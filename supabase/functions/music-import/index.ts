import { createClient } from "https://esm.sh/@supabase/supabase-js@2"

type ImportRequest = {
  source?: string
  external_id?: string
  work_type?: "album" | "ep" | "track" | "single"
}

type SpotifyWorkType = "album" | "ep" | "track" | "single"

type SpotifyToken = {
  accessToken: string
  expiresAt: number
}

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
}

let cachedToken: SpotifyToken | null = null

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders })
  }
  if (request.method !== "POST") {
    return json({ error: "Method not allowed" }, 405)
  }

  try {
    await requireAuthenticatedUser(request)
    const body = await request.json() as ImportRequest
    if (body.source !== "spotify" || !body.external_id || !body.work_type) {
      return json({ error: "source, external_id, and work_type are required." }, 400)
    }

    const admin = serviceClient()
    const existing = await findMusicWork(admin, body.external_id)
    if (existing) return json({ music_work_id: existing, created: false })

    const endpoint = body.work_type === "track" ? "/tracks/" : "/albums/"
    const response = await spotifyRequest(endpoint + encodeURIComponent(body.external_id))
    const spotifyItem = await response.json() as Record<string, unknown>
    const artist = firstArtist(spotifyItem)
    const artistID = await findOrCreateArtist(admin, artist)
    const isTrack = body.work_type === "track"
    const album = isTrack ? spotifyItem.album as Record<string, unknown> : spotifyItem
    const workType = isTrack ? "track" : spotifyWorkType(spotifyItem)

    const { data: work, error: workError } = await admin
      .from("music_works")
      .insert({
        title: spotifyItem.name,
        work_type: workType,
        primary_artist_id: artistID,
        artist_display_name: artistDisplayName(spotifyItem.artists as Array<{ name: string }>),
        release_date: releaseDate(album.release_date as string, album.release_date_precision as string),
        cover_art_url: imageURL(album.images as Array<{ url: string }>),
        external_ids: { spotify: body.external_id },
      })
      .select("id")
      .single()
    if (workError) throw workError

    if (!isTrack) {
      await createEditionAndTracks(admin, work.id, spotifyItem, artistID)
    }

    return json({ music_work_id: work.id, created: true })
  } catch (error) {
    console.error(error)
    return json({ error: error instanceof Error ? error.message : "Music import failed." }, 500)
  }
})

async function requireAuthenticatedUser(request: Request): Promise<void> {
  const authorization = request.headers.get("Authorization")
  const url = Deno.env.get("SUPABASE_URL")
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY")
  if (!authorization || !url || !anonKey) throw new Error("Authentication is required.")

  const client = createClient(url, anonKey, {
    global: { headers: { Authorization: authorization } },
  })
  const { data, error } = await client.auth.getUser()
  if (error || !data.user) throw new Error("Authentication is required.")
}

function serviceClient() {
  const url = Deno.env.get("SUPABASE_URL")
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")
  if (!url || !serviceRoleKey) throw new Error("Supabase service configuration is unavailable.")
  return createClient(url, serviceRoleKey)
}

async function findMusicWork(client: ReturnType<typeof serviceClient>, spotifyID: string): Promise<string | null> {
  const { data, error } = await client
    .from("music_works")
    .select("id")
    .contains("external_ids", { spotify: spotifyID })
    .maybeSingle()
  if (error) throw error
  return data?.id ?? null
}

async function findOrCreateArtist(
  client: ReturnType<typeof serviceClient>,
  artist: Record<string, unknown>,
): Promise<string> {
  const spotifyID = artist.id as string
  const { data: existing, error: lookupError } = await client
    .from("artists")
    .select("id")
    .contains("external_ids", { spotify: spotifyID })
    .maybeSingle()
  if (lookupError) throw lookupError
  if (existing) return existing.id

  const { data: created, error: insertError } = await client
    .from("artists")
    .insert({
      name: artist.name,
      image_url: imageURL(artist.images as Array<{ url: string }>),
      external_ids: { spotify: spotifyID },
    })
    .select("id")
    .single()
  if (insertError) throw insertError
  return created.id
}

function firstArtist(item: Record<string, unknown>): Record<string, unknown> {
  const artists = item.artists as Array<Record<string, unknown>> | undefined
  const artist = artists?.[0]
  if (!artist?.id || !artist.name) throw new Error("Spotify item has no primary artist.")
  return artist
}

async function createEditionAndTracks(
  client: ReturnType<typeof serviceClient>,
  musicWorkID: string,
  album: Record<string, unknown>,
  artistID: string,
): Promise<void> {
  const { data: edition, error: editionError } = await client
    .from("release_editions")
    .insert({
      music_work_id: musicWorkID,
      title: album.name,
      release_date: releaseDate(album.release_date as string, album.release_date_precision as string),
      label: album.label,
      external_ids: { spotify: album.id },
    })
    .select("id")
    .single()
  if (editionError) throw editionError

  const tracks = (album.tracks as { items?: Array<Record<string, unknown>> } | undefined)?.items ?? []
  if (tracks.length === 0) return

  const { error: trackError } = await client.from("tracks").insert(
    tracks.map((track) => ({
      music_work_id: musicWorkID,
      release_edition_id: edition.id,
      title: track.name,
      track_number: track.track_number,
      duration_ms: track.duration_ms,
      primary_artist_id: artistID,
      artist_display_name: artistDisplayName(track.artists as Array<{ name: string }>),
      external_ids: { spotify: track.id },
    })),
  )
  if (trackError) throw trackError
}

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  })
}

async function spotifyRequest(path: string): Promise<Response> {
  const token = await spotifyAccessToken()
  const response = await fetch("https://api.spotify.com/v1" + path, {
    headers: { Authorization: "Bearer " + token },
  })
  if (!response.ok) throw new Error("Spotify request failed (" + response.status + ").")
  return response
}

async function spotifyAccessToken(): Promise<string> {
  const now = Date.now()
  if (cachedToken && cachedToken.expiresAt > now + 60_000) {
    return cachedToken.accessToken
  }

  const clientID = Deno.env.get("SPOTIFY_CLIENT_ID")
  const clientSecret = Deno.env.get("SPOTIFY_CLIENT_SECRET")
  if (!clientID || !clientSecret) {
    throw new Error("Spotify Edge Function secrets are not configured.")
  }

  const response = await fetch("https://accounts.spotify.com/api/token", {
    method: "POST",
    headers: {
      Authorization: "Basic " + btoa(clientID + ":" + clientSecret),
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body: "grant_type=client_credentials",
  })
  if (!response.ok) throw new Error("Spotify token request failed (" + response.status + ").")

  const payload = await response.json() as { access_token: string; expires_in: number }
  cachedToken = {
    accessToken: payload.access_token,
    expiresAt: now + (payload.expires_in * 1_000),
  }
  return cachedToken.accessToken
}

function spotifyWorkType(item: Record<string, unknown>): SpotifyWorkType {
  if (item.type === "track") return "track"
  if (item.album_type === "single") return "single"
  if (item.album_type === "ep") return "ep"
  return "album"
}

function releaseDate(value?: string, precision?: string): string | null {
  if (!value) return null
  if (precision === "year" || value.length === 4) return value + "-01-01"
  if (precision === "month" || value.length === 7) return value + "-01"
  return value
}

function artistDisplayName(artists: Array<{ name: string }> = []): string {
  return artists.map((artist) => artist.name).join(", ")
}

function imageURL(images: Array<{ url: string }> = []): string | null {
  return images[0]?.url ?? null
}

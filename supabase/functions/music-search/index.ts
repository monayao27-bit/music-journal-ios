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
    const body = await request.json() as { query?: string; limit?: number }
    const query = body.query?.trim()
    if (!query) return json({ error: "A search query is required." }, 400)

    const limit = Math.min(Math.max(Number(body.limit) || 10, 1), 10)
    const response = await spotifyRequest(
      "/search?" + new URLSearchParams({ q: query, type: "album,track", limit: String(limit) }),
    )
    const data = await response.json() as {
      albums?: { items: Array<Record<string, unknown>> }
      tracks?: { items: Array<Record<string, unknown>> }
    }

    const albums = (data.albums?.items ?? []).map((album) => ({
      source: "spotify",
      external_id: album.id,
      title: album.name,
      artist_display_name: artistDisplayName(album.artists as Array<{ name: string }>),
      work_type: spotifyWorkType(album),
      release_date: releaseDate(album.release_date as string, album.release_date_precision as string),
      cover_art_url: imageURL(album.images as Array<{ url: string }>),
    }))
    const tracks = (data.tracks?.items ?? []).map((track) => {
      const album = track.album as Record<string, unknown> | undefined
      return {
        source: "spotify",
        external_id: track.id,
        title: track.name,
        artist_display_name: artistDisplayName(track.artists as Array<{ name: string }>),
        work_type: "track",
        release_date: releaseDate(album?.release_date as string, album?.release_date_precision as string),
        cover_art_url: imageURL(album?.images as Array<{ url: string }>),
      }
    })

    return json({ results: [...albums, ...tracks] })
  } catch (error) {
    console.error(error)
    return json({ error: error instanceof Error ? error.message : "Music search failed." }, 500)
  }
})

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

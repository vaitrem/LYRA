// Netlify Function: YouTube Data API proxy
// Required Netlify environment variable: YOUTUBE_API_KEY
exports.handler = async (event) => {
  const headers = {
    "Content-Type": "application/json; charset=utf-8",
    "Cache-Control": "public, max-age=60"
  };

  const key = process.env.YOUTUBE_API_KEY;
  if (!key) {
    return {
      statusCode: 503,
      headers,
      body: JSON.stringify({
        error: {
          message: "YouTube search is not configured. Add YOUTUBE_API_KEY in Netlify environment variables."
        }
      })
    };
  }

  const q = String((event.queryStringParameters || {}).q || "").trim();
  const requested = Number((event.queryStringParameters || {}).maxResults || 8);
  const maxResults = Math.max(1, Math.min(10, Number.isFinite(requested) ? requested : 8));

  if (!q || q.length > 150) {
    return {
      statusCode: 400,
      headers,
      body: JSON.stringify({ error: { message: "Enter a search term of up to 150 characters." } })
    };
  }

  try {
    const params = new URLSearchParams({
      part: "snippet",
      type: "video",
      videoEmbeddable: "true",
      videoCategoryId: "10",
      maxResults: String(maxResults),
      q,
      key
    });

    const response = await fetch("https://www.googleapis.com/youtube/v3/search?" + params.toString());
    const data = await response.json();

    if (!response.ok) {
      return {
        statusCode: response.status,
        headers,
        body: JSON.stringify(data)
      };
    }

    return {
      statusCode: 200,
      headers,
      body: JSON.stringify(data)
    };
  } catch (error) {
    return {
      statusCode: 502,
      headers,
      body: JSON.stringify({ error: { message: "Unable to contact YouTube right now." } })
    };
  }
};

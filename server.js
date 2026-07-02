const PORT = parseInt(process.env.PORT ?? "3000");
const BASE_URL = process.env.BASE_URL
  ?? (process.env.RAILWAY_PUBLIC_DOMAIN ? `https://${process.env.RAILWAY_PUBLIC_DOMAIN}` : `http://localhost:${PORT}`);
const PUBLIC_DIR = process.env.PUBLIC_DIR ?? null;

const links = new Map(); // code -> { code, url, shortUrl, hits, createdAt }

const CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
function randomCode() {
  let s = "";
  for (let i = 0; i < 6; i++) s += CHARS[Math.floor(Math.random() * 62)];
  return s;
}

function corsHeaders() {
  return {
    "Access-Control-Allow-Origin": "*",
    "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type",
  };
}

function json(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { "Content-Type": "application/json", ...corsHeaders() },
  });
}

async function serveStatic(pathname) {
  if (!PUBLIC_DIR) return null;
  const { join } = await import("path");
  const { existsSync } = await import("fs");
  let filePath = join(PUBLIC_DIR, pathname === "/" ? "index.html" : pathname);
  if (existsSync(filePath)) {
    const file = Bun.file(filePath);
    return new Response(file, { headers: corsHeaders() });
  }
  return null;
}

Bun.serve({
  port: PORT,
  async fetch(req) {
    const url = new URL(req.url);
    const { pathname } = url;
    const method = req.method.toUpperCase();

    // OPTIONS preflight
    if (method === "OPTIONS") {
      return new Response(null, { status: 204, headers: corsHeaders() });
    }

    // Static files take priority over short codes
    if (PUBLIC_DIR && method === "GET") {
      const staticRes = await serveStatic(pathname);
      if (staticRes) return staticRes;
    }

    // POST /api/links
    if (method === "POST" && pathname === "/api/links") {
      let body;
      try {
        body = await req.json();
      } catch {
        return json({ error: "Invalid JSON" }, 400);
      }
      const rawUrl = body?.url;
      let parsed;
      try {
        parsed = new URL(rawUrl);
      } catch {
        return json({ error: "Invalid URL" }, 400);
      }
      if (parsed.protocol !== "http:" && parsed.protocol !== "https:") {
        return json({ error: "URL must use http or https" }, 400);
      }
      let code;
      do { code = randomCode(); } while (links.has(code));
      const entry = {
        code,
        url: rawUrl,
        shortUrl: `${BASE_URL}/${code}`,
        hits: 0,
        createdAt: new Date().toISOString(),
      };
      links.set(code, entry);
      return json(entry, 201);
    }

    // GET /api/links
    if (method === "GET" && pathname === "/api/links") {
      return json([...links.values()]);
    }

    // GET /:code — redirect
    if (method === "GET" && pathname.length > 1) {
      const code = pathname.slice(1);
      const entry = links.get(code);
      if (!entry) return new Response("Not Found", { status: 404, headers: corsHeaders() });
      entry.hits++;
      return new Response(null, {
        status: 302,
        headers: { Location: entry.url, ...corsHeaders() },
      });
    }

    // 404 fallback
    return new Response("Not Found", { status: 404, headers: corsHeaders() });
  },
});

console.log(`Snip backend running on ${BASE_URL} (port ${PORT})`);

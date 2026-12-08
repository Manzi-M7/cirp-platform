// CIRP edge (Cloudflare Worker) - 602AZ
// UK-only access, origin lock header, real client IP, security headers.
// ORIGIN_URL (variable) and ORIGIN_SECRET (secret) are set in Cloudflare, never in code.
export default {
  async fetch(request, env) {
    // 1. UK-only: Cloudflare supplies the visitor's country
    if (request.cf?.country !== "GB") {
      return new Response(JSON.stringify({ message: "CIRP is only available in the UK" }), {
        status: 403, headers: { "content-type": "application/json" } });
    }
    // 2. Build the upstream URL: same path and query, on the API Gateway stage
    const incoming = new URL(request.url);
    const origin = new URL(env.ORIGIN_URL);
    const upstream = origin.origin + origin.pathname.replace(/\/$/, "") + incoming.pathname + incoming.search;
    // 3. Forward headers + origin-lock secret + real client IP
    const headers = new Headers(request.headers);
    headers.set("x-origin-verify", env.ORIGIN_SECRET);
    headers.set("x-client-ip", request.headers.get("CF-Connecting-IP") || "");
    const response = await fetch(upstream, {
      method: request.method, headers,
      body: ["GET", "HEAD"].includes(request.method) ? undefined : request.body,
      redirect: "manual" });
    // 4. Security headers on the way back
    const out = new Response(response.body, response);
    out.headers.set("Strict-Transport-Security", "max-age=31536000; includeSubDomains");
    out.headers.set("X-Content-Type-Options", "nosniff");
    out.headers.set("X-Frame-Options", "DENY");
    out.headers.set("Referrer-Policy", "no-referrer");
    return out;
  }
};

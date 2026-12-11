function jsonResponse(data: unknown, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      "Content-Type": "application/json; charset=utf-8",
      "Cache-Control": "no-store",
      "X-Content-Type-Options": "nosniff"
    }
  });
}
export default {
  async fetch(request: Request): Promise<Response> {
    const url = new URL(request.url);
    if (request.method !== "GET") {
      return jsonResponse({
        error: "Method not allowed"
      }, 405);
    }
    if (url.pathname === "/health") {
      return jsonResponse({
        status: "ok",
        service: "fanaticos360-backend",
        version: "0.1.0"
      });
    }
    return jsonResponse({
      error: "Endpoint not found"
    }, 404);
  }
};

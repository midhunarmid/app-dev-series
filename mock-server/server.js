// A tiny orders API for the networking and offline sessions (15, 16, 18, 24, 25).
// No dependencies: run with `node server.js` (Node 18+).
//
// From an Android emulator, the host machine is http://10.0.2.2:8080
// From the iOS simulator, desktop or web, it's http://localhost:8080
//
// The data is deliberately awkward, to reproduce the warm-up bugs:
//   - order A-1003 has status "on_hold", which old clients don't know (session 15)
//   - order A-1004 has no "note" field and a null tracking_url (session 24)
//   - cancelling a shipped order returns 409 (sessions 15 and 24)
//   - add ?slow=1 to any request to add a 2-second delay (session 14 search races)
//   - set FAIL_RATE=0.3 to make 30% of requests fail with 503 (sessions 16 and 18)

const http = require("http");
const fs = require("fs");
const path = require("path");
const { URL } = require("url");

const PORT = Number(process.env.PORT || 8080);
const FAIL_RATE = Number(process.env.FAIL_RATE || 0);
const TOKEN = "demo-token";

const orders = JSON.parse(fs.readFileSync(path.join(__dirname, "fixtures", "orders.json"), "utf8"));
const favourites = new Set();
const seenIdempotencyKeys = new Map();

function send(res, status, body) {
  res.writeHead(status, { "Content-Type": "application/json" });
  res.end(body === undefined ? "" : JSON.stringify(body));
}

function readBody(req) {
  return new Promise((resolve) => {
    let data = "";
    req.on("data", (c) => (data += c));
    req.on("end", () => {
      try { resolve(data ? JSON.parse(data) : {}); } catch { resolve({}); }
    });
  });
}

const withFavourite = (o) => ({ ...o, is_favourite: favourites.has(o.id) });

async function handle(req, res) {
  const url = new URL(req.url, `http://${req.headers.host}`);
  const parts = url.pathname.split("/").filter(Boolean); // ["v1", "orders", "42", "cancel"]

  if (url.searchParams.get("slow") === "1") await new Promise((r) => setTimeout(r, 2000));
  if (FAIL_RATE > 0 && Math.random() < FAIL_RATE) return send(res, 503, { code: "unavailable" });

  // POST /v1/token  { "username": "...", "password": "..." }  -> a fixed demo token
  if (req.method === "POST" && url.pathname === "/v1/token") {
    return send(res, 200, { access_token: TOKEN, refresh_token: "demo-refresh", expires_in: 900 });
  }

  // Everything else needs the token (sessions 15 and 24: auth interceptors)
  if (process.env.REQUIRE_AUTH === "1" && req.headers.authorization !== `Bearer ${TOKEN}`) {
    return send(res, 401, { code: "unauthorized" });
  }

  // GET /v1/orders?page=1&q=tea
  if (req.method === "GET" && parts[0] === "v1" && parts[1] === "orders" && parts.length === 2) {
    const page = Number(url.searchParams.get("page") || 1);
    const q = (url.searchParams.get("q") || "").toLowerCase();
    const filtered = orders.filter((o) => !q || (o.title || "").toLowerCase().includes(q));
    const size = 20;
    const items = filtered.slice((page - 1) * size, page * size).map(withFavourite);
    return send(res, 200, { page, has_more: page * size < filtered.length, items });
  }

  // GET /v1/orders/:id
  if (req.method === "GET" && parts[1] === "orders" && parts.length === 3) {
    const order = orders.find((o) => o.id === parts[2]);
    return order ? send(res, 200, withFavourite(order)) : send(res, 404, { code: "not_found" });
  }

  // POST /v1/orders/:id/favourite   { "favourite": true }
  if (req.method === "POST" && parts[1] === "orders" && parts[3] === "favourite") {
    const body = await readBody(req);
    if (body.favourite) favourites.add(parts[2]); else favourites.delete(parts[2]);
    return send(res, 204);
  }

  // POST /v1/orders/:id/cancel  (Idempotency-Key header honoured, session 16 outbox)
  if (req.method === "POST" && parts[1] === "orders" && parts[3] === "cancel") {
    const key = req.headers["idempotency-key"];
    if (key && seenIdempotencyKeys.has(key)) return send(res, 200, seenIdempotencyKeys.get(key));
    const order = orders.find((o) => o.id === parts[2]);
    if (!order) return send(res, 404, { code: "not_found" });
    if (order.status === "shipped" || order.status === "delivered") {
      return send(res, 409, { code: "already_shipped", message: "This order has already shipped." });
    }
    order.status = "cancelled";
    const result = { id: order.id, status: order.status };
    if (key) seenIdempotencyKeys.set(key, result);
    return send(res, 200, result);
  }

  send(res, 404, { code: "no_route" });
}

http.createServer((req, res) => {
  handle(req, res).catch((e) => send(res, 500, { code: "server_error", message: String(e) }));
}).listen(PORT, () => console.log(`orders mock server on http://localhost:${PORT}`));

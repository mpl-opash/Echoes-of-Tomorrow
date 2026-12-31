// Cloudflare Worker template for Echoes of Tomorrow public lobby matchmaking.
// Bind a KV namespace as ROOMS_KV (or upgrade to a Durable Object for strong consistency).
const ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

function json(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      "Content-Type": "application/json; charset=utf-8",
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Methods": "GET,POST,DELETE,OPTIONS",
      "Access-Control-Allow-Headers": "Content-Type,X-Host-Token"
    }
  });
}

function makeCode() {
  const bytes = new Uint8Array(6);
  crypto.getRandomValues(bytes);
  return Array.from(bytes, (b) => ALPHABET[b % ALPHABET.length]).join("");
}

function makeToken() {
  const bytes = new Uint8Array(24);
  crypto.getRandomValues(bytes);
  return Array.from(bytes, (b) => b.toString(16).padStart(2, "0")).join("");
}

function safeEqual(a, b) {
  if (typeof a !== "string" || typeof b !== "string" || a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return diff === 0;
}

export default {
  async fetch(request, env) {
    if (request.method === "OPTIONS") return json({}, 204);
    const url = new URL(request.url);
    const path = url.pathname;

    if (request.method === "GET" && path === "/health") {
      return json({ ok: true });
    }
    if (request.method === "GET" && path === "/rooms") {
      const version = url.searchParams.get("version") || "";
      const list = await env.ROOMS_KV.list({ prefix: "room:" });
      const rooms = [];
      for (const key of list.keys) {
        const raw = await env.ROOMS_KV.get(key.name, "json");
        if (!raw || (version && raw.version !== version)) continue;
        rooms.push({ code: raw.code, name: raw.name, host: raw.host, port: raw.port, version: raw.version });
      }
      return json({ rooms });
    }
    if (request.method === "POST" && path === "/rooms") {
      const body = await request.json().catch(() => null);
      if (!body || !body.host || !body.version) return json({ error: "Invalid room parameters" }, 400);
      const port = Number(body.port ?? 27845);
      if (!Number.isInteger(port) || port < 1024 || port > 65535) return json({ error: "Invalid port" }, 400);
      const code = makeCode();
      const token = makeToken();
      const room = { code, name: String(body.name || "Nova Meridian").slice(0, 32), host: String(body.host).trim(), port, version: String(body.version).slice(0, 16), token };
      await env.ROOMS_KV.put(`room:${code}`, JSON.stringify(room), { expirationTtl: 60 });
      return json(room, 201);
    }
    const match = path.match(/^\/rooms\/([A-Z0-9]{6})(\/join|\/heartbeat)?$/i);
    if (match) {
      const code = match[1].toUpperCase();
      const action = match[2] || "";
      const room = await env.ROOMS_KV.get(`room:${code}`, "json");
      if (!room) return json({ error: "Room not found" }, 404);
      if (request.method === "POST" && action === "/join") {
        const body = await request.json().catch(() => ({}));
        if (String(body.version || "") !== room.version) return json({ error: "Version mismatch" }, 409);
        return json({ code: room.code, name: room.name, host: room.host, port: room.port, version: room.version });
      }
      const token = request.headers.get("X-Host-Token") || "";
      if (!safeEqual(token, room.token)) return json({ error: "Invalid host token" }, 403);
      if (request.method === "POST" && action === "/heartbeat") {
        await env.ROOMS_KV.put(`room:${code}`, JSON.stringify(room), { expirationTtl: 60 });
        return json({ ok: true, code });
      }
      if (request.method === "DELETE" && action === "") {
        await env.ROOMS_KV.delete(`room:${code}`);
        return json({ ok: true });
      }
    }
    return json({ error: "Not found" }, 404);
  }
};

import http from "node:http";
import crypto from "node:crypto";
import path from "node:path";

const MAX_BODY_BYTES = 4096;
const ROOM_TTL_MS = 45_000;
const RATE_WINDOW_MS = 10_000;
const RATE_MAX_REQUESTS = 40;
const ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

function makeCode() {
  const bytes = crypto.randomBytes(6);
  return Array.from(bytes, (b) => ALPHABET[b % ALPHABET.length]).join("");
}

function makeToken() {
  return crypto.randomBytes(24).toString("hex");
}

function safeEqual(a, b) {
  if (typeof a !== "string" || typeof b !== "string") return false;
  const bufA = Buffer.from(a);
  const bufB = Buffer.from(b);
  if (bufA.length !== bufB.length) return false;
  return crypto.timingSafeEqual(bufA, bufB);
}

function isValidHost(value) {
  if (typeof value !== "string") return false;
  const trimmed = value.trim();
  if (trimmed.length < 3 || trimmed.length > 64) return false;
  return /^[a-zA-Z0-9.-]+$/.test(trimmed);
}

function readJson(req) {
  return new Promise((resolve, reject) => {
    let size = 0;
    const chunks = [];
    req.on("data", (chunk) => {
      size += chunk.length;
      if (size > MAX_BODY_BYTES) {
        reject(Object.assign(new Error("Payload too large"), { status: 413 }));
        req.destroy();
        return;
      }
      chunks.push(chunk);
    });
    req.on("end", () => {
      if (chunks.length === 0) return resolve({});
      try {
        resolve(JSON.parse(Buffer.concat(chunks).toString("utf8")));
      } catch {
        reject(Object.assign(new Error("Invalid JSON"), { status: 400 }));
      }
    });
    req.on("error", reject);
  });
}

function sendJson(res, status, data) {
  const body = JSON.stringify(data);
  res.writeHead(status, {
    "Content-Type": "application/json; charset=utf-8",
    "Content-Length": Buffer.byteLength(body),
    "Access-Control-Allow-Origin": "*",
    "Access-Control-Allow-Methods": "GET,POST,DELETE,OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type,X-Host-Token"
  });
  res.end(body);
}

export function createMatchmakerServer({ ttlMs = ROOM_TTL_MS } = {}) {
  const rooms = new Map();
  const buckets = new Map();

  function prune() {
    const now = Date.now();
    for (const [code, room] of rooms) {
      if (now - room.updatedAt > ttlMs) rooms.delete(code);
    }
    for (const [ip, bucket] of buckets) {
      if (now - bucket.start > RATE_WINDOW_MS) buckets.delete(ip);
    }
  }

  function rateAllowed(ip) {
    const now = Date.now();
    const bucket = buckets.get(ip);
    if (!bucket || now - bucket.start > RATE_WINDOW_MS) {
      buckets.set(ip, { start: now, count: 1 });
      return true;
    }
    bucket.count += 1;
    return bucket.count <= RATE_MAX_REQUESTS;
  }

  const server = http.createServer(async (req, res) => {
    prune();
    if (req.method === "OPTIONS") return sendJson(res, 204, {});
    const ip = req.socket.remoteAddress || "unknown";
    if (!rateAllowed(ip)) return sendJson(res, 429, { error: "Rate limit exceeded" });

    const url = new URL(req.url || "/", "http://localhost");
    const path = url.pathname;

    try {
      if (req.method === "GET" && path === "/health") {
        return sendJson(res, 200, { ok: true, rooms: rooms.size });
      }

      if (req.method === "GET" && path === "/rooms") {
        const versionFilter = url.searchParams.get("version") || "";
        const list = [];
        for (const room of rooms.values()) {
          if (versionFilter && room.version !== versionFilter) continue;
          list.push({
            code: room.code,
            name: room.name,
            host: room.host,
            port: room.port,
            version: room.version,
            updatedAt: room.updatedAt
          });
        }
        return sendJson(res, 200, { rooms: list });
      }

      if (req.method === "POST" && path === "/rooms") {
        const body = await readJson(req);
        const name = String(body.name || "Nova Meridian").trim().slice(0, 32);
        const host = String(body.host || "").trim();
        const port = Number(body.port ?? 27845);
        const version = String(body.version || "").trim().slice(0, 16);
        if (!isValidHost(host) || !Number.isInteger(port) || port < 1024 || port > 65535 || !version) {
          return sendJson(res, 400, { error: "Invalid room parameters" });
        }
        let code = makeCode();
        while (rooms.has(code)) code = makeCode();
        const token = makeToken();
        const room = { code, name, host, port, version, token, updatedAt: Date.now() };
        rooms.set(code, room);
        return sendJson(res, 201, { code, name, host, port, version, token });
      }

      const match = path.match(/^\/rooms\/([A-Z0-9]{6})(\/join|\/heartbeat)?$/i);
      if (match) {
        const code = match[1].toUpperCase();
        const action = match[2] || "";
        const room = rooms.get(code);
        if (!room) return sendJson(res, 404, { error: "Room not found" });

        if (req.method === "POST" && action === "/join") {
          const body = await readJson(req);
          if (String(body.version || "") !== room.version) {
            return sendJson(res, 409, { error: "Version mismatch", expected: room.version });
          }
          return sendJson(res, 200, { code: room.code, name: room.name, host: room.host, port: room.port, version: room.version });
        }

        const token = String(req.headers["x-host-token"] || "");
        if (!safeEqual(token, room.token)) {
          return sendJson(res, 403, { error: "Invalid host token" });
        }

        if (req.method === "POST" && action === "/heartbeat") {
          room.updatedAt = Date.now();
          return sendJson(res, 200, { ok: true, code: room.code });
        }
        if (req.method === "DELETE" && action === "") {
          rooms.delete(code);
          return sendJson(res, 200, { ok: true });
        }
      }

      return sendJson(res, 404, { error: "Not found" });
    } catch (err) {
      const status = err?.status || 500;
      return sendJson(res, status, { error: status === 500 ? "Internal error" : err.message });
    }
  });

  return server;
}

if (process.argv[1] && path.basename(process.argv[1]) === "matchmaker.mjs") {
  const port = Number(process.env.PORT || 8787);
  const host = process.env.HOST || "127.0.0.1";
  const server = createMatchmakerServer();
  server.listen(port, host, () => {
    console.log(`Echoes matchmaker listening on http://${host}:${port}`);
  });
}

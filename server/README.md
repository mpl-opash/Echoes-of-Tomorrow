# Echoes of Tomorrow — Matchmaking Lobby Server

Optional lightweight lobby server for room-code registration, version checking, and discovery across networks.

## Local run (zero dependencies, Node.js 18+)
```powershell
node server/matchmaker.mjs
```
Defaults to `http://127.0.0.1:8787`. Override with `HOST` and `PORT` environment variables.

## Automated test
```powershell
node --test server/test_matchmaker.mjs
```

## Public internet deployment (Cloudflare Workers)
Deploy `server/worker.js` with a bound KV namespace named `ROOMS_KV` (or Durable Object for strong consistency). Set the resulting `https://...` URL in the game's multiplayer lobby endpoint. Note: direct ENet UDP 27845 still requires a reachable host port or VPN/relay for players behind symmetric NAT.

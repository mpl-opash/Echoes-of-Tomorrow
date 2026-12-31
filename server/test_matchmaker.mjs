import test from "node:test";
import assert from "node:assert/strict";
import { createMatchmakerServer } from "./matchmaker.mjs";

async function startServer() {
  const server = createMatchmakerServer({ ttlMs: 5000 });
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  const { port } = server.address();
  return { server, base: `http://127.0.0.1:${port}` };
}

test("matchmaker full room lifecycle and security checks", async () => {
  const { server, base } = await startServer();
  try {
    const health = await fetch(`${base}/health`).then((r) => r.json());
    assert.equal(health.ok, true);

    const bad = await fetch(`${base}/rooms`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ name: "Bad", host: "http://evil", port: 80, version: "1.0.0" })
    });
    assert.equal(bad.status, 400);

    const createdRes = await fetch(`${base}/rooms`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ name: "Nova Squad", host: "192.168.1.20", port: 27845, version: "1.0.0" })
    });
    assert.equal(createdRes.status, 201);
    const created = await createdRes.json();
    assert.equal(created.code.length, 6);
    assert.equal(created.token.length, 48);

    const listed = await fetch(`${base}/rooms?version=1.0.0`).then((r) => r.json());
    assert.equal(listed.rooms.length, 1);
    assert.equal(listed.rooms[0].token, undefined);

    const mismatch = await fetch(`${base}/rooms/${created.code}/join`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ version: "0.74" })
    });
    assert.equal(mismatch.status, 409);

    const joined = await fetch(`${base}/rooms/${created.code}/join`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ version: "1.0.0" })
    });
    assert.equal(joined.status, 200);
    const joinData = await joined.json();
    assert.equal(joinData.host, "192.168.1.20");

    const badToken = await fetch(`${base}/rooms/${created.code}/heartbeat`, {
      method: "POST",
      headers: { "X-Host-Token": "wrong" }
    });
    assert.equal(badToken.status, 403);

    const hb = await fetch(`${base}/rooms/${created.code}/heartbeat`, {
      method: "POST",
      headers: { "X-Host-Token": created.token }
    });
    assert.equal(hb.status, 200);

    const del = await fetch(`${base}/rooms/${created.code}`, {
      method: "DELETE",
      headers: { "X-Host-Token": created.token }
    });
    assert.equal(del.status, 200);

    const empty = await fetch(`${base}/rooms`).then((r) => r.json());
    assert.equal(empty.rooms.length, 0);
  } finally {
    server.close();
  }
});

// node --test tests/web.test.mjs: the site's files fit together and the Worker routes requests correctly. No network.
import assert from "node:assert/strict";
import { existsSync, readFileSync } from "node:fs";
import test from "node:test";

const read = (p) => readFileSync(new URL(`../${p}`, import.meta.url), "utf8");
const exists = (p) => existsSync(new URL(`../${p}`, import.meta.url));
const html = read("web/index.html");

test("every local link and file on the landing page exists", () => {
  for (const [, url] of html.matchAll(/(?:href|src)="([^"]+)"/g)) {
    if (/^(https?:|mailto:)/.test(url)) continue;
    if (url.startsWith("#")) { assert.ok(html.includes(`id="${url.slice(1)}"`), `no element for ${url}`); continue; }
    const p = `web${url.split(/[?#]/)[0]}`;
    assert.ok(exists(p.endsWith("/") ? `${p}index.html` : p) && !p.endsWith("/") || exists(`${p}index.html`) || exists(`${p}.html`), `missing ${url}`);
  }
});

test("every id app.js looks up is on the page", () => {
  for (const [, id] of read("web/app.js").matchAll(/\$\("([\w-]+)"\)/g)) assert.ok(html.includes(`id="${id}"`), `missing #${id}`);
});

test("the site and the brand folder share the same tokens", () => assert.equal(read("web/tokens.css"), read("brand/tokens.css")));

test("every file the README links to exists", () => {
  for (const [, p] of read("README.md").matchAll(/\]\((?!https?:)([^)]+)\)/g)) assert.ok(exists(p), `missing ${p}`);
});

test("the Worker redirects the old host, serves pages, limits lookups and uses its cache", async () => {
  const { default: worker } = await import("../worker/index.js");
  let cached;
  globalThis.caches = { default: { match: async () => cached, put: async () => {} } };
  const env = { ASSETS: { fetch: async () => new Response("page") }, LIMITER: { limit: async () => ({ success: false }) } };
  const get = (u) => worker.fetch(new Request(u), env, { waitUntil() {} });
  const moved = await get("https://carton.jaybulb.com/support");
  assert.equal(moved.status, 301);
  assert.equal(moved.headers.get("location"), "https://cartons.jaybulb.com/support");
  assert.equal(await (await get("https://cartons.jaybulb.com/")).text(), "page");
  assert.equal(await (await get("https://cartons.jaybulb.com/api/track/not-a-number")).text(), "page");
  assert.equal((await get("https://cartons.jaybulb.com/api/track/1Z999AA10123456784")).status, 429);
  cached = new Response("hit");
  assert.equal(await (await get("https://cartons.jaybulb.com/api/track/1Z999AA10123456784")).text(), "hit");
});

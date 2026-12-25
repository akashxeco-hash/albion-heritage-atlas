/**
 * Albion Heritage Atlas — Zero-Dependency Node.js REST API
 * Serves curated British & Christian heritage entries, filters, maps, study paths, and quizzes.
 */
const http = require("node:http");
const fs = require("node:fs");
const path = require("node:path");
const { URL } = require("node:url");

const CATALOG_PATH = path.resolve(__dirname, "../data/heritage_catalog.json");
const catalog = JSON.parse(fs.readFileSync(CATALOG_PATH, "utf-8"));

const PORT = Number(process.env.PORT || 8080);
const HOST = process.env.K_SERVICE ? "0.0.0.0" : "127.0.0.1";

function sendJson(res, status, payload) {
  res.writeHead(status, {
    "Content-Type": "application/json; charset=utf-8",
    "Access-Control-Allow-Origin": "*",
    "Access-Control-Allow-Methods": "GET, OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type",
  });
  res.end(JSON.stringify(payload));
}

function filterItems(params) {
  const nation = params.get("nation");
  const category = params.get("category");
  const era = params.get("era");
  const county = params.get("county");
  const occupation = params.get("occupation");
  const q = (params.get("q") || "").trim().toLowerCase();

  return catalog.items.filter((item) => {
    if (nation && nation !== "All" && item.nation !== nation && item.nation !== "All Britain") return false;
    if (category && category !== "All" && item.category !== category) return false;
    if (era && era !== "All" && item.era !== era) return false;
    if (county && county !== "All" && item.county !== county) return false;
    if (occupation && occupation !== "All" && !item.occupations.includes(occupation)) return false;
    if (q) {
      const hay = [
        item.title,
        item.subtitle,
        item.region,
        item.county,
        item.summary,
        item.christianHeritageNote,
        ...(item.tags || []),
      ]
        .join(" ")
        .toLowerCase();
      if (!hay.includes(q)) return false;
    }
    return true;
  });
}

const server = http.createServer((req, res) => {
  if (req.method === "OPTIONS") {
    res.writeHead(204, {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Methods": "GET, OPTIONS",
      "Access-Control-Allow-Headers": "Content-Type",
    });
    res.end();
    return;
  }

  const url = new URL(req.url || "/", `http://localhost:${PORT}`);
  const pathname = url.pathname;

  if (pathname === "/api/health") {
    return sendJson(res, 200, {
      status: "ok",
      app: catalog.app.name,
      version: catalog.app.version,
      counts: {
        items: catalog.items.length,
        categories: catalog.categories.length,
        studyPaths: catalog.studyPaths.length,
        quizQuestions: catalog.quizQuestions.length,
      },
    });
  }

  if (pathname === "/api/filters") {
    const counties = Array.from(new Set(catalog.items.map((i) => i.county))).sort();
    return sendJson(res, 200, {
      nations: catalog.app.nations,
      categories: catalog.categories,
      eras: catalog.eras,
      occupations: catalog.occupations,
      counties,
      presets: catalog.presets,
    });
  }

  if (pathname === "/api/entries") {
    const filtered = filterItems(url.searchParams);
    return sendJson(res, 200, { total: filtered.length, items: filtered });
  }

  if (pathname.startsWith("/api/entries/")) {
    const id = decodeURIComponent(pathname.replace("/api/entries/", ""));
    const found = catalog.items.find((i) => i.id === id);
    if (!found) return sendJson(res, 404, { error: "Entry not found" });
    return sendJson(res, 200, found);
  }

  if (pathname === "/api/sites") {
    const mapped = catalog.items.filter((i) => i.mapCoords && typeof i.mapCoords.x === "number");
    return sendJson(res, 200, { regions: catalog.mapRegions, sites: mapped });
  }

  if (pathname === "/api/paths") {
    return sendJson(res, 200, { studyPaths: catalog.studyPaths });
  }

  if (pathname === "/api/quiz") {
    const category = url.searchParams.get("category");
    const nation = url.searchParams.get("nation");
    let pool = catalog.quizQuestions;
    if (category && category !== "All") pool = pool.filter((q) => q.category === category);
    if (nation && nation !== "All") pool = pool.filter((q) => q.nation === nation || q.nation === "All Britain");
    return sendJson(res, 200, { total: pool.length, questions: pool });
  }

  if (pathname === "/") {
    return sendJson(res, 200, {
      name: catalog.app.name,
      subtitle: catalog.app.subtitle,
      endpoints: ["/api/health", "/api/filters", "/api/entries", "/api/entries/:id", "/api/sites", "/api/paths", "/api/quiz"],
    });
  }

  return sendJson(res, 404, { error: "Not found" });
});

server.listen(PORT, HOST, () => {
  console.log(`Albion Heritage Atlas API listening at http://localhost:${PORT}`);
});

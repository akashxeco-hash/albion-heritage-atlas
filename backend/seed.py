#!/usr/bin/env python3
"""Seeds albion_heritage.db from data/heritage_catalog.json."""
import json
import os
import sqlite3

BASE_DIR = "/home/antigravity/albion_heritage_atlas"
CATALOG_PATH = os.path.join(BASE_DIR, "data", "heritage_catalog.json")
SCHEMA_PATH = os.path.join(BASE_DIR, "backend", "schema.sql")
DB_PATH = os.path.join(BASE_DIR, "backend", "albion_heritage.db")

with open(CATALOG_PATH, "r", encoding="utf-8") as f:
    catalog = json.load(f)

with open(SCHEMA_PATH, "r", encoding="utf-8") as f:
    schema_sql = f.read()

if os.path.exists(DB_PATH):
    os.remove(DB_PATH)

conn = sqlite3.connect(DB_PATH)
cur = conn.cursor()
cur.executescript(schema_sql)

for c in catalog["categories"]:
    cur.execute(
        "INSERT INTO categories (id, name, icon, description) VALUES (?, ?, ?, ?)",
        (c["id"], c["name"], c["icon"], c["desc"]),
    )

for it in catalog["items"]:
    coords = it.get("mapCoords") or {}
    cur.execute(
        """
        INSERT INTO items (
            id, title, subtitle, category_id, nation, region, county, era,
            year_label, summary, christian_heritage_note, etiquette_or_tip,
            map_x, map_y, tags_json, occupations_json
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """,
        (
            it["id"],
            it["title"],
            it["subtitle"],
            it["category"],
            it["nation"],
            it["region"],
            it["county"],
            it["era"],
            it["year"],
            it["summary"],
            it["christianHeritageNote"],
            it["etiquetteOrTip"],
            coords.get("x"),
            coords.get("y"),
            json.dumps(it.get("tags", []), ensure_ascii=False),
            json.dumps(it.get("occupations", []), ensure_ascii=False),
        ),
    )
    for link in it.get("links", []):
        cur.execute(
            "INSERT INTO store_links (item_id, label, url, link_type) VALUES (?, ?, ?, ?)",
            (it["id"], link["label"], link["url"], link["type"]),
        )

for p in catalog["studyPaths"]:
    cur.execute(
        "INSERT INTO study_paths (id, title, subtitle, duration, level, item_ids_json) VALUES (?, ?, ?, ?, ?, ?)",
        (p["id"], p["title"], p["subtitle"], p["duration"], p["level"], json.dumps(p["itemIds"])),
    )

for q in catalog["quizQuestions"]:
    cur.execute(
        "INSERT INTO quiz_questions (id, category_id, nation, question, options_json, answer_index, explanation) VALUES (?, ?, ?, ?, ?, ?, ?)",
        (q["id"], q["category"], q["nation"], q["question"], json.dumps(q["options"]), q["answer"], q["explanation"]),
    )

conn.commit()
counts = {}
for tbl in ("categories", "items", "store_links", "study_paths", "quiz_questions"):
    counts[tbl] = cur.execute(f"SELECT COUNT(*) FROM {tbl}").fetchone()[0]
conn.close()
print("Seeded SQLite database:", DB_PATH, counts)

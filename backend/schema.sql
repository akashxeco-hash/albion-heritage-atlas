-- Albion Heritage Atlas — Relational Database Schema (SQLite / PostgreSQL compatible)

CREATE TABLE IF NOT EXISTS categories (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    icon TEXT NOT NULL,
    description TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS items (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    subtitle TEXT NOT NULL,
    category_id TEXT NOT NULL REFERENCES categories(id),
    nation TEXT NOT NULL,
    region TEXT NOT NULL,
    county TEXT NOT NULL,
    era TEXT NOT NULL,
    year_label TEXT NOT NULL,
    summary TEXT NOT NULL,
    christian_heritage_note TEXT NOT NULL,
    etiquette_or_tip TEXT NOT NULL,
    map_x REAL,
    map_y REAL,
    tags_json TEXT NOT NULL DEFAULT '[]',
    occupations_json TEXT NOT NULL DEFAULT '[]'
);

CREATE TABLE IF NOT EXISTS store_links (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    item_id TEXT NOT NULL REFERENCES items(id) ON DELETE CASCADE,
    label TEXT NOT NULL,
    url TEXT NOT NULL,
    link_type TEXT NOT NULL CHECK (link_type IN ('store', 'official'))
);

CREATE TABLE IF NOT EXISTS study_paths (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    subtitle TEXT NOT NULL,
    duration TEXT NOT NULL,
    level TEXT NOT NULL,
    item_ids_json TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS quiz_questions (
    id TEXT PRIMARY KEY,
    category_id TEXT NOT NULL REFERENCES categories(id),
    nation TEXT NOT NULL,
    question TEXT NOT NULL,
    options_json TEXT NOT NULL,
    answer_index INTEGER NOT NULL,
    explanation TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS user_collections (
    user_id TEXT NOT NULL,
    item_id TEXT NOT NULL REFERENCES items(id) ON DELETE CASCADE,
    status TEXT NOT NULL CHECK (status IN ('saved', 'studied', 'experienced')),
    note TEXT DEFAULT '',
    updated_at TEXT DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, item_id)
);

CREATE INDEX IF NOT EXISTS idx_items_category ON items(category_id);
CREATE INDEX IF NOT EXISTS idx_items_nation ON items(nation);
CREATE INDEX IF NOT EXISTS idx_items_county ON items(county);
CREATE INDEX IF NOT EXISTS idx_items_era ON items(era);

# Albion Heritage Atlas

A comprehensive reference app exploring **traditional British and Christian heritage** across **England, Scotland, Wales, and Northern Ireland**, including a dedicated **Victorian Morals** section featuring all 16 classic virtues.

## Download Android APK

Get the latest properly signed release APK directly from **[GitHub Releases](https://github.com/akashxeco-hash/albion-heritage-atlas/releases/latest)**:
- **`albion-heritage-atlas-v1.0.2-arm64.apk`** — recommended for modern Android phones (smaller download)
- **`albion-heritage-atlas-v1.0.2.apk`** — universal APK (all Android architectures)

## What's Inside

- **122 curated entries** across **13 categories**: Literature & Poetry, Hymns & Carols, Music & Opera, Cinema / TV / Radio, Video Games, Festivals & Christmas, Royal Traditions, Architecture & Historic Sites, Food & Drink, Sports & Pastimes, Pubs / Clubs & Civic Life, Etiquette & Country Code, and **Victorian Morals** (all 16 virtues).
- **Focus Mode**: Multi-layer filtering across Nation → Historic County → Historical Era → Occupation/Vocation → Category, 1-click presets (including *Victorian Morals*), and a distraction-free Single-Card Reader.
- **Interactive Layered UK Map**: Toggle nations, regions, sacred sites, and heritage pins with clickable inspector cards.
- **6 Guided Study Paths** including *The 16 Victorian Morals: A Code of Virtue, Discipline and Honour*.
- **21-Question Heritage Quiz** with topic/nation filters, streak tracking, and scholarly explanations.
- **Personal Collection Tracker**: Mark entries as *Saved*, *Studied*, or *Visited / Kept* with personal notes.
- **Real Links**: Every entry includes verified official UK heritage/institution links alongside live Amazon UK search URLs.

## Project Structure

```
albion_heritage_atlas/
├── data/
│   ├── build_dataset.py            # Reproducible dataset generator
│   └── heritage_catalog.json       # Single source of truth (122 items)
├── backend/
│   ├── schema.sql                  # SQLite / PostgreSQL relational schema
│   ├── seed.py                     # Seeds albion_heritage.db
│   ├── albion_heritage.db          # Pre-seeded SQLite database
│   ├── package.json
│   └── server.js                   # Zero-dependency Node.js REST API
└── flutter_app/                    # iOS + Android ready Flutter app
    ├── pubspec.yaml
    ├── assets/
    │   ├── data/heritage_catalog.json
    │   └── images/victorian_morals.jpg
    └── lib/
        ├── main.dart
        ├── theme/heritage_theme.dart
        ├── models/heritage_item.dart
        ├── data/heritage_repository.dart
        └── screens/
            ├── explore_screen.dart
            ├── focus_mode_screen.dart
            ├── uk_map_screen.dart
            ├── learn_screen.dart
            ├── quiz_screen.dart
            ├── collection_screen.dart
            └── detail_screen.dart
```

## Running Locally

### Backend API
```bash
cd backend
npm start
# Serves http://localhost:8080/api/health, /api/entries, /api/filters, /api/sites, /api/paths, /api/quiz
```

### Rebuild Database
```bash
python3 data/build_dataset.py
python3 backend/seed.py
```

### Flutter App (iOS & Android)
```bash
cd flutter_app
flutter create . --platforms=ios,android   # Generates native runner scaffolding if needed
flutter pub get
flutter run
```

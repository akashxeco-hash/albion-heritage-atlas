# White

A prestige gallery & reference app exploring **traditional British and Christian heritage, the British & Sacred Art Canon, the 16 Victorian Morals, and the History of Education** across **England, Scotland, Wales, and Northern Ireland**.

## Download Android APK

Get the latest properly signed release APK directly from **[GitHub Releases](https://github.com/akashxeco-hash/albion-heritage-atlas/releases/latest)**:
- **`white-v3.1.0-arm64.apk`** — recommended for modern Android phones (smaller download)
- **`white-v3.1.0.apk`** — universal APK (all Android architectures)

## What's Inside (`v3.1.0`)

- **Gallery White & Midnight Modes**: Defaults to Gallery White (`#FFFFFF` + Midnight Ink + Burnished Gold) with one-tap toggle to Midnight Mode (`#0A0C11` + Champagne Gold).
- **3-Collection Fine Art Gallery (`5×` pinch-to-zoom)**:
  - **British Canon (7 Curated Wings, 49 Unique Works):** Royal & Classical, Romantic Landscapes, **Victorian & Pre-Raphaelite ★**, Historical & Moral, Aestheticism & Edwardian, Modern & Contemporary (*in-copyright 20th-century masters displayed as Museum Catalogue Plates with official Tate/IWM/Lowry links*), and Distinguished Additions (*The Monarch of the Glen* curated once).
  - **Sacred, Celestial & Mythological Art (9 Wings + 10 World Museums):** Angels & Archangels, God & Divine Majesty, Christ & Holy Family, Heaven & Paradise, Fallen Angels & Lucifer, Hell & Judgement, Bible & Saints, Classical Mythology, and Victorian Spiritual Art.
  - **V&A & 16 Virtue Studies:** 20 real oil paintings from the **Victoria & Albert Museum, London** — every single one of the **16 Victorian Morals** has its own unique painting.
- **History of Education & Oxford Lecture (`uol4V1Wa8B0`)**:
  - Featured lecture: *History of Oxford University (or "If I were you I wouldn't start from here")* by **Christopher "Chris" Day** (Kellogg College, University of Oxford) with direct YouTube & Oxford Podcasts links.
  - 900-year interactive timeline (**Bologna 1088 → Oxford 1096 → Henry II 1167 → Colleges → Halley & Newton's *Principia* → Jowett Tutorial System → 1920**).
  - **Italy's Age-14 Track Fork:** `Liceo Classico`, `Scientifico`, `Linguistico`, `Artistico`, `Scienze Umane`, `Tecnico`, `Professionale`, `IeFP` & the 4+2 model, plus Casati (1859), Gentile (1923), and 1969 reforms.
  - **Italy vs. Britain vs. Medieval** comparison matrix and interactive **Find Your Classical Track** explorer.
- **Live CARTO Basemaps UK Atlas**: *Positron White*, *Voyager Classic*, *Midnight Atlas*, *OpenTopoMap Relief*, and *Offline Natural Earth 10m UK GeoJSON* with **96 real GPS pins** (including Oxford & Keble College).
- **124 curated heritage entries · 25-question Heritage Quiz · Focus Mode · Study Paths · Personal Collection Tracker.**

## Project Structure

```
albion_heritage_atlas/
├── .github/workflows/build-apk.yml # Signed ARM64 + Universal release APK CI (v1+v2+v3)
├── data/                           # Reproducible dataset & museum metadata
├── backend/                        # Zero-dependency Node.js REST API + SQLite DB
└── flutter_app/                    # iOS + Android ready Flutter app ("White")
    ├── assets/data/                # Catalog, GeoJSON, Education, Canon & Sacred Art JSONs
    ├── assets/images/              # Generated heroes, V&A paintings, Education, Canon & Sacred art
    └── lib/screens/                # Explore, Gallery, Morals, Education, UK Atlas, Library & Zoom Viewer
```

## Running Locally

### Flutter App (iOS & Android)
```bash
cd flutter_app
flutter pub get
flutter analyze --no-fatal-infos
flutter run
```

### Backend API
```bash
cd backend
npm start
# Serves http://localhost:8080/api/health, /api/entries, /api/filters, /api/sites, /api/paths, /api/quiz
```

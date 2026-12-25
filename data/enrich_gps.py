#!/usr/bin/env python3
"""Adds accurate real-world GPS lat/lon coordinates and artwork keys to heritage_catalog.json."""
import json, os

BASE = "/home/antigravity/albion_heritage_atlas"
PATH = os.path.join(BASE, "data", "heritage_catalog.json")

with open(PATH, "r", encoding="utf-8") as f:
    cat = json.load(f)

# Accurate real-world GPS coordinates (latitude, longitude) across the UK
GPS = {
    "lit-beowulf": (52.091, 1.339),          # Sutton Hoo, Suffolk
    "lit-canterbury-tales": (51.2798, 1.0830), # Canterbury
    "lit-king-james-bible": (51.7520, -1.2577),# Oxford
    "lit-shakespeare-folios": (52.1917, -1.7083), # Stratford-upon-Avon
    "lit-pilgrims-progress": (52.1364, -0.4667),  # Bedford
    "lit-pride-prejudice": (51.1328, -0.9888),    # Chawton, Hampshire
    "lit-christmas-carol": (51.5194, -0.1180),    # Bloomsbury / London
    "lit-burns-poems": (55.4326, -4.6348),        # Alloway, Ayrshire
    "lit-under-milk-wood": (51.7706, -4.4628),    # Laugharne, Carmarthenshire
    "lit-narnia-lotr": (51.7544, -1.2591),        # Eagle & Child, Oxford
    "hym-jerusalem": (50.7932, -0.6656),          # Felpham / West Sussex
    "hym-abide-with-me": (50.3951, -3.5139),      # Brixham, Devon
    "hym-guide-me": (51.6360, -3.4950),           # Rhondda Valley
    "hym-amazing-grace": (52.1538, -0.7013),      # Olney, Bucks
    "hym-nine-lessons": (52.2048, 0.1165),        # King's College Chapel, Cambridge
    "hym-once-in-royal": (54.8280, -7.4690),      # Strabane / Co. Tyrone
    "hym-bleak-midwinter": (51.8152, -2.1597),    # Cranham, Gloucestershire
    "hym-dear-lord-father": (52.8390, -1.5290),   # Repton, Derbyshire
    "hym-crimond": (57.5990, -1.9180),            # Crimond, Aberdeenshire
    "hym-be-thou-my-vision": (54.3478, -6.6562),  # Armagh
    "mus-tallis-spem": (51.4826, -0.0077),        # Greenwich / Kent
    "mus-handel-messiah": (51.5125, -0.1460),     # Mayfair, London
    "mus-elgar-enigma": (52.1112, -2.3257),       # Malvern Hills, Worcestershire
    "mus-vaughan-williams-lark": (51.1869, -0.3510), # Leith Hill, Surrey
    "mus-gilbert-sullivan": (51.5100, -0.1206),   # Savoy Theatre, London
    "mus-purcell-dido": (51.4993, -0.1273),       # Westminster Abbey
    "mus-britten-war-requiem": (52.1516, 1.6004), # Aldeburgh, Suffolk
    "mus-greensleeves-folk": (54.2797, -0.4044),  # Scarborough, Yorkshire
    "mus-welsh-male-choir": (51.6596, -3.5082),   # Treorchy, Rhondda
    "scr-brief-encounter": (54.1278, -2.7712),    # Carnforth Station, Lancs
    "scr-chariots-fire": (56.3484, -2.8118),      # West Sands, St Andrews
    "scr-man-all-seasons": (51.4832, -0.1714),    # Chelsea Old Church
    "scr-all-creatures": (54.2329, -1.3446),      # Thirsk, North Yorkshire
    "scr-songs-of-praise": (51.4816, -3.1791),    # Cardiff
    "scr-choral-evensong": (51.4994, -0.1274),    # Westminster Abbey
    "scr-downton-brideshead": (54.1213, -0.9056), # Castle Howard, Yorkshire
    "scr-railway-children": (53.8397, -1.9469),   # Oakworth Station, Yorkshire
    "scr-shadowlands": (51.7519, -1.2465),        # Magdalen College, Oxford
    "gam-dear-esther": (57.3180, -7.3680),        # Outer Hebrides
    "gam-everybodys-gone": (52.5419, -2.7850),    # Shropshire Hills
    "gam-total-war-britannia": (51.0642, -0.3279),# Horsham, Sussex
    "gam-sherlock-crimes": (51.5238, -0.1586),    # Baker Street, London
    "gam-80-days": (52.2053, 0.1218),             # Cambridge
    "gam-the-room": (51.2362, -0.5704),           # Guildford, Surrey
    "fes-st-georges-day": (51.4839, -0.6044),     # Windsor
    "fes-st-andrews-day": (56.3398, -2.7879),     # St Andrews Cathedral
    "fes-st-davids-day": (51.8820, -5.2683),      # St Davids
    "fes-st-patricks-day": (54.3279, -5.7190),    # Downpatrick
    "fes-harvest-festival": (50.9102, -4.5579),   # Morwenstow, Cornwall
    "fes-remembrance": (51.5024, -0.1262),        # Cenotaph, Whitehall
    "fes-bonfire-night": (50.8736, 0.0085),       # Lewes, East Sussex
    "fes-eisteddfod": (53.0680, -4.0760),         # North Wales
    "roy-coronation": (51.4995, -0.1275),         # Westminster Abbey
    "roy-christmas-broadcast": (52.8295, 0.5141), # Sandringham, Norfolk
    "roy-royal-maundy": (51.5014, -0.1419),       # Buckingham Palace
    "roy-trooping": (51.5048, -0.1282),           # Horse Guards Parade
    "roy-ceremony-keys": (51.5081, -0.0759),      # Tower of London
    "roy-order-garter": (51.4836, -0.6074),       # St George's Chapel, Windsor
    "roy-swan-upping": (51.5370, -0.9030),        # Henley / Thames
    "arc-canterbury": (51.2798, 1.0830),          # Canterbury Cathedral
    "arc-westminster-abbey": (51.4993, -0.1273),  # Westminster Abbey
    "arc-york-minster": (53.9623, -1.0819),       # York Minster
    "arc-durham": (54.7732, -1.5764),             # Durham Cathedral
    "arc-salisbury": (51.0649, -1.7975),          # Salisbury Cathedral
    "arc-st-pauls": (51.5138, -0.0984),           # St Paul's Cathedral
    "arc-lindisfarne": (55.6693, -1.7988),        # Holy Island / Lindisfarne
    "arc-fountains-abbey": (54.1095, -1.5813),    # Fountains Abbey
    "arc-iona-abbey": (56.3346, -6.3913),         # Iona Abbey
    "arc-st-giles": (55.9495, -3.1909),           # St Giles', Edinburgh
    "arc-st-davids": (51.8820, -5.2683),          # St Davids Cathedral
    "arc-conwy-tintern": (53.2801, -3.8255),      # Conwy Castle
    "arc-armagh-cathedrals": (54.3478, -6.6562),  # Armagh
    "arc-cotswold-churches": (51.7185, -1.9685),  # Cirencester / Cotswolds
    "foo-sunday-roast": (53.9591, -1.0815),       # York
    "foo-afternoon-tea": (50.7184, -3.5339),      # Exeter, Devon
    "foo-haggis-cranachan": (56.3950, -3.4308),   # Perthshire
    "foo-welsh-cawl": (53.0685, -4.0762),         # Gwynedd
    "foo-ulster-fry": (54.5973, -5.9301),         # Belfast
    "foo-cheeses": (51.2816, -2.7689),            # Cheddar, Somerset
    "foo-real-ale": (52.8069, -1.6426),           # Burton-on-Trent
    "foo-cornish-pasty": (50.2632, -5.0510),      # Cornwall
    "spo-cricket": (51.5294, -0.1727),            # Lord's, London
    "spo-rugby": (52.3709, -1.2650),              # Rugby School
    "spo-wimbledon": (51.4344, -0.2144),          # Wimbledon
    "spo-golf-st-andrews": (56.3435, -2.8024),    # Old Course, St Andrews
    "spo-boat-race-henley": (51.5390, -0.8965),   # Henley-on-Thames
    "spo-highland-games": (57.0056, -3.3970),     # Braemar Gathering
    "spo-fell-walking": (54.4609, -3.0886),       # Lake District
    "civ-village-pub": (52.9548, -1.1581),        # Ye Olde Trip to Jerusalem, Nottingham
    "civ-womens-institute": (53.2249, -4.2033),   # Llanfairpwll, Anglesey
    "civ-choral-societies": (53.6458, -1.7850),   # Huddersfield
    "civ-learned-clubs": (51.5059, -0.1322),      # Royal Society, London
    "civ-livery-companies": (51.5155, -0.0922),   # Guildhall, London
    "eti-dress-codes": (55.5890, -2.7850),        # Scottish Borders
}

# Artwork mapping by category (bundled locally for offline crispness!)
CAT_IMAGE = {
    "literature": "assets/images/cat_literature.jpg",
    "hymns": "assets/images/cat_hymns.jpg",
    "music": "assets/images/cat_music.jpg",
    "screen": "assets/images/hero_cathedral.jpg",
    "games": "assets/images/cat_countryside.jpg",
    "festivals": "assets/images/cat_hymns.jpg",
    "royal": "assets/images/cat_royal.jpg",
    "architecture": "assets/images/hero_cathedral.jpg",
    "food": "assets/images/cat_food.jpg",
    "sports": "assets/images/cat_countryside.jpg",
    "civic": "assets/images/hero_heritage_painting.jpg",
    "etiquette": "assets/images/cat_food.jpg",
    "morals": "assets/images/victorian_morals.jpg",
}

updated = 0
for it in cat["items"]:
    if it["id"] in GPS:
        lat, lon = GPS[it["id"]]
        it["lat"] = lat
        it["lon"] = lon
        updated += 1
    it["image"] = CAT_IMAGE.get(it["category"], "assets/images/hero_heritage_painting.jpg")

cat["app"]["version"] = "2.0.0"
with open(PATH, "w", encoding="utf-8") as f:
    json.dump(cat, f, indent=2, ensure_ascii=False)

# Also sync to Flutter assets
fl_path = os.path.join(BASE, "flutter_app", "assets", "data", "heritage_catalog.json")
with open(fl_path, "w", encoding="utf-8") as f:
    json.dump(cat, f, indent=2, ensure_ascii=False)

print(f"Enriched {updated} items with real UK GPS coordinates + artwork paths!")

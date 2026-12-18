# Sekala Boutique — Full Edition (Godot 4.7+)

A full cozy fantasy Nusantara dress-up visual novel built on top of your existing **Sekala Boutique** Godot project!

## What's New
- **Animated Main Menu** — Gentle Ken Burns boutique parallax, drifting *bunga melati* petals, breathing Sekala & Alya, **Level Select**, **How to Play**, **Settings**, **Credits**, persistent best scores, and **Bilingual `ID / EN` toggle**!
- **21 Custom Audio Assets (`assets/audio/`)**:
  - 4 seamless looping BGM tracks: *Gamelan-LoFi Menu*, *Pastel Kalimba Hangout*, *Synth-Pop Concert*, and *Hipdut Ketipung Fashion Show*
  - 17 crisp SFX: boutique bell, typewriter blips, cloth rustle, sparkle chimes, camera shutter, clock tick, fanfares!
- **Full 3-Level Loop + Grand Finale**:
  - **Main Menu → Intro / Level Briefing → Timed Dress-Up (`05:00`) → Polaroid Result Card → Styled Outfit Outro → Grand 3-Look Runway Finale → Replay All / Replay Any Level!**
- **Upgraded Dress-Up Room**: Dynamic folder scanner + Web-safe manifest fallback, auto-cropped thumbnails, `< 1 / 2 >` pagination, Live Style Meter, Undo (`Ctrl+Z`), Randomize, Clear, Sekala Tips, Wearing Chips, Live Alya Expressions & Heart/Sparkle Particle Bursts!
- **18 Bonus Standalone Accessories (`assets/outfits/Accessories/`)**: Strictly formatted as `<type>_<item_name>.png` (hats, glasses, ribbons, necklaces, earrings, armband, bags, ring).
- **3 GL Compatibility Shaders (`shaders/`)**: soft vignette, golden shimmer, and animated sunburst.
- **GitHub Pages Export Kit**: `GITHUB_PAGES_GUIDE.md`, `export_presets.cfg.example`, and `.github/workflows/deploy-pages.yml`.

## Optional Bonus Art Drop-In Paths
Save any of the bonus generated illustrations here and the game automatically activates them (falling back cleanly to your existing art if omitted):
- `assets/ui_v2/boutique_crest.png` — Main Menu logo emblem
- `assets/backgrounds/bg_hangout.jpg` — Sunlit cafe terrace (Level 1 Outro)
- `assets/backgrounds/bg_concert.jpg` — Twilight bamboo concert stage (Level 2 Outro)
- `assets/backgrounds/bg_fashion_show.jpg` — Javanese pavilion runway (Level 3 Outro & Finale)
- `assets/characters/Alya/alya_happy.png` — Alya happy/love reaction portrait
- `assets/characters/Alya/alya_dislike.png` — Alya unsure/pouty reaction portrait

## Preserved Art Naming Rules
- **Accessories (`assets/outfits/Accessories/`):** strictly `<type>_<item_name>.png` (`shoes`, `ribbon`, `hat`, `glasses`, `earring`, `necklace`, `armband`, `glove`, `ring`, `bag`).
- **Tops, Bottoms, Outers:** full `1536×2048` transparent PNGs aligned over `Base chibi Alya.png`.

# Publishing Sekala Boutique to GitHub Pages

This upgraded build uses **`GL Compatibility`** rendering and a **Web-safe asset manifest**, so it runs smoothly both natively in Godot 4 and in browsers on GitHub Pages!

## Steps
1. Back up your existing `TUGAS NOGLE` project folder (just in case).
2. Extract **`SekalaBoutique_FullEdition_Upgrade.zip`** directly into your existing `TUGAS NOGLE` project root, replacing `project.godot`, `scenes/`, `scripts/`, and `README.md`.
   - All your original artwork (`assets/backgrounds/`, `assets/characters/`, `assets/ui/`, `assets/outfits/Top/`, `Bottom/`, `Outer/`, `shoes_white.png`, `ribbon_bow.png`) is **preserved untouched**.
   - *(Optional)* Save the bonus generated art images into the paths listed in `README.md` to enable custom occasion backgrounds, logo crest, and Alya's happy/dislike portraits!
3. Open the folder in **Godot 4.7+** (or 4.3+). Let Godot import the new `.wav` and `.png` files, then press **F5** to play from the Main Menu through to the Grand Finale & Replay!
4. Export to Web:
   - Go to **Project → Export → Add… → Web**.
   - Install Web Export Templates if prompted.
   - Set **Thread Support** = **OFF** (single-threaded export runs directly on GitHub Pages without COOP/COEP errors).
   - Set **Export Path** to `build/web/index.html` and click **Export Project**.
5. Commit and push to GitHub (ensure `build/web/` is not ignored by `.gitignore`).
6. On GitHub: **Settings → Pages → Build and deployment → Source: GitHub Actions**. The included `.github/workflows/deploy-pages.yml` automatically publishes your game to `https://<username>.github.io/<repo>/`!

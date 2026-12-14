# mod.io images (1920x1080, PNG)

Same style as Line Manager Stats and Easy Platform Choices. `tools/mod_images.py` builds them in
`src/kesso247_helicopter_maintenance/_metadata/` from `assets/screenshots/building.png` (Seb's in-game shot,
2026-12-13), with Lato and the logo from `~/Development/kesso247-brand`:

- `0.png` (cover in the mod grid) and `1.png` (first gallery image), the same card: title, amber bar, one-line
  summary, the screenshot as a rounded card on the right, a line of facts under it, the Kesso247 logo bottom-left.

To rebuild with a new screenshot: replace `assets/screenshots/building.png`, adjust `CROP` in the script, and run
`python3 tools/mod_images.py`. More gallery images (2.png, ...) are feature cards: kicker, title, amber bar, text on
the left and a screenshot card on the right (see `line-manager-expanded/tools/mod_images.py`).

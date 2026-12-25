# mod.io images (1920x1080, PNG)

Same style as Line Insights and Platform Picker. `tools/mod_images.py` builds them in
`src/kesso247_helicopter_maintenance/_metadata/` from Seb's in-game shots (2026-12-14) in `assets/screenshots/`, with
Lato and the logo from `~/Development/kesso247-brand`:

- `world.png`: the building placed in the world, with its 0 / 16 pool tag and its 800 m range circle.
- `range_mod.png`: the building's window with the Maintenance range slider that Cargo & Passenger Station Range adds.
- `bulldozer.png`: the bulldozer open (2026-12-23), taken before v1.1, so its pin is still the plain garage.
- `fleet.png`: a medium building and its window with the fleet list (2026-12-25, v2.0).
- `assets/icons/`: the pin's background and garage-and-helicopter icon, from the base game's `gui.zip`.

Cards:

- `0.png` (cover in the mod grid) and `1.png` (first gallery image), the same card: title, amber bar, one-line
  summary, the range circle from `world.png` as a rounded card on the right, the Kesso247 logo bottom-left. The crop
  leaves out the cut-off window on the right of the shot.
- `2.png`, feature card "Adjustable range": kicker, title, amber bar, text about Cargo & Passenger Station Range on
  the left; on the right the range window from `range_mod.png` (cut-off window edges cropped away) and a smaller card
  of the whole range circle with a caption.
- `3.png`, feature card "Helicopter icon and sound" (v1.1): on the right `bulldozer.png`, with the v1.1 pin drawn over
  the old one, and a smaller crop of `world.png` with the wrench tag. Replace the drawn pin with a real v1.1 shot when
  there is one.

- `4.png`, feature card "Three sizes, two looks" (v2.0): the two preview pictures from `assets/icons/`. Replace them with
  in-game shots when there are some.
- `5.png`, feature card "Helicopter fleet list" (v2.0): the Helicopter Fleet card from `fleet.png`, and a smaller crop of
  the building from the same shot.

Every new version updates the cards to match its features, in the same PR.

To rebuild with new screenshots: replace the files in `assets/screenshots/`, adjust the `*_CROP` boxes in the script,
and run `python3 tools/mod_images.py`.

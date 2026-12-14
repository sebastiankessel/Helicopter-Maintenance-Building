### Task 9: Texts, translations and release prep

**Files:**
- Modify: `strings.json` (every `epc_*` key in all game languages), `_metadata/modinfo.json` (final description per `CLAUDE.md`'s language rule: English, then Spanish, German, Simplified Chinese sections; AI-translation note on German and Chinese only), `README.md`, `docs/testing.md`
- Create: `_metadata/0.png` (1920×1080 screenshot, from the user)
- Test: `spec/strings_spec.lua`

- [ ] **Step 1: Write `spec/strings_spec.lua`**: every `epc_` key used in `src/` exists in `strings.json` for every language present in `en`'s set of languages; no unused keys.
- [ ] **Step 2–4: fail, write texts, pass.**
- [ ] **Step 5:** `npm test` all green; `tools/deploy.sh`; the user does a last pass with `docs/testing.md`.
- [ ] **Step 6: Commit** `git commit -m "Add texts and translations"`. Publishing follows `CLAUDE.md` § Publishing and is the user's call.

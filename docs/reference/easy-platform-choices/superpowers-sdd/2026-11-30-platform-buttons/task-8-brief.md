### Task 8: Zoomed-out pills

Skip and note in `docs/testing.md` if Task 2 found no zoom signal.

**Files:**
- Modify: `buttons.lua`, `buttons.css.lua`
- Test: `spec/buttons_spec.lua`

**Interfaces:**
- Produces: `buttons.collapsed(zoom_value: number) -> boolean` using the threshold from `.planning/01-probe-results.md`.

- [ ] **Step 1: Test** `collapsed` just below and above the threshold; a pill shows the platform count and the line colour when any platform is on the line.
- [ ] **Step 2–4: fail, implement (hover expands the pill), pass.**
- [ ] **Step 5: In game:** zoom out on a city, hover a pill, pick a platform.
- [ ] **Step 6: Commit** `git commit -m "Collapse platform buttons when zoomed out"`

---


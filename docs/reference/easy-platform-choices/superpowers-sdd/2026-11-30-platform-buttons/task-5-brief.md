### Task 5: Platforms of a station group

**Files:**
- Create: `src/.../gui/platforms.lua`
- Modify: `spec/support/mock_engine.lua` (station groups, stations, terminals as the probe logged them)
- Test: `spec/platforms_spec.lua`

**Interfaces:**
- Produces: `platforms.list(group: integer, ed: Editor) -> { PlatformInfo }` sorted by `flat`, where
  `PlatformInfo = Platform + { entity: integer, arrow: "one_way"|"both"|"end"|"none", angle: number|nil, length: number|nil, usable: boolean, reason: "cargo"|"too_short"|nil }`.

Rules: carriers filter by `ed.carriers` (nil = all, during new-line creation); `arrow`/`angle` from the field path and camera heading recorded in `.planning/01-probe-results.md` (`"none"` for ship and air, and for every type if the probe found no heading); `length` = `line_util.getTerminalLength` for rail only; `usable=false, reason="too_short"` from `api.engine.system.transportVehicleSystem.checkLineStopForVehicleOverlength` as `line_manager_panel.tl:191` uses it; `reason="cargo"` when the terminal neither loads nor unloads what the line carries (`passengersLoad/Unload`, `cargoLoad/Unload`).

- [ ] **Step 1: Write `spec/platforms_spec.lua`**: two stations in one group number 1..4 by flat index; a tram terminal in a bus group is left out for a bus line and kept when `carriers == nil`; a cargo-only terminal on a passenger line is `usable=false, reason="cargo"`; an overlength terminal is `reason="too_short"`; harbour terminals have `arrow="none"`.
- [ ] **Step 2: `npm test platforms`** — FAIL.
- [ ] **Step 3: Implement `platforms.lua`** (engine reads only; no GUI calls, so it is safe inside `useStepStateTimer`).
- [ ] **Step 4: `npm test platforms`** — PASS.
- [ ] **Step 5: Commit** `git commit -m "List a station group's platforms"`

---


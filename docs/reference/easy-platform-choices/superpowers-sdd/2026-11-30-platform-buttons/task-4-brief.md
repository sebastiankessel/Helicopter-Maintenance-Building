### Task 4: Click resolution

**Files:**
- Create: `src/.../gui/actions.lua`
- Test: `spec/actions_spec.lua`

**Interfaces:**
- Consumes: `Editor`, `Stop` (Task 3).
- Produces: `actions.resolve(ed: Editor, p: Platform, mods: {ctrl: boolean, shift: boolean}) -> Action` where `Platform = { group, station, terminal, flat }` (1-based) and
  `Action = { kind = "new_line"|"add"|"change_main"|"move"|"toggle_alt"|"none", stop: integer|nil, insert_after: integer|nil, add: boolean|nil, reason: string|nil }`.
- Produces: `actions.apply(cp, ed, p, action)` calling exactly one game function; `actions.select(cp, n)` = `cp.switchMode({"SEGMENT", n})`.

Rules (spec table), with `n = ed.selected`:

| Input | Action |
|---|---|
| `ed.creating` and no line | `new_line` |
| ctrl, target `t = n or #stops` (last non-waypoint), `stops[t].group == p.group`, platform ≠ main | `toggle_alt`, `stop = t`, `add = not already alt` |
| ctrl, other group / no stops / platform is main | `none` with reason `"other_station"` / `"no_stop"` / `"is_main"` |
| shift and `n` | `move`, `stop = n` (`none`, reason `"already"` if same platform) |
| shift and no `n` | as a plain click |
| plain, `n`, same group | `change_main`, `stop = n` (`none`, reason `"already"` if same platform) |
| plain, `n`, other group | `add`, `insert_after = n` |
| plain, no `n` | `add`, `insert_after = nil` |

`apply` mapping: `add` → `cp.addStop(details(p), insert_after)`; `change_main` → `cp.changeMainTerminal(stop, p.station, p.terminal)`; `move` → `cp.moveStop(editor.stop_details(cp, stop), details(p))`; `toggle_alt` → `cp.selectAlternativeTerminal(stop, p.station, p.terminal, add)`; `new_line` → `cp.newLine(details(p), {})`; `none` → nothing. `details(p)` = `{stationGroup, stationIndex1, station (entity, from the icon), terminalIndex1, flatStationTerminalIndex1}`.

- [ ] **Step 1: Write `spec/actions_spec.lua`**: one `it` per table row (assert the full `Action` table), plus `apply` tests with a recording fake `cp` asserting the exact function and arguments, including `addStop(d, 2)` for "insert after stop 2" and `addStop(d, nil)` for append.
- [ ] **Step 2: `npm test actions`** — FAIL.
- [ ] **Step 3: Implement `actions.lua`.**
- [ ] **Step 4: `npm test actions`** — PASS.
- [ ] **Step 5: Commit** `git commit -m "Add click resolution"`

---


### Task 3: Editor snapshot

**Files:**
- Create: `src/.../gui/editor.lua`
- Test: `spec/editor_spec.lua`

**Interfaces:**
- Produces: `editor.snapshot(cp: CommonActionParams) -> Editor`, where
  `Editor = { mode: string, selected: integer|nil, creating: boolean, line: integer|nil, color: {r,g,b}|nil, carriers: {[carrier]=true}|nil, stops: { [n] = Stop|false } }` and
  `Stop = { group: integer, station: integer, terminal: integer, alts: { {station: integer, terminal: integer} } }` (all 1-based; `false` marks a waypoint so stop numbers equal path indices).
- Produces: `editor.stop_details(cp, n) -> LineUtil.StopSelectionDetails` (for `moveStop`), built as the game builds it in `manager_window.tl` for `MOVE_STOP`.

- [ ] **Step 1: Write `spec/editor_spec.lua`** with a fake `cp` (`getModeState`, `lineState:old()`, `creatingNewLineState:old()`):
  - `{"SEGMENT", 2}` → `selected == 2`; `{"SEGMENT", nil}` → `selected == nil`; `{"MOVE_STOP", details}` → `mode == "MOVE_STOP"`, `selected == nil`.
  - a path `{ {stop={stationGroup=10, station1=1, terminal1=2, alternativeTerminals={{station=0, terminal=3}}}}, {waypoint={}} }` → `stops[1] == {group=10, station=1, terminal=2, alts={{station=1, terminal=4}}}`, `stops[2] == false` (alternatives are 0-based in the game, 1-based here).
  - `selected` past `#stops` → `nil` (Review Focus 3).
  - no `lineState` → `stops == {}`, `line == nil`.
- [ ] **Step 2: `npm test editor`** — FAIL.
- [ ] **Step 3: Implement `editor.lua`.** Read carriers from `lineState:old().carrierFilter`; color from `.color`.
- [ ] **Step 4: `npm test editor`** — PASS.
- [ ] **Step 5: Commit** `git commit -m "Add editor snapshot"`

---


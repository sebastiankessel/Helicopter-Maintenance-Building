### Task 6: Button state

**Files:**
- Create: `src/.../gui/look.lua`
- Test: `spec/look_spec.lua`

**Interfaces:**
- Produces: `look.button(ed: Editor, p: PlatformInfo, hovered: boolean) -> { state: "free"|"main"|"alt"|"selected"|"move_target"|"unusable", badge: string|nil, badge_kind: "main"|"alt"|nil, select_stop: integer|nil, tooltip_key: string }`.

Rules: `main` when some stop's main platform is `p` (badge = all such stop numbers joined with `·`, `select_stop` = the first); `selected` when that includes `ed.selected`; `alt` when only alternatives use it (dashed badge); `move_target` when `ed.selected`'s group is `p.group` and `p` is not its main; `unusable` overrides all except `main`/`selected`. Tooltip keys: `epc_tip_add`, `epc_tip_insert`, `epc_tip_move`, `epc_tip_cargo`, `epc_tip_too_short`, `epc_tip_alt_other_station`.

- [ ] **Step 1: Write `spec/look_spec.lua`**: each state once; badge `"3·7"` with `select_stop == 3` (Review Focus 1); unusable-but-main stays `main`.
- [ ] **Step 2–4: fail, implement, pass.**
- [ ] **Step 5: Commit** `git commit -m "Add button states"`

---


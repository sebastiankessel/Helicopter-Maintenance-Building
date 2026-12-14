# Probe results: line editor HUD (Task 2)

Game build 40444. Probe `skessel_epc_probe`, runs A to A15, 2026-12-01. The user ran the game; findings come from
`crash_dump/stdout.txt` (`[epc_probe]` lines) and the user's screenshots. Checklist with every run:
https://claude.ai/artifact/2UC1ggzDdcVvEn2vDyxYzb

## 1. Replacement and chaining

- `ReplaceRecipe(manager_hud_util.LineVehicleManagerHudIconMaster, ours)` takes effect; the original renders through
  `react.CallOriginalRecipe`.
- Another installed mod replaces the same recipe: Scramjet Line View (`scramjet_line_view`, mod.io 6523707). It chains
  itself. **Decision:** chain too. Before replacing, read `_react.recipeReplace[react.GetRecipeId(recipe)]` and draw that
  earlier replacement if present, else the original. Verified with Scramjet installed; both draw.
- A recipe must return a layout. A bare `Button` fails with "Recipe child must be a layout" and the line manager
  doesn't open.

## 2. Clicks

- Buttons inside `builtin.HudIconChildConfig{ selectorSupport = false, overrideSelectionDetails = true, item = ... }`
  receive clicks (the game's own stop badges use the same config).
- Shift and Ctrl are read in the click handler: `api.gui.inputAction.modifierOnlyActionIsActive("IA_PRECISION_MODE")`
  (Shift) and `("IA_SECONDARY_MODE")` (Ctrl).
- Click handlers, `onMouseEvent` and a plain `react.onStep` in the editor window run on the main thread. HUD icon
  renders and every `useStepStateTimer` / `onStepTimer` callback run on worker threads ("Main Pool N").
- Open: in A11 to A14 the line sometimes changed between two probe clicks (a stop added, moved or removed) with no probe
  click in between, during Shift/Ctrl clicking. The game handled those clicks itself. A15's wrapper on the editor
  functions logged nothing (the functions aren't called through the `cp` table we wrap), and in A15 the user saw no
  stray changes. **Decision (user):** settings to switch Ctrl+click and Shift+click off, and a debug-log setting that
  logs every click with the line before and after.

## 3. Icons per station group and per terminal

- Far out, the game shows one icon per station group (`hudIconParam.index == -1`, `terminalIndex1` nil). Closer
  (`hud_react_util.DefaultVisDistDetailThreshold` 350) it shows one icon per terminal (`index >= 0`) and keeps the
  group icon mounted but invisible.
- Some station groups have a second station-level icon (index -1 on another entity; seen at a one-platform truck
  station). Only one may draw the row: the icon whose entity is the group, else the first one whose timer ticks.
- **Decision:** far out, one row of buttons below the station group's icon. Zoomed in, one button above each
  terminal's own icon and stop badge; the row is hidden while the terminal icons are mounted. "Mounted" is read from
  the terminal icons' timer ticks (an icon's timer runs while mounted; it only re-renders on change, so "last drawn"
  goes stale). Where two terminals' icons overlap on screen (both kerbs of a bus stop), their buttons sit side by side,
  ordered by screen x, one button width apart. Harbours and airports are left centred.
- Spec change: per-terminal buttons when zoomed in, not only the group row.

## 4. Stopping direction (arrows)

- Road and tram: `station.terminals[i].vehicleNodeId {entity, index}` → the `TRANSPORT_NETWORK` component of that
  entity → the edge whose `conns[2]` is that node (incoming: `geometry.params.tangent[2]`, `pos[2]`, height
  `geometry.height.y`) or whose `conns[1]` is (outgoing: `tangent[1]`, `pos[1]`, `height.x`).
- Rail: no edge of the station's own network meets the node; no direction found. **Decision:** no mark on trains (no
  guess), as the spec says.
- Water and air: no arrow (spec).
- Camera: `api.gui.camera.world2Screen(Vec3f)` gives screen x, y (y down). The arrow's angle is the screen angle
  between the stopping point and a point 8 m further along the tangent. It can only be read on the main thread
  (workers raise "API is currently restricted"), so a plain `react.onStep` in a wrapper of
  `manager_window.ManagerWindowContent` updates the angles every 8th frame and bumps a version the icons watch.
- The arrow is a white 64×64 image (`<modid>::/…/arrow.tga`, file `arrow@2x.tga`, made by `tools/make_arrow.js`),
  rotated with `ImageView.rotation` (degrees).

## 5. Editor actions

All resolve and apply as the spec's table says (log of every click, before and settled):

- `newLine(details, {})` while creating; `addStop(details, n)` inserts after n (nil appends) and selects the new stop;
  `changeMainTerminal(n, station1, terminal1)`; `selectAlternativeTerminal(n, station1, terminal1, add)` adds and
  removes; `moveStop(stopDetails, details)` moves across station groups.
- `moveStop` clears the selection (`switchMode({"SEGMENT", nil})`); follow it with `switchMode({"SEGMENT", n})`.
- `lineState:old()` updates a moment after the call, not within the click handler.
- `addFeedback(text, "Error", nil, 1)` shows the game's own message. **User:** these messages for clicks that can't do
  anything are "perfect"; keep them.
- The game's own `MOVE_STOP` mode and its own add/remove-alternative button on terminal icons stay untouched.
- Spec change: no 3D terminal highlight (`ctx.highlightTerminal` isn't reachable; the user dropped it).

## 6. Zoom signal

- Not read directly. The switch between group and terminal icons is the game's own (350 vis-distance threshold); the
  probe follows it through the terminal icons' timer ticks (see 3). A pill for far zoom wasn't probed; Task 8 needs a
  camera-distance threshold (`api.gui.camera.getCameraData()` z is the distance, readable on the main thread).

## 7. Look (user's choices)

- Three states only: unused = neutral grey; a stop's platform = filled with the line's colour; an alternative = dark
  plate with a 1 px outline in the line's colour and "alt". No mark for the selected stop.
- Line colour: the `COLOR` component of `lineState:old().entityAndRevision.entity` (`.color` x, y, z). A line not saved
  yet has none; fall back to a neutral teal.
- Light line colours (mean of r, g, b > 0.5): dark number and arrow, no extra edge.
- Buttons about 80 × 40, number in `font-scale-title-4`, arrow 20 px.
- Inline styles: `meta.styleSheet = styleutil.makeStyle{ backgroundColor1 = ..., color = ... }` (game file
  `gui/main/styleutil.tl`). A node keeps an inline style after `meta` stops passing one, so every button always gets
  an explicit colour, and a `meta.localKey` that includes its look makes the game rebuild it when the look changes.
- Look must come in as props: a button that reads the line itself isn't redrawn when the line changes.
- Style rules: `"R::OurRecipe !class"` reaches a `builtin.Component`; `"Component!class"` and `"R::Component!class"` don't.
  Several classes are comma-separated: `class = "a, b"`.

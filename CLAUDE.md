# Helicopter-Maintenance-Building

A Transport Fever 3 mod that adds a placeable helicopter maintenance building, like the base game's train, road and
boat maintenance buildings. It must work with Cargo & Passenger Station Range (`gabri_cargo_catchment_1`) whenever
that mod is installed. How the mod does both is in `README.md` ("How it works"); what the game files show is in
`docs/modding.md`.

These notes started as a copy of Easy Platform Choices' `CLAUDE.md`. All of that repo's docs are kept, unchanged, in
`docs/reference/easy-platform-choices/`.

## The manual

The **Transport Fever 3 Modding Manual** is the source of truth for this project:
https://wiki.transportfever3.com/doku.php?id=modding:start

Before writing or changing mod files, scripts, or metadata, check the relevant page of the manual and follow it. Fetch it again instead of working from memory, because the wiki is still being filled in. If the manual and these notes disagree, the manual wins. Update these notes when that happens.

Key pages (all under `https://wiki.transportfever3.com/doku.php?id=`):

| Topic | Page |
|---|---|
| Lua/Teal syntax | `modding:general:syntax` |
| Mod folder layout, `mod.json`, `modinfo.json`, `strings.json` | `modding:general:moddefinition` |
| Mod params and script hooks | `modding:general:modscripts` |
| Base config (overridable settings) | `modding:scripting:baseconfig` |
| Resource types and paths | `modding:general:resourcetypes` |
| Guidelines and validation requirements | `modding:general:guidelines` |
| Best practices | `modding:general:bestpractice` |
| Publishing | `modding:general:publishing` |
| Localizations | `modding:misc:localizations` |
| Mod tags (allowed values for `tags`) | `modding:general:modtags` |
| Scripting API (incomplete) | `modding:scripting:api` |
| In-game console | `modding:tools:ingame#console` |

Full scripting reference: https://wiki.transportfever3.com/script-doc/

The manual's "Game Scripts" and "User Interface" pages are still marked "Coming Soon". For UI or event APIs, use the script-doc reference. If it doesn't cover something, say so. Don't guess an API.

## Mod layout (per the manual)

```
<author>_<modname>/
  _metadata/
    modinfo.json        # required: name (≤32 chars), summary (≤100), authors, tags, ...
    description.html    # optional
    0.png, 1.png ...    # optional, 1920x1080
  content/              # game resources, mirroring the base game's structure
    mod.script.tl       # optional Teal script (functions referenced from mod.json)
  mod.json              # required: modId, revision, severityAdd/Remove, params, scripts
  strings.json          # optional translations: { "en": {...}, "de": {...} }
```

## Rules to follow

- `modId`: only `a-z`, `0-9`, `_`. Use the `<author>_<modname>` form. Bump `revision` on every publish. Change `modId` for incompatible updates.
- Script hooks are referenced as `"<modid>::<file>@<function>"`: `preRunScript`, `runScript`, `postRunScript`. Prefer `postRunScript` for resource changes through `api.res.*`.
- Scripts are Lua/Teal. Every variable must be `local`, because the game doesn't support globals. Use `ug_require "::/..."` to import.
- Lua arrays are 1-indexed, but `defaultIndex` in `mod.json` params is 0-indexed.
- Read param values with `allModParams[getCurrentModId()].<key>`.
- Use only the official TF3 scripting API.
- Text files must be UTF-8 without BOM. File and folder names must be lowercase, with no spaces or special characters.
- Don't include executables, shell or batch scripts, or source assets (.psd, .fbx) in the shipped mod.
- Set `severityRemove` correctly.
- Write content and descriptions in English. Add other languages through `strings.json` (UI texts) and `modinfo.json`'s `localization` object (mod name, summary, description per language, e.g. `de`, `zh_CN`; per `modding:general:moddefinition`). On mod.io the game joins the languages into one description until mod.io supports languages, in an order it picks itself (it ignores the key order). Each language has its own `description` in `localization`, and each one ends with a `----------` line, so the joined text has a divider between languages. A changelog comes only once there is a real entry: then every language gets it just before the divider, under a heading in caps (`CHANGELOG`, `REGISTRO DE CAMBIOS`, `ÄNDERUNGEN`, `更新日志`). The in-game strings in `strings.json` still cover every game language. Each description ends, after the credits, with the author's request to upvote, or to leave a message with a downvote. The German and Chinese descriptions then end with a note that they were translated with AI, asking for corrections through a GitHub issue; the Spanish description has no such note, because the author is fluent in Spanish.
- Debug with the in-game console and `debugPrint(table)`.

## Publishing on mod.io (per `modding:general:publishing`)

The mod is published on mod.io, the official TF3 mod browser. Publishing goes through the game's **Mod Hub**, not the mod.io REST API (docs.mod.io). We don't need the API.

- Copy the mod folder into the staging area. On this Mac that's `~/Library/Application Support/Steam/userdata/<steam id>/3493540/local/staging_area/`. Then use Mod Hub → My Mods → select the mod → Upload. The game validates the mod before upload. If the mod passes the stricter console checks, it also goes to PS5/Xbox.
- The first upload writes `_metadata/mod.io_fileid.txt` into the staging copy. Copy it back into the repo and commit it. Without it, the next upload creates a new mod.io entry instead of updating this one. The file contains just the mod.io entry id.
- Bump `revision` in `mod.json` before every upload, and write a useful changelog message.
- The "Version" mod.io shows on a file is not our `revision`: the game's upload metadata has no revision field, so mod.io's number can lag ours. The game's own mod detail page shows `revision`. Set the mod.io label by hand on the file if wanted.
- `modinfo.json` name, summary and description overwrite any edits made on mod.io at each upload, so keep the texts in `modinfo.json`, not on mod.io.
- Mods must be free and non-commercial, and must not contain content we lack the rights to. Borrowed code keeps its copyright notice (list it in `THIRD_PARTY_NOTICES.md`). When using base-game files, state the source.
- Tags: choose at most three from `modding:general:modtags`. A UI/script mod uses `Script Mod`.
- Set `url` in `modinfo.json` to the mod.io page once it exists.
- A feature PR includes everything the upload needs: the version in the mod name, `CHANGELOG.md`, the changelog in every
  description, `revision`, and image cards that match the features (`tools/mod_images.py`).

## GUI modding (not in the manual yet)

The manual has no GUI page yet. What we know comes from the game's own sources (`base/content/gui.zip`, `base/tealdef/gui/**.d.tl` in the install) and from UI Overhaul (https://github.com/maxblan/ui-overhaul). Verify against the current game sources before relying on any of it, because the GUI internals change between builds (build 40444, for example, changed the arguments of `line_react_util.ManagerNotificationWidget`).

- A `react-replacement-config` generic resource (`*.res.lua`) names a `*.script.lua` file and a `doReplaceFn`. The game calls `doReplaceFn(replacementApi)` before the UI starts (`gui/main/bootstrap_game.tl`). `replacementApi.ReplaceRecipe(original, replacement)` swaps an exported recipe. Only one mod can replace a given recipe.
- An error that escapes a recipe drops the whole game UI. Declare hooks unconditionally, in the same order on every render. pcall everything after the hooks and render an empty `builtin.BoxLayout{}` on failure.
- A recipe must return a layout. Call the replaced original with `react.CallOriginalRecipe(original, ...)`, captured at load time, and wrap its result in a layout.
- `require("/x.lua")` resolves inside this mod only at load time. At render time or in callbacks, use `"<modid>::/..."`.
- Don't call GUI-thread functions (`_()`, `api.util.getApplicationTime()`) inside `useStepStateTimer` callbacks. That's a native crash.
- Stylesheets (`*.css.lua`) should select only our own recipes and classes (`R::<OurRecipe>`, our own class prefix). Stylesheets run without `api.engine` (build 40444), so they can't read mod params.
- In the GUI, read mod params with `api.engine.config.getModParams()[<modid>]`. The value is the 1-based index of the chosen option.
- The game log is `crash_dump/stdout.txt` in the userdata folder above. Prefix our log lines with the mod id.

### Verified on build 40444 (Easy Platform Choices probe, 2026-12-01; details in `docs/reference/easy-platform-choices/planning/01-probe-results.md`)

- Chain recipe replacements: read `_react.recipeReplace[react.GetRecipeId(recipe)]` before `ReplaceRecipe` and draw that earlier replacement if present (Scramjet Line View replaces `LineVehicleManagerHudIconMaster` too).
- HUD icon renders and all `useStepStateTimer`/`onStepTimer` callbacks run on worker threads; the camera there raises "API is currently restricted". Click handlers, `onMouseEvent` and a plain `react.onStep` inside a wrapper of `manager_window.ManagerWindowContent` run on the main thread.
- Shift = `api.gui.inputAction.modifierOnlyActionIsActive("IA_PRECISION_MODE")`, Ctrl = `("IA_SECONDARY_MODE")`, read in the click handler.
- Pass everything that decides a child recipe's look as props; a child that reads state itself isn't redrawn. A node keeps an inline `meta.styleSheet` after it is no longer passed, so always pass one; a `meta.localKey` that changes forces a rebuild.
- Style a `builtin.Component` with `"R::OurRecipe !class"`. Several classes: `class = "a, b"`.
- An icon's step timer runs while it is mounted, even when it doesn't re-render: use its ticks, not "last drawn", to know an icon is on screen.

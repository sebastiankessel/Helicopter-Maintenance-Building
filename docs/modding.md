# How this mod is built

Notes on building a Transport Fever 3 mod, taken from Easy Platform Choices
(https://github.com/sebastiankessel/easy-platform-choices) and adapted to this mod.

## The manual

The **Transport Fever 3 Modding Manual** is the source of truth: https://wiki.transportfever3.com/doku.php?id=modding:start

Check the relevant page before writing or changing mod files, scripts or metadata. Fetch it again instead of working
from memory, because the wiki is still being filled in. If the manual and these notes disagree, the manual wins.
Update these notes when that happens.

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

If the manual doesn't cover something, look at the base game's own files in the install (`base/content/...`) and
copy what they do. Don't guess an API.

## Mod layout

```
kesso247_helicopter_maintenance/
  _metadata/
    modinfo.json        # required: name (≤32 chars), summary (≤100), authors, tags, ...
    0.png, 1.png ...    # optional, 1920x1080
  content/              # game resources, mirroring the base game's structure
  _content.json         # list of the files under content/ (tools/deploy.sh writes it)
  mod.json              # required: modId, revision, severityAdd/Remove, params, scripts
  strings.json          # optional translations: { "en": {...}, "de": {...} }
```

## Rules to follow

- `modId`: only `a-z`, `0-9`, `_`, in the `<author>_<modname>` form: `kesso247_helicopter_maintenance`. Bump
  `revision` on every publish. Change `modId` for incompatible updates.
- Script hooks are referenced as `"<modid>::<file>@<function>"`: `preRunScript`, `runScript`, `postRunScript`.
  Prefer `postRunScript` for resource changes through `api.res.*`.
- Scripts are Lua/Teal. Every variable must be `local`, because the game doesn't support globals.
- Lua arrays are 1-indexed, but `defaultIndex` in `mod.json` params is 0-indexed.
- Text files must be UTF-8 without BOM. File and folder names must be lowercase, with no spaces or special
  characters.
- Don't ship executables, shell or batch scripts, or source assets (.psd, .fbx).
- Set `severityAdd` and `severityRemove` correctly. A mod that places buildings in a save can't be removed safely
  while one of them is still on the map.
- Write content and descriptions in English. Add other languages through `strings.json` (texts in the game) and
  `modinfo.json`'s `localization` object (name, summary, description per language, e.g. `de`, `es`, `zh_CN`). Each
  language's `description` ends with a `----------` line. A changelog comes only once there is a real entry, in every
  language, just before the divider, under a heading in caps (`CHANGELOG`, `REGISTRO DE CAMBIOS`, `ÄNDERUNGEN`,
  `更新日志`). Each description ends with the author's request to upvote, or to leave a message with a downvote. The
  German and Chinese descriptions then say they were translated with AI and ask for corrections through a GitHub
  issue.
- When the mod uses base-game files (models, textures), say so in the description.
- Debug with the in-game console and `debugPrint(table)`. Prefix log lines with the mod id.

## What we know from the game files (build 40464)

The manual doesn't cover these yet. They come from the base game's files and from installed mods.

- Maintenance buildings are constructions in `base/content/depots/<mode>/<mode>_maint_station.con.lua` with a
  `.script.lua`. The script's subconstruction has a `depot = { catchmentArea = { radius, position }, transportModes,
  maintenancePool }` and no lanes. That is the whole maintenance building; a depot with `inNodes`/`outNodes` and
  `capacity` is the kind that buys and stores vehicles.
- Ranges: rail 800 m, road 600 m (the road script takes `captureParams.radius`), ship 1400 m. Cost rail and ship
  240000 / 40000 a year, road 60000 / 10000, times 3 from 1940 and 9 from 1980 in the menu.
- Transport modes include `HELICOPTER`. Helicopters and the base helipad/heliport come in 1950.
- Menus: `menuCategory.categories = { { category = "air_buildings", order = ... } }`. Air orders: airfield 5000,
  airport 10000, heliport 15000, helipad 20000.
- Icons while placing: `configureHudIconsScript` names a function that returns which existing buildings show an icon
  (`componentTypes`, `params`), not an image. `ConstructionMenuHudIconMaster` draws them. The base
  `configureDepotHudIconsFn` takes `depotType` `ROAD`, `TRAM`, `RAIL` or `WATER` only and hides every depot of another
  kind, so ours returns the same table without `constructionType`. Then depots and stations of every kind show; there
  is no filter for air only. Maintenance buildings show as a wrench bar with the used and total places.
- Icon on the normal map: `hudIconScript` at the top level of the construction names a function that returns the icon.
  `HudIconMasterGame` (`gui/main/hud_icon_toolbox.tl`) calls it for the first subconstruction. Without it, a maintenance
  building has no icon there. `hud_icon_toolbox.PerkHudIcon{ class, path }` is a blue pin with any image; the base
  Cleaning Plant uses it. This mod has no pin: Seb decided against it (2026-12-23).
  The type definitions say that the map's `SUBCONSTRUCTION` filter only covers subconstructions of no other type, so it
  may not show for a depot at all.
- Bulldozer: its `hudIcons` have only `componentTypes`, so `ConstructionMenuHudIconMaster` ends at
  `builtin.UseDefaultHudIcon`. For a maintenance building the engine (`VehicleMaintenanceStationItem`) always draws
  `gui/hud/icons/building_depot_32.tga`; the path is fixed in the program, and no construction field changes it.
  `heli_maint_bulldoze.script.lua` replaces the recipe for our building only, where that default icon would show.
  `heli_maint_bulldoze.css.lua` copies the look of the game's pin.
- The infrastructure view and the building's own window draw their own icons. `hudIconScript` doesn't change them.
- A `.script.lua` file returns its functions from `function data()`. The base game's `.script.tl` files return the
  table directly.
- `addModifier(name, fn)` in a `runFn`: names include `loadConstruction`, `loadMetaConstruction`, `loadScript`,
  `loadModel`. A `loadScript` callback gets `(fileName, script)` and returns the script table; normalise `fileName`
  with `:gsub("^.-::", ""):gsub("@.*$", ""):gsub("%.lua$", "")`.
- A construction can run another mod's or the base game's script: `updateScript.fileName =
  "::/depots/road/road_maint_station.script@updateFn"`; its `params` arrive as the script's `captureParams`.
- Base asset paths: heliport icon `::/stations/air/heliport@2x.tga`, preview `::/stations/air/heliport_preview@2x.tga`
  (both show the landing pad; ours are crops of them, without it, in `content/depots/air/`),
  hangar `::/stations/air/heliport/heliport.mdl`, road maintenance
  `sound/truckdepot.snd` (an empty sound set, so it is silent).
- Click sound: `soundConfig.effects.select`. The heliport's, `::/stations/air/sound/selected_heliport.wav`,
  is airport terminal noise by its wav label, not a helicopter. Ours is the light helicopter's slow blades,
  `::/vehicle/helicopter/shared/sound/helicopter_light/helicopter_light_slow_blades.wav`,
  an engine loop without a fade at the end (Seb's choice). `selected_airdepot3.wav`, next to the heliport's, is a hangar
  door. The heliport's sound set is `iron_ore_mine`, which plays by industry production; don't copy it.
- The maintenance window's cards are plugins of `MaintenanceStationEowExtensionPoint`
  (`gui/entity_window/maintenance_station/`): pool 20, balance 30, statistics 40, vehicles 50. A
  `react-plugin ::MaintenanceStationEowExtensionPoint` resource adds a card. This mod replaces the vehicles card instead,
  so that the helicopters aren't listed twice. The window may pass a ref before the plugin's params.
- `params.year` in a construction's `updateFn` is the year it was built; the base maintenance buildings pick their look
  by it. The base saw mill's `industries/saw_mill/era_a_msc_hangar_2.mdl` has its open bays on +Y; `heliport.mdl` has its
  doors on -X.
- Mod tags come from mod.io at runtime. Tags in use include `Maintenance Building`, `Helicopter`, `Depot`,
  `Airport/Heliport`, `Script Mod`.

## Publishing on mod.io (per `modding:general:publishing`)

Publishing goes through the game's **Mod Hub**, not the mod.io API.

- `tools/deploy.sh` copies the mod into the staging area
  (`~/Library/Application Support/Steam/userdata/<steam id>/3493540/local/staging_area/` on a Mac). Then Mod Hub →
  My Mods → select the mod → Upload. The game validates the mod before upload.
- The first upload writes `_metadata/mod.io_fileid.txt` into the staging copy. `tools/deploy.sh` copies it back;
  commit it. Without it, the next upload creates a new mod.io entry.
- Bump `revision` in `mod.json` before every upload, and write a changelog.
- `modinfo.json` name, summary and description overwrite any edits on mod.io at each upload, so keep the texts in
  `modinfo.json`.
- Tags: at most three from `modding:general:modtags`.
- Set `url` in `modinfo.json` to the mod.io page once it exists.

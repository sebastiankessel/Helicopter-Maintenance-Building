# Helicopter Maintenance Building

A Transport Fever 3 mod. It adds a **Helicopter Maintenance Building** that you can place on the map, like the
train, road and ship maintenance buildings of the base game. It automatically maintains the
helicopters around it. With it, you can maintain your helicopters without building a whole heliport with
landing pads. It is a maintenance building only: you can't buy or store helicopters there.

## How to use it

- Open the air menu, then **Buildings**, and pick a size. They are available from 1950, when the first helicopters
  come:

  | Size | Helicopters | Range | Cost |
  |---|---|---|---|
  | Small | 8 | 500 m | half of medium |
  | Medium | 16 | 800 m | same as the train and ship maintenance buildings |
  | Large | 32 | 1,200 m | twice medium |

- Buildings placed before 1980 are timber sheds, later ones are modern hangars.
- Place it next to a road, near your helicopter stops. The range circle shows which area it covers.
- Click the building to see its helicopters with their line, age and condition, worst condition first.
- Use the bulldozer to remove it, like any other building.

## Works with

- **[Cargo & Passenger Station Range](https://mod.io/g/transportfever3/m/2x-cargo-station-range)**: its
  **Maintenance range** applies to this building like to the base maintenance buildings: the slider when you place it,
  the card when you select it, and **Apply to all depots**.

## Install

Subscribe on mod.io (the Mod Hub in the game) and enable the mod in the mod list. Before you remove the mod from a
save, bulldoze every helicopter maintenance building in it.

## Report a problem

Open a bug report: https://github.com/sebastiankessel/Helicopter-Maintenance-Building/issues/new?template=bug_report.yml

Add your mod list and the lines from `stdout.txt` that start with `[kesso247_helicopter_maintenance]`. The file is in
`Steam/userdata/<your Steam id>/3493540/local/crash_dump`. Copy it before you start the game again.

## How it works

- `content/depots/air/heli_maint_station.con.lua` is the medium building, `heli_maint_station_small.con.lua` and
  `heli_maint_station_large.con.lua` the other two. `heli_maint_sizes.lua` has the numbers, `heli_maint_construction.lua`
  the shared description. Each runs the base game's road maintenance script
  (`::/depots/road/road_maint_station.script`), with its range, its size and a flag in the script params.
- `content/mod.script.lua` wraps that base script. Only for a construction with the flag, it changes the maintained
  vehicles to `HELICOPTER`, sets the cost and swaps the workshop for the base heliport's hangar (from 1980)
  or the base saw mill's old shed (before 1980), by the year in the construction's params. Road maintenance buildings stay as they are.
- Mods that recognise the base maintenance buildings by script path, such as Cargo & Passenger Station Range,
  recognise this one too, so they need no change.
- `content/depots/air/heli_maint_hud.script.lua` chooses which buildings show an icon while you place this one, so the
  helicopter maintenance buildings already on the map show too.
- `content/depots/air/heli_maint_bulldoze.*` give the building a garage-and-helicopter pin in the bulldozer. The game has
  no setting for that icon, so the mod replaces the icon recipe of the construction tools. Every other building still
  gets the game's own icon, or that of another mod that replaced the recipe earlier.
- `content/depots/air/heli_maint_fleet.*` replace the vehicle list in the maintenance window, for this mod's buildings
  only. If that fails, the game's own list shows.
- The click sound is the base game's light helicopter with slow blades
  (`vehicle/helicopter/shared/sound/helicopter_light/helicopter_light_slow_blades.wav`).
- The menu icon and preview are crops of the base game's heliport icons (`stations/air/heliport@2x.tga`,
  `heliport_preview@2x.tga`), without the landing pad. The shed's are renders of
  the base game's `era_a_msc_hangar_2.mdl`. `tools/menu_icons.py` adds the size letters. Both building models are the
  base game's.

## Development

- `tools/deploy.sh` copies the mod into the game's staging area.
- `tools/mod_images.py` builds the mod.io images (`docs/screenshots.md`).
- `docs/modding.md` is how a TF3 mod is built, and the rules this repo follows.
- `docs/testing.md` is the test in the game, and what each test round found.

License: see `LICENSE`.

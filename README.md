# Helicopter Maintenance Building

A Transport Fever 3 mod. It adds a **Helicopter maintenance** building that you can place on the map, like the
train, road and boat maintenance buildings of the base game. Helicopters in its range get their service there.

This mod is a beta version. It was tested only on Mac with Steam.

## How to use it

- Open the construction menu for air traffic and pick **Helicopter maintenance**.
- Place it near your heliports. It works like the other maintenance buildings: vehicles in its range get serviced
  there.
- Use the bulldozer to remove it, like any other building.

## Works with

- A maintenance range mod: if a mod that sets the range of the maintenance buildings is in the game, the helicopter
  maintenance building uses the same range as the others.

## Install

Subscribe on mod.io (the Mod Hub in the game) and enable the mod in the mod list. Before you remove the mod from a
save, bulldoze every helicopter maintenance building in it.

## Report a problem

Open a bug report: https://github.com/sebastiankessel/Helicopter-Maintenance-Building/issues/new?template=bug_report.yml

Add your mod list and the lines from `stdout.txt` that start with `[kesso247_helicopter_maintenance]`. The file is in
`Steam/userdata/<your Steam id>/3493540/local/crash_dump`. Copy it before you start the game again.

## Development

- `tools/deploy.sh` copies the mod into the game's staging area.
- `docs/modding.md` is how a TF3 mod is built, and the rules this repo follows.
- `docs/testing.md` is the test in the game, and what each test round found.

License: see `LICENSE`.

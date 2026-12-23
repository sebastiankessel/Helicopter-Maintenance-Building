# Testing Helicopter Maintenance Building in the game

## Setup

1. `tools/deploy.sh` copies the mod into the staging area.
2. Enable Helicopter Maintenance Building in the mod list and start a new game (or load a save) in an era with
   helicopters.

## The pass

- Air menu → Buildings: the building is there from 1950, with its name, description, icon and preview in the game's
  language. Before 1950 it is not.
- Place it next to a road: it snaps to the road like the road maintenance building, shows the small heliport hangar (no helicopter), shows an 800 m circle and costs
  the same as the train maintenance building.
- Select it: the maintenance window shows helicopters only. Buses and trucks in range are not maintained by it.
- A helicopter line in range: its helicopters get maintained (the window's vehicle list and statistics fill up).
- A road maintenance building placed in the same game still maintains buses, trucks and trams.
- Click it: it plays rotor blades once (4.5 s), not the road depot's sound. It doesn't loop, and it doesn't end with a
  hard cut.
- Normal map, no window or layer open: the building shows no pin, like the base maintenance buildings.
- Place a second one: the first one shows its wrench bar (used / 16) while you place. Heliports, airports and the other
  stations and depots show their icons too.
- Bulldozer: the building shows a dark pin with a garage and a helicopter. It gets darker under the mouse, and clicking
  it removes the building as clicking the game's pins does. A road, train or ship maintenance building still shows the
  plain garage, and stations keep their icons. Try it with and without the other interface mods.
- Infrastructure view: the building shows the game's own maintenance building icon, as every maintenance building does.
- `stdout.txt` has no error that names `heli_maint_hud` or `heli_maint_bulldoze`, and no line that starts with
  `[kesso247_helicopter_maintenance]`.
- With Cargo & Passenger Station Range: the Maintenance range slider shows when placing; the building's card changes
  its range; Apply to all depots counts it.
- Save, load: the building and its range stay.

## Findings

None yet.

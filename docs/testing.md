# Testing Helicopter Maintenance Building in the game

## Setup

1. `tools/deploy.sh` copies the mod into the staging area.
2. Enable Helicopter Maintenance Building in the mod list and start a new game (or load a save) in an era with
   helicopters.

## The pass

- Air menu → Buildings: the building is there from 1950, with its name, description, icon and preview in the game's
  language, once per size (S, M, L). Before 1950 it is not.
- Place it next to a road: it snaps to the road like the road maintenance building, shows its building (no helicopter) with the doors to the road
  and its range circle: 500, 800 or 1,200 m. Medium costs the same as the train maintenance building, small half, large
  twice.
- Before 1980 each size is a timber shed (large: two), from 1980 a modern hangar. A shed stays a shed after 1980.
- A save from v1: its buildings are still there, with 16 places and 800 m. One placed before 1980 may turn into a shed
  when it is rebuilt, for example by a range change.
- Fleet list: click a building with helicopters in range. The list shows name, line, age and condition, worst first.
  The columns sort, and clicking a name opens the helicopter. With no helicopters it says so. Sell one while the
  window is open. Road, train and ship maintenance buildings keep the game's list.
- Select it: the maintenance window shows helicopters only. Buses and trucks in range are not maintained by it.
- A helicopter line in range: its helicopters get maintained (the window's vehicle list and statistics fill up).
- A road maintenance building placed in the same game still maintains buses, trucks and trams.
- Click it: it plays rotor blades once (4.5 s), not the road depot's sound. It doesn't loop, and it doesn't end with a
  hard cut.
- Normal map, no window or layer open: the building shows no pin, like the base maintenance buildings.
- Place a second one: the first one shows its wrench bar (used / 8, 16 or 32) while you place. Heliports, airports and the other
  stations and depots show their icons too.
- Bulldozer: the building shows a dark pin with a garage and a helicopter. It gets darker under the mouse, and clicking
  it removes the building as clicking the game's pins does. A road, train or ship maintenance building still shows the
  plain garage, and stations keep their icons. Try it with and without the other interface mods.
- Infrastructure view: the building shows the game's own maintenance building icon, as every maintenance building does.
- `stdout.txt` has no error that names `heli_maint`, and no line that starts with
  `[kesso247_helicopter_maintenance]`.
- With Cargo & Passenger Station Range: the Maintenance range slider shows when placing; the building's card changes
  its range, for each size; Apply to all depots counts it.
- Save, load: the building and its range stay.

## Findings

None yet.

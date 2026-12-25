-- The three sizes of the helicopter maintenance building. heli_maint_station.con.lua (medium, the building of v1),
-- heli_maint_station_small.con.lua and heli_maint_station_large.con.lua describe them in the menu, and mod.script.lua
-- builds them.
--
-- radius: range in metres. Cargo & Passenger Station Range multiplies it, so each size keeps its own base range.
-- places: helicopters it can maintain at the same time.
-- cost, upkeep: before the menu's year factor. Medium costs the same as the rail and ship maintenance buildings.
-- hangar: scale of the modern hangar (from 1980). shed, sheds: scale and number of the timber sheds (before 1980).
return {
	small = { radius = 500, places = 8, cost = 120000, upkeep = 20000, hangar = 0.42, shed = 1.0, sheds = 1 },
	medium = { radius = 800, places = 16, cost = 240000, upkeep = 40000, hangar = 0.6, shed = 1.4, sheds = 1 },
	large = { radius = 1200, places = 32, cost = 480000, upkeep = 80000, hangar = 0.85, shed = 1.25, sheds = 2 },
	-- The year the look changes. Same as the menu's second entry.
	modernYear = 1980,
}

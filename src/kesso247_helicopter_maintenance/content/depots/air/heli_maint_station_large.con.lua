-- Large helicopter maintenance building.
local construction = require "/depots/air/heli_maint_construction.lua"

function data()
	return construction{
		size = "large",
		name = _("KESSO247_HELI_MAINT_STATION_LARGE_NAME"),
		description = _("KESSO247_HELI_MAINT_STATION_LARGE_DESCRIPTION"),
		order = 26000,
	}
end

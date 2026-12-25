-- Small helicopter maintenance building.
local construction = require "/depots/air/heli_maint_construction.lua"

function data()
	return construction{
		size = "small",
		name = _("KESSO247_HELI_MAINT_STATION_SMALL_NAME"),
		description = _("KESSO247_HELI_MAINT_STATION_SMALL_DESCRIPTION"),
		order = 24000,
	}
end

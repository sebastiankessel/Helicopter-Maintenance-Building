-- Medium helicopter maintenance building. It keeps the file name of v1, so buildings in older saves become this one.
local construction = require "/depots/air/heli_maint_construction.lua"

function data()
	return construction{
		size = "medium",
		name = _("KESSO247_HELI_MAINT_STATION_NAME"),
		description = _("KESSO247_HELI_MAINT_STATION_DESCRIPTION"),
		order = 25000,
	}
end

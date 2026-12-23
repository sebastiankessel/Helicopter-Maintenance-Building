-- The pin of heli_maint_bulldoze.script.lua. Same look as the game's own maintenance building pin
-- (VehicleMaintenanceStationItem in gui/main/internal_hud.css.lua, build 40464).
local color_util = require "::/gui/main/color_util.tl"
local ssu = require "::/gui/main/stylesheetutil.lua"

function data()
	local result = {}
	local a = ssu.makeAdder(result)

	local colorDefault = api.gui.genericRep.get(api.gui.genericRep.find("::/gui/main/default_colors.gres")).data
	local transparency = api.gui.genericRep.get(api.gui.genericRep.find("::/gui/main/transparency.gres")).data

	a("R::Kesso247HeliMaintPin", {
		backgroundImage1 = { fileName = "::/gui/hud/icons/hud_background.tga" },
		backgroundColor1 = color_util.withTransparencyRaw(colorDefault.BaseMedium, transparency.VeryLow),
	})
	a("R::Kesso247HeliMaintPin ImageView", {
		color = colorDefault.NeutralLightest,
		padding = { 4, 4, 16, 4 },
	})
	a("R::Kesso247HeliMaintPin:hover", {
		backgroundColor1 = color_util.withTransparencyRaw(colorDefault.BaseVeryDark, transparency.VeryLow),
	})

	return result
end

-- The fleet list of heli_maint_fleet.script.lua. Sizes follow the game's own vehicle list (R::VehicleTable in
-- gui/entity_window/entity_window.css.lua, build 40464), with room for the age. With margins and a scroll bar the three
-- columns must fit in a card: 400 wide (InnerCardWidth in entity_window_sizes.lua).
local color_util = require "::/gui/main/color_util.tl"
local ssu = require "::/gui/main/stylesheetutil.lua"

function data()
	local result = {}
	local a = ssu.makeAdder(result)

	local colorDefault = api.gui.genericRep.get(api.gui.genericRep.find("::/gui/main/default_colors.gres")).data
	local transparency = api.gui.genericRep.get(api.gui.genericRep.find("::/gui/main/transparency.gres")).data

	a("R::Kesso247HeliFleetTable", {
		maxSize = { -1, 530 },
	})
	a("R::Kesso247HeliFleetNameCell Button TextView", {
		size = { 184, -1 },
	})
	a("R::Kesso247HeliFleetNameCell TextView!kesso247-heli-line", {
		size = { 184, -1 },
		padding = { 0, 4, 2, 4 },
	})
	a("R::Kesso247HeliFleetAgeCell", {
		size = { 72, -1 },
		gravity = { -1, 0.5 },
	})
	a("R::Kesso247HeliFleetConditionCell", {
		size = { 118, -1 },
		gravity = { -1, 0.5 },
	})
	a([[!input-controller R::Kesso247HeliFleetTable R::Kesso247HeliFleetNameCell:hover,
		!input-controller R::Kesso247HeliFleetTable R::Kesso247HeliFleetAgeCell:hover,
		!input-controller R::Kesso247HeliFleetTable R::Kesso247HeliFleetConditionCell:hover]], {
		backgroundColor = color_util.withTransparencyRaw(colorDefault.NeutralLightest, transparency.Medium),
	})

	return result
end

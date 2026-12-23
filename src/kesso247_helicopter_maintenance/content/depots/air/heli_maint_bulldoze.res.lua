-- Tells the game to run heli_maint_bulldoze.script.lua before the UI starts. A high order runs it after other mods'
-- replacements, so that it can keep them.
function data()
	return {
		type = "react-replacement-config",
		data = {
			filePath = "kesso247_helicopter_maintenance::/depots/air/heli_maint_bulldoze.script",
			doReplaceFn = "doReplace",
			order = 999999999,
		},
	}
end

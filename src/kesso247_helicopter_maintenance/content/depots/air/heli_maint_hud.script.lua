-- Map icons of the helicopter maintenance building.
--
-- hudIconFn: the pin on the normal map (hudIconScript in heli_maint_station.con.lua). Built like the base Cleaning
-- Plant's game_mechanics/emission/pollution_cleanup_facility_hud.script.tl (build 40464), with a base game image.
--
-- configureHudIconsFn: which buildings show an icon while this one is being placed. It is the base game's
-- getDepotHudIconsConfig without constructionType. That field only knows ROAD, TRAM, RAIL and WATER, so with any of
-- them the helicopter buildings that are already on the map stay hidden. Without it, every station, depot and
-- maintenance building shows.
local hud_icon_toolbox = ug_require "::/gui/main/hud_icon_toolbox.tl"

local PIN_ICON = "::/game_mechanics/notifications/gui/icons/relation_helicopter_repair_32.tga"

function data()
	return {
		hudIconFn = function(_captureParams, _params, _userParam)
			return hud_icon_toolbox.PerkHudIcon{
				class = "helicopter-maintenance",
				path = PIN_ICON,
			}
		end,
		configureHudIconsFn = function(_capturedParams)
			return {
				componentTypes = {
					api.type.ComponentType.STATION_GROUP,
					api.type.ComponentType.VEHICLE_DEPOT,
				},
				params = {
					customIcons = { "MAINTENANCE_STATION" },
				},
			}
		end,
	}
end

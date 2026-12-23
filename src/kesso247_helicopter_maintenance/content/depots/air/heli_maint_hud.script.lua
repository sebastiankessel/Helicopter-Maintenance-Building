-- configureHudIconsFn: which buildings show an icon while this one is being placed. It is the base game's
-- getDepotHudIconsConfig without constructionType. That field only knows ROAD, TRAM, RAIL and WATER, so with any of
-- them the helicopter buildings that are already on the map stay hidden. Without it, every station, depot and
-- maintenance building shows.

function data()
	return {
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

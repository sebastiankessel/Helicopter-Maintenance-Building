-- Helicopter maintenance building, in the air buildings menu.
--
-- Built like the base game's depots/rail|road|water/*_maint_station.con.lua (build 40460). It reuses the base
-- road maintenance building's script, so it gets that building's model, props, ground and snapping. The flag in
-- updateScript.params tells this mod's mod.script.lua to switch the maintained vehicles to helicopters.
--
-- Because the script path is the base one, mods that support the base maintenance buildings by script path
-- (Cargo & Passenger Station Range: maintenance range slider, building card, Apply to all) support this one too.
local function makeConstructionTemplates()
	local templates = {}

	local function addTemplate(from, to)
		local yearCoefficient = from >= 1980 and 9 or 3
		table.insert(templates, {
			type = "DYNAMIC",
			configureLayerScript = {
				fileName = "::/gui/construction/construction_desc_layers.script@configureDefaultLayerFn",
				params = {
					heightmapContours = true,
				}
			},
			-- There is no air depot type for the map icons; ROAD gives the maintenance building icon.
			configureHudIconsScript = {
				fileName = "::/gui/construction/construction_desc_hud_icons.script@configureDepotHudIconsFn",
				params = {
					depotType = "ROAD",
				}
			},
			availability = {
				yearFrom = from,
				yearTo = to
			},
			description = {
				name = _("KESSO247_HELI_MAINT_STATION_NAME"),
				description = _("KESSO247_HELI_MAINT_STATION_DESCRIPTION"),
				icon = "::/depots/road/road_maint_station.tga",
				previewIcon = "::/depots/road/road_maint_station_preview.tga",
				attributes = {
					noise = { 30, -1 },
					pollution = { 50, -1 },
					maintenanceCost = { 40000 * yearCoefficient, -1 },
					cost = { 240000 * yearCoefficient, -1 },
				}
			},
			data = {
				params = {},
			},
			menuCategory = {
				categories = {
					{
						category = "air_buildings",
						order = 25000,
					},
				},
			},
		})
	end
	addTemplate(1950, 1980)
	addTemplate(1980, 0)

	return templates
end

function data()

return {
	configureLayerScript = {
		fileName = "::/gui/construction/construction_desc_layers.script@configureDefaultLayerFn",
		params = {
			heightmapContours = true,
		}
	},
	namePrefix = _("{townName} Helicopter Maintenance"),
	subConstructionNamePrefix = "{constructionName}",
	order = 1000,
	-- Which base-game models dress the building (see mod.script.lua). The value arrives as params.kesso247_heli_look.
	params = {
		{
			key = "kesso247_heli_look",
			name = _("KESSO247_HELI_LOOK"),
			tooltip = _("KESSO247_HELI_LOOK_TOOLTIP"),
			values = { _("KESSO247_HELI_LOOK_WORKSHOP"), _("KESSO247_HELI_LOOK_HELIPAD"), _("KESSO247_HELI_LOOK_HANGAR"), _("KESSO247_HELI_LOOK_SMALL_HANGAR") },
			numbers = { 1, 2, 3, 4 },
			defaultIndex = 0,
			uiType = "ComboBox",
			location = "Toolbar",
			displayMode = "Vertical",
			yearFrom = 0,
			yearTo = 0,
			postConstructionModifiable = true,
		},
	},
	updateScript = {
		fileName = "::/depots/road/road_maint_station.script@updateFn",
		params = {
			radius = 800,
			kesso247HelicopterMaintenance = true,
		}
	},
	createTemplateScript = {
		fileName = "::/depots/road/road_maint_station.script@createTemplateFn",
		params = {
		}
	},
	soundConfig = {
		soundSet = {
			name = "::/depots/road/sound/truckdepot.snd",
		},
		effects = {
			select = {
				"::/depots/road/sound/selected_road_maint_station.wav",
			},
		},
		builderAudioRes = "::/gui/construction/sound/buildoze_construction_small.builder_audio",
	},
	constructionTemplates = makeConstructionTemplates(),
}

end

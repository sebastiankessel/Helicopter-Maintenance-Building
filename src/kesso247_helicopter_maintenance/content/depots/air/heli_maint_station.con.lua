-- Helicopter maintenance building, in the air buildings menu.
--
-- Built like the base game's depots/rail|road|water/*_maint_station.con.lua (build 40460). It reuses the base
-- road maintenance building's script, so it gets that building's ground and snapping. The flag in updateScript.params
-- tells this mod's mod.script.lua to switch the maintained vehicles to helicopters and to put up the heliport's
-- hangar at 60 % instead of the workshop. Icon and preview are crops of the base heliport's, without the landing
-- pad.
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
			-- The base function has no air depot type, so this mod brings its own (see heli_maint_hud.script.lua).
			configureHudIconsScript = {
				fileName = "kesso247_helicopter_maintenance::/depots/air/heli_maint_hud.script@configureHudIconsFn",
			},
			availability = {
				yearFrom = from,
				yearTo = to
			},
			description = {
				name = _("KESSO247_HELI_MAINT_STATION_NAME"),
				description = _("KESSO247_HELI_MAINT_STATION_DESCRIPTION"),
				icon = "kesso247_helicopter_maintenance::/depots/air/heli_maint_station@2x.tga",
				previewIcon = "kesso247_helicopter_maintenance::/depots/air/heli_maint_station_preview@2x.tga",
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
	-- The pin on the normal map.
	hudIconScript = {
		fileName = "kesso247_helicopter_maintenance::/depots/air/heli_maint_hud.script@hudIconFn",
	},
	namePrefix = _("{townName} Helicopter Maintenance"),
	subConstructionNamePrefix = "{constructionName}",
	order = 1000,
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
				"::/stations/air/sound/selected_heliport.wav",
			},
		},
		builderAudioRes = "::/gui/construction/sound/buildoze_construction_small.builder_audio",
	},
	constructionTemplates = makeConstructionTemplates(),
}

end

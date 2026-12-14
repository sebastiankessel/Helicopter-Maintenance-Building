-- Helicopter maintenance building. Built like the base game's depots/rail|road|water/*_maint_station.con.lua
-- (build 40460): same templates per era, cost and menu placement, in the air buildings menu.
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
	addTemplate(1940, 1980)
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
	namePrefix = _("{townName} Maintenance Building"),
	subConstructionNamePrefix = "{constructionName}",
	order = 1000,
	updateScript = {
		fileName = "heli_maint_station.script@updateFn",
		params = {
		}
	},
	createTemplateScript = {
		fileName = "heli_maint_station.script@createTemplateFn",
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

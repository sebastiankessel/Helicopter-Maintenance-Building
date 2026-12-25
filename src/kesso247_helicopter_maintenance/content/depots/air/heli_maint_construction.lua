-- Describes one size of the helicopter maintenance building; the heli_maint_station*.con.lua files call it.
--
-- Built like the base game's depots/rail|road|water/*_maint_station.con.lua (build 40460). It reuses the base
-- road maintenance building's script, so it gets that building's ground and snapping. updateScript.params tell this
-- mod's mod.script.lua to switch the maintained vehicles to helicopters and which size to build. Icons and previews
-- are crops of the base game's own (docs/modding.md).
--
-- Because the script path is the base one, mods that support the base maintenance buildings by script path
-- (Cargo & Passenger Station Range: maintenance range slider, building card, Apply to all) support this one too.
local sizes = require "/depots/air/heli_maint_sizes.lua"

local FOLDER = "kesso247_helicopter_maintenance::/depots/air/"

-- Before 1980 the menu shows the shed, from 1980 the modern hangar.
local function makeTemplates(size, param)
	local templates = {}
	local function addTemplate(from, to, look, yearCoefficient)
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
				fileName = FOLDER .. "heli_maint_hud.script@configureHudIconsFn",
			},
			availability = {
				yearFrom = from,
				yearTo = to
			},
			description = {
				name = param.name,
				description = param.description,
				icon = FOLDER .. "heli_maint_" .. look .. "_" .. param.size .. "@2x.tga",
				previewIcon = FOLDER .. "heli_maint_" .. look .. "_preview@2x.tga",
				attributes = {
					noise = { 30, -1 },
					pollution = { 50, -1 },
					maintenanceCost = { size.upkeep * yearCoefficient, -1 },
					cost = { size.cost * yearCoefficient, -1 },
				}
			},
			data = {
				params = {},
			},
			menuCategory = {
				categories = {
					{
						category = "air_buildings",
						order = param.order,
					},
				},
			},
		})
	end
	addTemplate(1950, sizes.modernYear, "shed", 3)
	addTemplate(sizes.modernYear, 0, "hangar", 9)
	return templates
end

-- param: size ("small", "medium", "large"), name, description, order (place in the air menu)
return function(param)
	local size = sizes[param.size]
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
		updateScript = {
			fileName = "::/depots/road/road_maint_station.script@updateFn",
			params = {
				radius = size.radius,
				kesso247HelicopterMaintenance = true,
				kesso247Size = param.size,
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
					"::/vehicle/helicopter/shared/sound/helicopter_light/helicopter_light_slow_blades.wav",
				},
			},
			builderAudioRes = "::/gui/construction/sound/buildoze_construction_small.builder_audio",
		},
		constructionTemplates = makeTemplates(size, param),
	}
end

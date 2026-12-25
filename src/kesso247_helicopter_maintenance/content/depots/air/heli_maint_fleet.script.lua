-- The helicopter fleet list in the window of the helicopter maintenance buildings.
--
-- The game lists the vehicles a maintenance building looks after with their name and condition. For this mod's
-- buildings only, this puts a list in its place that also shows the line and the age, worst condition first. Every
-- other maintenance building gets the game's own list, or that of another mod that replaced it earlier.
--
-- An error that escapes a recipe drops the whole game UI. So hooks come first, in the same order every time, the rest
-- runs in pcall, and a failure falls back to the game's list. Functions given to useStepStateTimer may run on worker
-- threads: they only read the engine and never translate.
local builtin = ug_require "::/gui/main/builtin.lua"
local react = ug_require "::/gui/main/react.lua"
local content_card = ug_require "::/gui/main/content_card.tl"
local engine_react_util = ug_require "::/gui/main/engine_react_util.tl"
local entity_window_util = ug_require "::/gui/entity_window/entity_window_util.tl"
local maintenance_station_eow = ug_require "::/gui/entity_window/maintenance_station/maintenance_station_eow.script.tl"
local vehicle_util = ug_require "::/gui/line_vehicle_mgmt/vehicle_util.tl"
local isOurBuilding = ug_require "kesso247_helicopter_maintenance::/depots/air/heli_maint_building.lua"

local previousList -- the list this one replaces

local logged = {}
local function logOnce(text)
	if logged[text] then return end
	logged[text] = true
	print("[kesso247_helicopter_maintenance] " .. text)
end

-- A value read from the engine, or the fallback if the helicopter was sold a moment ago.
local function read(fallback, fn, ...)
	local ok, value = pcall(fn, ...)
	if ok and value ~= nil then return value end
	return fallback
end

local function lineName(entity)
	local vehicle = api.engine.getComponent(entity, api.type.ComponentType.TRANSPORT_VEHICLE)
	local line = vehicle and vehicle.line
	if type(line) ~= "number" or line < 0 or not api.engine.entityExists(line) then return "" end
	return api.engine.util.getEntityName(line)
end

local function age(entity) return vehicle_util.getAge(entity) end
local function condition(entity) return (vehicle_util.getAvgMaintenanceState(entity)) end
local function vehicleName(entity) return api.engine.util.getEntityName(entity) end

local NameCell = react.RegisterRecipe("Kesso247HeliFleetNameCell", function(params)
	local entity = params.rowKey
	local state = engine_react_util.useStepStateTimer(function()
		return { name = read("", vehicleName, entity), line = read("", lineName, entity) }
	end, 1)
	local now = state:old()
	return builtin.BoxLayout{
		orientation = builtin.type.Orientation.Vertical,
		children = {
			builtin.Button{
				content = builtin.TextView{ meta = { class = "font-scale-body" }, text = now.name },
				onClick = function()
					react.fireEvent(nil, "selectEntity", { entity = entity, stack = true })
				end,
			},
			builtin.TextView{
				meta = { class = "font-scale-annotation, kesso247-heli-line" },
				text = now.line ~= "" and now.line or _("KESSO247_HELI_FLEET_NO_LINE"),
			},
		},
	}
end)

local AgeCell = react.RegisterRecipe("Kesso247HeliFleetAgeCell", function(params)
	local entity = params.rowKey
	local state = engine_react_util.useStepStateTimer(function()
		return read({ age = "" }, age, entity).age or ""
	end, 1)
	return builtin.BoxLayout{
		children = { builtin.TextView{ meta = { class = "font-scale-body" }, text = state:old() } },
	}
end)

local ConditionCell = react.RegisterRecipe("Kesso247HeliFleetConditionCell", function(params)
	return builtin.BoxLayout{
		children = { entity_window_util.VehicleCondition{ entityId = params.rowKey, addIcon = false } },
	}
end)

local FleetTable = react.RegisterRecipe("Kesso247HeliFleetTable", function(params)
	local building = params.entityId
	local state = engine_react_util.useStepStateTimer(function()
		local vehicles = {}
		local found = read({}, api.engine.system.transportVehicleSystem.getVehiclesForMaintenanceStation, building)
		for _, entity in ipairs(found) do vehicles[#vehicles + 1] = entity end
		table.sort(vehicles)
		return vehicles
	end, 0.5)
	local vehicles = state:old()
	if #vehicles == 0 then
		return builtin.BoxLayout{
			children = {
				builtin.TextView{ meta = { class = "font-scale-body" }, text = _("KESSO247_HELI_FLEET_EMPTY") },
			},
		}
	end
	return builtin.BoxLayout{
		children = {
			builtin.DataTable{
				rowKeys = vehicles,
				initialSortColumn = { 3, true }, -- worst condition first
				columns = {
					builtin.ColumnDesc{
						name = _("KESSO247_HELI_FLEET_HELICOPTER"),
						recipe = NameCell,
						weight = 5,
						getCompareValue = function(entity) return read("", vehicleName, entity) end,
					},
					builtin.ColumnDesc{
						name = _("KESSO247_HELI_FLEET_AGE"),
						recipe = AgeCell,
						weight = 2,
						getCompareValue = function(entity) return -read({ purchaseTime = 0 }, age, entity).purchaseTime end,
					},
					builtin.ColumnDesc{
						name = _("KESSO247_HELI_FLEET_CONDITION"),
						recipe = ConditionCell,
						weight = 3,
						getCompareValue = function(entity) return read(1, condition, entity) end,
					},
				},
			},
		},
	}
end)

local FleetCard = react.RegisterRecipe("Kesso247HeliFleetCard", function(params)
	local ok, layout = pcall(function()
		return builtin.BoxLayout{
			child = content_card.ContentCard{
				title = _("KESSO247_HELI_FLEET_TITLE"),
				initialCalloutTextPermanent = "",
				recipeAndParamPermanent = content_card.makeRecipeAndParam(FleetTable, { entityId = params.entityId }),
				gameCtx = params.gameCtx,
				showOnRightSide = params.showCalloutOnRightSide,
			},
		}
	end)
	if ok then return layout end
	logOnce("could not draw the fleet list: " .. tostring(layout))
	return builtin.BoxLayout{ children = { previousList(params) } }
end)

local function install(replacementApi)
	local list = maintenance_station_eow.MaintenanceStationVehiclesPlugin
	local id = react.GetRecipeId(list)
	previousList = id ~= nil and (_react.recipeReplace[id] or _react.originalRecipeFn[id]) or nil
	if type(previousList) ~= "function" then
		logOnce("the maintenance window keeps the game's vehicle list: its recipe was not found")
		return
	end
	-- No hooks here: this only picks which recipe to call. The window may put a ref before the params.
	replacementApi.ReplaceRecipe(list, function(...)
		local count = select("#", ...)
		local params = count > 0 and (select(count, ...)) or nil
		local ok, ours = pcall(function() return isOurBuilding(params.entityId) end)
		if ok and ours then return FleetCard(...) end
		return previousList(...)
	end)
end

function data()
	return {
		doReplace = function(replacementApi)
			local ok, message = pcall(install, replacementApi)
			if not ok then logOnce("the maintenance window keeps the game's vehicle list: " .. tostring(message)) end
		end,
	}
end

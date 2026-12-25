-- The helicopter maintenance building's pin in the bulldozer.
--
-- The bulldozer shows the game's default icon for every maintenance building. The engine always draws the plain
-- garage there (building_depot_32.tga), whatever the building maintains, and no field of a construction changes it
-- (build 40464). So this replaces the icon recipe of the construction tools, ConstructionMenuHudIconMaster. It draws
-- its own pin only for this mod's building, and only where the game would draw that default icon. Everything else goes
-- to the earlier replacement or the game's own recipe with the arguments untouched.
local builtin = ug_require "::/gui/main/builtin.lua"
local react = ug_require "::/gui/main/react.lua"
local notification_react_util = ug_require "::/game_mechanics/notifications/types/notification_react_util.tl"
local ConstructionMenuHudIconMaster = ug_require "::/gui/construction/constructionHudIconMaster.tl"

local CONSTRUCTION = "/depots/air/heli_maint_station" -- every size
local ICON = "::/gui/hud/icons/building_depot_helicopter_32.tga"

local logged = {}
local function logOnce(text)
	if logged[text] then return end
	logged[text] = true
	print("[kesso247_helicopter_maintenance] " .. text)
end

-- True where the game's recipe ends at the default icon of a depot: no kind of depot asked for, no wrench bar.
local function drawsDefaultDepotIcon(userParam)
	if userParam.showPerksAndTowns or userParam.customIcons or userParam.constructionType or userParam.depotType then
		return false
	end
	for _, componentType in ipairs(userParam.defaultIcons) do
		if componentType == api.type.ComponentType.VEHICLE_DEPOT then return true end
	end
	return false
end

local function isOurBuilding(entity)
	if entity < 0 or not api.engine.entityExists(entity) then return false end
	if api.engine.getComponent(entity, api.type.ComponentType.VEHICLE_DEPOT) == nil then return false end
	local owner = api.engine.system.streetConnectorSystem.getConstructionEntityForSubconstruction(entity)
	if not owner or owner < 0 then return false end
	local construction = api.engine.getComponent(owner, api.type.ComponentType.CONSTRUCTION)
	return construction ~= nil and construction.fileName:find(CONSTRUCTION, 1, true) ~= nil
end

local Pin = react.RegisterRecipe("Kesso247HeliMaintPin", function()
	return builtin.BoxLayout{ children = { builtin.ImageView{ path = ICON } } }
end)

-- Like the end of the game's recipe: the building's notifications, then its icon.
local Icon = react.RegisterRecipe("Kesso247HeliMaintBulldozeIcon", function(param, userParam)
	react.setMouseTransparent(true)
	local ok, layout = pcall(function()
		return builtin.BoxLayout{ children = {
			notification_react_util.NotificationHudIcons({
				accessNotificationCacheFn = userParam.accessNotificationCacheFn,
				entity = param.entity,
			}),
			Pin({}),
		} }
	end)
	if ok then return layout end
	logOnce("could not draw the bulldozer icon: " .. tostring(layout))
	return builtin.BoxLayout{ children = { builtin.UseDefaultHudIcon(param) } }
end)

local function install(replacementApi)
	local id = react.GetRecipeId(ConstructionMenuHudIconMaster)
	local previous = id ~= nil and (_react.recipeReplace[id] or _react.originalRecipeFn[id]) or nil
	if type(previous) ~= "function" then
		logOnce("the bulldozer keeps the game's icon: its recipe was not found")
		return
	end
	-- No hooks here: this only picks which recipe to call.
	replacementApi.ReplaceRecipe(ConstructionMenuHudIconMaster, function(...)
		local param, userParam = ...
		local ok, ours = pcall(function()
			return drawsDefaultDepotIcon(userParam) and isOurBuilding(param.entity)
		end)
		if ok and ours then
			local drawn, node = pcall(Icon, param, userParam)
			if drawn and node ~= nil then return node end
			logOnce("could not make the bulldozer icon: " .. tostring(node))
		end
		return previous(...)
	end)
end

function data()
	return {
		doReplace = function(replacementApi)
			local ok, message = pcall(install, replacementApi)
			if not ok then logOnce("the bulldozer keeps the game's icon: " .. tostring(message)) end
		end,
	}
end

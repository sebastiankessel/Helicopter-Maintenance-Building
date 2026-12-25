-- Tells whether an entity (the building's depot part) belongs to this mod's helicopter maintenance buildings, of any
-- size. Main thread or a recipe body only.
local CONSTRUCTION = "/depots/air/heli_maint_station"

return function(entity)
	if type(entity) ~= "number" or entity < 0 or not api.engine.entityExists(entity) then return false end
	if api.engine.getComponent(entity, api.type.ComponentType.VEHICLE_DEPOT) == nil then return false end
	local owner = api.engine.system.streetConnectorSystem.getConstructionEntityForSubconstruction(entity)
	if not owner or owner < 0 then return false end
	local construction = api.engine.getComponent(owner, api.type.ComponentType.CONSTRUCTION)
	return construction ~= nil and construction.fileName:find(CONSTRUCTION, 1, true) ~= nil
end

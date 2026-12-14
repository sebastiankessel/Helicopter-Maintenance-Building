-- Turns the base road maintenance building's script into a helicopter maintenance building, but only for
-- constructions that ask for it (heli_maint_station.con.lua sets kesso247HelicopterMaintenance in its
-- updateScript params). The base road maintenance building itself is never changed.
--
-- The building looks like the base heliport's helicopter hangar at 60 % size. It replaces the road workshop and
-- its props; the workshop's ground stays as the apron in front of the doors. Size and door side come from the base
-- files (build 40460): heliport.mdl's doors face -X, its footprint is x -1.56..48.83, y -15.41..48.80.
local ROAD_MAINT_SCRIPT = "/depots/road/road_maint_station.script"
local FLAG = "kesso247HelicopterMaintenance"

-- Same as the rail and ship maintenance buildings; a road building would be 60000 / 10000.
local COST = 240000
local MAINTENANCE_COST = 40000
local MAINTENANCE_POOL = 16

local HANGAR = "::/stations/air/heliport/heliport.mdl"
local HANGAR_SCALE = 0.6

-- "::/depots/road/road_maint_station.script.lua@updateFn" -> "/depots/road/road_maint_station.script"
local function normalize(fileName)
	if type(fileName) ~= "string" then return nil end
	local path = fileName:gsub("\\", "/"):gsub("^.-::", ""):gsub("@.*$", ""):gsub("%.lua$", "")
	return path
end

-- 4x4 column-major, like the transforms in the base scripts: rotate around Z, scale, then translate.
local function place(x, y, z, angle, scale)
	local c, s, k = math.cos(angle or 0), math.sin(angle or 0), scale or 1
	return { k * c, k * s, 0, 0, -k * s, k * c, 0, 0, 0, 0, k, 0, x, y, z, 1 }
end

local function rect(x1, y1, x2, y2)
	return { { x1, y1, 0 }, { x2, y1, 0 }, { x2, y2, 0 }, { x1, y2, 0 } }
end

local function flatten(part, x1, y1, x2, y2)
	part.terrainAlignmentLists = part.terrainAlignmentLists or {}
	table.insert(part.terrainAlignmentLists, { type = "EQUAL", faces = { rect(x1, y1, x2, y2) } })
end

local function addBox(part, x, y, z, hx, hy, hz)
	part.colliders = part.colliders or {}
	table.insert(part.colliders, { type = "BOX", transf = place(x, y, z), params = { halfExtents = { hx, hy, hz } } })
end

local function addHangar(part, scale)
	-- Keep the workshop's ground (it becomes the apron), drop its building and props.
	local kept = {}
	for _, model in ipairs(part.models or {}) do
		local id = type(model) == "table" and model.id or ""
		if not id:find("road_maint_station", 1, true) and not id:find("/assets/buildings/", 1, true) then
			kept[#kept + 1] = model
		end
	end
	part.models = kept
	-- Rotate 90 degrees so the doors (-X) face the street (-Y); centre it on x.
	local tx = 16.71 * scale
	table.insert(part.models, { id = HANGAR, transf = place(tx, 0, 0, math.pi / 2, scale) })
	local halfX, depth = 32.1 * scale, 48.8 * scale
	flatten(part, -halfX - 1, -16, halfX + 1, depth + 1)
	addBox(part, 0, 23.63 * scale, 8.25 * scale, 32.1 * scale, 25.19 * scale, 8.25 * scale)
end

local function toHelicopters(result)
	for _, part in ipairs(result.subconstructions or {}) do
		if type(part.depot) == "table" then
			-- Copy the depot, so a definition shared with another construction is never changed. Keep the
			-- catchmentArea table itself: a range mod may have scaled it already, or scale it next.
			local depot = {}
			for key, value in pairs(part.depot) do depot[key] = value end
			depot.transportModes = { "HELICOPTER" }
			depot.maintenancePool = MAINTENANCE_POOL
			part.depot = depot
		end
	end
	result.cost = COST
	result.maintenanceCost = MAINTENANCE_COST
	local part = (result.subconstructions or {})[1]
	if type(part) == "table" then addHangar(part, HANGAR_SCALE) end
end

function data()
	return {
		runFn = function(_, _, _)
			addModifier("loadScript", function(fileName, script)
				if normalize(fileName) ~= ROAD_MAINT_SCRIPT or type(script) ~= "table"
					or type(script.updateFn) ~= "function" then
					return script
				end
				local originalUpdate = script.updateFn
				script.updateFn = function(captureParams, params, ...)
					local result = originalUpdate(captureParams, params, ...)
					if type(captureParams) == "table" and captureParams[FLAG] and type(result) == "table" then
						local ok, message = pcall(toHelicopters, result)
						if not ok then
							print("[kesso247_helicopter_maintenance] could not set up the building: " .. tostring(message))
						end
					end
					return result
				end
				return script
			end)
		end,
	}
end

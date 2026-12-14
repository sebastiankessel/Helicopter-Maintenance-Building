-- Turns the base road maintenance building's script into a helicopter maintenance building, but only for
-- constructions that ask for it (heli_maint_station.con.lua sets kesso247HelicopterMaintenance in its
-- updateScript params). The base road maintenance building itself is never changed.
--
-- The "Look" parameter (LOOK_PARAM) dresses the building with base-game models: the road maintenance workshop
-- as it is, the workshop with a raised helipad and a parked helicopter, or the heliport hangar at full or 60 %
-- size. Model sizes and the hangar's door side come from the base files (build 40460): heliport.mdl's doors face
-- -X, its footprint is x -1.56..48.83, y -15.41..48.80.
local ROAD_MAINT_SCRIPT = "/depots/road/road_maint_station.script"
local FLAG = "kesso247HelicopterMaintenance"
local LOOK_PARAM = "kesso247_heli_look"

-- Same as the rail and ship maintenance buildings; a road building would be 60000 / 10000.
local COST = 240000
local MAINTENANCE_COST = 40000
local MAINTENANCE_POOL = 16

local LOOK_WORKSHOP, LOOK_HELIPAD, LOOK_HANGAR, LOOK_SMALL_HANGAR = 1, 2, 3, 4

local HELIPAD = "::/stations/air/helipad/helipad.mdl"
local HELIPAD_MARKINGS = "::/stations/air/helipad/helipad_sm.mdl"
local HANGAR = "::/stations/air/heliport/heliport.mdl"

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

-- A parked helicopter of the building's era: Bell 47 (1950), Bell 206L (1965), Airbus H225 (2013).
local function helicopterFor(year)
	year = tonumber(year) or 1990
	if year >= 2013 then return "::/vehicle/helicopter/airbus_helicopters_h225/airbus_helicopters_h225.mdl" end
	if year >= 1965 then return "::/vehicle/helicopter/bell_206_l_long_ranger/bell_206_l_long_ranger.mdl" end
	return "::/vehicle/helicopter/bell_47/bell_47.mdl"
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

-- The road workshop sits on x -12.5..13.8, y -15..11.05; the street snaps at y -16.
local function addHelipad(part, year)
	local x, y = 34, 2
	-- The base helipad script places both models 0.22, -2.14 off its centre. The pad's deck is 5 m high.
	table.insert(part.models, { id = HELIPAD, transf = place(x + 0.22, y - 2.14, 0) })
	table.insert(part.models, { id = HELIPAD_MARKINGS, transf = place(x + 0.22, y - 2.14, 0) })
	table.insert(part.models, { id = helicopterFor(year), transf = place(x - 1, y - 1, 5.0, math.pi / 2) })
	flatten(part, x - 17, y - 17, x + 16, y + 13)
	addBox(part, x - 0.68, y - 1.58, 3.2, 16.1, 14.5, 3.3)
end

local function addHangar(part, scale, year)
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
	-- A helicopter parked on the apron, in front of the doors.
	table.insert(part.models, { id = helicopterFor(year), transf = place(-6, -8, 0) })
end

local function applyLook(result, look, year)
	if look == LOOK_WORKSHOP then return end
	local part = (result.subconstructions or {})[1]
	if type(part) ~= "table" then return end
	part.models = part.models or {}
	if look == LOOK_HELIPAD then addHelipad(part, year)
	elseif look == LOOK_HANGAR then addHangar(part, 1, year)
	elseif look == LOOK_SMALL_HANGAR then addHangar(part, 0.6, year) end
end

local function toHelicopters(result, params)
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
	params = type(params) == "table" and params or {}
	applyLook(result, tonumber(params[LOOK_PARAM]) or LOOK_WORKSHOP, params.year)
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
						local ok, message = pcall(toHelicopters, result, params)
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

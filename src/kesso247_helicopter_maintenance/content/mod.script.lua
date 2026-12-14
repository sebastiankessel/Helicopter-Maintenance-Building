-- Turns the base road maintenance building's script into a helicopter maintenance building, but only for
-- constructions that ask for it (heli_maint_station.con.lua sets kesso247HelicopterMaintenance in its
-- updateScript params). The base road maintenance building itself is never changed.
local ROAD_MAINT_SCRIPT = "/depots/road/road_maint_station.script"
local FLAG = "kesso247HelicopterMaintenance"

-- Same as the rail and ship maintenance buildings; a road building would be 60000 / 10000.
local COST = 240000
local MAINTENANCE_COST = 40000
local MAINTENANCE_POOL = 16

-- "::/depots/road/road_maint_station.script.lua@updateFn" -> "/depots/road/road_maint_station.script"
local function normalize(fileName)
	if type(fileName) ~= "string" then return nil end
	local path = fileName:gsub("\\", "/"):gsub("^.-::", ""):gsub("@.*$", ""):gsub("%.lua$", "")
	return path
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

-- Turns the base road maintenance building's script into a helicopter maintenance building, but only for
-- constructions that ask for it (heli_maint_station.con.lua sets kesso247HelicopterMaintenance in its
-- updateScript params). The base road maintenance building itself is never changed.
--
-- Sizes are in heli_maint_sizes.lua. From 1980 the building looks like the base heliport's helicopter hangar, before
-- that like the base saw mill's old timber shed (two of them for the large size). The look follows the year the building was placed. It
-- replaces the road workshop and its props; the workshop's ground stays as the apron in front of the doors.
local sizes = ug_require "kesso247_helicopter_maintenance::/depots/air/heli_maint_sizes.lua"

local ROAD_MAINT_SCRIPT = "/depots/road/road_maint_station.script"
local FLAG = "kesso247HelicopterMaintenance"

-- Footprint (min/max x and y) and height at 100 %, from each model's boundingInfo (build 40460), and the turn that
-- makes the doors face the street (-Y).
local FRONT = -0.94 -- where the front wall stands, as in v1
local APRON = 12 -- half the width of the workshop's ground
local HANGAR = {
	id = "::/stations/air/heliport/heliport.mdl", -- doors on -X
	x1 = -1.56, x2 = 48.83, y1 = -15.41, y2 = 48.80, height = 16.5, angle = math.pi / 2,
}
local SHED = {
	id = "::/industries/saw_mill/era_a_msc_hangar_2.mdl", -- open bays on +Y
	x1 = -9.02, x2 = 9.02, y1 = -8.72, y2 = 7.59, height = 6.63, angle = math.pi,
}
local SHED_GAP = 1.5 -- between two sheds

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

-- The model's footprint after its turn, at 100 %.
local function turnedFootprint(model)
	local c, s = math.cos(model.angle), math.sin(model.angle)
	local x1, x2, y1, y2 = math.huge, -math.huge, math.huge, -math.huge
	for _, x in ipairs({ model.x1, model.x2 }) do
		for _, y in ipairs({ model.y1, model.y2 }) do
			local tx, ty = c * x - s * y, s * x + c * y
			x1, x2, y1, y2 = math.min(x1, tx), math.max(x2, tx), math.min(y1, ty), math.max(y2, ty)
		end
	end
	return x1, x2, y1, y2
end

-- count buildings side by side, doors to the street (-Y), front wall at FRONT, centred on x.
local function addBuilding(part, model, scale, count)
	-- Keep the workshop's ground (it becomes the apron), drop its building and props.
	local kept = {}
	for _, old in ipairs(part.models or {}) do
		local id = type(old) == "table" and old.id or ""
		if not id:find("road_maint_station", 1, true) and not id:find("/assets/buildings/", 1, true) then
			kept[#kept + 1] = old
		end
	end
	part.models = kept
	local x1, x2, y1, y2 = turnedFootprint(model)
	local halfX, depth, halfZ = (x2 - x1) / 2 * scale, (y2 - y1) * scale, model.height / 2 * scale
	local step = halfX * 2 + SHED_GAP
	for i = 1, count do
		local x = (i - (count + 1) / 2) * step
		local transf = place(x - (x1 + x2) / 2 * scale, FRONT - y1 * scale, 0, model.angle, scale)
		table.insert(part.models, { id = model.id, transf = transf })
		addBox(part, x, FRONT + depth / 2, halfZ, halfX, depth / 2, halfZ)
	end
	local flatX = math.max(halfX + (count - 1) / 2 * step, APRON) + 1
	flatten(part, -flatX, -16, flatX, FRONT + depth + 1)
end

-- The base script names its ground texture relative to itself ("road_maint_station.gtex"), but the game looks for it next
-- to our .con files and logs "referenced ground texture not found". So point it at the base game's folder.
local function fixGroundTextures(part)
	for _, ground in ipairs(part.groundFaces or {}) do
		for _, mode in ipairs(ground.modes or {}) do
			if type(mode.key) == "string" and not mode.key:find("::", 1, true) and mode.key:sub(1, 1) ~= "/" then
				mode.key = "::/depots/road/" .. mode.key
			end
		end
	end
end

local function toHelicopters(result, sizeName, year)
	-- Buildings from v1 have no size: they are medium.
	local size = sizes[sizeName] or sizes.medium
	for _, part in ipairs(result.subconstructions or {}) do
		if type(part.depot) == "table" then
			-- Copy the depot, so a definition shared with another construction is never changed. Keep the
			-- catchmentArea table itself: a range mod may have scaled it already, or scale it next.
			local depot = {}
			for key, value in pairs(part.depot) do depot[key] = value end
			depot.transportModes = { "HELICOPTER" }
			depot.maintenancePool = size.places
			part.depot = depot
		end
	end
	result.cost = size.cost
	result.maintenanceCost = size.upkeep
	local part = (result.subconstructions or {})[1]
	if type(part) == "table" then
		fixGroundTextures(part)
		if type(year) == "number" and year < sizes.modernYear then
			addBuilding(part, SHED, size.shed, size.sheds)
		else
			addBuilding(part, HANGAR, size.hangar, 1)
		end
	end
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
						local ok, message = pcall(toHelicopters, result, captureParams.kesso247Size,
							type(params) == "table" and params.year or nil)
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

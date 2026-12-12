-- A stand-in for QuestieDB's Get(id, field) on Quest, Npc, Object and Item. Field names follow QuestieDB
-- 1.1.0's src/meta; startedBy and finishedBy are { npcIDs, objectIDs, itemIDs }.
local quests = {
	[194] = {
		name = "Raptor Mastery",
		questLevel = 34,
		requiredLevel = 30,
		startedBy = { { 715 } },
		finishedBy = { { 715 } },
	},
	[155] = {
		name = "The Defias Brotherhood",
		questLevel = 18,
		requiredLevel = 14,
		startedBy = { { 234 } },
		finishedBy = { { 234 } },
	},
	-- Lua pattern characters and a parenthesised part in the name.
	[9001] = {
		name = "100% Ready - Part (2)",
		questLevel = 10,
		requiredLevel = 10,
		startedBy = { nil, { 900 } },
		finishedBy = { { 1, 2, 3 } },
	},
	[9002] = {
		name = "A Note in the Water",
		questLevel = 20,
		requiredLevel = 16,
		startedBy = { nil, nil, { 5000 } },
		finishedBy = { { 1 } },
	},
	-- No level on record.
	[9003] = {
		name = "Levelless Quest",
	},
}

local npcs = {
	[715] = { name = "Hemet Nesingwary Jr.", zoneID = 33 },
	[234] = { name = "Gryan Stoutmantle", zoneID = 40 },
	[1] = { name = "First Finisher", spawns = { [12] = { { 10, 20 } } } },
	[2] = { name = "Second Finisher", zoneID = 12 },
	[3] = { name = "Third Finisher", zoneID = 12 },
}
local objects = { [900] = { name = "Wanted Poster", zoneID = 12 } }
local items = { [5000] = { name = "Soggy Note" } }

local function entity(rows)
	return {
		Get = function(id, field)
			local row = rows[id]
			return row and row[field]
		end,
	}
end

local accessor = FAKE_QUESTIEDB_ACCESSOR
local lib = {
	Quest = entity(quests),
	Npc = entity(npcs),
	Object = entity(objects),
	Item = entity(items),
	contractVersion = FAKE_QUESTIEDB_CONTRACT or (accessor == "available" and 6 or 4),
	minSupportedContract = accessor == "available" and 6 or 1,
}

function lib.RequireContract(required)
	if required > lib.contractVersion or required < lib.minSupportedContract then
		return false, "incompatible QuestieDB contract"
	end
	return true
end

if accessor then
	local requests = {}
	FAKE_QUESTIEDB_REQUESTS = requests
	function GetLibQuestieDB(contract, addonName)
		requests[#requests + 1] = { contract = contract, addonName = addonName }
		if lib.RequireContract(contract) then
			return lib
		end
	end
end

-- Keep a usable global alongside a refusal to catch an improper fallback to it.
if accessor ~= "available" then
	LibQuestieDB = lib
end

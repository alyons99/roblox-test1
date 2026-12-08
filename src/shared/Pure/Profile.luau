--!strict
-- Engine-free: the saved player profile, and sanitizing it when loaded from storage.
local Config = require("./Config")

export type Profile = {
	Coins: number,
}

local Profile = {}

function Profile.new(): Profile
	return { Coins = Config.StartingCoins }
end

local function sanitizeCoins(v: unknown): number
	if typeof(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then
		return Config.StartingCoins
	end
	return math.clamp(math.floor(v), 0, Config.MaxCoins)
end

-- Builds a profile from whatever the DataStore returned (nil for new players, possibly corrupt).
function Profile.fromData(data: unknown): Profile
	local p = Profile.new()
	if typeof(data) == "table" then
		p.Coins = sanitizeCoins((data :: { [string]: unknown }).Coins)
	end
	return p
end

function Profile.toData(p: Profile): { [string]: unknown }
	return { Version = 1, Coins = p.Coins }
end

return Profile

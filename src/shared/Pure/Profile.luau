--!strict
-- Engine-free: the saved player profile, and sanitizing it when loaded from storage.
local Config = require("./Config")

export type Profile = {
	Coins: number,
}

-- What to do when a player's saved profile can't be loaded.
--   Kick: live servers. Playing on a blank profile and saving it would overwrite real data.
--   UseTemporary: Studio only (usually "Studio access to API services" is off). The player gets a
--   fresh profile that is never saved, so stored data can't be overwritten.
export type LoadFailureAction = "Kick" | "UseTemporary"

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

function Profile.onLoadFailure(isStudio: boolean): LoadFailureAction
	return if isStudio then "UseTemporary" else "Kick"
end

function Profile.toData(p: Profile): { [string]: unknown }
	return { Version = 1, Coins = p.Coins }
end

return Profile

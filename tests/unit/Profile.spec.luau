--!strict
local Config = require("../../src/shared/Config")
local Profile = require("../../src/shared/Pure/Profile")

return {
	["Profile: new starts at StartingCoins"] = function()
		local p = Profile.new()
		assert(p.Coins == Config.StartingCoins, `got {p.Coins}`)
	end,
	["Profile: toData/fromData round-trips"] = function()
		local p = Profile.new()
		p.Coins = 1234
		local back = Profile.fromData(Profile.toData(p))
		assert(back.Coins == 1234, `got {back.Coins}`)
	end,
	["Profile: fromData(nil) is a new profile"] = function()
		local p = Profile.fromData(nil)
		assert(p.Coins == Config.StartingCoins, `got {p.Coins}`)
	end,
	["Profile: fromData sanitizes corrupt coins"] = function()
		for _, bad in { "12", -5, 0 / 0, 2.5, math.huge, true } do
			local p = Profile.fromData({ Coins = bad })
			assert(p.Coins >= 0 and p.Coins % 1 == 0 and p.Coins <= Config.MaxCoins, `bad {bad} -> {p.Coins}`)
		end
		local floored = Profile.fromData({ Coins = 2.5 })
		assert(floored.Coins == 2, `expected 2, got {floored.Coins}`)
	end,
	["Profile: load failure kicks on live servers"] = function()
		assert(Profile.onLoadFailure(false) == "Kick", "live server must kick, not play on a blank profile")
	end,
	["Profile: load failure in Studio uses a temporary profile"] = function()
		assert(Profile.onLoadFailure(true) == "UseTemporary", "Studio should fall back to a temporary profile")
	end,
	["AC-3: loaded balance above MaxCoins is clamped"] = function()
		local p = Profile.fromData({ Coins = Config.MaxCoins * 10 })
		assert(p.Coins == Config.MaxCoins, `got {p.Coins}`)
	end,
}

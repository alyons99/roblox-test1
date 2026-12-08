--!strict
-- The one server API for coins. Other features (shops, rewards) call Grant/Spend; the client never can.
-- Rules live in Shared.Pure.Wallet; this module applies results to the profile and leaderstats.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Wallet = require(ReplicatedStorage.Shared.Pure.Wallet)
local DataService = require(script.Parent.DataService)

local CurrencyService = {}

local started = false

local function coinsValue(player: Instance): IntValue?
	local stats = player:FindFirstChild("leaderstats")
	local coins = stats and stats:FindFirstChild("Coins")
	if coins and coins:IsA("IntValue") then
		return coins
	end
	return nil
end

-- Creates leaderstats.Coins for a player whose profile is loaded. Safe to call more than once.
function CurrencyService:SetupPlayer(player: Instance)
	local profile = DataService:GetProfile(player)
	if not profile then
		return
	end
	local stats = player:FindFirstChild("leaderstats")
	if not stats then
		local folder = Instance.new("Folder")
		folder.Name = "leaderstats"
		folder.Parent = player
		stats = folder
	end
	local coins = coinsValue(player)
	if not coins then
		local v = Instance.new("IntValue")
		v.Name = "Coins"
		v.Parent = stats
		coins = v
	end
	(coins :: IntValue).Value = profile.Coins
end

local function apply(player: Instance, balance: number)
	local profile = DataService:GetProfile(player)
	if profile then
		profile.Coins = balance
	end
	local coins = coinsValue(player)
	if coins then
		coins.Value = balance
	end
end

-- Current balance, or nil if the player's profile isn't loaded.
function CurrencyService:Get(player: Instance): number?
	local profile = DataService:GetProfile(player)
	return profile and profile.Coins
end

-- Adds n coins (integer > 0; errors otherwise), clamped at Config.MaxCoins.
-- Returns the new balance, or nil if the player's profile isn't loaded.
function CurrencyService:Grant(player: Instance, n: number): number?
	local profile = DataService:GetProfile(player)
	if not profile then
		return nil
	end
	local balance = Wallet.credit(profile.Coins, n)
	apply(player, balance)
	return balance
end

-- Removes n coins (integer > 0; errors otherwise). Returns false and changes nothing
-- if funds are insufficient or the profile isn't loaded.
function CurrencyService:Spend(player: Instance, n: number): boolean
	local profile = DataService:GetProfile(player)
	if not profile then
		return false
	end
	local ok, balance = Wallet.debit(profile.Coins, n)
	if ok then
		apply(player, balance)
	end
	return ok
end

function CurrencyService:Start()
	if started then
		return
	end
	started = true
	DataService:OnProfileLoaded(function(player)
		CurrencyService:SetupPlayer(player)
	end)
end

return CurrencyService

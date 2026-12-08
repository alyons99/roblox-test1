--!strict
-- Engine tests for spec 001 (coin wallet). Runs in a headless server with no Players,
-- so a Folder stands in for the player (services key per-player state by Instance).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage.Shared
local Services = ServerScriptService.Server.Services

local Config = require(Shared.Config)
local Profile = require(Shared.Pure.Profile)
local Remotes = require(Shared.Remotes)
local DataService = require(Services.DataService)
local CurrencyService = require(Services.CurrencyService)

-- Test-only DataStore scope. Never equal to the live scope; key -1 can't be a real UserId.
local TEST_SCOPE = "engine-tests"
local TEST_USER_ID = -1

-- Remotes that a human has reviewed and confirmed cannot change currency. Adding a remote
-- to Remotes.luau makes AB-1 fail until it's classified here, on purpose.
local REVIEWED_SAFE_REMOTES: { [string]: boolean } = {}

local REMOTE_CLASSES = { "RemoteEvent", "RemoteFunction", "UnreliableRemoteEvent" }

local function isRemote(inst: Instance): boolean
	for _, c in REMOTE_CLASSES do
		if inst:IsA(c) then
			return true
		end
	end
	return false
end

local function coinsValue(player: Instance): IntValue
	local stats = player:FindFirstChild("leaderstats")
	assert(stats, "leaderstats missing")
	local coins = stats:FindFirstChild("Coins")
	assert(coins and coins:IsA("IntValue"), "leaderstats.Coins IntValue missing")
	return coins
end

return {
	["AC-4: Grant updates leaderstats.Coins and profile"] = function()
		local fake = Instance.new("Folder")
		fake.Name = "FakePlayer"
		-- Exercise the production wiring: Start subscribes to OnProfileLoaded, which creates leaderstats.
		-- Start is idempotent, so this is safe whether or not main.server already ran it.
		CurrencyService:Start()
		DataService:AttachProfile(fake, Profile.new())
		task.wait() -- OnProfileLoaded callbacks are task.spawn'ed

		local ok, err = pcall(function()
			local start = Config.StartingCoins
			local got = CurrencyService:Grant(fake, 25)
			assert(got == start + 25, `Grant returned {got}`)
			assert(coinsValue(fake).Value == start + 25, `leaderstats.Coins = {coinsValue(fake).Value}`)
			local profile = DataService:GetProfile(fake)
			assert(profile and profile.Coins == start + 25, "profile not updated")
			assert(CurrencyService:Get(fake) == start + 25, "Get disagrees")

			-- Invalid amounts error and change nothing.
			for _, bad in { 0, -5, 1.5, 0 / 0 } do
				assert(not pcall(CurrencyService.Grant, CurrencyService, fake, bad), `Grant accepted {bad}`)
			end
			assert(coinsValue(fake).Value == start + 25, "invalid grant changed leaderstats")
			local after = DataService:GetProfile(fake)
			assert(after and after.Coins == start + 25, "invalid grant changed profile")

			-- Spend goes through the same path; insufficient funds is a no-op.
			assert(CurrencyService:Spend(fake, 10) == true, "Spend failed")
			assert(coinsValue(fake).Value == start + 15, "Spend did not update leaderstats")
			assert(CurrencyService:Spend(fake, 1_000_000) == false, "overspend succeeded")
			assert(coinsValue(fake).Value == start + 15, "overspend changed leaderstats")
		end)

		DataService:DetachProfile(fake)
		fake:Destroy()
		assert(ok, err)
	end,

	["AC-4: Grant without a loaded profile returns nil and creates nothing"] = function()
		local fake = Instance.new("Folder")
		local got = CurrencyService:Grant(fake, 5)
		fake:Destroy()
		assert(got == nil, `expected nil, got {got}`)
	end,

	["AC-5: DataService round-trips a profile in a test scope"] = function()
		assert(TEST_SCOPE ~= Config.DataStoreScope, "test scope must differ from the live scope")
		local p = Profile.new()
		p.Coins = math.random(1, 1_000_000)
		assert(DataService:SaveData(TEST_USER_ID, p, TEST_SCOPE), "SaveData failed")
		local ok, loaded = DataService:LoadData(TEST_USER_ID, TEST_SCOPE)
		assert(ok, "LoadData failed")
		assert(loaded.Coins == p.Coins, `expected {p.Coins}, got {loaded.Coins}`)
	end,

	["AB-1: no remote can change the client's balance"] = function()
		local folder = ReplicatedStorage:FindFirstChild("Remotes")
		assert(folder, "Remotes folder missing")
		local declared: { [string]: boolean } = {}
		for _, name in Remotes.Names do
			declared[name] = true
			assert(
				not string.find(string.lower(name), "coin")
					and not string.find(string.lower(name), "currency")
					and not string.find(string.lower(name), "balance")
					and not string.find(string.lower(name), "wallet"),
				`remote {name} looks like a currency mutator`
			)
		end
		-- Every remote anywhere the client can see is declared, and reviewed as safe.
		local roots: { Instance } = {
			ReplicatedStorage,
			workspace,
			game:GetService("ReplicatedFirst"),
			game:GetService("StarterGui"),
			game:GetService("StarterPlayer"),
			game:GetService("StarterPack"),
		}
		for _, root in roots do
			for _, inst in root:GetDescendants() do
				if isRemote(inst) then
					assert(inst.Parent == folder, `stray remote outside Remotes: {inst:GetFullName()}`)
					assert(declared[inst.Name], `undeclared remote: {inst.Name}`)
					assert(REVIEWED_SAFE_REMOTES[inst.Name], `remote {inst.Name} not reviewed for currency safety`)
				end
			end
		end
	end,
}

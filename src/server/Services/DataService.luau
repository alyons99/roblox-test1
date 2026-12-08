--!strict
-- The only module that touches DataStoreService (see CLAUDE.md).
-- Loads a profile on PlayerAdded, keeps it in memory, saves it on PlayerRemoving and BindToClose.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Profile = require(ReplicatedStorage.Shared.Pure.Profile)

type Profile = Profile.Profile
type LoadedCallback = (player: Instance, profile: Profile) -> ()

local DataService = {}

-- Keyed by Instance (not Player) so engine tests can use a stand-in. Entries are removed on detach.
local profiles: { [Instance]: Profile } = {}
-- Studio-only profiles created when loading failed. Never saved. Cleared on detach.
local temporary: { [Instance]: true } = {}
local loadedCallbacks: { LoadedCallback } = {}
local stores: { [string]: DataStore } = {}
local started = false

local function getStore(scope: string): DataStore
	local store = stores[scope]
	if not store then
		store = DataStoreService:GetDataStore(Config.DataStoreName, scope)
		stores[scope] = store
	end
	return store
end

local function keyFor(userId: number): string
	return `u_{userId}`
end

-- Calls fn up to Config.DataRetries times with exponential backoff. Returns (ok, result or last error).
local function withRetries<T>(label: string, fn: () -> T): (boolean, T | string)
	local lastErr = ""
	local delay = Config.DataRetryBaseDelay
	for attempt = 1, Config.DataRetries do
		local ok, result = pcall(fn)
		if ok then
			return true, result
		end
		lastErr = tostring(result)
		warn(`[DataService] {label} failed (attempt {attempt}/{Config.DataRetries}): {lastErr}`)
		if attempt < Config.DataRetries then
			task.wait(delay)
			delay *= 2
		end
	end
	return false, lastErr
end

-- Returns (true, profile) on success, including a fresh profile for a new player.
-- Returns (false, fresh profile) if the store could not be read; callers must not save that profile.
function DataService:LoadData(userId: number, scope: string?): (boolean, Profile)
	local store = getStore(scope or Config.DataStoreScope)
	local ok, result = withRetries(`load {userId}`, function(): unknown
		return store:GetAsync(keyFor(userId))
	end)
	if not ok then
		return false, Profile.new()
	end
	return true, Profile.fromData(result)
end

function DataService:SaveData(userId: number, profile: Profile, scope: string?): boolean
	local store = getStore(scope or Config.DataStoreScope)
	local data = Profile.toData(profile)
	local ok = withRetries(`save {userId}`, function(): boolean
		store:UpdateAsync(keyFor(userId), function(): any -- any: UpdateAsync's transform is typed loosely
			return data
		end)
		return true
	end)
	return ok
end

-- True for a Studio fallback profile that will not be saved.
function DataService:IsTemporary(player: Instance): boolean
	return temporary[player] == true
end

function DataService:GetProfile(player: Instance): Profile?
	return profiles[player]
end

-- Registers a loaded profile and notifies listeners. Used by PlayerAdded and by engine tests.
function DataService:AttachProfile(player: Instance, profile: Profile)
	profiles[player] = profile
	for _, cb in loadedCallbacks do
		task.spawn(cb, player, profile)
	end
end

function DataService:DetachProfile(player: Instance)
	profiles[player] = nil
	temporary[player] = nil
end

-- Calls cb for every profile already loaded and every one loaded later.
function DataService:OnProfileLoaded(cb: LoadedCallback)
	table.insert(loadedCallbacks, cb)
	for player, profile in profiles do
		task.spawn(cb, player, profile)
	end
end

local function onPlayerAdded(player: Player)
	local ok, profile = DataService:LoadData(player.UserId)
	local isTemporary = false
	if not ok then
		if Profile.onLoadFailure(RunService:IsStudio()) == "Kick" then
			player:Kick("Couldn't load your data. Please rejoin.")
			return
		end
		warn(
			"[DataService] Couldn't load data in Studio, so you're playing on a TEMPORARY profile that won't be saved. "
				.. "To test saving, turn on Game Settings > Security > Enable Studio Access to API Services."
		)
		isTemporary = true
	end
	if player.Parent ~= Players then
		return -- left while loading; nothing to save
	end
	if isTemporary then
		temporary[player] = true
	end
	DataService:AttachProfile(player, profile)
end

local savesInFlight = 0

local function saveAndRelease(player: Player)
	local profile = profiles[player]
	if not profile then
		return -- never loaded, load failed, or already being saved: never save twice or over stored data
	end
	local isTemporary = temporary[player] == true
	-- Detach first so PlayerRemoving and BindToClose can't both save this player.
	DataService:DetachProfile(player)
	if isTemporary then
		return -- Studio fallback profile: never written over stored data
	end
	savesInFlight += 1
	if not DataService:SaveData(player.UserId, profile) then
		warn(`[DataService] giving up saving {player.UserId}; changes this session are lost`)
	end
	savesInFlight -= 1
end

function DataService:Start()
	if started then
		return
	end
	started = true
	Players.PlayerAdded:Connect(onPlayerAdded) -- server lifetime
	Players.PlayerRemoving:Connect(saveAndRelease) -- server lifetime
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
	game:BindToClose(function()
		local toSave: { Player } = {}
		for inst in profiles do
			if inst:IsA("Player") then
				table.insert(toSave, inst)
			end
		end
		for _, player in toSave do
			task.spawn(saveAndRelease, player)
		end
		-- Also waits for saves PlayerRemoving started before shutdown.
		while savesInFlight > 0 do
			task.wait()
		end
	end)
end

return DataService

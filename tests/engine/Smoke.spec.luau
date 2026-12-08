--!strict
-- Engine specs run inside a real headless server (no Players). Same shape as unit specs.
-- Call services directly; fake players with plain tables where the service allows it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

return {
	["smoke: Remotes folder exists"] = function()
		require(ReplicatedStorage.Shared.Remotes)
		assert(ReplicatedStorage:FindFirstChild("Remotes"), "Remotes not created")
	end,
	["smoke: place has a floor and a spawn"] = function()
		local baseplate = workspace:FindFirstChild("Baseplate")
		assert(baseplate and baseplate:IsA("BasePart") and baseplate.Anchored, "anchored Baseplate missing")
		local spawn = workspace:FindFirstChildWhichIsA("SpawnLocation")
		assert(spawn and spawn.Anchored, "anchored SpawnLocation missing")
		assert(spawn.Position.Y > baseplate.Position.Y, "spawn is below the baseplate")
	end,
}

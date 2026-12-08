--!strict
-- Engine specs run inside a real headless server (no Players). Same shape as unit specs.
-- Call services directly; fake players with plain tables where the service allows it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

return {
	["smoke: Remotes folder exists"] = function()
		require(ReplicatedStorage.Shared.Remotes)
		assert(ReplicatedStorage:FindFirstChild("Remotes"), "Remotes not created")
	end,
}

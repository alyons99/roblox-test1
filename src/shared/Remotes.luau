--!strict
-- Single registry of every network boundary. Server creates, client waits.
-- Every server handler must validate its arguments (see CLAUDE.md).
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NAMES: { string } = {
	-- "RequestPurchase",
}

local folder: Folder
if RunService:IsServer() then
	folder = Instance.new("Folder")
	folder.Name = "Remotes"
	for _, name in NAMES do
		local r = Instance.new("RemoteEvent")
		r.Name = name
		r.Parent = folder
	end
	folder.Parent = ReplicatedStorage
else
	folder = ReplicatedStorage:WaitForChild("Remotes") :: Folder
end

return {
	Names = NAMES,
	get = function(name: string): RemoteEvent
		return folder:WaitForChild(name) :: RemoteEvent
	end,
}

--!strict
-- Bootstraps client controllers (src/client/Controllers/*), same Init/Start lifecycle as the server.
local controllersFolder = script.Parent:WaitForChild("Controllers")

type Controller = { Init: ((any) -> ())?, Start: ((any) -> ())? } -- any: controllers are heterogeneous

local controllers: { Controller } = {}
for _, child in controllersFolder:GetChildren() do
	if child:IsA("ModuleScript") then
		table.insert(controllers, require(child) :: any) -- any: see Controller type
	end
end
for _, c in controllers do
	if c.Init then
		c.Init(c)
	end
end
for _, c in controllers do
	if c.Start then
		task.spawn(c.Start, c)
	end
end

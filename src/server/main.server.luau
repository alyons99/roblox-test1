--!strict
-- Bootstraps services: requires all, calls Init() on each, then Start() on each.
local servicesFolder = script.Parent:WaitForChild("Services")

type Service = { Init: ((any) -> ())?, Start: ((any) -> ())? } -- any: services are heterogeneous

local services: { Service } = {}
for _, child in servicesFolder:GetChildren() do
	if child:IsA("ModuleScript") then
		table.insert(services, require(child) :: any)
	end
end
for _, s in services do
	if s.Init then
		s.Init(s)
	end
end
for _, s in services do
	if s.Start then
		task.spawn(s.Start, s)
	end
end

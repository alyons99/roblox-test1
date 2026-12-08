-- Sent as the Luau Execution task script. Requires every ModuleScript named *.spec
-- under ServerScriptService.EngineTests and runs its tests. Errors (= task FAILED) on any failure.
local root = game:GetService("ServerScriptService"):WaitForChild("EngineTests")
local passed, failures = 0, {}
for _, m in root:GetDescendants() do
	if m:IsA("ModuleScript") and m.Name:match("%.spec$") then
		local ok, spec = pcall(require, m)
		if not ok then
			table.insert(failures, `{m:GetFullName()} (load): {spec}`)
			continue
		end
		for name, fn in spec do
			local tOk, err = pcall(fn)
			if tOk then
				passed += 1
			else
				table.insert(failures, `{m.Name} :: {name}: {err}`)
			end
		end
	end
end
for _, f in failures do
	print("FAIL " .. f)
end
print(`engine: {passed} passed, {#failures} failed`)
if #failures > 0 or passed == 0 then
	error(`{#failures} engine test(s) failed`)
end
return passed

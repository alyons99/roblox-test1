-- Lune test runner: lune run tests/unit/run [filter]
-- Finds *.spec.luau under tests/unit and runs each exported function.
local fs = require("@lune/fs")
local process = require("@lune/process")

local filter = process.args[1]
local ROOT = "tests/unit" -- fs paths are relative to cwd (repo root)
local passed, failed = 0, 0

local function runSpec(fsPath: string, requirePath: string)
	local ok, spec = pcall(require, requirePath)
	if not ok then
		failed += 1
		print(`FAIL {fsPath} (load)\n  {spec}`)
		return
	end
	for name, fn in spec do
		if filter == nil or string.find(name, filter, 1, true) then
			local tOk, err = pcall(fn)
			if tOk then
				passed += 1
			else
				failed += 1
				print(`FAIL {fsPath} :: {name}\n  {err}`)
			end
		end
	end
end

local function walk(dir: string, rel: string)
	for _, name in fs.readDir(dir) do
		local p = `{dir}/{name}`
		if fs.isDir(p) then
			walk(p, `{rel}{name}/`)
		elseif string.match(name, "%.spec%.luau$") then
			runSpec(p, `./{rel}{string.gsub(name, "%.luau$", "")}`)
		end
	end
end

walk(ROOT, "")
print(`unit: {passed} passed, {failed} failed`)
process.exit(if failed == 0 and passed > 0 then 0 else 1)

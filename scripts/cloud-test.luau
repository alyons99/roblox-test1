-- Runs tests/engine in a real headless Roblox server via Open Cloud. Cross-platform (Lune).
--   lune run scripts/cloud-test
-- 1. rojo build test.project.json  2. upload as a new version of the TEST place
-- 3. start a Luau Execution task running scripts/engine-runner.luau  4. poll, print logs
-- Never point ROBLOX_PLACE_ID at your production place: every run overwrites it.
local fs = require("@lune/fs")
local net = require("@lune/net")
local process = require("@lune/process")
local serde = require("@lune/serde")
local task = require("@lune/task")

local API = process.env.ROBLOX_API_BASE or "https://apis.roblox.com"
local POLL_SECONDS, MAX_POLLS = 3, 100

local function fail(msg: string): never
	print(msg)
	process.exit(1)
	error("unreachable")
end

local function need(name: string): string
	local v = process.env[name]
	if v == nil or v == "" then
		fail(`{name} is not set (see .env.example)`)
	end
	return v :: string
end

local KEY = need("ROBLOX_API_KEY")
local UNIVERSE = need("ROBLOX_UNIVERSE_ID")
local PLACE = need("ROBLOX_PLACE_ID")

local function call(method: net.HttpMethod, path: string, body: string?, contentType: string?): any
	local headers: { [string]: string } = { ["x-api-key"] = KEY }
	if contentType then
		headers["content-type"] = contentType
	end
	local res = net.request({ url = API .. path, method = method, headers = headers, body = body })
	if not res.ok then
		fail(`{method} {path} -> HTTP {res.statusCode}\n{res.body}`)
	end
	return serde.decode("json", res.body)
end

-- 1. Build
fs.writeDir("build")
local build = process.exec("rojo", { "build", "test.project.json", "-o", "build/test.rbxl" })
if not build.ok then
	fail(`rojo build failed:\n{build.stderr}{build.stdout}`)
end

-- 2. Upload
local uploaded = call(
	"POST",
	`/universes/v1/{UNIVERSE}/places/{PLACE}/versions?versionType=Saved`,
	fs.readFile("build/test.rbxl"),
	"application/octet-stream"
)
local version = uploaded.versionNumber
print(`uploaded place version {version}`)

-- 3. Start task
local created = call(
	"POST",
	`/cloud/v2/universes/{UNIVERSE}/places/{PLACE}/versions/{version}/luau-execution-session-tasks`,
	serde.encode("json", { script = fs.readFile("scripts/engine-runner.luau") }),
	"application/json"
)
local taskPath: string = created.path

-- 4. Poll
local state, body = "", nil :: any
for _ = 1, MAX_POLLS do
	body = call("GET", `/cloud/v2/{taskPath}`)
	state = body.state
	if state == "COMPLETE" or state == "FAILED" or state == "CANCELLED" then
		break
	end
	task.wait(POLL_SECONDS)
end

local logs = call("GET", `/cloud/v2/{taskPath}/logs`)
for _, entry in logs.luauExecutionSessionTaskLogs or {} do
	for _, message in entry.messages or {} do
		print(message)
	end
end

if state ~= "COMPLETE" then
	fail(`task {state}: {serde.encode("json", body.error or {})}`)
end

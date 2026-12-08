-- PostToolUse hook: format the Luau file Claude just wrote. Never blocks.
local process = require("@lune/process")
local serde = require("@lune/serde")
local stdio = require("@lune/stdio")

local ok, input = pcall(serde.decode, "json", stdio.readToEnd())
local path = ok and input.tool_input and input.tool_input.file_path
if type(path) == "string" and string.match(path, "%.luau$") then
	pcall(process.exec, "stylua", { path })
end

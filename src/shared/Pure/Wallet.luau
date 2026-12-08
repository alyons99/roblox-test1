--!strict
-- Engine-free: no game/Instance/task. Unit tested in tests/unit via Lune.
local Config = require("./Config")

local Wallet = {}

local function assertAmount(n: number)
	if n ~= n or n <= 0 or n % 1 ~= 0 then
		error(`invalid amount: {n}`, 3)
	end
end

-- Adds n coins. Clamps at Config.MaxCoins rather than erroring.
function Wallet.credit(balance: number, n: number): number
	assertAmount(n)
	return math.min(balance + n, Config.MaxCoins)
end

-- Returns (ok, newBalance). Balance is unchanged when ok is false.
function Wallet.debit(balance: number, n: number): (boolean, number)
	assertAmount(n)
	if n > balance then
		return false, balance
	end
	return true, balance - n
end

-- 1234567 -> "1,234,567"
function Wallet.format(n: number): string
	local s = tostring(math.floor(n))
	local sign, digits = string.match(s, "^(-?)(%d+)$")
	if not digits then
		return s
	end
	local out = string.reverse((string.gsub(string.reverse(digits), "(%d%d%d)", "%1,")))
	if string.sub(out, 1, 1) == "," then
		out = string.sub(out, 2)
	end
	return (sign or "") .. out
end

return Wallet

--!strict
-- Engine-free: no game/Instance/task. Unit tested in tests/unit via Lune.
local Config = require("./Config")

local Wallet = {}

local function assertAmount(n: number)
	if n ~= n or n <= 0 or n % 1 ~= 0 then
		error(`invalid amount: {n}`, 3)
	end
end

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

return Wallet

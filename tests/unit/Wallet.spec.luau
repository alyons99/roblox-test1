--!strict
-- A spec returns { [testName]: () -> () }. Prefix names with the AC id.
local Config = require("../../src/shared/Config")
local Wallet = require("../../src/shared/Pure/Wallet")

local MAX = Config.MaxCoins

return {
	["AC-1: credit adds positive integers"] = function()
		local got = Wallet.credit(10, 5)
		assert(got == 15, `expected 15, got {got}`)
		local fromZero = Wallet.credit(0, 1)
		assert(fromZero == 1, `expected 1, got {fromZero}`)
	end,
	["AC-1: credit rejects zero, negative, fractional, NaN, inf"] = function()
		for _, bad in { 0, -1, 1.5, 0 / 0, math.huge, -math.huge } do
			assert(not pcall(Wallet.credit, 10, bad), `accepted {bad}`)
		end
	end,
	["AC-2: debit with insufficient funds leaves balance unchanged"] = function()
		local ok, bal = Wallet.debit(3, 5)
		assert(ok == false, "debit should fail")
		assert(bal == 3, `balance changed to {bal}`)
	end,
	["AC-2: debit with enough funds subtracts"] = function()
		local ok, bal = Wallet.debit(10, 10)
		assert(ok == true, "exact debit should succeed")
		assert(bal == 0, `expected 0, got {bal}`)
	end,
	["AC-2: debit rejects invalid amounts"] = function()
		for _, bad in { 0, -1, 1.5, 0 / 0, math.huge } do
			assert(not pcall(Wallet.debit, 10, bad), `accepted {bad}`)
		end
	end,
	["AC-3: credit clamps at MaxCoins instead of erroring"] = function()
		local ok, got = pcall(Wallet.credit, MAX - 1, 5)
		assert(ok, `credit errored near cap: {got}`)
		assert(got == MAX, `expected {MAX}, got {got}`)
		local atCap = Wallet.credit(MAX, 1)
		assert(atCap == MAX, `expected {MAX}, got {atCap}`)
	end,
	["Wallet.format adds thousands separators"] = function()
		local cases: { [number]: string } = {
			[0] = "0",
			[999] = "999",
			[1000] = "1,000",
			[1234567] = "1,234,567",
			[MAX] = "1,000,000,000",
		}
		for n, want in cases do
			local got = Wallet.format(n)
			assert(got == want, `format({n}) = {got}, want {want}`)
		end
	end,
}

--!strict
-- A spec returns { [testName]: () -> () }. Prefix names with the AC id.
local Wallet = require("../../src/shared/Pure/Wallet")

return {
	["AC-1: credit adds positive integers"] = function()
		local got = Wallet.credit(10, 5)
		assert(got == 15, `expected 15, got {got}`)
	end,
	["AC-1: credit rejects zero, negative, fractional, NaN"] = function()
		for _, bad in { 0, -1, 1.5, 0 / 0 } do
			assert(not pcall(Wallet.credit, 10, bad), `accepted {bad}`)
		end
	end,
	["AC-2: debit with insufficient funds leaves balance unchanged"] = function()
		local ok, bal = Wallet.debit(3, 5)
		assert(ok == false, "debit should fail")
		assert(bal == 3, `balance changed to {bal}`)
	end,
}

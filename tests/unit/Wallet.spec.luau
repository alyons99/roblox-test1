--!strict
-- A spec returns { [testName]: () -> () }. Prefix names with the AC id.
local Wallet = require("../../src/shared/Pure/Wallet")

return {
	["AC-1: credit adds positive integers"] = function()
		assert(Wallet.credit(10, 5) == 15)
	end,
	["AC-1: credit rejects zero, negative, fractional, NaN"] = function()
		for _, bad in { 0, -1, 1.5, 0 / 0 } do
			assert(not pcall(Wallet.credit, 10, bad), `accepted {bad}`)
		end
	end,
	["AC-2: debit with insufficient funds leaves balance unchanged"] = function()
		local ok, bal = Wallet.debit(3, 5)
		assert(ok == false and bal == 3)
	end,
}

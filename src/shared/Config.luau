--!strict
-- All tunable numbers live here. Engine-free so Pure modules can require it.
return table.freeze({
	-- Wallet
	MaxCoins = 1_000_000_000,
	StartingCoins = 0,

	-- Persistence (DataService)
	DataStoreName = "PlayerData_v1",
	DataStoreScope = "live", -- engine tests use their own scope; never reuse this one there
	DataRetries = 3, -- attempts per load/save
	DataRetryBaseDelay = 1, -- seconds; doubles after each failed attempt

	-- Coin counter UI (client)
	CoinCounterSize = { X = 0.18, Y = 0.07 }, -- fraction of the screen
	CoinCounterMinSize = { X = 120, Y = 36 }, -- pixels, keeps it legible on phones
	CoinCounterMaxSize = { X = 260, Y = 56 },
	CoinCounterMargin = 12, -- pixels from the top-right safe-area corner
	CoinCounterTextColor = { R = 255, G = 215, B = 64 },
	CoinCounterBackgroundColor = { R = 20, G = 20, B = 24 },
	CoinCounterBackgroundTransparency = 0.25,
	CoinCounterCornerRadius = 0.25, -- fraction of the label's height
	CoinCounterPaddingX = 0.06, -- fraction of the label's width
	CoinCounterPaddingY = 0.12, -- fraction of the label's height
})

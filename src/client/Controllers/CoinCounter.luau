--!strict
-- Top-right coin counter. Display only: mirrors the server-owned leaderstats.Coins.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Wallet = require(ReplicatedStorage.Shared.Pure.Wallet)

local CoinCounter = {}

local function buildGui(parent: Instance): TextLabel
	local gui = Instance.new("ScreenGui")
	gui.Name = "CoinCounter"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets -- stay clear of the notch and the top bar

	local label = Instance.new("TextLabel")
	label.Name = "Amount"
	label.AnchorPoint = Vector2.new(1, 0)
	label.Position = UDim2.new(1, -Config.CoinCounterMargin, 0, Config.CoinCounterMargin)
	label.Size = UDim2.fromScale(Config.CoinCounterSize.X, Config.CoinCounterSize.Y)
	local bg, fg = Config.CoinCounterBackgroundColor, Config.CoinCounterTextColor
	label.BackgroundColor3 = Color3.fromRGB(bg.R, bg.G, bg.B)
	label.BackgroundTransparency = Config.CoinCounterBackgroundTransparency
	label.TextColor3 = Color3.fromRGB(fg.R, fg.G, fg.B)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.TextXAlignment = Enum.TextXAlignment.Right
	label.Text = "🪙 …"

	local constraint = Instance.new("UISizeConstraint")
	constraint.MinSize = Vector2.new(Config.CoinCounterMinSize.X, Config.CoinCounterMinSize.Y)
	constraint.MaxSize = Vector2.new(Config.CoinCounterMaxSize.X, Config.CoinCounterMaxSize.Y)
	constraint.Parent = label

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(Config.CoinCounterCornerRadius, 0)
	corner.Parent = label

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(Config.CoinCounterPaddingX, 0)
	padding.PaddingRight = UDim.new(Config.CoinCounterPaddingX, 0)
	padding.PaddingTop = UDim.new(Config.CoinCounterPaddingY, 0)
	padding.PaddingBottom = UDim.new(Config.CoinCounterPaddingY, 0)
	padding.Parent = label

	label.Parent = gui
	gui.Parent = parent
	return label
end

function CoinCounter:Start()
	local player = Players.LocalPlayer
	local label = buildGui(player:WaitForChild("PlayerGui"))

	-- leaderstats is created by the server once the profile loads; it lives as long as the player,
	-- and so do these connections (the player leaving ends this client).
	local stats = player:WaitForChild("leaderstats")
	local coins = stats:WaitForChild("Coins") :: IntValue
	local function render()
		label.Text = `🪙 {Wallet.format(coins.Value)}`
	end
	coins.Changed:Connect(render)
	render()
end

return CoinCounter

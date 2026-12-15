local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local feedback = ReplicatedStorage:WaitForChild("BonkFeedback")

local gui = Instance.new("ScreenGui")
gui.Name = "BonkABlobHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function rounded(parent, size, position, color)
	local frame = Instance.new("Frame")
	frame.Size = size
	frame.Position = position
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = 0.08
	frame.BorderSizePixel = 0
	frame.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = frame
	return frame
end

local panel = rounded(gui, UDim2.fromOffset(270, 104), UDim2.fromOffset(20, 20), Color3.fromRGB(255, 248, 224))

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 36)
title.Position = UDim2.fromOffset(10, 5)
title.BackgroundTransparency = 1
title.Text = "BONK A BLOB!"
title.TextColor3 = Color3.fromRGB(71, 135, 85)
title.TextScaled = true
title.Font = Enum.Font.GothamBlack
title.Parent = panel

local stats = Instance.new("TextLabel")
stats.Size = UDim2.new(1, -20, 0, 30)
stats.Position = UDim2.fromOffset(10, 43)
stats.BackgroundTransparency = 1
stats.TextColor3 = Color3.fromRGB(75, 67, 55)
stats.TextScaled = true
stats.Font = Enum.Font.GothamBold
stats.Parent = panel

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -20, 0, 21)
hint.Position = UDim2.fromOffset(10, 76)
hint.BackgroundTransparency = 1
hint.Text = "Equip your hammer, then click near a blob!"
hint.TextColor3 = Color3.fromRGB(107, 100, 86)
hint.TextScaled = true
hint.Font = Enum.Font.Gotham
hint.Parent = panel

local toast = Instance.new("TextLabel")
toast.AnchorPoint = Vector2.new(0.5, 0)
toast.Position = UDim2.new(0.5, 0, 0, 28)
toast.Size = UDim2.fromOffset(340, 58)
toast.BackgroundColor3 = Color3.fromRGB(255, 248, 224)
toast.BackgroundTransparency = 1
toast.TextTransparency = 1
toast.TextScaled = true
toast.Font = Enum.Font.GothamBlack
toast.Visible = false
toast.Parent = gui
local toastCorner = Instance.new("UICorner")
toastCorner.CornerRadius = UDim.new(0, 16)
toastCorner.Parent = toast

local function updateStats()
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		return
	end
	local goo = leaderstats:FindFirstChild("Goo")
	local blobs = leaderstats:FindFirstChild("Blobs")
	if goo and blobs then
		stats.Text = string.format("Goo: %d    Blobs: %d", goo.Value, blobs.Value)
	end
end

task.spawn(function()
	local leaderstats = player:WaitForChild("leaderstats")
	leaderstats:WaitForChild("Goo").Changed:Connect(updateStats)
	leaderstats:WaitForChild("Blobs").Changed:Connect(updateStats)
	updateStats()
end)

local toastSequence = 0
local function showToast(message, color)
	toastSequence += 1
	local thisToast = toastSequence
	toast.Text = message
	toast.TextColor3 = color
	toast.Visible = true
	toast.BackgroundTransparency = 0.08
	toast.TextTransparency = 0
	task.delay(2.2, function()
		if toastSequence ~= thisToast then
			return
		end
		local fade = TweenService:Create(toast, TweenInfo.new(0.35), {
			BackgroundTransparency = 1,
			TextTransparency = 1,
		})
		fade:Play()
		fade.Completed:Wait()
		if toastSequence == thisToast then
			toast.Visible = false
		end
	end)
end

feedback.OnClientEvent:Connect(function(result, name, rarity, reward)
	if result == "hit" then
		local rarityColor = ({
			Common = Color3.fromRGB(71, 135, 85),
			Uncommon = Color3.fromRGB(38, 154, 104),
			Rare = Color3.fromRGB(53, 121, 205),
			Epic = Color3.fromRGB(156, 79, 205),
			Legendary = Color3.fromRGB(194, 139, 20),
		})[rarity] or Color3.fromRGB(71, 135, 85)
		showToast(string.format("%s %s!  +%d Goo", rarity, name, reward), rarityColor)
	elseif result == "miss" then
		showToast("No blob close enough!", Color3.fromRGB(130, 113, 90))
	end
end)

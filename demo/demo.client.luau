--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local modes = { "off", "protan", "deutan", "tritan" }
local selected = 1

local gui = Instance.new("ScreenGui")
gui.Name = "ChromaCuesDemoControls"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0.94, 0, 0, 102)
panel.Position = UDim2.fromScale(0.5, 0.98)
panel.AnchorPoint = Vector2.new(0.5, 1)
panel.BackgroundColor3 = Color3.fromRGB(21, 25, 34)
panel.Parent = gui

local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(760, 102)
limit.Parent = panel

local function control(className: "TextLabel" | "TextButton", x: number, y: number, width: number, height: number)
	local item = Instance.new(className)
	item.Position = UDim2.new(x, 0, 0, y)
	item.Size = UDim2.new(width, 0, 0, height)
	item.BackgroundColor3 = Color3.fromRGB(44, 53, 68)
	item.TextColor3 = Color3.new(1, 1, 1)
	item.Font = Enum.Font.GothamMedium
	item.TextScaled = true
	item.Parent = panel
	local textLimit = Instance.new("UITextSizeConstraint")
	textLimit.MinTextSize = 10
	textLimit.MaxTextSize = 16
	textLimit.Parent = item
	return item
end

local status = control("TextLabel", 0.02, 4, 0.96, 26) :: TextLabel
status.BackgroundTransparency = 1
local hint = control("TextLabel", 0.02, 78, 0.96, 20) :: TextLabel
hint.BackgroundTransparency = 1
hint.Text = "Keys 1–4 select a mode"
local buttons: { TextButton } = {}

local function update()
	local mode = modes[selected]
	player:SetAttribute("ChromaMode", mode)
	local name = mode:sub(1, 1):upper() .. mode:sub(2)
	local condition = if selected == 1 then "Authored scene" else "Tagged cues"
	status.Text = name .. "  ·  " .. condition
	for index, button in buttons do
		button.BackgroundColor3 = if index == selected then Color3.fromRGB(28, 80, 124) else Color3.fromRGB(44, 53, 68)
	end
end

local function selectMode(index: number)
	selected = index
	update()
end

for index, mode in modes do
	local button = control("TextButton", 0.02 + (index - 1) * 0.245, 34, 0.225, 42) :: TextButton
	button.Text = mode:sub(1, 1):upper() .. mode:sub(2)
	button.Activated:Connect(function ()
		selectMode(index)
	end)
	buttons[index] = button
end

local keys = { [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3, [Enum.KeyCode.Four] = 4 }
UserInputService.InputBegan:Connect(function (input, processed)
	if processed then
		return
	end
	local index = keys[input.KeyCode]
	if index then
		selectMode(index)
	end
end)

local function configureCamera()
	local camera = workspace.CurrentCamera
	if camera then
		camera.CameraType = Enum.CameraType.Scriptable
		local aspect = camera.ViewportSize.X / math.max(1, camera.ViewportSize.Y)
		local distance = math.max(24, 23 / math.max(0.25, aspect))
		camera.CFrame = CFrame.lookAt(Vector3.new(0, 2.3, distance), Vector3.new(0, 2.3, 0))
		camera.FieldOfView = 48
	end
end

RunService:BindToRenderStep("ChromaCuesDemoCamera", Enum.RenderPriority.Camera.Value + 1, configureCamera)
configureCamera()
update()

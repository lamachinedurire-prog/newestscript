local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

-- CONFIG
local AUTO_LOCK_ON_SPAWN = true

-- state
local locked = AUTO_LOCK_ON_SPAWN
local autoRun = false
local lockedPos: Vector3? = nil

local function getChar()
	local char = player.Character or player.CharacterAdded:Wait()
	return char, char:WaitForChild("HumanoidRootPart") :: BasePart, char:WaitForChild("Humanoid") :: Humanoid
end

local char, rootPart, humanoid = getChar()

local function lockHere()
	if rootPart then
		lockedPos = rootPart.Position
		locked = true
	end
end

if AUTO_LOCK_ON_SPAWN then
	task.wait(0.2)
	lockHere()
end

player.CharacterAdded:Connect(function(newChar)
	char = newChar
	rootPart = newChar:WaitForChild("HumanoidRootPart")
	humanoid = newChar:WaitForChild("Humanoid")
	task.wait(0.2)
	if AUTO_LOCK_ON_SPAWN then
		lockHere()
	end
end)

-- CREATE BUTTON GUI
local gui = Instance.new("ScreenGui")
gui.Name = "AutoRunGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(130, 70)
frame.Position = UDim2.fromOffset(20, 200)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

local autoRunBtn = Instance.new("TextButton")
autoRunBtn.Size = UDim2.new(1, -10, 0, 35)
autoRunBtn.Position = UDim2.fromOffset(5, 5)
autoRunBtn.Text = "Auto Run: OFF"
autoRunBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
autoRunBtn.TextColor3 = Color3.new(1,1,1)
autoRunBtn.TextScaled = true
autoRunBtn.Font = Enum.Font.GothamBold
autoRunBtn.Parent = frame

local c2 = Instance.new("UICorner")
c2.CornerRadius = UDim.new(0, 8)
c2.Parent = autoRunBtn

local lockBtn = Instance.new("TextButton")
lockBtn.Size = UDim2.new(1, -10, 0, 25)
lockBtn.Position = UDim2.fromOffset(5, 45)
lockBtn.Text = "Lock: ON"
lockBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
lockBtn.TextColor3 = Color3.new(1,1,1)
lockBtn.TextScaled = true
lockBtn.Font = Enum.Font.Gotham
lockBtn.Parent = frame

local c3 = Instance.new("UICorner")
c3.CornerRadius = UDim.new(0, 8)
c3.Parent = lockBtn

-- BUTTON LOGIC
autoRunBtn.MouseButton1Click:Connect(function()
	autoRun = not autoRun
	if autoRun then
		autoRunBtn.Text = "Auto Run: ON"
		autoRunBtn.BackgroundColor3 = Color3.fromRGB(60, 220, 90)
	else
		autoRunBtn.Text = "Auto Run: OFF"
		autoRunBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
	end
end)

lockBtn.MouseButton1Click:Connect(function()
	if locked then
		locked = false
		lockBtn.Text = "Lock: OFF"
	else
		lockHere()
		lockBtn.Text = "Lock: ON"
	end
end)

-- MAIN LOOP
RunService.RenderStepped:Connect(function()
	if not rootPart or not humanoid or not char then return end
	if not humanoid.Parent then return end

	-- 1. Handle Auto Run
	if autoRun then
		-- Force the humanoid to think it's moving forward
		-- This triggers the running animation
		humanoid:Move(Vector3.new(0, 0, -1), true)
	end

	-- 2. Handle Position Lock (run in place)
	if locked and lockedPos then
		-- Keep run anim playing if we're trying to move or autoRun is on
		if autoRun or humanoid.MoveDirection.Magnitude > 0 then
			humanoid:ChangeState(Enum.HumanoidStateType.Running)
		end

		-- Lock position, but allow rotation so you can turn
		local currentLook = rootPart.CFrame.LookVector
		local flatLook = Vector3.new(currentLook.X, 0, currentLook.Z)
		if flatLook.Magnitude > 0.01 then
			rootPart.CFrame = CFrame.new(lockedPos, lockedPos + flatLook)
		else
			rootPart.CFrame = CFrame.new(lockedPos)
		end
		rootPart.AssemblyLinearVelocity = Vector3.zero
		rootPart.AssemblyAngularVelocity = Vector3.zero
	end
end)

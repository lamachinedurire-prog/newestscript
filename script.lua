local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

local locked = true -- auto locked on spawn
local lockedPos: Vector3? = nil
local lockedLook: Vector3? = nil -- to keep your rotation

local function getCharacter()
	local char = player.Character or player.CharacterAdded:Wait()
	local root = char:WaitForChild("HumanoidRootPart") :: BasePart
	local humanoid = char:WaitForChild("Humanoid") :: Humanoid
	return char, root, humanoid
end

local char, rootPart, humanoid = getCharacter()

-- Save position where you are
local function lockHere()
	if rootPart then
		lockedPos = rootPart.Position
		lockedLook = rootPart.CFrame.LookVector
		locked = true
	end
end

-- Auto lock where you spawn
lockHere()

player.CharacterAdded:Connect(function(newChar)
	char = newChar
	rootPart = newChar:WaitForChild("HumanoidRootPart")
	humanoid = newChar:WaitForChild("Humanoid")
	task.wait(0.2)
	lockHere()
end)

-- Toggle with L
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.L then
		if locked then
			locked = false
			print("UNLOCKED")
		else
			lockHere()
			print("LOCKED at", lockedPos)
		end
	end
end)

RunService.RenderStepped:Connect(function()
	if not locked then return end
	if not rootPart or not humanoid or not lockedPos then return end
	
	-- If you are trying to move, force run animation to play
	if humanoid.MoveDirection.Magnitude > 0 then
		humanoid:ChangeState(Enum.HumanoidStateType.Running)
	end

	-- HARD LOCK POSITION but allow you to look around
	-- We keep your Y rotation from current look
	local currentLook = rootPart.CFrame.LookVector
	local lookFlat = Vector3.new(currentLook.X, 0, currentLook.Z)
	if lookFlat.Magnitude > 0.01 then
		local newCFrame = CFrame.new(lockedPos, lockedPos + lookFlat)
		rootPart.CFrame = newCFrame
	else
		rootPart.CFrame = CFrame.new(lockedPos) * (CFrame.new():Lerp(CFrame.new(), 0))
	end
	
	rootPart.AssemblyLinearVelocity = Vector3.zero
	rootPart.AssemblyAngularVelocity = Vector3.zero
end)

-- Also prevent Roblox from pushing you
humanoid.StateChanged:Connect(function(old, new)
	if locked and new == Enum.HumanoidStateType.Ragdoll then
		humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
	end
end)

print("AutoLock loaded - Press L to toggle. You will run in place.")

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local BALL_NAME = "FootBall"
local KICK_COOLDOWN = 0.15
local KICK_FORCE = 80
local UPWARD_FORCE = 28

local ball = Workspace:FindFirstChild(BALL_NAME)

if not ball or not ball:IsA("BasePart") then
	warn(string.format("[Football] Workspace.%s not found or not a BasePart", BALL_NAME))
	return
end

if ball:IsA("Part") then
	ball.Shape = Enum.PartType.Ball
end

ball.Anchored = false
ball.CanCollide = true
ball.Massless = false
ball.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.35, 0.55, 1, 1)

local lastKickByCharacter = {}

local function getCharacterFromHit(hitPart: BasePart): Model?
	local model = hitPart:FindFirstAncestorOfClass("Model")
	if not model then
		return nil
	end

	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return nil
	end

	return model
end

ball.Touched:Connect(function(hit)
	if not hit:IsA("BasePart") then
		return
	end

	local character = getCharacterFromHit(hit)
	if not character then
		return
	end

	local player = Players:GetPlayerFromCharacter(character)
	if not player then
		return
	end

	local now = os.clock()
	local lastKick = lastKickByCharacter[character]
	if lastKick and (now - lastKick) < KICK_COOLDOWN then
		return
	end
	lastKickByCharacter[character] = now

	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart or not rootPart:IsA("BasePart") then
		return
	end

	local direction = rootPart.CFrame.LookVector
	local currentVelocity = rootPart.AssemblyLinearVelocity

	local horizontalBoost = Vector3.new(direction.X, 0, direction.Z)
	if horizontalBoost.Magnitude < 0.01 then
		horizontalBoost = Vector3.new(currentVelocity.X, 0, currentVelocity.Z)
	end

	if horizontalBoost.Magnitude < 0.01 then
		horizontalBoost = Vector3.new(1, 0, 0)
	else
		horizontalBoost = horizontalBoost.Unit
	end

	local desiredVelocity = horizontalBoost * KICK_FORCE + Vector3.new(0, UPWARD_FORCE, 0)
	ball.AssemblyLinearVelocity = desiredVelocity
end)

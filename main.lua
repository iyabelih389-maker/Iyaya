--// SERVICES
local Players = game:GetService("Players")
local PathfindingService = game:GetService("PathfindingService")
local RunService = game:GetService("RunService")

--// PLAYER
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

--// SETTINGS
local FARMING = true

local ATTACK_DISTANCE = 12
local DAMAGE = 10
local HEIGHT_ABOVE_MOB = 10
local STUCK_TIME = 3

--// MOB PRIORITY
local MobPriority = {
	"Pickaxe Dwarf",
	"Knife Goblin",
	"Warhammer Dwarf",
	"Archer Goblin",
	"Dwarf King",
	"Mutant Warhammer Dwarf",
	"Mutant Archer Goblin",
	"Big Bird's Nest"
}

--// SKILLS
local Skills = {
	{
		Name = "Skill1",
		Cooldown = 5,
		LastUse = 0
	},
	{
		Name = "Skill2",
		Cooldown = 10,
		LastUse = 0
	}
}

--====================================================
-- CHARACTER HELPERS
--====================================================

local function getCharacter()
	character = player.Character or player.CharacterAdded:Wait()
	return character
end

local function getHumanoid()
	local char = getCharacter()
	return char:FindFirstChild("Humanoid")
end

local function getRoot()
	local char = getCharacter()
	return char:FindFirstChild("HumanoidRootPart")
end

--====================================================
-- TARGET SYSTEM
--====================================================

local function getTarget()

	for _, mobName in ipairs(MobPriority) do

		local closest = nil
		local shortest = math.huge

		for _, mob in pairs(workspace.Mobs:GetChildren()) do

			local humanoid = mob:FindFirstChild("Humanoid")
			local root = mob:FindFirstChild("HumanoidRootPart")

			if humanoid
			and root
			and humanoid.Health > 0
			and mob.Name == mobName then

				local playerRoot = getRoot()

				if playerRoot then

					local distance =
						(playerRoot.Position - root.Position).Magnitude

					if distance < shortest then
						shortest = distance
						closest = mob
					end
				end
			end
		end

		-- Return first available mob
		if closest then
			return closest
		end
	end

	return nil
end

--====================================================
-- MOVE ABOVE TARGET
--====================================================

local function moveAboveTarget(targetRoot)

	local root = getRoot()

	if not root then
		return
	end

	-- Hover position above mob
	local targetPosition =
		targetRoot.Position + Vector3.new(0, HEIGHT_ABOVE_MOB, 0)

	-- Smooth teleport above mob
	root.CFrame = CFrame.new(targetPosition)

end

--====================================================
-- AUTO SKILLS
--====================================================

local function useSkills()

	for _, skill in pairs(Skills) do

		local now = tick()

		if now - skill.LastUse >= skill.Cooldown then

			skill.LastUse = now

			print("Using Skill:", skill.Name)

			-- Example:
			-- game.ReplicatedStorage.UseSkill:FireServer(skill.Name)

		end
	end
end

--====================================================
-- AUTO LOOT
--====================================================

local function pickupDrops()

	if not workspace:FindFirstChild("Drops") then
		return
	end

	local root = getRoot()

	if not root then
		return
	end

	for _, drop in pairs(workspace.Drops:GetChildren()) do

		if drop:IsA("BasePart") then

			local distance =
				(root.Position - drop.Position).Magnitude

			if distance <= 15 then

				firetouchinterest(root, drop, 0)
				firetouchinterest(root, drop, 1)

			end
		end
	end
end

--====================================================
-- ANTI STUCK
--====================================================

local lastPosition = nil
local stuckStart = tick()

local function antiStuck()

	local root = getRoot()

	if not root then
		return
	end

	if lastPosition then

		local moved =
			(root.Position - lastPosition).Magnitude

		if moved < 1 then

			if tick() - stuckStart >= STUCK_TIME then

				root.CFrame =
					root.CFrame + Vector3.new(0,5,0)

				stuckStart = tick()

			end

		else
			stuckStart = tick()
		end
	end

	lastPosition = root.Position
end

--====================================================
-- ATTACK SYSTEM
--====================================================

local function attackTarget(target)

	local targetHumanoid =
		target:FindFirstChild("Humanoid")

	if targetHumanoid then

		targetHumanoid:TakeDamage(DAMAGE)

	end
end

--====================================================
-- MAIN FARM LOOP
--====================================================

RunService.Heartbeat:Connect(function()

	if not FARMING then
		return
	end

	local target = getTarget()

	if target then

		local targetRoot =
			target:FindFirstChild("HumanoidRootPart")

		local targetHumanoid =
			target:FindFirstChild("Humanoid")

		local root = getRoot()

		if targetRoot
		and targetHumanoid
		and root then

			-- Move above mob
			moveAboveTarget(targetRoot)

			-- Distance check
			local distance =
				(root.Position - targetRoot.Position).Magnitude

			-- Attack
			if distance <= ATTACK_DISTANCE then

				attackTarget(target)

				useSkills()

			end
		end
	end

	-- Pickup drops
	pickupDrops()

	-- Anti stuck
	antiStuck()

end)

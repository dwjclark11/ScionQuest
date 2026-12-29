--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Player = S2D_Class("Player", Actor)

Player.FACING_ROWS = { up = 2, down = 0, left = 3, right = 1 }
Player.Body = { x = 0, y = 0, width = 16, height = 32 }
Player.InvulnerableDuration = 1.0
Player.MaxHealthCount = 32
Player.bAlwaysActive = true

local InteractRange <const> = 26

function Player:Init(params)
	params = params or {}
	Actor.Init(self, { entity = params.entity, team = "player", health = 6 })
	self.speed = params.speed or 500
	self.facing = "down"
	self.machine:addState(PlayerWalkState:Create({ player = self }):GetState())
	self.machine:addState(PlayerAttackState:Create({ player = self }):GetState())
	self.machine:addState(HurtState:Create({ actor = self }):GetState())
	self.machine:addState(DeadState:Create({ actor = self }):GetState())
	self.defaultState = "walk"
	self.machine:changeState("walk")
end

function Player:ChangeState(name)
	self.machine:changeState(name)
end

function Player:Update(dt)
	self.machine:update(dt)
	self:UpdateTimers(dt)
	self:UpdateBlink()
end

function Player:OnDeath()
	ActorUtils.SetTint(self.entity, 90, 90, 90, 255)
	S2D_log("Game over")
	Game.OnPlayerDied()
end

function Player:UpdateBlink()
	if self.bDead or self.machine:currentState() == "hurt" then
		return
	end

	local alpha = 255
	if self.invulnerableTime > 0 and math.floor(self.invulnerableTime / 0.08) % 2 == 0 then
		alpha = 90
	end
	ActorUtils.SetTint(self.entity, 255, 255, 255, alpha)
end

function Player:TryInteract()
	local facing = ActorUtils.FACING_VECTORS[self.facing]
	local x, y = self:GetCenter()
	
	for _, actor in ipairs(World.actors) do
		if actor.bInteractable and not actor.bRemoved then
			local directionX, directionY, distance = ActorUtils.GetDirection(x, y, actor:GetCenter())
			local alignment = directionX * facing.x + directionY * facing.y
			
			if distance < InteractRange and (distance < 6 or alignment > 0.5) then
				S2D_log("Interacting with: %s", actor.name)
				if actor:OnInteract(self) then
					return true
				end
			end
		end
	end

	return false
end

function Player:UseItem()
	if not Inventory.UseBomb() then
		return false
	end

	Bomb.Place(self)
	return true
end

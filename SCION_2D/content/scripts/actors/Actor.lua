--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Actor = S2D_Class("Actor")

Actor.Body = { x = 0, y = 0, width = 16, height = 16 }
Actor.InvulnerableDuration = 0.5
Actor.MaxHealthCount = math.huge -- No Cap set unless the child class sets it
Actor.bInteractable = false
Actor.bAlwaysActive = false
Actor.bTransient = false
Actor.bBlocksShots = false

function Actor:Init(params)
	params = params or {}
	self.entity = params.entity
	self.id = self.entity:id()
	self.name = self.entity:name()
	self.team = params.team or "none"
	self.bRemoved = false
	self.maxHealth = params.health or 1
	self.health = self.maxHealth
	self.bDead = false
	self.invulnerableTime = 0
	self.machine = StateMachine()
end

function Actor:GetBodyRect()
	local position = self.entity:getComponent(Transform).position
	local body = self.Body
	return { x = position.x + body.x, y = position.y + body.y, width = body.width, height = body.height }
end

function Actor:GetCenter()
	local rect = self:GetBodyRect()
	return rect.x + rect.width * 0.5, rect.y + rect.height * 0.5
end

function Actor:DistanceTo(other)
	if not other then
		return math.huge
	end

	local x, y = self:GetCenter()
	local otherX, otherY = other:GetCenter()
	local _, _, distance = ActorUtils.GetDirection(x, y, otherX, otherY)
	return distance
end

function Actor:ChangeState(name)
	self.machine:changeState(name)
end

function Actor:Update(dt)
end

function Actor:UpdateTimers(dt)
	self.invulnerableTime = math.max(0, self.invulnerableTime - dt)
end

function Actor:TakeDamage(amount, sourceX, sourceY)
	if self.bDead or self.team == "none" or self.invulnerableTime > 0 then
		return false
	end

	self.health = math.max(0, self.health - amount)
	self.hurtFromX = sourceX
	self.hurtFromY = sourceY
	S2D_log("%s health: %d / %d", self.name, self.health, self.maxHealth)

	if self.health == 0 then
		self.bDead = true
		self:ChangeState("dead")
	else
		self.invulnerableTime = self.InvulnerableDuration
		self:ChangeState("hurt")
	end

	return true
end

function Actor:OnDeath()
end

function Actor:Heal(amount)
	if self.bDead then
		return false
	end

	self.health = math.min(self.maxHealth, self.health + amount)
	S2D_log("%s health: %d / %d", self.name, self.health, self.maxHealth)
	return true
end

function Actor:AddMaxHealth(amount)
	self.maxHealth = math.min(self.MaxHealthCount, self.maxHealth + amount)
	self.health = self.maxHealth
end

function Actor:OnInteract(player)
	return false
end

function Actor:OnRoomExit()
end

function Actor:FlagName(suffix)
	local name = Game.sceneName .. "/" .. self.name
	if suffix then
		name = name .. "/" .. suffix
	end
	return name
end

function Actor:SetSaveFlag(suffix)
	SaveGame.SetFlag(self:FlagName(suffix))
end

function Actor:HasSaveFlag(suffix)
	return SaveGame.HasFlag(self:FlagName(suffix))
end

function Actor:ApplySave()
end

function Actor:OnRemove()
	self.entity:destroy()
end

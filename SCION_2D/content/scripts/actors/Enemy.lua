--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Enemy = S2D_Class("Enemy", Actor)

Enemy.InvulnerableDuration = 0.4
Enemy.Drops = {}

function Enemy:Init(params)
	params = params or {}
	Actor.Init(self, { entity = params.entity, team = "enemy", health = params.health })
	self.speed = params.speed or 150
end

function Enemy:Update(dt)
	self.machine:update(dt)
	self:UpdateTimers(dt)
end

function Enemy:DistanceToPlayer()
	return self:DistanceTo(gPlayer)
end

function Enemy:RollDrop()
	local roll = math.random()
	local total = 0
	for _, drop in ipairs(self.Drops) do
		total = total + drop.chance
		if roll < total then
			return drop.kind
		end
	end
	return nil
end

function Enemy:OnDeath()
	local x, y = self:GetCenter()
	World.Add(Effect:Create({ x = x, y = y }))
	local kind = self:RollDrop()
	if kind then
		Pickup.Spawn(kind, x, y)
	end
	World.Remove(self)
end

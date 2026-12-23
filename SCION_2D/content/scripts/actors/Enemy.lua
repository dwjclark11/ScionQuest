--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Enemy = S2D_Class("Enemy", Actor)

function Enemy:Init(params)
	params = params or {}
	Actor.Init(self, { entity = params.entity, team = "enemy" })
	self.speed = params.speed or 150
end

function Enemy:Update(dt)
	self.machine:update(dt)
end

function Enemy:DistanceToPlayer()
	return self:DistanceTo(gPlayer)
end

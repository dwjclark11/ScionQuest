--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
LogStump = S2D_Class("LogStump", Enemy)

LogStump.Body = { x = 9, y = 14, width = 14, height = 14 }

function LogStump:Init(params)
	params = params or {}
	Enemy.Init(self, { entity = params.entity, health = 3, speed = 0 })
	self.machine:addState(StumpSleepState:Create({ stump = self }):GetState())
	self.machine:addState(StumpAwakeState:Create({ stump = self }):GetState())
	self.machine:addState(StumpShootState:Create({ stump = self }):GetState())
	self.machine:addState(HurtState:Create({ actor = self }):GetState())
	self.machine:addState(DeadState:Create({ actor = self }):GetState())
	self.defaultState = "awake"
	self:ChangeState("sleep")
end

function LogStump:Fire()
	if not gPlayer or gPlayer.bDead then
		return
	end

	local x, y = self:GetCenter()
	local playerX, playerY = gPlayer:GetCenter()
	local directionX, directionY = ActorUtils.GetDirection(x, y, playerX, playerY)
	World.Add(Projectile:Create({
		owner = self, x = x, y = y, directionX = directionX, directionY = directionY, speed = 100, damage = 1
	}))
end

World.RegisterFactory("LogStump", function(entity)
	return LogStump:Create({ entity = entity })
end)

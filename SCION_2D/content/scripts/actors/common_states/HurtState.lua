--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
HurtState = S2D_Class("HurtState")

local HurtDuration <const> = 0.25
local KnockbackSpeed <const> = 400

function HurtState:Init(params)
	params = params or {}
	self.actor = params.actor
	self.timer = 0
	self.directionX = 0
	self.directionY = 0
	self.state = State("hurt")
	self.state:setVariableTable(self)
	self.state:setOnEnter(HurtState.OnEnter)
	self.state:setOnExit(HurtState.OnExit)
	self.state:setOnUpdate(HurtState.OnUpdate)
end

function HurtState:GetState()
	return self.state
end

function HurtState:OnEnter()
	local actor = self.actor
	local x, y = actor:GetCenter()
	self.timer = 0
	self.directionX, self.directionY = ActorUtils.GetDirection(actor.hurtFromX, actor.hurtFromY, x, y)
	ActorUtils.SetTint(actor.entity, 255, 90, 90, 255)
	S2D_log("Hurt: %s", self.actor.entity:name())
end

function HurtState:OnExit()
	local actor = self.actor
	ActorUtils.StopActor(actor.entity)
	ActorUtils.SetTint(actor.entity, 255, 255, 255, 255)
end

function HurtState:OnUpdate(dt)
	local actor = self.actor
	self.timer = self.timer + dt
	local falloff = 1 - math.min(1, self.timer / HurtDuration)
	local speed = KnockbackSpeed * falloff
	ActorUtils.MoveActor(actor.entity, self.directionX * speed * dt, self.directionY * speed * dt)

	if self.timer >= HurtDuration then
		actor:ChangeState(actor.defaultState)
	end
end

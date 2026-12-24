--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
DeadState = S2D_Class("DeadState")
function DeadState:Init(params)
	params = params or {}
	self.actor = params.actor
	self.state = State("dead")
	self.state:setVariableTable(self)
	self.state:setOnEnter(DeadState.OnEnter)
	self.state:setOnExit(DeadState.OnExit)
	self.state:setOnUpdate(DeadState.OnUpdate)
end

function DeadState:GetState()
	return self.state
end

function DeadState:OnEnter()
	ActorUtils.StopActor(self.actor.entity)
	self.actor:OnDeath()
end

function DeadState:OnExit()
end

function DeadState:OnUpdate(dt)
end

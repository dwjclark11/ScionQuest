--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
StumpSleepState = S2D_Class("StumpSleepState")

local WakeRange <const> = 96

function StumpSleepState:Init(params)
	params = params or {}
	self.stump = params.stump
	self.state = State("sleep")
	self.state:setVariableTable(self)
	self.state:setOnEnter(StumpSleepState.OnEnter)
	self.state:setOnExit(StumpSleepState.OnExit)
	self.state:setOnUpdate(StumpSleepState.OnUpdate)
end

function StumpSleepState:GetState()
	return self.state
end

function StumpSleepState:OnEnter()
	ActorUtils.SetFrame(self.stump.entity, 4, 0)
end

function StumpSleepState:OnExit()
end

function StumpSleepState:OnUpdate(dt)
	if self.stump:DistanceToPlayer() < WakeRange then
		self.stump:ChangeState("awake")
	end
end

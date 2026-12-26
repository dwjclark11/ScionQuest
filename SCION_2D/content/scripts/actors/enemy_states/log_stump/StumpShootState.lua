--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
StumpShootState = S2D_Class("StumpShootState")

local FireTime <const> = 0.15
local PoseTime <const> = 0.35

function StumpShootState:Init(params)
	params = params or {}
	self.stump = params.stump
	self.timer = 0
	self.bFired = false
	self.state = State("shoot")
	self.state:setVariableTable(self)
	self.state:setOnEnter(StumpShootState.OnEnter)
	self.state:setOnExit(StumpShootState.OnExit)
	self.state:setOnUpdate(StumpShootState.OnUpdate)
end

function StumpShootState:GetState()
	return self.state
end

function StumpShootState:OnEnter()
	self.timer = 0
	self.bFired = false
	ActorUtils.SetFrame(self.stump.entity, 5, 0)
end

function StumpShootState:OnExit()
end

function StumpShootState:OnUpdate(dt)
	self.timer = self.timer + dt
	if not self.bFired and self.timer >= FireTime then
		self.bFired = true
		self.stump:Fire()
	end

	if self.timer >= PoseTime then
		self.stump:ChangeState("awake")
	end
end

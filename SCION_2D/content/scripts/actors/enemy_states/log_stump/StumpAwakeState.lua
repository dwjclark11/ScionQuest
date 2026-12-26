--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
StumpAwakeState = S2D_Class("StumpAwakeState")

local IdleFramesPerSecond <const> = 6
local IdleFrameCount <const> = 4
local SleepRange <const> = 160
local ShotDelayMin <const> = 2.0
local ShotDelayMax <const> = 3.0

function StumpAwakeState:Init(params)
	params = params or {}
	self.stump = params.stump
	self.animTime = 0
	self.shotTimer = 0
	self.state = State("awake")
	self.state:setVariableTable(self)
	self.state:setOnEnter(StumpAwakeState.OnEnter)
	self.state:setOnExit(StumpAwakeState.OnExit)
	self.state:setOnUpdate(StumpAwakeState.OnUpdate)
end

function StumpAwakeState:GetState()
	return self.state
end

function StumpAwakeState:ResetShotTimer()
	self.shotTimer = ShotDelayMin + math.random() * (ShotDelayMax - ShotDelayMin)
end

function StumpAwakeState:OnEnter()
	self.animTime = 0
	self:ResetShotTimer()
end

function StumpAwakeState:OnExit()
end

function StumpAwakeState:OnUpdate(dt)
	local stump = self.stump
	if stump:DistanceToPlayer() > SleepRange then
		stump:ChangeState("sleep")
		return
	end

	self.animTime = self.animTime + dt
	local frame = math.floor(self.animTime * IdleFramesPerSecond) % IdleFrameCount
	ActorUtils.SetFrame(stump.entity, frame, 0)

	self.shotTimer = self.shotTimer - dt
	if self.shotTimer <= 0 then
		stump:ChangeState("shoot")
		return
	end
end

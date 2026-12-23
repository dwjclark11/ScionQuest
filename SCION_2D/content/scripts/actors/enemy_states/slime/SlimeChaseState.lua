--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
SlimeChaseState = S2D_Class("SlimeChaseState")

local HopFramesPerSecond <const> = 10
local HopFrameCount <const> = 4
local LoseRange <const> = 96

function SlimeChaseState:Init(params)
	params = params or {}
	self.slime = params.slime
	self.animTime = 0
	self.state = State("chase")
	self.state:setVariableTable(self)
	self.state:setOnEnter(SlimeChaseState.OnEnter)
	self.state:setOnExit(SlimeChaseState.OnExit)
	self.state:setOnUpdate(SlimeChaseState.OnUpdate)
end

function SlimeChaseState:GetState()
	return self.state
end

function SlimeChaseState:OnEnter()
	self.animTime = 0
end

function SlimeChaseState:OnExit()
	ActorUtils.StopActor(self.slime.entity)
end

function SlimeChaseState:OnUpdate(dt)
	local slime = self.slime
	if slime:DistanceToPlayer() > LoseRange then
		slime:ChangeState("idle")
		return
	end

	local x, y = slime:GetCenter()
	local playerX, playerY = gPlayer:GetCenter()
	local directionX, directionY = ActorUtils.GetDirection(x, y, playerX, playerY)
	ActorUtils.MoveActor(slime.entity, directionX * slime.speed * dt, directionY * slime.speed * dt)

	self.animTime = self.animTime + dt
	local frame = math.floor(self.animTime * HopFramesPerSecond) % HopFrameCount
	ActorUtils.SetFrame(slime.entity, frame, 0)
end

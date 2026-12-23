--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
SlimeIdleState = S2D_Class("SlimeIdleState")

local HopFramesPerSecond <const> = 6
local HopFrameCount <const> = 4
local WanderTime <const> = 1.5
local WanderSpeedScale <const> = 0.4
local SightRange <const> = 64

function SlimeIdleState:Init(params)
	params = params or {}
	self.slime = params.slime
	self.animTime = 0
	self.wanderTimer = 0
	self.directionX = 0
	self.directionY = 0
	self.state = State("idle")
	self.state:setVariableTable(self)
	self.state:setOnEnter(SlimeIdleState.OnEnter)
	self.state:setOnExit(SlimeIdleState.OnExit)
	self.state:setOnUpdate(SlimeIdleState.OnUpdate)
end

function SlimeIdleState:GetState()
	return self.state
end

function SlimeIdleState:PickDirection()
	local choice = math.random(1, #ActorUtils.DIRECTIONS + 1)
	if choice > #ActorUtils.DIRECTIONS then
		self.directionX = 0
		self.directionY = 0
	else
		local vector = ActorUtils.FACING_VECTORS[ActorUtils.DIRECTIONS[choice]]
		self.directionX = vector.x
		self.directionY = vector.y
	end

	self.wanderTimer = WanderTime
end

function SlimeIdleState:OnEnter()
	self.animTime = 0
	self:PickDirection()
end

function SlimeIdleState:OnExit()
	ActorUtils.StopActor(self.slime.entity)
end

function SlimeIdleState:OnUpdate(dt)
	local slime = self.slime
	self.animTime = self.animTime + dt
	self.wanderTimer = self.wanderTimer - dt
	if self.wanderTimer <= 0 then
		self:PickDirection()
	end

	local speed = slime.speed * WanderSpeedScale
	ActorUtils.MoveActor(slime.entity, self.directionX * speed * dt, self.directionY * speed * dt)
	local frame = math.floor(self.animTime * HopFramesPerSecond) % HopFrameCount
	ActorUtils.SetFrame(slime.entity, frame, 0)

	if slime:DistanceToPlayer() < SightRange then
		slime:ChangeState("chase")
	end
end


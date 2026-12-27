--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
PlayerWalkState = S2D_Class("PlayerWalkState")

local WALK_FRAME_RATE <const> = 10
local WALK_FRAME_COUNT <const> = 4

function PlayerWalkState:Init(params)
	params = params or {}

	self.player = params.player
	self.walkTime = 0
	self.state = State("walk")
	self.state:setVariableTable(self)
	self.state:setOnEnter( PlayerWalkState.OnEnter )
	self.state:setOnExit( PlayerWalkState.OnExit )
	self.state:setOnUpdate( PlayerWalkState.OnUpdate )
end

function PlayerWalkState:GetState()
	return self.state
end

function PlayerWalkState:OnEnter()
	self.walkTime = 0
end

function PlayerWalkState:OnExit()
end

function PlayerWalkState:ReadDirection()
	local bPressed = false
	for _, direction in ipairs(ActorUtils.DIRECTIONS) do
		if Input.Held(direction) then
			self.player.facing = direction
			bPressed = true
		end
	end

	return bPressed
end

function PlayerWalkState:OnUpdate(dt)
	local player = self.player
	ActorUtils.StopActor(player.entity)

	if self:ReadDirection() then
		local vector = ActorUtils.FACING_VECTORS[player.facing]
		ActorUtils.MoveActor(player.entity, vector.x * player.speed * dt, vector.y * player.speed * dt)
		self.walkTime = self.walkTime + dt
		local frame = math.floor(self.walkTime * WALK_FRAME_RATE) % WALK_FRAME_COUNT
		ActorUtils.SetFrame(player.entity, frame, player.FACING_ROWS[player.facing])
	else
		self.walkTime = 0
		ActorUtils.SetFrame(player.entity, 0, player.FACING_ROWS[player.facing])
	end

	if Input.Pressed("attack") then
		if not player:TryInteract() then
			player:ChangeState("attack")
		end
	end

	if Input.Pressed("item") then
		player:UseItem()
	end
end

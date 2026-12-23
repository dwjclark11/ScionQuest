--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Player = S2D_Class("Player")

local FACING_ROWS <const> = { up = 2, down = 0, left = 3, right = 1 }
local WALK_FRAME_RATE <const> = 10
local WALK_FRAME_COUNT <const> = 4

local ATTACK_DURATION <const> = 0.25
local ATTACK_FRAME_COUNT <const> = 4
local ATTACK_HIT_BOX <const> = { width =  16, height = 16 }
local ATTACK_REACH <const> = 16
local PLAYER_BODY_SIZE <const> = { width = 16, height = 32 }

local SWING_DATA <const> = 
{
	up = 
	{
		{ body = { x = 0, y = 5 }, hand = {}, reach = {} },
		{ body = { x = 1, y = 5 }, hand = {}, reach = {} },
		{ body = { x = 2, y = 5 }, hand = {}, reach = {} },
		{ body = { x = 3, y = 5 }, hand = {}, reach = {} }
	},
	down = 
	{
		{ body = { x = 0, y = 4 }, hand = {}, reach = {} },
		{ body = { x = 1, y = 4 }, hand = {}, reach = {} },
		{ body = { x = 2, y = 4 }, hand = {}, reach = {} },
		{ body = { x = 3, y = 4 }, hand = {}, reach = {} }
	},
	left = 
	{
		{ body = { x = 0, y = 7 }, hand = {}, reach = {} },
		{ body = { x = 1, y = 7 }, hand = {}, reach = {} },
		{ body = { x = 2, y = 7 }, hand = {}, reach = {} },
		{ body = { x = 3, y = 7 }, hand = {}, reach = {} }
	},
	right = 
	{
		{ body = { x = 0, y = 6 }, hand = {}, reach = {} },
		{ body = { x = 1, y = 6 }, hand = {}, reach = {} },
		{ body = { x = 2, y = 6 }, hand = {}, reach = {} },
		{ body = { x = 3, y = 6 }, hand = {}, reach = {} }
	}
}

function Player:Init(params)
	params = params or {}
	self.entity = params.entity
	self.speed = params.speed or 500
	self.facing = "down"
	self.walkTime = 0
	self.bAttacking = false
	self.attackTime = 0
	self.hitBox = nil
	self.hitIds = {}
	self.frontRect = nil
end

function Player:ReadDirection()
	local bPressed = false
	for _, direction in ipairs(ActorUtils.DIRECTIONS) do
		if Input.Held(direction) then
			self.facing = direction
			bPressed = true
		end
	end
	return bPressed
end

function Player:Walk(dt)
	ActorUtils.StopActor(self.entity)

	if self:ReadDirection() then
		local vector = ActorUtils.FACING_VECTORS[self.facing]
		ActorUtils.MoveActor(self.entity, vector.x * self.speed * dt, vector.y * self.speed * dt)
		self.walkTime = self.walkTime + dt
		local frame = math.floor(self.walkTime * WALK_FRAME_RATE) % WALK_FRAME_COUNT
		ActorUtils.SetFrame(self.entity, frame, FACING_ROWS[self.facing])
	else
		self.walkTime = 0
		ActorUtils.SetFrame(self.entity, 0, FACING_ROWS[self.facing])
	end

	if Input.Pressed("attack") then
		self:StartAttack()
	end
end

function Player:StartAttack()
	self.bAttacking = true
	self.attackTime = 0
	local step = SWING_DATA[self.facing][1]
	ActorUtils.SetSpriteSize(self.entity, 32, -8, step.body.x, step.body.y)

	-- Set the front Rect
	self.frontRect = CombatUtils.GetFrontRect(
		self.entity, self.facing, PLAYER_BODY_SIZE, ATTACK_HIT_BOX, ATTACK_REACH 
	)
		
	-- Create hitBox
	self.hitBox = CombatUtils.CreateDebugBox(self.frontRect)
end

function Player:TraceHits(rect)
	for _, data in ipairs(CombatUtils.BoxTrace(self.entity, rect, nil, self.hitIds)) do
		S2D_log("Hit entity: %d - Tag [%s] - Group [%s]", data.entityID, data.tag, data.group)
	end
end

function Player:UpdateAttack(dt)
	self.attackTime = self.attackTime + dt
	local frameIndex = math.min(
		ATTACK_FRAME_COUNT, math.floor(self.attackTime / (ATTACK_DURATION / ATTACK_FRAME_COUNT)) + 1
	)
	local step = SWING_DATA[self.facing][frameIndex]
	ActorUtils.SetFrame(self.entity, step.body.x, step.body.y)

	self:TraceHits(self.frontRect)

	if self.attackTime > ATTACK_DURATION then
		self:EndAttack()
	end
end

function Player:EndAttack()
	self.bAttacking = false
	self.attackTime = 0
	self.hitBox:destroy()
	self.hitBox = nil
	self.frontRect = nil
	self.hitIds = {}
	ActorUtils.SetSpriteSize(self.entity, 16, 0, 0, FACING_ROWS[self.facing])
end

function Player:Update(dt)
	if self.bAttacking then
		self:UpdateAttack(dt)
	else
		self:Walk(dt)
	end
end

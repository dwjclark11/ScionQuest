--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
PlayerAttackState = S2D_Class("PlayerAttackState")

local ATTACK_DURATION <const> = 0.25
local ATTACK_FRAME_COUNT <const> = 4
local ATTACK_HIT_BOX <const> = { width =  16, height = 16 }
local ATTACK_REACH <const> = 16
local PLAYER_BODY_SIZE <const> = { width = 16, height = 32 }

local Damage <const> = 1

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

function PlayerAttackState:Init(params)
	params = params or {}
	self.player = params.player
	self.attackTime = 0
	self.state = State("attack")
	self.state:setVariableTable(self)
	self.state:setOnEnter(PlayerAttackState.OnEnter)
	self.state:setOnExit(PlayerAttackState.OnExit)
	self.state:setOnUpdate(PlayerAttackState.OnUpdate)
end

function PlayerAttackState:GetState()
	return self.state
end

function PlayerAttackState:GetHitRect()
	local player = self.player
	return CombatUtils.GetFrontRect(player.entity, player.facing, PLAYER_BODY_SIZE, ATTACK_HIT_BOX )
end

function PlayerAttackState:TraceHits(rect)
	local player = self.player
	for _, actor in ipairs(World.TraceActors(player.entity, rect, self.hitIds)) do
		if actor.team ~= player.team then
			local x, y = player:GetCenter()
			actor:TakeDamage(Damage, x, y)
		end
	end
end

function PlayerAttackState:OnEnter()
	local player = self.player
	self.attackTime = 0 
	self.hitIds = {}
	ActorUtils.StopActor(player.entity)
	local step = SWING_DATA[player.facing][1]
	ActorUtils.SetSpriteSize(player.entity, 32, -8, step.body.x, step.body.y)
	self.frontRect = self:GetHitRect()
	self.hitBox = CombatUtils.CreateDebugBox(self.frontRect)
end

function PlayerAttackState:OnExit()
	local player = self.player
	if self.hitBox then
		self.hitBox:destroy()
		self.hitBox = nil
	end
	
	self.frontRect = nil
	ActorUtils.SetSpriteSize(player.entity, 16, 0, 0, Player.FACING_ROWS[player.facing])
end

function PlayerAttackState:OnUpdate(dt)
	local player = self.player
	self.attackTime = self.attackTime + dt
	local frameIndex = math.min(
		ATTACK_FRAME_COUNT, math.floor(self.attackTime / (ATTACK_DURATION / ATTACK_FRAME_COUNT)) + 1
	)
	local step = SWING_DATA[player.facing][frameIndex]
	ActorUtils.SetFrame(player.entity, step.body.x, step.body.y)

	self:TraceHits(self.frontRect)

	if self.attackTime > ATTACK_DURATION then
		player:ChangeState("walk")
	end
end

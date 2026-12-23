--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Player = S2D_Class("Player", Actor)

Player.FACING_ROWS = { up = 2, down = 0, left = 3, right = 1 }

function Player:Init(params)
	params = params or {}
	Actor.Init(self, { entity = params.entity, team = "player" })
	self.speed = params.speed or 500
	self.facing = "down"
	self.machine = StateMachine()
	self.machine:addState(PlayerWalkState:Create({ player = self }):GetState())
	self.machine:addState(PlayerAttackState:Create({ player = self }):GetState())
	self.machine:changeState("walk")
end

function Player:ChangeState(name)
	self.machine:changeState(name)
end

function Player:Update(dt)
	self.machine:update(dt)
end

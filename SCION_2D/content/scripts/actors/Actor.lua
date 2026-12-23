--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Actor = S2D_Class("Actor")

Actor.Body = { x = 0, y = 0, width = 16, height = 16 }

function Actor:Init(params)
	params = params or {}
	self.entity = params.entity
	self.id = self.entity:id()
	self.name = self.entity:name()
	self.team = params.team or "none"
	self.bRemoved = false
	self.machine = StateMachine()
end

function Actor:ChangeState(name)
	self.machine:changeState(name)
end

function Actor:Update(dt)
end

function Actor:OnRemove()
	self.entity:destroy()
end

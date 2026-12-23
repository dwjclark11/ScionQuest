--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Actor = S2D_Class("Actor")

function Actor:Init(params)
	params = params or {}
	self.entity = params.entity
	self.id = self.entity:id()
	self.name = self.entity:name()
	self.team = params.team or "none"
	self.bRemoved = false
end

function Actor:Update(dt)
end

function Actor:OnRemove()
	self.entity:destroy()
end

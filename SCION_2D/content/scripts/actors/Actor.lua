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

function Actor:GetBodyRect()
	local position = self.entity:getComponent(Transform).position
	local body = self.Body
	return { x = position.x + body.x, y = position.y + body.y, width = body.width, height = body.height }
end

function Actor:GetCenter()
	local rect = self:GetBodyRect()
	return rect.x + rect.width * 0.5, rect.y + rect.height * 0.5
end

function Actor:DistanceTo(other)
	if not other then
		return math.huge
	end

	local x, y = self:GetCenter()
	local otherX, otherY = other:GetCenter()
	local _, _, distance = ActorUtils.GetDirection(x, y, otherX, otherY)
	return distance
end

function Actor:ChangeState(name)
	self.machine:changeState(name)
end

function Actor:Update(dt)
end

function Actor:OnRemove()
	self.entity:destroy()
end

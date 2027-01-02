--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Slide = S2D_Class("Slide")

Slide.Time = 0.25

Slide.Eases =
{
	Out = function(t) return 1 - (1 - t) ^ 3 end,
	In = function(t) return t ^ 3 end,
}

function Slide:Init(params)
	self.anchors = {}
end

function Slide:Add(entity)
	local position = entity:getComponent(Transform).position
	self.anchors[#self.anchors + 1] = { entity = entity, x = position.x, y = position.y }
	return entity
end

function Slide:AddAll(entities)
	for _, entity in ipairs(entities) do
		self:Add(entity)
	end
end

function Slide:SetOffset(x, y)
	for _, anchor in ipairs(self.anchors) do
		ActorUtils.MoveEntity(anchor.entity, anchor.x + x, anchor.y + y)
	end
end

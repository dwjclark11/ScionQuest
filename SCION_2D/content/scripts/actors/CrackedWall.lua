--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
CrackedWall = S2D_Class("CrackedWall", Barrier)

CrackedWall.Frame = 1

function CrackedWall:Init(params)
	params = params or {}
	Barrier.Init(self, { entity = params.entity, frame = CrackedWall.Frame })
end

function CrackedWall:OnExplode()
	self:Open()
end

World.RegisterFactory("CrackedWall", function(entity)
	return CrackedWall:Create({ entity = entity })
end)

--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
CrackedWall = S2D_Class("CrackedWall", Barrier)

CrackedWall.Frame = 1
CrackedWall.Row = 0

function CrackedWall:Init(params)
	params = params or {}
	Barrier.Init(self, { entity = params.entity, frame = CrackedWall.Frame, row = CrackedWall.Row })
end

function CrackedWall:OnExplode()
	self:Open()
end

World.RegisterFactory("CrackedWall", function(entity)
	return CrackedWall:Create({ entity = entity })
end)

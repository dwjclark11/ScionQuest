--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Barrier = S2D_Class("Barrier", Actor)

Barrier.Body = { x = 0, y = 0, width = 16, height = 16 }
Barrier.bBlocksShots = true
Barrier.bPersistent = true

function Barrier:Init(params)
	params = params or {}
	Actor.Init(self, { entity = params.entity, team = "none" })
	ActorUtils.SetFrame(self.entity, params.frame, params.row)
end

function Barrier:Open()
	if self.bPersistent then
		self:SetSaveFlag()
	end
	local x, y = self:GetCenter()
	World.Add(Effect:Create({ x = x, y = y }))
	World.Remove(self)
end

function Barrier:ApplySave()
	if self.bPersistent and self:HasSaveFlag() then
		World.Remove(self)
	end
end

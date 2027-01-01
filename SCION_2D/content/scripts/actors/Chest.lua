--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Chest = S2D_Class("Chest", Actor)

Chest.OpenFrame = 1
Chest.bBlocksShots = true

function Chest:Init(params)
	params = params or {}
	Actor.Init(self, { entity = params.entity, team = "none" })
	self.bInteractable = true
	self.bOpen = false
	self.contents = params.contents
end

function Chest:Give()
	local kind = self.contents
	if not kind then
		S2D_log("The chest is empty")
		return
	end

	local def = Pickup.Kinds[kind]
	def.OnCollect(def)
	S2D_log("The chest gave %s", kind)

	local x, y = self:GetCenter()
	World.Add(Popup:Create({ kind = kind, x = x, y = y - 12 }))
end

function Chest:OnInteract(player)
	if self.bOpen then
		return false
	end

	self.bOpen = true
	self.bInteractable = false
	ActorUtils.SetFrame(self.entity, Chest.OpenFrame, 0)
	self:SetSaveFlag()
	self:Give()
	return true
end

function Chest:ApplySave()
	if self:HasSaveFlag() then
		self.bOpen = true
		self.bInteractable = false
		ActorUtils.SetFrame(self.entity, Chest.OpenFrame, 0)
	end
end

World.RegisterFactory("Chest", function(entity)
	return Chest:Create({ entity = entity })
end)

for kind in pairs(Pickup.Kinds) do
	World.RegisterFactory("Chest" .. kind, function(entity)
		return Chest:Create({ entity = entity, contents = kind })
	end)
end

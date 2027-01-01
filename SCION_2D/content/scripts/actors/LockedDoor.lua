--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
LockedDoor = S2D_Class("LockedDoor", Barrier)

LockedDoor.Frame = 0
LockedDoor.Row = 0

function LockedDoor:Init(params)
	params = params or {}
	Barrier.Init(self, { entity = params.entity, frame = LockedDoor.Frame, row = LockedDoor.Row })
	self.bInteractable = true
end

function LockedDoor:OnInteract(player)
	if not Inventory.UseKey() then
		S2D_log("The door is locked")
		return true
	end

	S2D_log("The door is unlocked")
	self:Open()
	return true
end

World.RegisterFactory("LockedDoor", function(entity)
	return LockedDoor:Create({ entity = entity })
end)

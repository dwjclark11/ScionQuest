--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Popup = S2D_Class("Popup", Actor)

Popup.Duration = 1.0
Popup.Rise = 14
Popup.Layer = 4

function Popup:Init(params)
	params = params or {}
	local def = Pickup.Kinds[params.kind]
	self.x = params.x - 8
	self.startY = params.y - 8
	local texture, column, row = Pickup.GetIcon(def)
	local entity = ActorUtils.CreateWorldSprite(texture, 16, 16, column, row, Popup.Layer, self.x, self.startY)

	if def.tint then
		ActorUtils.SetTint(entity, def.tint[1], def.tint[2], def.tint[3], 255)
	end
	
	Actor.Init(self, { entity = entity })
	self.age = 0
	self.bTransient = true
end

function Popup:Update(dt)
	self.age = self.age + dt
	if self.age >= Popup.Duration then
		World.Remove(self)
		return
	end

	local progress = self.age / Popup.Duration
	ActorUtils.MoveEntity(self.entity, self.x, self.startY - Popup.Rise * progress)
end

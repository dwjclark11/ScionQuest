--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]

Effect = S2D_Class("Effect", Actor)

Effect.Frames = { 0, 1 }
Effect.FrameTime = 0.12
Effect.Size = 32
Effect.Layer = 6

Effect.Kinds =
{
	Puff = { texture = "enemy_puff", size = 32, frames = { 0, 1, 2, 3 }, frameTime = 0.08 },
	Explosion = { texture = "bombs", size = 32, frames = { 0, 1, 2, 3 }, frameTime = 0.07 },
}

function Effect:Init(params)
	params = params or {}
	local def = Effect.Kinds[params.kind or "Puff"]
	local size = def.size
	local entity = ActorUtils.CreateWorldSprite(
		def.texture, size, size, 0, 0, Effect.Layer, params.x - size * 0.5, params.y - size * 0.5
	)
	Actor.Init(self, { entity = entity })
	self.bTransient = true
	self.def = def
	self.time = 0
end

function Effect:Update(dt)
	self.time = self.time + dt
	local index = math.floor(self.time / self.def.frameTime) + 1
	if index > #self.def.frames then
		World.Remove(self)
		return
	end
	ActorUtils.SetFrame(self.entity, self.def.frames[index], 0)
end

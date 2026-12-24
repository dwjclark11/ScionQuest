--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]

Effect = S2D_Class("Effect", Actor)

Effect.Frames = { 0, 1 }
Effect.FrameTime = 0.12
Effect.Size = 32
Effect.Layer = 5

function Effect:Init(params)
	params = params or {}
	local size = Effect.Size
	local entity = ActorUtils.CreateWorldSprite(
		"enemy_puff", size, size, 0, 0, Effect.Layer, params.x - size * 0.5, params.y - size * 0.5
	)
	Actor.Init(self, { entity = entity })
	self.time = 0
end

function Effect:Update(dt)
	self.time = self.time + dt
	local index = math.floor(self.time / Effect.FrameTime) + 1
	
	if index > #Effect.Frames then
		World.Remove(self)
		return
	end

	ActorUtils.SetFrame(self.entity, Effect.Frames[index], 0)
end

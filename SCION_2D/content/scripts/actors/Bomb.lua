--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Bomb = S2D_Class("Bomb", Actor)

Bomb.Body = { x = 0, y = 0, width = 16, height = 16 }
Bomb.FuseTime = 2.0
Bomb.SlowBlink = 0.3
Bomb.FastBlink = 0.1
Bomb.FastBlinkStart = 0.8
Bomb.PlaceDistance = 20
Bomb.Radius = 28
Bomb.Damage = 2
Bomb.Layer = 5

function Bomb:Init(params)
	params = params or {}
	Actor.Init(self, { entity = params.entity, team = "none" })
	self.timer = Bomb.FuseTime
	self.bTransient = true
end

function Bomb:Explode()
	local x, y = self:GetCenter()
	World.Add(Effect:Create({ kind = "Explosion", x = x, y = y }))
	
	for _, actor in ipairs(World.actors) do
		if actor ~= self and not actor.bRemoved and self:DistanceTo(actor) < Bomb.Radius then
			if actor.OnExplode then
				actor:OnExplode()
			elseif actor.team ~= "none" and not actor.bDead then
				actor:TakeDamage(Bomb.Damage, x, y)
			end
		end
	end

	World.Remove(self)
end

function Bomb:Update(dt)
	self.timer = self.timer - dt
	if self.timer <= 0 then
		self:Explode()
		return
	end

	local interval = Bomb.SlowBlink
	if self.timer < Bomb.FastBlinkStart then
		interval = Bomb.FastBlink
	end
	local frame = math.floor(self.timer / interval) % 2
	ActorUtils.SetFrame(self.entity, frame, 2)
end

Bomb.Place = function(owner)
	local facing = ActorUtils.FACING_VECTORS[owner.facing]
	local x, y = owner:GetCenter()
	local bombX = x + facing.x * Bomb.PlaceDistance
	local bombY = y + 8 + facing.y * Bomb.PlaceDistance
	local entity = ActorUtils.CreateWorldSprite("bombs", 16, 16, 0, 2, Bomb.Layer, bombX - 8, bombY - 8)
	World.Add(Bomb:Create({ entity = entity }))
end

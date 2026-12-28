--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Projectile = S2D_Class("Projectile", Actor)

Projectile.Body = { x = 4, y = 4, width = 8, height = 8 }
Projectile.Layer = 4
Projectile.Lifetime = 3
Projectile.FramesPerSecond = 12
Projectile.FrameCount = 4

function Projectile:Init(params)
	params = params or {}
	local entity = ActorUtils.CreateWorldSprite(
		"shots", 16, 16, 0, 0, Projectile.Layer, params.x - 8, params.y - 8
	)
	Actor.Init(self, { entity = entity, team = "none" })
	self.bTransient = true
	self.owner = params.owner
	self.ownerTeam = params.owner.team
	self.x = params.x
	self.y = params.y
	self.directionX = params.directionX
	self.directionY = params.directionY
	self.speed = params.speed or 100
	self.damage = params.damage or 1
	self.age = 0
end

function Projectile:CheckHits()
	local rect = self:GetBodyRect()

	for _, actor in ipairs(World.actors) do
		if actor.team ~= self.ownerTeam and actor.team ~= "none" and not actor.bDead and not actor.bRemoved then
			if CombatUtils.RectsOverlap(rect, actor:GetBodyRect()) then
				actor:TakeDamage(self.damage, self.x, self.y)
				World.Remove(self)
				return
			end
		end
	end

	if not gPlayer then
		return
	end

	for _, data in ipairs(CombatUtils.BoxTrace(gPlayer.entity, rect)) do
		if not World.Get(data.entityID) then
			World.Remove(self)
			return
		end
	end
end

function Projectile:Update(dt)
	self.age = self.age + dt
	if self.age >= Projectile.Lifetime then
		World.Remove(self)
		return
	end

	self.x = self.x + self.directionX * self.speed * dt
	self.y = self.y + self.directionY * self.speed * dt
	ActorUtils.MoveEntity(self.entity, self.x - 8, self.y - 8)

	local frame = math.floor(self.age * Projectile.FramesPerSecond) % Projectile.FrameCount
	ActorUtils.SetFrame(self.entity, frame, 0)

	self:CheckHits()
end

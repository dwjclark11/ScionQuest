--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Arrow = S2D_Class("Arrow", Actor)

Arrow.Body = { x = 4, y = 4, width = 8, height = 8 }
Arrow.Layer = 4
Arrow.Speed = 240
Arrow.Damage = 2
Arrow.Lifetime = 1.0
Arrow.Frames = { up = 0, down = 1, left = 2, right = 3 }

function Arrow:Init(params)
	params = params or {}
	local entity = ActorUtils.CreateWorldSprite(
		"items", 16, 16, Arrow.Frames[params.facing], 1, Arrow.Layer, params.x - 8, params.y - 8
	)
	Actor.Init(self, { entity = entity, team = "none" })
	self.bTransient = true
	self.owner = params.owner
	self.x = params.x
	self.y = params.y
	self.directionX = params.directionX
	self.directionY = params.directionY
	self.age = 0
end

function Arrow:CheckHits()
	local rect = self:GetBodyRect()
	
	for _, actor in ipairs(World.actors) do
		local bFoe = actor.team ~= self.owner.team and actor.team ~= "none"
		if bFoe and not actor.bDead and not actor.bRemoved and CombatUtils.RectsOverlap(rect, actor:GetBodyRect()) then
			actor:TakeDamage(Arrow.Damage, self.x, self.y)
			World.Remove(self)
			return
		end
	end

	if CombatUtils.HitsSolid(self.owner, rect) then
		World.Remove(self)
	end
end

function Arrow:Update(dt)
	self.age = self.age + dt
	if self.age >= Arrow.Lifetime then
		World.Remove(self)
		return
	end

	self.x = self.x + self.directionX * Arrow.Speed * dt
	self.y = self.y + self.directionY * Arrow.Speed * dt
	ActorUtils.MoveEntity(self.entity, self.x - 8, self.y - 8)
	self:CheckHits()
end

Arrow.Shoot = function(owner)
	local facing = ActorUtils.FACING_VECTORS[owner.facing]
	local x, y = owner:GetCenter()

	World.Add(Arrow:Create(
		{
			owner = owner,
			facing = owner.facing,
			x = x + facing.x * 12,
			y = y + 8 + facing.y * 12,
			directionX = facing.x,
			directionY = facing.y,
		}
	))

end

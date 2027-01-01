--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Boomerang = S2D_Class("Boomerang", Actor)

Boomerang.Body = { x = 2, y = 2, width = 12, height = 12 }
Boomerang.Layer = 4
Boomerang.Speed = 180
Boomerang.Range = 96
Boomerang.Damage = 1
Boomerang.FramesPerSecond = 16
Boomerang.FrameCount = 4
Boomerang.CatchDistance = 10
Boomerang.MaxAge = 6
Boomerang.active = nil

function Boomerang:Init(params)
	params = params or {}
	local entity = ActorUtils.CreateWorldSprite("items", 16, 16, 0, 1, Boomerang.Layer, params.x - 8, params.y - 8)
	Actor.Init(self, { entity = entity, team = "none" })
	self.bTransient = true
	self.owner = params.owner
	self.x = params.x
	self.y = params.y
	self.directionX = params.directionX
	self.directionY = params.directionY
	self.travelled = 0
	self.age = 0
	self.bReturning = false
	self.hit = {}
end

function Boomerang:HitActor(actor)
	if actor.OnBoomerang then
		actor:OnBoomerang(self)
	end

	local bFoe = actor.team ~= self.owner.team and actor.team ~= "none"
	if bFoe and not actor.bDead and not self.hit[actor.id] then
		self.hit[actor.id] = true
		actor:TakeDamage(Boomerang.Damage, self.x, self.y)
		self.bReturning = true
	end
end

function Boomerang:CheckHits()
	local rect = self:GetBodyRect()
	for _, actor in ipairs(World.actors) do
		if actor ~= self and not actor.bRemoved and CombatUtils.RectsOverlap(rect, actor:GetBodyRect()) then
			self:HitActor(actor)
		end
	end

	if not self.bReturning and CombatUtils.HitsSolid(self.owner, rect) then
		self.bReturning = true
	end
end

function Boomerang:Update(dt)
	self.age = self.age + dt
	local step = Boomerang.Speed * dt

	if self.bReturning then
		local ownerX, ownerY = self.owner:GetCenter()
		local directionX, directionY, distance = ActorUtils.GetDirection(self.x, self.y, ownerX, ownerY + 8)
		if distance < Boomerang.CatchDistance or self.age > Boomerang.MaxAge then
			World.Remove(self)
			return
		end
		self.directionX = directionX
		self.directionY = directionY
	else
		self.travelled = self.travelled + step
		if self.travelled >= Boomerang.Range then
			self.bReturning = true
		end
	end

	self.x = self.x + self.directionX * step
	self.y = self.y + self.directionY * step
	ActorUtils.MoveEntity(self.entity, self.x - 8, self.y - 8)
	ActorUtils.SetFrame(self.entity, math.floor(self.age * Boomerang.FramesPerSecond) % Boomerang.FrameCount, 0)
	self:CheckHits()
end

function Boomerang:OnRemove()
	if Boomerang.active == self then
		Boomerang.active = nil
	end
	Actor.OnRemove(self)
end


Boomerang.Throw = function(owner)
	local facing = ActorUtils.FACING_VECTORS[owner.facing]
	local x, y = owner:GetCenter()
	local boomerang = Boomerang:Create(
		{
			owner = owner,
			x = x + facing.x * 10,
			y = y + 8 + facing.y * 10,
			directionX = facing.x,
			directionY = facing.y,
		}
	)
	Boomerang.active = boomerang
	World.Add(boomerang)
end

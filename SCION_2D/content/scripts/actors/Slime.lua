--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Slime = S2D_Class("Slime", Enemy)

Slime.Body = { x = 8, y = 17, width = 16, height = 12 }
Slime.Drops = { { kind = "Rupee", chance = 0.4 }, { kind = "Heart", chance = 0.2 } }

local ContactCooldown <const> = 1.0

function Slime:Init(params)
	params = params or {}
	Enemy.Init(self, { entity = params.entity, health = 3, speed = 150 })
	self.contactTimer = 0
	self.machine:addState(SlimeIdleState:Create({ slime = self }):GetState())
	self.machine:addState(SlimeChaseState:Create({ slime = self }):GetState())
	self.machine:addState(HurtState:Create({ actor = self }):GetState())
	self.machine:addState(DeadState:Create({ actor = self }):GetState())
	self.defaultState = "idle"
	self:ChangeState("idle")
end

function Slime:CheckContact(dt)
	self.contactTimer = math.max(0, self.contactTimer - dt)
	if self.contactTimer > 0 then
		return
	end

	for _, actor in ipairs(World.TraceActors(self.entity, self:GetBodyRect())) do
		if actor.team == "player" then
			local x, y = self:GetCenter()
			if actor:TakeDamage(1, x, y) then
				self.contactTimer = ContactCooldown
			end
		end
	end
end

function Slime:Update(dt)
	Enemy.Update(self, dt)
	self:CheckContact(dt)
end

World.RegisterFactory("Slime", function(entity)
	return Slime:Create({ entity = entity })
end)

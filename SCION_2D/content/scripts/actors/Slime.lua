--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Slime = S2D_Class("Slime", Enemy)

Slime.Body = { x = 8, y = 17, width = 16, height = 12 }

function Slime:Init(params)
	params = params or {}
	Enemy.Init(self, { entity = params.entity, health = 3, speed = 150 })
	self.machine:addState(SlimeIdleState:Create({ slime = self }):GetState())
	self.machine:addState(SlimeChaseState:Create({ slime = self }):GetState())
	self:ChangeState("idle")
end

World.RegisterFactory("Slime", function(entity)
	return Slime:Create({ entity = entity })
end)

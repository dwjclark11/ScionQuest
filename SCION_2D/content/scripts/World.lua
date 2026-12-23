--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
World = {}

World.actors = {}

World.Add = function(actor)
	World.actors[#World.actors + 1] = actor
end

World.Update = function(dt)
	for _, actor in ipairs(World.actors) do
		actor:Update(dt)
	end
end

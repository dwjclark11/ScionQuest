--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]

-- World owns every actor, updates them each frame
-- defers add/remove so the list is never changed mid-loop
World = {}

World.actors = {}
World.pending = {}
World.byId = {}
World.factories = {}

-- Adds the actor to the pending world to be added in the update
World.Add = function(actor)
	World.byId[actor.id] = actor
	World.pending[#World.pending + 1] = actor
	S2D_log("Added actor: %s", actor.name)
end

-- Set the actors remove flag so it can be removed during the sweep
World.Remove = function(actor)
	actor.bRemoved = true
end

-- Get the actor based on it's entityID directly
World.Get = function(entityId)
	return World.byId[entityId]
end

-- Removes all actors that have their bRemoved flag set and recreates alive actors table
World.Sweep = function()
	local alive = {}
	for _, actor in ipairs(World.actors) do
		if actor.bRemoved then
			World.byId[actor.id] = nil
			actor:OnRemove()
		else
			alive[#alive + 1] = actor
		end
	end

	World.actors = alive
end

World.StopBodies = function()
	for _, actor in ipairs(World.actors) do
		if actor.entity:hasComponent(PhysicsComp) then
			ActorUtils.StopActor(actor.entity)
		end
	end
end

-- Adds pending actors to the world and then updates all of the actors that are not
-- pending removal
World.Update = function(dt)
	for _, actor in ipairs(World.pending) do
		World.actors[#World.actors + 1] = actor
	end
	World.pending = {}

	for _, actor in ipairs(World.actors) do
		if not actor.bRemoved and Room.IsActive(actor) then
			actor:Update(dt)
		end
	end

	World.Sweep()
end

-- Clears all live actors and pending actors
World.Clear = function()
	for _, actor in ipairs(World.actors) do
		actor:OnRemove()
	end
	for _, actor in ipairs(World.pending) do
		actor:OnRemove()
	end
	World.actors = {}
	World.pending = {}
	World.byId = {}
end

-- Registers the function that builds an actor for entities with this name
World.RegisterFactory = function(kind, factory)
	World.factories[kind] = factory
end

-- Strips the editor suffix, so Slime_2 becomes Slime
local function KindFromName(name)
	return string.match(name, "^%a+")
end

-- Builds an actor for every scene entity that has a registered factory
World.Load = function()
	-- Collect first, create later, so the registry is not changed mid-loop
	local found = {}
	Registry():getEntities(Transform):for_each(
		function(entity)
			local kind = KindFromName(entity:name())
			if kind and World.factories[kind] then
				found[#found + 1] = { id = entity:id(), kind = kind }
			end
		end
	)

	for _, item in ipairs(found) do
		local actor = World.factories[item.kind](Entity(item.id))
		if not actor then
			S2D_log("Factory returned nil for %s", tostring(item.kind))
		else
			World.Add(actor)
			actor:ApplySave()
		end
	end
end

World.TraceActors = function(entity, rect, hitIds)
	local actors = {}
	for _, data in ipairs(CombatUtils.BoxTrace(entity, rect, nil, hitIds)) do
		local actor = World.byId[data.entityID]
		if actor and not actor.bRemoved then
			actors[#actors + 1] = actor
		end
	end
	return actors
end

World.CountTeam = function(team)
	local count = 0
	for _, actor in ipairs(World.actors) do
		if actor.team == team and not actor.bRemoved and not actor.bDead and Room.IsActive(actor) then
			count = count + 1
		end
	end
	return count
end

-- Copyright @ Jadeite Games Studios 2026 All Rights Reserved

CombatUtils = {}


CombatUtils.GetFrontRect = function(entity, facingDir, bodySize, hitBox, reach)
	local position = entity:getComponent(Transform).position
	local facingVector = ActorUtils.FACING_VECTORS[facingDir]

	-- Get the center of the actor
	local centerX = position.x + bodySize.width * 0.5
	local centerY = position.y + bodySize.height * 0.5

	-- Get the reach of the actor
	local reachX = reach or (bodySize.width * 0.5 + hitBox.width * 0.5)
	local reachY = reach or (bodySize.height * 0.5 + hitBox.height * 0.5)
	
	-- Calculate the rect for the hitbox
	return 
	{
		x = centerX + facingVector.x * reachX - hitBox.width * 0.5,
		y = centerY + facingVector.y * reachY - hitBox.height * 0.5,
		width = hitBox.width,
		height = hitBox.height
	}
end

CombatUtils.BoxTrace = function(entity, rect, group, hitIds)
	local physics = entity:getComponent(PhysicsComp)
	local hits = physics:boxTrace(vec2(rect.x, rect.y), vec2(rect.x + rect.width, rect.y + rect.height))
	local results = {}

	if not hits then
		return results
	end

	local selfId = entity:id()
	for _, data in pairs(hits) do
		local bAlreadyHit = hitIds and hitIds[data.entityID]
		local bWrongGroup = group and group ~= data.group

		if data.entityID ~= selfId and not bAlreadyHit and not bWrongGroup then
			if hitIds then
				hitIds[data.entityID] = true
			end

			results[#results + 1] = data
		end
	end

	return results
end

-- Create a debug entity rect. User must destroy the entity
CombatUtils.CreateDebugBox = function(rect)
	local entity = Entity("", "")
	entity:addComponent(Transform(vec2(rect.x, rect.y), vec2(1, 1), 0.0))
	entity:addComponent(BoxCollider(rect.width, rect.height, vec2(0, 0)))
	return entity
end

CombatUtils.RectsOverlap = function(first, second)
	return first.x < second.x + second.width
		and first.x + first.width > second.x
		and first.y < second.y + second.height
		and first.y + first.height > second.y
end

CombatUtils.HitsSolid = function(owner, rect)
	for _, data in ipairs(CombatUtils.BoxTrace(owner.entity, rect)) do
		local actor = World.Get(data.entityID)
		if not actor or actor.bBlocksShots then
			return true
		end
	end
	return false
end

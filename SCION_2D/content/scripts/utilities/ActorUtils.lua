-- Copyright @ Jadeite Games Studios 2026 All Rights Reserved

ActorUtils = { }
               
ActorUtils.CreateUISprite = function(texture, width, height, startX, startY, layer, positionX, positionY, scale)
	local entity = Entity("", "")
	local factor = scale or 1
	entity:addComponent(Transform(vec2(positionX, positionY), vec2(factor, factor), 0))
	local sprite = entity:addComponent(Sprite(texture, width, height, startX, startY, layer))
	sprite:generateUVs()
	entity:addComponent(UIComp())
	return entity
end

ActorUtils.CreateWorldSprite = function(texture, width, height, startX, startY, layer, positionX, positionY, scale)
	local entity = Entity("", "")
	local factor = scale or 1
	entity:addComponent(Transform(vec2(positionX, positionY), vec2(factor, factor), 0))
	local sprite = entity:addComponent(Sprite(texture, width, height, startX, startY, layer))
	sprite:generateUVs()
	return entity
end

ActorUtils.SetTint = function(entity, red, green, blue, alpha)
	entity:getComponent(Sprite).color = Color(red, green, blue, alpha or 255)
end

ActorUtils.MoveEntity = function(entity, positionX, positionY)
	entity:getComponent(Transform).position = vec2(positionX, positionY)
end

ActorUtils.MoveActor = function(entity, velx, vely)
	local physics = entity:getComponent(PhysicsComp)
	assert(physics, "ActorUtils.MoveActor - Actor does not have a physics component.")
	physics:setLinearVelocity(vec2(velx, vely))
end

ActorUtils.StopActor = function(entity)
	ActorUtils.MoveActor(entity, 0.0, 0.0)
end

ActorUtils.TeleportActor = function(entity, centerX, centerY)
	local physics = entity:getComponent(PhysicsComp)
	physics:setTransform(vec2(centerX, centerY))
	-- We need to do this after a teleport because, setting Transform
	-- directly in Box2D can break physics for that body for that step.
	physics:setLinearVelocity(vec2(0, 0))
end

ActorUtils.GetDirection = function(fromX, fromY, toX, toY)
	local deltaX = toX - fromX
	local deltaY = toY - fromY
	local distance = math.sqrt(deltaX * deltaX + deltaY * deltaY)
	if distance < 0.0001 then
		return 0.0, 1.0, 0.0
	end
	return deltaX / distance, deltaY / distance, distance
end

ActorUtils.SetFrame = function(entity, startX, startY)
	local sprite = entity:getComponent(Sprite)
	assert(sprite, "ActorUtils.SetFrame - Actor does not have a sprite component.")
	if sprite.startX ~= startX or sprite.startY ~= startY then
		sprite.startX = startX
		sprite.startY = startY
		sprite:generateUVs()
	end
end

ActorUtils.SetSpriteSize = function(entity, width, offsetX, startX, startY)
	local sprite = entity:getComponent(Sprite)
	sprite.width = width
	sprite.renderOffset.x = offsetX
	sprite.startX = startX
	sprite.startY = startY
	sprite:generateUVs()
end

ActorUtils.SetHidden = function(entity, bHidden)
	entity:getComponent(Sprite).bHidden = bHidden
end

ActorUtils.DIRECTIONS = { "up", "down", "left", "right"}

ActorUtils.FACING_VECTORS = 
{
	up		= { x = 0.0, y = -1.0 },
	down	= { x = 0.0, y = 1.0 },
	left	= { x = -1.0, y = 0.0 },
	right	= { x = 1.0, y = 0.0 },
}

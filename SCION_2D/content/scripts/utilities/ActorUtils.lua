-- Copyright @ Jadeite Games Studios 2026 All Rights Reserved

ActorUtils = { }
                      
ActorUtils.MoveActor = function(entity, velx, vely)
	local physics = entity:getComponent(PhysicsComp)
	assert(physics, "ActorUtils.MoveActor - Actor does not have a physics component.")
	physics:setLinearVelocity(vec2(velx, vely))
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

ActorUtils.DIRECTIONS = { "up", "down", "left", "right"}

ActorUtils.FACING_VECTORS = 
{
	up		= { x = 0.0, y = -1.0 },
	down	= { x = 0.0, y = 1.0 },
	left	= { x = -1.0, y = 0.0 },
	right	= { x = 1.0, y = 0.0 },
}

--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Ui = {}

Ui.Font = "ui"
Ui.Layer = 8
Ui.TextureSize = 4

Ui.CreatePanel = function(x, y, width, height, red, green, blue, alpha, layer)
	local entity = ActorUtils.CreateUISprite("px", Ui.TextureSize, Ui.TextureSize, 0, 0, layer or Ui.Layer, x, y, 1)
	entity:getComponent(Transform).scale = vec2(width / Ui.TextureSize, height / Ui.TextureSize)
	ActorUtils.SetTint(entity, red, green, blue, alpha)
	return entity
end

Ui.SetPanelWidth = function(entity, width)
	entity:getComponent(Transform).scale.x = width / Ui.TextureSize
end

Ui.CreateText = function(text, x, y, red, green, blue, wrap)
	local entity = Entity("", "")
	entity:addComponent(Transform(vec2(x, y), vec2(1, 1), 0))
	local component = entity:addComponent(TextComponent(Ui.Font, text))
	component.color = Color(red or 255, green or 255, blue or 255, 255)
	if wrap then
		component:setWrap(wrap)
	end
	return entity
end

Ui.SetText = function(entity, text)
	entity:getComponent(TextComponent):setText(text)
end

Ui.Destroy = function(entities)
	for _, entity in ipairs(entities) do
		entity:destroy()
	end
end

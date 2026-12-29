--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Ui = {}

Ui.Font = "ui"
Ui.Layer = 8
Ui.TextureSize = 4

Ui.Colors =
{
	border = { 255, 255, 255, 255 },
	fill = { 20, 24, 48, 235 },
	dim = { 0, 0, 0, 140 },
	highlight = { 255, 255, 255, 45 },
	text = { 255, 255, 255 },
	accent = { 255, 220, 90 },
	muted = { 130, 130, 145 },
}

Ui.CreatePanel = function(x, y, width, height, red, green, blue, alpha, layer)
	local entity = ActorUtils.CreateUISprite("px", Ui.TextureSize, Ui.TextureSize, 0, 0, layer or Ui.Layer, x, y, 1)
	entity:getComponent(Transform).scale = vec2(width / Ui.TextureSize, height / Ui.TextureSize)
	ActorUtils.SetTint(entity, red, green, blue, alpha)
	return entity
end

Ui.CreateFill = function(x, y, width, height, color, layer)
	return Ui.CreatePanel(x, y, width, height, color[1], color[2], color[3], color[4] or 255, layer)
end

Ui.CreateBox = function(x, y, width, height)
	return
	{
		Ui.CreateFill(x - 2, y - 2, width + 4, height + 4, Ui.Colors.border, Ui.Layer),
		Ui.CreateFill(x, y, width, height, Ui.Colors.fill, Ui.Layer + 1),
	}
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

Ui.SetTextColor = function(entity, color)
	entity:getComponent(TextComponent).color = Color(color[1], color[2], color[3], 255)
end 

Ui.SetText = function(entity, text)
	entity:getComponent(TextComponent):setText(text)
end

Ui.Destroy = function(entities)
	for _, entity in ipairs(entities) do
		entity:destroy()
	end
end

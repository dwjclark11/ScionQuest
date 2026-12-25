--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Hud = {}

Hud.hearts = {}
Hud.builtMaxHealth = 0

local Layer <const> = 4
local Margin <const> = 16
local HeartScale <const> = 2
local HeartSpacing <const> = 32

function Hud.BuildHearts()
	local count = math.ceil(Hud.player.maxHealth / 2)
	for index = 1, count do
		local x = Margin + (index - 1) * HeartSpacing
		Hud.hearts[index] = ActorUtils.CreateUISprite("hud_icons", 16, 16, 0, 0, Layer, x, Margin, HeartScale)
	end
	Hud.builtMaxHealth = Hud.player.maxHealth
end

Hud.Create = function(player)
	Hud.player = player
	Hud.BuildHearts()
end

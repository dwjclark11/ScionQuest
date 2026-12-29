--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Hud = {}

Hud.hearts = {}
Hud.builtMaxHealth = 0
Hud.counters = {}

local Layer <const> = 4
local Margin <const> = 16
local HeartScale <const> = 2
local HeartSpacing <const> = 32
local HeartsPerRow <const> = 8
local RowSpacing <const> = 32
local IconSize <const> = 32
local CounterWidth <const> = 72
local CounterRowSpacing <const> = 38

local function BandMiddle(height)
	return (Room.ScreenTop - height) * 0.5
end

local function HeartPosition(index)
	local column = (index - 1) % HeartsPerRow
	local row = (index - 1) // HeartsPerRow
	local rowWidth = (HeartsPerRow - 1) * HeartSpacing + IconSize
	local left = Room.ScreenLeft + Room.Width * Room.Scale - Margin - rowWidth
	local top = BandMiddle(RowSpacing + IconSize)
	return left + column * HeartSpacing, top + row * RowSpacing
end

function Hud.BuildHearts()
	local count = math.ceil(Hud.player.maxHealth / 2)
	for index = 1, count do
		local x, y = HeartPosition(index)
		Hud.hearts[index] = ActorUtils.CreateUISprite("hud_icons", 16, 16, 0, 0, Layer, x, y, HeartScale)
	end
	Hud.builtMaxHealth = Hud.player.maxHealth
end

function Hud.ClearHearts()
	for _, heart in ipairs(Hud.hearts) do
		heart:destroy()
	end
	Hud.hearts = {}
end

local function CreateCounter(frame, x, y)
	local counter = { value = -1 }
	counter.icon = ActorUtils.CreateUISprite("hud_icons", 16, 16, frame, 0, Layer, x, y, 2)
	counter.tens = ActorUtils.CreateUISprite("hud_icons", 8, 16, 0, 1, Layer, x + 40, y, 2)
	counter.ones = ActorUtils.CreateUISprite("hud_icons", 8, 16, 0, 1, Layer, x + 56, y, 2)
	return counter
end

local function SetCounter(counter, value)
	if counter.value == value then
		return
	end

	counter.value = value
	local tens = value // 10
	ActorUtils.SetHidden(counter.tens, tens == 0)
	ActorUtils.SetFrame(counter.tens, tens, 1)
	ActorUtils.SetFrame(counter.ones, value % 10, 1)
end

function Hud.BuildCounters()
	local left = S2D_WindowWidth() - Margin - CounterWidth
	local top = BandMiddle(CounterRowSpacing * 2 + IconSize)
	Hud.counters.rupees = CreateCounter(3, left, top)
	Hud.counters.keys = CreateCounter(4, left, top + CounterRowSpacing)
	Hud.counters.bombs = CreateCounter(5, left, top + CounterRowSpacing * 2)
end

function Hud.UpdateCounters()
	SetCounter(Hud.counters.rupees, Inventory.rupees)
	SetCounter(Hud.counters.keys, Inventory.keys)
	SetCounter(Hud.counters.bombs, Inventory.bombs)
end

Hud.Create = function(player)
	Hud.player = player
	Hud.hearts = {}
	Hud.builtMaxHealth = 0
	Hud.counters = {}
	Hud.BuildHearts()
	Hud.BuildCounters()
	Hud.UpdateCounters()
end

function Hud.UpdateHearts()
	local player = Hud.player
	if player.maxHealth ~= Hud.builtMaxHealth then
		Hud.ClearHearts()
		Hud.BuildHearts()
	end

	for index, heart in ipairs(Hud.hearts) do
		local points = player.health - (index - 1) * 2
		local frame = 2
		if points >= 2 then
			frame = 0
		elseif points == 1 then
			frame = 1
		end
		ActorUtils.SetFrame(heart, frame, 0)
	end
end

Hud.Update = function()
	Hud.UpdateHearts()
	Hud.UpdateCounters()
end

--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Hud = {}

Hud.hearts = {}
Hud.builtMaxHealth = 0
Hud.counters = {}
Hud.slots = {}

local Layer <const> = 4
local Margin <const> = 16
local HeartScale <const> = 2
local HeartSpacing <const> = 32
local HeartsPerRow <const> = 8
local RowSpacing <const> = 32
local IconSize <const> = 32
local CounterScale <const> = 1
local CounterWidth <const> = 36
local CounterGap <const> = 12

local function BandMiddle(height)
	return (Room.ScreenTop - height) * 0.5
end

function Hud.BuildHearts()
	local player = Hud.player
	local count = math.ceil(math.min(player.maxHealth, player.MaxHealthCount) / 2)
	local top = BandMiddle(RowSpacing + IconSize)
	for index = 1, count do
		local column = (index - 1) % HeartsPerRow
		local row = (index - 1) // HeartsPerRow
		local x = Margin + column * HeartSpacing
		local y = top + row * RowSpacing
		Hud.hearts[index] = ActorUtils.CreateUISprite("hud_icons", 16, 16, 0, 0, Layer, x, y, HeartScale)
	end
	Hud.builtMaxHealth = player.maxHealth
end

function Hud.ClearHearts()
	for _, heart in ipairs(Hud.hearts) do
		heart:destroy()
	end
	Hud.hearts = {}
end

local CounterDefs =
{
	{ key = "rupees", texture = "hud_icons", column = 3, row = 0 },
	{ key = "keys", texture = "hud_icons", column = 4, row = 0 },
	{ key = "bombs", texture = "hud_icons", column = 5, row = 0 },
	{ key = "arrows", texture = ShopIcons.Texture, column = ShopIcons.Cells.arrows.column, row = ShopIcons.Cells.arrows.row },
}

local function CreateCounter(def, x, y)
	local counter = { value = -1 }
	counter.icon = ActorUtils.CreateUISprite(def.texture, 16, 16, def.column, def.row, Layer, x, y, CounterScale)
	counter.tens = ActorUtils.CreateUISprite("hud_icons", 8, 16, 0, 1, Layer, x + 20, y, CounterScale)
	counter.ones = ActorUtils.CreateUISprite("hud_icons", 8, 16, 0, 1, Layer, x + 28, y, CounterScale)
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
	local total = #CounterDefs * CounterWidth + (#CounterDefs - 1) * CounterGap
	Hud.counterLeft = S2D_WindowWidth() - Margin - total
	local top = BandMiddle(16 * CounterScale)
	for index, def in ipairs(CounterDefs) do
		local x = Hud.counterLeft + (index - 1) * (CounterWidth + CounterGap)
		Hud.counters[def.key] = CreateCounter(def, x, top)
	end
end

function Hud.UpdateCounters()
	SetCounter(Hud.counters.rupees, Inventory.rupees)
	SetCounter(Hud.counters.keys, Inventory.keys)
	SetCounter(Hud.counters.bombs, Inventory.bombs)
	SetCounter(Hud.counters.arrows, Inventory.arrows)
end

local SlotSize <const> = 56
local SlotGap <const> = 16
local SlotIconScale <const> = 2

local function CreateSlot(x, y)
	Ui.CreateFill(x - 2, y - 2, SlotSize + 4, SlotSize + 4, Ui.Colors.border, Layer)
	Ui.CreateFill(x, y, SlotSize, SlotSize, Ui.Colors.fill, Layer + 1)
end

local function CreateSlotIcon(x, y, iconName)
	local cell = ShopIcons.Cells[iconName]
	local offset = (SlotSize - 16 * SlotIconScale) * 0.5
	return ActorUtils.CreateUISprite(
		ShopIcons.Texture, 16, 16, cell.column, cell.row, Layer + 2, x + offset, y + offset, SlotIconScale
	)
end

function Hud.BuildSlots()
	local middleLeft = Margin + HeartsPerRow * HeartSpacing
	local middleRight = Hud.counterLeft
	local swordLeft = middleLeft + (middleRight - middleLeft - SlotSize * 2 - SlotGap) * 0.5
	local itemLeft = swordLeft + SlotSize + SlotGap
	local top = BandMiddle(SlotSize)
	CreateSlot(swordLeft, top)
	CreateSlot(itemLeft, top)
	Hud.slots.sword = CreateSlotIcon(swordLeft, top, "sword")
	Hud.slots.item = CreateSlotIcon(itemLeft, top, "sword")
end

function Hud.UpdateItem()
	local def = Items.Defs[Items.selected]
	ActorUtils.SetHidden(Hud.slots.item, def == nil)

	if def then
		local cell = ShopIcons.Cells[def.icon]
		ActorUtils.SetFrame(Hud.slots.item, cell.column, cell.row)
	end
end

Hud.Create = function(player)
	Hud.player = player
	Hud.hearts = {}
	Hud.builtMaxHealth = 0
	Hud.counters = {}
	Hud.BuildHearts()
	Hud.BuildCounters()
	Hud.UpdateCounters()
	Hud.slots = {}
	Hud.BuildSlots()
	Hud.UpdateItem()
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
	Hud.UpdateItem()
end


ItemMenu = {}

local Columns <const> = 4
local CellSize <const> = 56
local CellGap <const> = 8
local Padding <const> = 16
local TitleHeight <const> = 28
local InfoHeight <const> = 56
local Top <const> = 90
local CursorWidth <const> = 3
local IconScale <const> = 2
local SlideTime <const> = 0.25
local EquippedColor <const> = { 255, 220, 90, 110 }

local Moves <const> =
{
	left = { x = -1, y = 0 },
	right = { x = 1, y = 0 },
	up = { x = 0, y = -1 },
	down = { x = 0, y = 1 },
}

local Eases <const> =
{
	opening = function(t) return 1 - (1 - t) ^ 3 end,
	closing = function(t) return t ^ 3 end,
}

ItemMenu.bOpen = false
ItemMenu.state = "closed"
ItemMenu.parts = {}
ItemMenu.anchors = {}
ItemMenu.cells = {}
ItemMenu.offset = 0
ItemMenu.time = 0

function ItemMenu.IsOpen()
	return ItemMenu.bOpen
end

local function Track(entity)
	local position = entity:getComponent(Transform).position
	ItemMenu.parts[#ItemMenu.parts + 1] = entity
	ItemMenu.anchors[#ItemMenu.anchors + 1] = { entity = entity, x = position.x, y = position.y }
	return entity
end

local function TrackCursor(entity)
	ItemMenu.parts[#ItemMenu.parts + 1] = entity
	return entity
end

local function RowCount()
	return math.ceil(#Items.Order / Columns)
end

local function CellPosition(index)
	local column = (index - 1) % Columns
	local row = (index - 1) // Columns
	local x = ItemMenu.left + Padding + column * (CellSize + CellGap)
	local y = ItemMenu.top + Padding + TitleHeight + row * (CellSize + CellGap)
	return x, y
end

local function CreateCell(index, name)
	local x, y = CellPosition(index)
	local def = Items.Defs[name]
	local cell = {}
	cell.fill = Track(Ui.CreateFill(x, y, CellSize, CellSize, Ui.Colors.highlight, Ui.Layer + 2))

	local cellIcon = ShopIcons.Cells[def.icon]
	local offset = (CellSize - 16 * IconScale) * 0.5
	cell.icon = Track(ActorUtils.CreateUISprite(
		ShopIcons.Texture, 16, 16, cellIcon.column, cellIcon.row, Ui.Layer + 3, x + offset, y + 4, IconScale
	))
	if def.Count then
		cell.count = Track(Ui.CreateText("", x + offset, y + CellSize - 20))
	end
	return cell
end

local function CreateCursor()
	local size = CellSize + CursorWidth * 2
	local color = Ui.Colors.border
	ItemMenu.cursor =
	{
		top = TrackCursor(Ui.CreateFill(0, 0, size, CursorWidth, color, Ui.Layer + 4)),
		bottom = TrackCursor(Ui.CreateFill(0, 0, size, CursorWidth, color, Ui.Layer + 4)),
		left = TrackCursor(Ui.CreateFill(0, 0, CursorWidth, size, color, Ui.Layer + 4)),
		right = TrackCursor(Ui.CreateFill(0, 0, CursorWidth, size, color, Ui.Layer + 4)),
	}
end

local function PlaceCursor()
	local x, y = CellPosition(ItemMenu.index)
	y = y + ItemMenu.offset
	local cursor = ItemMenu.cursor
	ActorUtils.MoveEntity(cursor.top, x - CursorWidth, y - CursorWidth)
	ActorUtils.MoveEntity(cursor.bottom, x - CursorWidth, y + CellSize)
	ActorUtils.MoveEntity(cursor.left, x - CursorWidth, y - CursorWidth)
	ActorUtils.MoveEntity(cursor.right, x + CellSize, y - CursorWidth)
end

local function SetOffset(offset)
	ItemMenu.offset = offset
	for _, anchor in ipairs(ItemMenu.anchors) do
		ActorUtils.MoveEntity(anchor.entity, anchor.x, anchor.y + offset)
	end
	PlaceCursor()
end

function ItemMenu.Refresh()
	for index, name in ipairs(Items.Order) do
		local cell = ItemMenu.cells[index]
		local def = Items.Defs[name]
		local bOwned = Items.Owns(name)
		local color = Ui.Colors.highlight
		if name == Items.selected then
			color = EquippedColor
		end
		ActorUtils.SetTint(cell.fill, color[1], color[2], color[3], color[4])
		ActorUtils.SetHidden(cell.icon, not bOwned)
		if cell.count then
			Ui.SetText(cell.count, bOwned and ("x" .. def.Count()) or "")
		end
	end

	local name = Items.Order[ItemMenu.index]
	local def = Items.Defs[name]
	if Items.Owns(name) then
		Ui.SetText(ItemMenu.title, def.title)
		Ui.SetText(ItemMenu.info, def.info)
	else
		Ui.SetText(ItemMenu.title, "???")
		Ui.SetText(ItemMenu.info, "You have not found this yet.")
	end
	PlaceCursor()
end

function ItemMenu.Open(onClose)
	if ItemMenu.bOpen then
		return
	end

	local rows = RowCount()
	local width = Padding * 2 + Columns * CellSize + (Columns - 1) * CellGap
	local height = Padding * 2 + TitleHeight + rows * CellSize + (rows - 1) * CellGap + InfoHeight
	ItemMenu.left = (S2D_WindowWidth() - width) * 0.5
	ItemMenu.top = Top
	ItemMenu.hiddenOffset = -(Top + height + CursorWidth)
	ItemMenu.onClose = onClose
	ItemMenu.index = 1
	ItemMenu.bOpen = true
	ItemMenu.parts = {}
	ItemMenu.anchors = {}

	for _, part in ipairs(Ui.CreateBox(ItemMenu.left, ItemMenu.top, width, height)) do
		Track(part)
	end

	local heading = Track(Ui.CreateText("Items", ItemMenu.left + Padding, ItemMenu.top + Padding))
	Ui.SetTextColor(heading, Ui.Colors.accent)

	ItemMenu.cells = {}
	for index, name in ipairs(Items.Order) do
		ItemMenu.cells[index] = CreateCell(index, name)
	end
	CreateCursor()

	local infoTop = ItemMenu.top + height - InfoHeight + 6
	ItemMenu.title = Track(Ui.CreateText("", ItemMenu.left + Padding, infoTop))
	Ui.SetTextColor(ItemMenu.title, Ui.Colors.accent)
	ItemMenu.info = Track(Ui.CreateText("", ItemMenu.left + Padding, infoTop + 20, 255, 255, 255, width - Padding * 2))

	ItemMenu.Refresh()
	ItemMenu.state = "opening"
	ItemMenu.time = 0
	SetOffset(ItemMenu.hiddenOffset)
end

function ItemMenu.Destroy()
	if not ItemMenu.bOpen then
		return
	end

	Ui.Destroy(ItemMenu.parts)
	ItemMenu.parts = {}
	ItemMenu.anchors = {}
	ItemMenu.cells = {}
	ItemMenu.bOpen = false
	ItemMenu.state = "closed"
end

function ItemMenu.Close()
	if ItemMenu.state ~= "open" then
		return
	end

	ItemMenu.state = "closing"
	ItemMenu.time = 0
end

function ItemMenu.Move(direction)
	local move = Moves[direction]
	local count = #Items.Order
	local row = (ItemMenu.index - 1) // Columns + move.y
	row = row % RowCount()
	local rowLength = math.min(Columns, count - row * Columns)
	local column = ((ItemMenu.index - 1) % Columns + move.x) % rowLength
	ItemMenu.index = row * Columns + column + 1
	ItemMenu.Refresh()
end

function ItemMenu.Equip()
	if Items.Select(Items.Order[ItemMenu.index]) then
		ItemMenu.Refresh()
	end
end

local function UpdateSlide(dt)
	ItemMenu.time = ItemMenu.time + dt
	local t = math.min(1, ItemMenu.time / SlideTime)
	local eased = Eases[ItemMenu.state](t)
	if ItemMenu.state == "opening" then
		SetOffset(ItemMenu.hiddenOffset * (1 - eased))
		if t >= 1 then
			ItemMenu.state = "open"
		end
	else
		SetOffset(ItemMenu.hiddenOffset * eased)
		if t >= 1 then
			local onClose = ItemMenu.onClose
			ItemMenu.Destroy()
			if onClose then
				onClose()
			end
		end
	end
end

function ItemMenu.Update(dt)
	if ItemMenu.state == "opening" or ItemMenu.state == "closing" then
		UpdateSlide(dt)
		return
	end

	if ItemMenu.state ~= "open" then
		return
	end

	for direction in pairs(Moves) do
		if Input.Pressed(direction) then
			ItemMenu.Move(direction)
		end
	end

	if Input.Pressed("confirm") then
		ItemMenu.Equip()
	elseif Input.Pressed("back") then
		ItemMenu.Close()
	end
end

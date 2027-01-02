--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
ItemMenuState = S2D_Class("ItemMenuState")

local Columns <const> = 4
local Rows <const> = 2
local CellSize <const> = 56
local CellGap <const> = 8
local Padding <const> = 16
local TitleHeight <const> = 28
local InfoHeight <const> = 56
local Left <const> = 40
local Top <const> = 90
local CursorWidth <const> = 3
local IconScale <const> = 2
local PauseShift <const> = 160
local EquippedColor <const> = { 255, 220, 90, 110 }

local Moves <const> =
{
	left = { x = -1, y = 0 },
	right = { x = 1, y = 0 },
	up = { x = 0, y = -1 },
	down = { x = 0, y = 1 },
}

function ItemMenuState:Init(params)
	self.pause = params.pause
	self.phase = "opening"
	self.time = 0
	self.offset = 0
	self.index = 1
	self.parts = {}
	self.cells = {}
	self.state = StateUtils.Create("items", self)
end

function ItemMenuState:GetState()
	return self.state
end

function ItemMenuState:Track(entity)
	self.parts[#self.parts + 1] = entity
	self.slide:Add(entity)
	return entity
end

function ItemMenuState:CellPosition(index)
	local column = (index - 1) % Columns
	local row = (index - 1) // Columns
	local x = Left + Padding + column * (CellSize + CellGap)
	local y = Top + Padding + TitleHeight + row * (CellSize + CellGap)
	return x, y
end

function ItemMenuState:CreateCell(index)
	local x, y = self:CellPosition(index)
	local name = Items.Order[index]
	local cell = { name = name }
	cell.fill = self:Track(Ui.CreateFill(x, y, CellSize, CellSize, Ui.Colors.highlight, Ui.Layer + 2))
	if not name then
		return cell
	end

	local def = Items.Defs[name]
	local icon = ShopIcons.Cells[def.icon]
	local inset = (CellSize - 16 * IconScale) * 0.5
	cell.icon = self:Track(ActorUtils.CreateUISprite(
		ShopIcons.Texture, 16, 16, icon.column, icon.row, Ui.Layer + 3, x + inset, y + 4, IconScale
	))
	if def.Count then
		cell.count = self:Track(Ui.CreateText("", x + inset, y + CellSize - 20))
	end
	return cell
end

function ItemMenuState:CreateCursor()
	local size = CellSize + CursorWidth * 2
	local color = Ui.Colors.border
	self.cursor =
	{
		top = Ui.CreateFill(0, 0, size, CursorWidth, color, Ui.Layer + 4),
		bottom = Ui.CreateFill(0, 0, size, CursorWidth, color, Ui.Layer + 4),
		left = Ui.CreateFill(0, 0, CursorWidth, size, color, Ui.Layer + 4),
		right = Ui.CreateFill(0, 0, CursorWidth, size, color, Ui.Layer + 4),
	}
end

function ItemMenuState:PlaceCursor()
	local x, y = self:CellPosition(self.index)
	x = x + self.offset
	local cursor = self.cursor
	ActorUtils.MoveEntity(cursor.top, x - CursorWidth, y - CursorWidth)
	ActorUtils.MoveEntity(cursor.bottom, x - CursorWidth, y + CellSize)
	ActorUtils.MoveEntity(cursor.left, x - CursorWidth, y - CursorWidth)
	ActorUtils.MoveEntity(cursor.right, x + CellSize, y - CursorWidth)
end

function ItemMenuState:OnEnter()
	local width = Padding * 2 + Columns * CellSize + (Columns - 1) * CellGap
	local height = Padding * 2 + TitleHeight + Rows * CellSize + (Rows - 1) * CellGap + InfoHeight
	self.hidden = -(Left + width + 4)
	self.slide = Slide:Create()

	for _, part in ipairs(Ui.CreateBox(Left, Top, width, height)) do
		self:Track(part)
	end

	local heading = self:Track(Ui.CreateText("Items", Left + Padding, Top + Padding))
	Ui.SetTextColor(heading, Ui.Colors.accent)

	for index = 1, Columns * Rows do
		self.cells[index] = self:CreateCell(index)
	end
	self:CreateCursor()

	local infoTop = Top + height - InfoHeight + 6
	self.title = self:Track(Ui.CreateText("", Left + Padding, infoTop))
	Ui.SetTextColor(self.title, Ui.Colors.accent)
	self.info = self:Track(Ui.CreateText("", Left + Padding, infoTop + 20, 255, 255, 255, width - Padding * 2))

	self:Refresh()
	self:Place(0)
end

function ItemMenuState:OnExit()
	Ui.Destroy(self.parts)
	for _, piece in pairs(self.cursor) do
		piece:destroy()
	end
end

function ItemMenuState:Place(progress)
	self.offset = self.hidden * (1 - progress)
	self.slide:SetOffset(self.offset, 0)
	self.pause:SetShift(PauseShift * progress)
	self:PlaceCursor()
end

function ItemMenuState:Refresh()
	for _, cell in ipairs(self.cells) do
		local name = cell.name
		if name then
			local bOwned = Items.Owns(name)
			local color = Ui.Colors.highlight
			if name == Items.selected then
				color = EquippedColor
			end
			ActorUtils.SetTint(cell.fill, color[1], color[2], color[3], color[4])
			ActorUtils.SetHidden(cell.icon, not bOwned)
			if cell.count then
				Ui.SetText(cell.count, bOwned and ("x" .. Items.Defs[name].Count()) or "")
			end
		end
	end

	local name = Items.Order[self.index]
	if name and Items.Owns(name) then
		Ui.SetText(self.title, Items.Defs[name].title)
		Ui.SetText(self.info, Items.Defs[name].info)
	else
		Ui.SetText(self.title, "")
		Ui.SetText(self.info, "")
	end
	self:PlaceCursor()
end

function ItemMenuState:Move(direction)
	local move = Moves[direction]
	local column = ((self.index - 1) % Columns + move.x) % Columns
	local row = ((self.index - 1) // Columns + move.y) % Rows
	self.index = row * Columns + column + 1
	self:Refresh()
end

function ItemMenuState:Equip()
	local name = Items.Order[self.index]
	if name and Items.Select(name) then
		Hud.UpdateItem()
		self:Refresh()
	end
end

function ItemMenuState:Close()
	self.phase = "closing"
	self.time = 0
end

function ItemMenuState:Update(dt)
	if self.phase == "open" then
		return
	end

	self.time = self.time + dt
	local t = math.min(1, self.time / Slide.Time)
	if self.phase == "opening" then
		self:Place(Slide.Eases.Out(t))
		if t >= 1 then
			self.phase = "open"
		end
	else
		self:Place(1 - Slide.Eases.In(t))
		if t >= 1 then
			self.phase = "closed"
			Game.Pop()
		end
	end
end

function ItemMenuState:HandleInputs()
	if self.phase ~= "open" then
		return
	end

	for direction in pairs(Moves) do
		if Input.Pressed(direction) then
			self:Move(direction)
		end
	end

	if Input.Pressed("confirm") then
		self:Equip()
	elseif Input.Pressed("back") then
		self:Close()
	end
end

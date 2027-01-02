--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
ShopState = S2D_Class("ShopState")

local Width <const> = 400
local Padding <const> = 16
local RowHeight <const> = 40
local IconSize <const> = 32
local TitleHeight <const> = 36
local InfoHeight <const> = 64
local PriceWidth <const> = 64

ShopState.bOpen = false

function ShopState.Open(stand)
	if ShopState.bOpen then
		return
	end

	ShopState.bOpen = true
	Game.Push(ShopState:Create({ stand = stand }))
end

function ShopState:Init(params)
	self.stand = params.stand
	self.index = 1
	self.parts = {}
	self.rows = {}
	self.state = StateUtils.Create("shop", self)
end

function ShopState:GetState()
	return self.state
end

function ShopState:Track(entity)
	self.parts[#self.parts + 1] = entity
	return entity
end

function ShopState:CreateOfferRow(offer, left, top)
	local icon = offer.def.icon
	local row = { offer = offer, info = offer.def.info }
	row.icon = self:Track(ActorUtils.CreateUISprite(icon.texture, 16, 16, icon.column, icon.row, Ui.Layer + 3, left + Padding, top + 4, 2))
	row.name = self:Track(Ui.CreateText(offer.def.title, left + Padding + IconSize + 12, top + 12))
	row.price = self:Track(Ui.CreateText("", left + Width - Padding - PriceWidth, top + 12))
	return row
end

function ShopState:CreateLeaveRow(left, top)
	return { info = "Come back anytime.", name = self:Track(Ui.CreateText("Leave", left + Padding + IconSize + 12, top + 12)) }
end

function ShopState:OnEnter()
	local offers = self.stand:GetOffers()
	local height = Padding * 2 + TitleHeight + (#offers + 1) * RowHeight + InfoHeight
	local left = Room.ScreenLeft + (Room.Width * Room.Scale - Width) * 0.5
	local top = Room.ScreenTop + (Room.Height * Room.Scale - height) * 0.5
	self.rowsTop = top + Padding + TitleHeight
	self.parts = Ui.CreateBox(left, top, Width, height)
	self.highlight = self:Track(Ui.CreateFill(left + 6, self.rowsTop, Width - 12, RowHeight, Ui.Colors.highlight, Ui.Layer + 2))

	local title = self:Track(Ui.CreateText(self.stand.shop.greeting, left + Padding, top + Padding))
	Ui.SetTextColor(title, Ui.Colors.accent)
	self.rupees = self:Track(Ui.CreateText("", left + Width - Padding - 150, top + Padding))
	self.info = self:Track(Ui.CreateText("", left + Padding, top + height - InfoHeight + 8, 255, 255, 255, Width - Padding * 2))

	self.rows = {}
	for index, offer in ipairs(offers) do
		self.rows[index] = self:CreateOfferRow(offer, left, self.rowsTop + (index - 1) * RowHeight)
	end
	self.rows[#offers + 1] = self:CreateLeaveRow(left, self.rowsTop + #offers * RowHeight)
	self:Refresh()
end

function ShopState:OnExit()
	Ui.Destroy(self.parts)
	ShopState.bOpen = false
end

function ShopState:Refresh()
	local stand = self.stand
	for _, row in ipairs(self.rows) do
		local offer = row.offer
		if offer then
			local priceText = tostring(offer.price)
			local bDim = false
			bDim = Inventory.rupees < offer.price
			if stand:IsSold(offer) then
				priceText = "Sold"
				bDim = true
			end
			local color = bDim and Ui.Colors.muted or Ui.Colors.text
			local tint = offer.def.icon.tint or { 255, 255, 255 }
			if bDim then
				tint = { 100, 100, 100 }
			end

			Ui.SetText(row.price, priceText)
			Ui.SetTextColor(row.price, color)
			Ui.SetTextColor(row.name, color)
			ActorUtils.SetTint(row.icon, tint[1], tint[2], tint[3], 255)
		end
	end

	local transform = self.highlight:getComponent(Transform)
	transform.position = vec2(transform.position.x, self.rowsTop + (self.index - 1) * RowHeight)
	Ui.SetText(self.rupees, "Rupees " .. Inventory.rupees)
	Ui.SetText(self.info, self.message or self.rows[self.index].info)
end

function ShopState:Move(index)
	self.index = index
	self.message = nil
	self:Refresh()
end

function ShopState:Confirm()
	local row = self.rows[self.index]
	if not row.offer then
		Game.Pop()
		return
	end

	self.message = self.stand:Buy(row.offer)
	self:Refresh()
end

function ShopState:HandleInputs()
	local count = #self.rows
	if Input.Pressed("down") then
		self:Move(self.index % count + 1)
	elseif Input.Pressed("up") then
		self:Move((self.index - 2) % count + 1)
	elseif Input.Pressed("confirm") then
		self:Confirm()
	elseif Input.Pressed("attack") then
		Game.Pop()
	end
end

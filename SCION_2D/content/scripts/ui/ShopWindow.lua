--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
ShopWindow = {}

local Width <const> = 400
local Padding <const> = 16
local RowHeight <const> = 40
local IconSize <const> = 32
local TitleHeight <const> = 36
local InfoHeight <const> = 64
local PriceWidth <const> = 64

ShopWindow.bOpen = false
ShopWindow.parts = {}
ShopWindow.rows = {}

function ShopWindow.IsOpen()
	return ShopWindow.bOpen
end

local function Track(entity)
	ShopWindow.parts[#ShopWindow.parts + 1] = entity
	return entity
end

local function CreateOfferRow(offer, left, top)
	local icon = offer.def.icon
	local row = { offer = offer, info = offer.def.info }
	row.icon = Track(ActorUtils.CreateUISprite(icon.texture, 16, 16, icon.column, icon.row, Ui.Layer + 3, left + Padding, top + 4, 2))
	row.name = Track(Ui.CreateText(offer.def.title, left + Padding + IconSize + 12, top + 12))
	row.price = Track(Ui.CreateText("", left + Width - Padding - PriceWidth, top + 12))
	return row
end

local function CreateLeaveRow(left, top)
	return { info = "Come back anytime.", name = Track(Ui.CreateText("Leave", left + Padding + IconSize + 12, top + 12)) }
end

function ShopWindow.Open(stand)
	if ShopWindow.bOpen then
		return
	end

	local offers = stand:GetOffers()
	local height = Padding * 2 + TitleHeight + (#offers + 1) * RowHeight + InfoHeight
	local left = Room.ScreenLeft + (Room.Width * Room.Scale - Width) * 0.5
	local top = Room.ScreenTop + (Room.Height * Room.Scale - height) * 0.5
	ShopWindow.stand = stand
	ShopWindow.index = 1
	ShopWindow.rowsTop = top + Padding + TitleHeight
	ShopWindow.bOpen = true
	ShopWindow.bJustOpened = true
	ShopWindow.parts = Ui.CreateBox(left, top, Width, height)
	ShopWindow.highlight = Track(Ui.CreateFill(left + 6, ShopWindow.rowsTop, Width - 12, RowHeight, Ui.Colors.highlight, Ui.Layer + 2))

	local title = Track(Ui.CreateText(stand.shop.greeting, left + Padding, top + Padding))
	Ui.SetTextColor(title, Ui.Colors.accent)
	ShopWindow.rupees = Track(Ui.CreateText("", left + Width - Padding - 150, top + Padding))
	ShopWindow.info = Track(Ui.CreateText("", left + Padding, top + height - InfoHeight + 8, 255, 255, 255, Width - Padding * 2))

	ShopWindow.rows = {}
	for index, offer in ipairs(offers) do
		ShopWindow.rows[index] = CreateOfferRow(offer, left, ShopWindow.rowsTop + (index - 1) * RowHeight)
	end
	ShopWindow.rows[#offers + 1] = CreateLeaveRow(left, ShopWindow.rowsTop + #offers * RowHeight)
	ShopWindow.Refresh()
end

function ShopWindow.Refresh()
	local stand = ShopWindow.stand
	for _, row in ipairs(ShopWindow.rows) do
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

	local transform = ShopWindow.highlight:getComponent(Transform)
	transform.position = vec2(transform.position.x, ShopWindow.rowsTop + (ShopWindow.index - 1) * RowHeight)
	Ui.SetText(ShopWindow.rupees, "Rupees " .. Inventory.rupees)
	Ui.SetText(ShopWindow.info, ShopWindow.message or ShopWindow.rows[ShopWindow.index].info)
end

function ShopWindow.Move(index)
	ShopWindow.index = index
	ShopWindow.message = nil
	ShopWindow.Refresh()
end

function ShopWindow.Close()
	Ui.Destroy(ShopWindow.parts)
	ShopWindow.parts = {}
	ShopWindow.rows = {}
	ShopWindow.bOpen = false
	ShopWindow.message = nil
end

function ShopWindow.Confirm()
	local row = ShopWindow.rows[ShopWindow.index]
	if not row.offer then
		ShopWindow.Close()
		return
	end

	ShopWindow.message = ShopWindow.stand:Buy(row.offer)
	ShopWindow.Refresh()
end

function ShopWindow.Update(dt)
	if not ShopWindow.bOpen then
		return
	end

	if ShopWindow.bJustOpened then
		ShopWindow.bJustOpened = false
		return
	end

	local count = #ShopWindow.rows
	if Input.Pressed("down") then
		ShopWindow.Move(ShopWindow.index % count + 1)
	elseif Input.Pressed("up") then
		ShopWindow.Move((ShopWindow.index - 2) % count + 1)
	elseif Input.Pressed("confirm") then
		ShopWindow.Confirm()
	elseif Input.Pressed("attack") then
		ShopWindow.Close()
	end
end


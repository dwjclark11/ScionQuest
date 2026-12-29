--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Menu = {}

local LineHeight <const> = 28
local Padding <const> = 16
local PanelWidth <const> = 240

Menu.bOpen = false
Menu.parts = {}

function Menu.IsOpen()
	return Menu.bOpen
end

function Menu.Open(entries, x, y, title)
	if Menu.bOpen then
		return
	end

	Menu.entries = entries
	Menu.index = 1
	Menu.bOpen = true
	Menu.bJustOpened = true
	Menu.labels = {}

	local left = x or (S2D_WindowWidth() - PanelWidth) * 0.5
	local top = y or 120
	local height = #entries * LineHeight + Padding * 2
	Menu.parts =
	{
		Ui.CreatePanel(left - 2, top - 2, PanelWidth + 4, height + 4, 255, 255, 255, 255, Ui.Layer),
		Ui.CreatePanel(left, top, PanelWidth, height, 20, 24, 48, 235, Ui.Layer + 1),
	}

	for index, entry in ipairs(entries) do
		local label = Ui.CreateText("", left + Padding, top + Padding + (index - 1) * LineHeight, 255, 255, 255)
		Menu.labels[index] = label
		Menu.parts[#Menu.parts + 1] = label
	end

	Menu.Refresh()
end

function Menu.Refresh()
	for index, entry in ipairs(Menu.entries) do
		local prefix = "  "
		if index == Menu.index then
			prefix = "> "
		end
		Ui.SetText(Menu.labels[index], prefix .. entry.label)
	end
end

function Menu.Close()
	Ui.Destroy(Menu.parts)
	Menu.parts = {}
	Menu.bOpen = false
end

function Menu.Update(dt)
	if not Menu.bOpen then
		return
	end

	if Menu.bJustOpened then
		Menu.bJustOpened = false
		return
	end

	if Dialogue.IsOpen() then
		return
	end

	local count = #Menu.entries
	if Input.Pressed("down") then
		Menu.index = Menu.index % count + 1
		Menu.Refresh()
	elseif Input.Pressed("up") then
		Menu.index = (Menu.index - 2) % count + 1
		Menu.Refresh()
	elseif Input.Pressed("confirm") then
		Menu.entries[Menu.index].Run()
	end
end


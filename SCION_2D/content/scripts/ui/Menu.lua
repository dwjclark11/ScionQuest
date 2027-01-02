--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Menu = {}

local LineHeight <const> = 28
local Padding <const> = 16
local PanelWidth <const> = 240

Menu.parts = {}

function Menu.IsOpen()
	return Menu.bOpen
end

function Menu.Open(entries, x, y, title)
	Menu.entries = entries
	Menu.index = 1
	Menu.labels = {}

	local left = x or (S2D_WindowWidth() - PanelWidth) * 0.5
	local top = y or 120
	local height = #entries * LineHeight + Padding * 2
	Menu.parts = Ui.CreateBox(left, top, PanelWidth, height)
	
	for index, entry in ipairs(entries) do
		local label = Ui.CreateText("", left + Padding, top + Padding + (index - 1) * LineHeight, 255, 255, 255)
		Menu.labels[index] = label
		Menu.parts[#Menu.parts + 1] = label
	end

	Menu.bottom = top + height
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
end

function Menu.HandleInput()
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


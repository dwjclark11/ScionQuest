--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Game = {}

Game.bFrozen = false
Game.mode = "play"

function Game.IsFrozen()
	return Game.mode ~= "play" or Dialogue.IsOpen() or Room.IsScrolling()
end

function Game.ApplyFreeze()
	local bFrozen = Game.IsFrozen()
	if bFrozen == Game.bFrozen then
		return
	end

	Game.bFrozen = bFrozen
	if bFrozen then
		World.StopBodies()
	end
end

Game.PauseEntries =
{
	{ label = "Resume", Run = function() Game.SetMode("play") end },
}

Game.OverEntries =
{
	{ label = "Continue", Run = function() Game.Respawn() end },
}

function Game.CreateDim()
	return Ui.CreatePanel(0, 0, S2D_WindowWidth(), S2D_WindowHeight(), 0, 0, 0, 140, Ui.Layer - 1)
end

function Game.SetMode(mode)
	Game.ClearOverlay()
	Game.mode = mode
	if mode == "pause" then
		Game.overlay = 
		{ 
			Game.CreateDim(),
			Ui.CreateText("PAUSED", 280, 70, 255, 255, 255), 
			Ui.CreateText(Game.StatusText(), 190, 330, 255, 220, 90) 
		}

		Menu.Open(Game.PauseEntries)
	elseif mode == "over" then
		Game.overlay = { Game.CreateDim(), Ui.CreateText("GAME OVER", 262, 70, 255, 90, 90) }
		Menu.Open(Game.OverEntries)
	else
		Menu.Close()
	end
end

function Game.ClearOverlay()
	if Game.overlay then
		Ui.Destroy(Game.overlay)
		Game.overlay = nil
	end
end

function Game.StatusText()
	return string.format("Rupees %d   Keys %d   Bombs %d", Inventory.rupees, Inventory.keys, Inventory.bombs)
end

function Game.Update(dt)
	Game.ApplyFreeze()

	if Input.Pressed("pause") then
		if Game.mode == "play" and not Dialogue.IsOpen() then
			Game.SetMode("pause")
		elseif Game.mode == "pause" then
			Game.SetMode("play")
		end
	end
end


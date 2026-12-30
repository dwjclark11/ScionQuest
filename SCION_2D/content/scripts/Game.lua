--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Game = {}

Game.bFrozen = false
Game.mode = "play"
Game.DeathDelay = 1.5
Game.BlankScene = "blank"
Game.sceneName = "overworld" -- Temporary, needs to get the current scene frome the Manager

function Game.IsFrozen()
	return Game.mode ~= "play" or Dialogue.IsOpen() or Menu.IsOpen() or ShopWindow.IsOpen() or Room.IsScrolling()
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
	{ label = "Save", Run = function() Game.SaveGame() end },
	{ label = "Restart room", Run = function() Game.Respawn() end },
}

Game.OverEntries =
{
	{ label = "Continue", Run = function() Game.Respawn() end },
}

function Game.SaveGame()
	SaveGame.Save()
	Dialogue.Open("Game saved.")
end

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
		Game.overlay = 
		{ 
			Game.CreateDim(), 
			Ui.CreateText("GAME OVER", 262, 70, 255, 90, 90) 
		}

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

function Game.OnPlayerDied()
	Game.deathTimer = Game.DeathDelay
end

local function ClearScreenEntities()
	local doomed = {}
	Registry():getEntities(Transform):for_each(
		function(entity)
			if entity:hasComponent(UIComp) or entity:hasComponent(TextComponent) then
				doomed[#doomed + 1] = entity:id()
			end
		end
	)
	for _, id in ipairs(doomed) do
		Entity(id):destroy()
	end
end

function Game.Start(bApplySave)
	Game.mode = "play"
	Game.deathTimer = nil
	World.RegisterFactory("Player", function(entity)
		gPlayer = Player:Create({ entity = entity })
		return gPlayer
	end)

	World.Load()

	if bApplySave then
		--SaveGame.Apply()
	end
	
	Room.Start(gPlayer)
	Hud.Create(gPlayer)
	S2D_log("Created Player: %d", gPlayer.entity:id())
end

function Game.Respawn()
	SaveGame.Capture()
	SaveGame.data.health = SaveGame.data.maxHealth
	Game.SetMode("play")
	World.Clear()
	ClearScreenEntities()
	SceneManager.changeScene(Game.BlankScene)
	SceneManager.changeScene(Game.sceneName)
	Game.Start(true)
end

function Game.Update(dt)
	Game.ApplyFreeze()
	 
	if Game.deathTimer then
		Game.deathTimer = Game.deathTimer - dt
		if Game.deathTimer <= 0 then
			Game.deathTimer = nil
			Game.SetMode("over")
		end
		return
	end

	if Game.mode == "over" then
		return
	end

	if Input.Pressed("pause") then
		if Game.mode == "play" and not Dialogue.IsOpen() and not Menu.IsOpen() then
			Game.SetMode("pause")
		elseif Game.mode == "pause" then
			Game.SetMode("play")
		end
	end
end


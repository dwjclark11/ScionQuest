--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Game = {}

Game.DeathDelay = 1.5
Game.BlankScene = "blank"
Game.sceneName = "overworld" -- Temporary, needs to get the current scene frome the Manager
Game.stack = nil


function Game.Push(owner)
	Game.stack:push(owner:GetState())
	local play = GameState.current
	if play and play.bActive then
		play.bActive = false
		World.StopBodies()
		S2D_warn("Gamestate not active")
	end
end 

function Game.Pop()
	Game.stack:pop()
end

function Game.SaveGame()
	SaveGame.Save()
	DialogueState.Open("Game saved.")
end

function Game.CreateDim()
	return Ui.CreatePanel(0, 0, S2D_WindowWidth(), S2D_WindowHeight(), 0, 0, 0, 140, Ui.Layer - 1)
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
	Game.deathTimer = nil
	World.RegisterFactory("Player", function(entity)
		gPlayer = Player:Create({ entity = entity })
		return gPlayer
	end)

	World.Clear()
	ClearScreenEntities()
	SceneManager.changeScene(Game.BlankScene)
	SceneManager.changeScene(Game.sceneName)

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
	World.Clear()
	ClearScreenEntities()
	SceneManager.changeScene(Game.BlankScene)
	SceneManager.changeScene(Game.sceneName)
	Game.Start(true)
end

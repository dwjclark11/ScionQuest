--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
GameState = S2D_Class("GameState")

function GameState:Init(params)
	self.bActive = false
	self.state = StateUtils.Create("game", self)
	GameState.current = self
end

function GameState:GetState()
	return self.state
end

function GameState:OnEnter()
	self.bActive = true
end

function GameState:Update(dt)
	self.bActive = true
	if not Room.IsScrolling() then
		World.Update(dt)
	end

	Hud.Update()
	Room.Update(dt)
	Items.Update(dt)

	if Game.deathTimer then
		Game.deathTimer = Game.deathTimer - dt
		if Game.deathTimer <= 0 then
			Game.deathTimer = nil
			Game.Push(GameOverState:Create())
		end
	end

	self:FreezeIfCovered()
end

function GameState:HandleInputs()
	if Game.deathTimer then
		return
	end

	if Input.Pressed("pause") then
		Game.Push(PauseState:Create())
	end

	self:FreezeIfCovered()
end

function GameState:FreezeIfCovered()
	if not self.bActive then
		S2D_warn("Stopping bodies!")
		World.StopBodies()
	end
end

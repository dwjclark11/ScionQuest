--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
GameOverState = S2D_Class("GameOverState")

function GameOverState:Init(params)
	self.bDestroyed = false
	self.state = StateUtils.Create("gameover", self)
end

function GameOverState:GetState()
	return self.state
end

function GameOverState:OnEnter()
	self.parts = { Game.CreateDim(), Ui.CreateText("GAME OVER", 262, 70, 255, 90, 90) }
	Menu.Open(
	{
		{ label = "Continue", Run = function() self:Continue() end },
	})
end

function GameOverState:OnExit()
	self:Destroy()
end

function GameOverState:Destroy()
	if self.bDestroyed then
		return
	end

	self.bDestroyed = true
	Ui.Destroy(self.parts)
	Menu.Close()
end

function GameOverState:Continue()
	self:Destroy()
	Game.Respawn()
	Game.Pop()
end

function GameOverState:HandleInputs()
	Menu.HandleInput()
end

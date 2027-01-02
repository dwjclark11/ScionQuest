--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
TitleState = S2D_Class("TitleState")

local PromptBlinkTime <const> = 0.5

function TitleState:Init(params)
	self.time = 0
	self.state = StateUtils.Create("title", self)
end

function TitleState:GetState()
	return self.state
end

function TitleState:CreateCentered(text, y, scale, color)
	local entity = Ui.CreateText(text, 0, y, color[1], color[2], color[3])
	local transform = entity:getComponent(Transform)
	transform.scale = vec2(scale, scale)
	local width = S2D_MeasureText(entity:getComponent(TextComponent), transform)
	transform.position = vec2((S2D_WindowWidth() - width) * 0.5, y)
	return entity
end

function TitleState:OnEnter()
	self.cover = Ui.CreateFill(0, 0, S2D_WindowWidth(), S2D_WindowHeight(), { 20, 24, 48, 255 }, Ui.Layer)
	self.title = self:CreateCentered("SCION QUEST", 150, 3, Ui.Colors.accent)
	self.prompt = self:CreateCentered("Press Enter", 320, 1, Ui.Colors.text)
end

function TitleState:OnExit()
	--self.cover:destroy()
	--self.title:destroy()
	--self.prompt:destroy()
end

function TitleState:Update(dt)
	self.time = self.time + dt
	local bShow = math.floor(self.time / PromptBlinkTime) % 2 == 0
	self.prompt:getComponent(TextComponent).bHidden = not bShow
end

function TitleState:HandleInputs()
	if not Input.Pressed("confirm") then
		return
	end

	SaveGame.Load()
	Game.Start(true)
	Game.Push(GameState:Create())
	Game.Pop()
end

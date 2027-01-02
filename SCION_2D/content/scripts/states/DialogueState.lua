--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
DialogueState = S2D_Class("DialogueState")

local BoxMargin <const> = 24
local BoxHeight <const> = 120
local TextPadding <const> = 16
local CharsPerSecond <const> = 45
local PromptBlinkTime <const> = 0.4

DialogueState.bOpen = false

function DialogueState.Open(pages)
	if DialogueState.bOpen then
		return
	end

	if type(pages) == "string" then
		pages = { pages }
	end

	DialogueState.bOpen = true
	Game.Push(DialogueState:Create({ pages = pages }))
end

function DialogueState:Init(params)
	self.pages = params.pages
	self.pageIndex = 1
	self.state = StateUtils.Create("dialogue", self)
end

function DialogueState:GetState()
	return self.state
end

function DialogueState:OnEnter()
	local width = S2D_WindowWidth() - BoxMargin * 2
	local top = S2D_WindowHeight() - BoxHeight - BoxMargin
	self.parts = Ui.CreateBox(BoxMargin, top, width, BoxHeight)
	self.text = Ui.CreateText("", BoxMargin + TextPadding, top + TextPadding, 255, 255, 255, width - TextPadding * 2)
	self.prompt = Ui.CreateText("v", BoxMargin + width - 32, top + BoxHeight - 32, 255, 220, 90)
	self.parts[#self.parts + 1] = self.prompt
	self.parts[#self.parts + 1] = self.text
	self:ShowPage(1)
end

function DialogueState:OnExit()
	Ui.Destroy(self.parts)
	DialogueState.bOpen = false
end

function DialogueState:ShowPage(index)
	self.pageIndex = index
	self.shown = 0
	self.promptTime = 0
	Ui.SetText(self.text, "")
end

function DialogueState:IsPageComplete()
	return self.shown >= #self.pages[self.pageIndex]
end

function DialogueState:Advance()
	local page = self.pages[self.pageIndex]
	if not self:IsPageComplete() then
		self.shown = #page
		Ui.SetText(self.text, page)
		return
	end

	if self.pageIndex < #self.pages then
		self:ShowPage(self.pageIndex + 1)
	else
		Game.Pop()
	end
end

function DialogueState:Update(dt)
	if not self:IsPageComplete() then
		self.shown = self.shown + CharsPerSecond * dt
		local page = self.pages[self.pageIndex]
		Ui.SetText(self.text, string.sub(page, 1, math.floor(self.shown)))
	end

	self.promptTime = self.promptTime + dt
	local bShowPrompt = self:IsPageComplete() and math.floor(self.promptTime / PromptBlinkTime) % 2 == 0
	self.prompt:getComponent(TextComponent).bHidden = not bShowPrompt
end

function DialogueState:HandleInputs()
	if Input.Pressed("confirm") then
		self:Advance()
	end
end 

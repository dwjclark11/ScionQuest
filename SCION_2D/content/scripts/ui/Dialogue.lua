--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Dialogue = {}

local BoxMargin <const> = 24
local BoxHeight <const> = 120
local TextPadding <const> = 16
local CharsPerSecond <const> = 45
local PromptBlinkTime <const> = 0.4

Dialogue.bOpen = false
Dialogue.parts = {}

function Dialogue.IsOpen()
	return Dialogue.bOpen
end

function Dialogue.Open(pages, onClose)
	if Dialogue.bOpen then
		return
	end

	if type(pages) == "string" then
		pages = { pages }
	end

	local width = S2D_WindowWidth() - BoxMargin * 2
	local top = S2D_WindowHeight() - BoxHeight - BoxMargin
	Dialogue.pages = pages
	Dialogue.pageIndex = 1
	Dialogue.onClose = onClose
	Dialogue.bOpen = true
	Dialogue.bJustOpened = true
	Dialogue.parts = Ui.CreateBox(BoxMargin, top, width, BoxHeight)
	Dialogue.text = Ui.CreateText("", BoxMargin + TextPadding, top + TextPadding, 255, 255, 255, width - TextPadding * 2)
	Dialogue.prompt = Ui.CreateText("v", BoxMargin + width - 32, top + BoxHeight - 32, 255, 220, 90)
	Dialogue.parts[#Dialogue.parts + 1] = Dialogue.prompt
	Dialogue.parts[#Dialogue.parts + 1] = Dialogue.text
	Dialogue.ShowPage(1)
end

function Dialogue.ShowPage(index)
	Dialogue.pageIndex = index
	Dialogue.shown = 0
	Dialogue.promptTime = 0
	Ui.SetText(Dialogue.text, "")
end

function Dialogue.Close()
	Ui.Destroy(Dialogue.parts)
	Dialogue.parts = {}
	Dialogue.bOpen = false
	local onClose = Dialogue.onClose
	Dialogue.onClose = nil
	if onClose then
		onClose()
	end
end

function Dialogue.IsPageComplete()
	return Dialogue.shown >= #Dialogue.pages[Dialogue.pageIndex]
end

function Dialogue.Advance()
	local page = Dialogue.pages[Dialogue.pageIndex]
	if not Dialogue.IsPageComplete() then
		Dialogue.shown = #page
		Ui.SetText(Dialogue.text, page)
		return
	end

	if Dialogue.pageIndex < #Dialogue.pages then
		Dialogue.ShowPage(Dialogue.pageIndex + 1)
	else
		Dialogue.Close()
	end
end

function Dialogue.Update(dt)
	if not Dialogue.bOpen then
		return
	end

	if Dialogue.bJustOpened then
		Dialogue.bJustOpened = false
		return
	end

	if not Dialogue.IsPageComplete() then
		Dialogue.shown = Dialogue.shown + CharsPerSecond * dt
		local page = Dialogue.pages[Dialogue.pageIndex]
		Ui.SetText(Dialogue.text, string.sub(page, 1, math.floor(Dialogue.shown)))
	end

	Dialogue.promptTime = Dialogue.promptTime + dt
	local bShowPrompt = Dialogue.IsPageComplete() and math.floor(Dialogue.promptTime / PromptBlinkTime) % 2 == 0
	Dialogue.prompt:getComponent(TextComponent).bHidden = not bShowPrompt

	if Input.Pressed("confirm") then
		Dialogue.Advance()
	end
end

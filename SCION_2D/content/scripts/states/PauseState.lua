--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
PauseState = S2D_Class("PauseState")

function PauseState:Init(params)
	self.bDestroyed = false
	self.phase = "opening"
	self.time = 0
	self.shift = 0
	self.offset = 0
	self.state = StateUtils.Create("pause", self)
end

function PauseState:GetState()
	return self.state
end

function PauseState:CreateEntries()
	return
	{
		{ label = "Resume", Run = function() self:Close() end },
		{ label = "Items", Run = function() self:OpenItems() end },
		{ label = "Save", Run = function() Game.SaveGame() end },
		{ label = "Restart room", Run = function() self:Restart() end },
	}
end

function PauseState:OnEnter()
	self.dim = Game.CreateDim()
	self.title = Ui.CreateText("PAUSED", 280, 70, 255, 255, 255)
	Menu.Open(self:CreateEntries())
	self.slide = Slide:Create()
	self.slide:Add(self.title)
	self.slide:AddAll(Menu.parts)
	self.hidden = -(Menu.bottom + 8)
	self.offset = self.hidden
	self:Place()
end

function PauseState:OnExit()
	self:Destroy()
end

function PauseState:Destroy()
	if self.bDestroyed then
		return
	end

	self.bDestroyed = true
	self.dim:destroy()
	self.title:destroy()
	Menu.Close()
end

function PauseState:Place()
	self.slide:SetOffset(self.shift, self.offset)
end

function PauseState:SetShift(shift)
	self.shift = shift
	self:Place()
end

function PauseState:OpenItems()
	Game.Push(ItemMenuState:Create({ pause = self }))
end

function PauseState:Update(dt)
	if self.phase ~= "opening" and self.phase ~= "closing" then
		return
	end

	self.time = self.time + dt
	local t = math.min(1, self.time / Slide.Time)
	if self.phase == "opening" then
		self.offset = self.hidden * (1 - Slide.Eases.Out(t))
		if t >= 1 then
			self.phase = "open"
		end
	else
		self.offset = self.hidden * Slide.Eases.In(t)
		if t >= 1 then
			self.phase = "closed"
			Game.Pop()
		end
	end
	self:Place()
end

function PauseState:Close()
	if self.phase == "open" then
		self.phase = "closing"
		self.time = 0
	end
end

function PauseState:Restart()
	self:Destroy()
	Game.Respawn()
	Game.Pop()
end

function PauseState:HandleInputs()
	if self.phase ~= "open" then
		return
	end

	if Input.Pressed("pause") then
		self:Close()
		return
	end

	Menu.HandleInput()
end

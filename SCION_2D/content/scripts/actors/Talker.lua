--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Talker = S2D_Class("Talker", Actor)

local function ElderLines()
	if Inventory.keys > 0 then
		return { "You found a key!", "There is a locked door to the east.", "Use the attack button on it." }
	end

	return { "Chests hold keys, hearts and more.", "Stand in front of one and press attack." }
end

local function BombSignLines()
	if Inventory.bombs > 0 then
		return { "Cracked walls hide secrets.", "You have bombs. Drop one and step back." }
	end

	return { "Cracked walls hide secrets.", "Find some bombs first." }
end

Talker.Kinds =
{
	SignWelcome = { column = 0, row = 1, lines = { "Welcome to the village.", "Mind the slimes, they bite." } },
	SignBomb = { column = 1, row = 1, lines = BombSignLines },
	Elder = { column = 7, row = 2, lines = ElderLines },
	Merchant = { column = 4, row = 2, lines = { "Welcome!", "Everything here is for sale.", "Stand in front of an item and press attack." } },
}

function Talker:Init(params)
	params = params or {}
	Actor.Init(self, { entity = params.entity, team = "none" })
	self.kind = params.kind
	self.def = Talker.Kinds[self.kind]
	self.bInteractable = true
	ActorUtils.SetFrame(self.entity, self.def.column, self.def.row)
end

function Talker:GetLines()
	local lines = self.def.lines
	if type(lines) == "function" then
		return lines()
	end

	return lines
end

function Talker:OnInteract(player)
	DialogueState.Open(self:GetLines())
	return true
end

for kind in pairs(Talker.Kinds) do
	World.RegisterFactory(kind, function(entity)
		return Talker:Create({ entity = entity, kind = kind })
	end)
end 

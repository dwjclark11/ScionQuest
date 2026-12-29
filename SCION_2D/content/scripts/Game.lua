--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Game = {}

Game.bFrozen = false

function Game.IsFrozen()
	return Dialogue.IsOpen() or Room.IsScrolling()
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

function Game.Update(dt)
	Game.ApplyFreeze()
end


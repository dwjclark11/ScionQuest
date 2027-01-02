--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
StateUtils = {}

StateUtils.Create = function(name, owner)
	local state = State(name)
	state:setVariableTable(owner)
	state:setOnEnter(function() if owner.OnEnter then owner:OnEnter() end end)
	state:setOnExit(function() if owner.OnExit then owner:OnExit() end end)
	state:setOnUpdate(function(dt) if owner.Update then owner:Update(dt) end end)
	state:setHandleInputs(function() if owner.HandleInputs then owner:HandleInputs() end end)
	return state
end


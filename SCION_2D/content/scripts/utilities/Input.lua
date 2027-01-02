-- Copyright @ Jadeite Games Studios 2026 All Rights Reserved
Input = {}

-- Map of various actions to keys
local KEY_MAP <const> = 
{
	up		= { KEY_W, KEY_UP },
	down	= { KEY_S, KEY_DOWN },
	left	= { KEY_A, KEY_LEFT },
	right	= { KEY_D, KEY_RIGHT },
	attack	= { KEY_SPACE, KEY_J },
	item	= { KEY_I, KEY_K },
	confirm = { KEY_SPACE },
	pause	= { KEY_BACKSPACE },
	back	= { KEY_BACKSPACE },
	-- Add more key bindings for different actions
}

local BUTTON_MAP <const> = 
{
	up		= { DPAD_UP },
	down	= { DPAD_DOWN },
	left	= { DPAD_LEFT },
	right	= { DPAD_RIGHT },
	attack	= { GP_BTN_A },
	item	= { GP_BTN_X },
	confirm = { GP_BTN_A },
	pause	= { GP_BTN_START },
	back	= { GP_BTN_B },
}

local STICK_THRESHOLD <const> = 16000

local gamepadIndex = nil
local previousStick = { up = false, down = false, left = false, right = false }
local currentStick = { up = false, down = false, left = false, right = false }

local function FindGamepad()
	if not Gamepad or not Gamepad.anyConnected() then
		return nil
	end

	for index = 0, 3 do
		if Gamepad.connected(index) then
			return index
		end
	end

	return nil
end

function Input.Poll()
	gamepadIndex = FindGamepad()

	-- We can determine if any stick is pressed and get the direction based on the position
	for direction, _ in pairs(currentStick) do
		previousStick[direction] = currentStick[direction]
		currentStick[direction] = false
	end
	
	if gamepadIndex then
		local axisX = Gamepad.getAxisPosition(gamepadIndex, AXIS_X1)
		local axisY = Gamepad.getAxisPosition(gamepadIndex, AXIS_Y1)
		currentStick.left = axisX < -STICK_THRESHOLD
		currentStick.right = axisX > STICK_THRESHOLD
		currentStick.up = axisY < -STICK_THRESHOLD
		currentStick.down = axisY > STICK_THRESHOLD
	end
end

function Input.Held(action)
	for _, key in ipairs(KEY_MAP[action]) do
		if Keyboard.pressed(key) then
			return true
		end
	end

	if gamepadIndex then
		for _, button in ipairs(BUTTON_MAP[action]) do
			if Gamepad.pressed(gamepadIndex, button) then
				return true
			end
		end
	end

	return currentStick[action] == true
end

function Input.Pressed(action)
	for _, key in ipairs(KEY_MAP[action]) do
		if Keyboard.justPressed(key) then
			return true
		end
	end

	if gamepadIndex then
		for _, button in ipairs(BUTTON_MAP[action]) do
			if Gamepad.justPressed(gamepadIndex, button) then
				return true
			end
		end
	end


	return currentStick[action] == true and previousStick[action] == false
end

function Input.Released(action)
	for _, key in ipairs(KEY_MAP[action]) do
		if Keyboard.justReleased(key) then
			return true
		end
	end

	if gamepadIndex then
		for _, button in ipairs(BUTTON_MAP[action]) do
			if Gamepad.justReleased(gamepadIndex, button) then
				return true
			end
		end
	end

	return currentStick[action] == false and previousStick[action] == true
end

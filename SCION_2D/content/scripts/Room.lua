--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Room = {}

Room.Width = 256
Room.Height = 176
Room.Scale = 2.0
Room.Columns = 1
Room.Rows = 1
Room.CoverLayer = 3
Room.ScreenLeft = (S2D_WindowWidth() - Room.Width * Room.Scale) * 0.5
Room.ScreenTop = S2D_WindowHeight() - Room.Height * Room.Scale
Room.ScrollDuration = 0.55
Room.WalkFramesPerSecond = 10

Room.column = 0
Room.row = 0
Room.camera = { x = 0, y = 0 }
Room.scroll = nil

function Room.RoomOf(positionX, positionY)
	local column = math.floor(positionX / Room.Width)
	local row = math.floor(positionY / Room.Height)
	return math.max(0, math.min(Room.Columns - 1, column)), math.max(0, math.min(Room.Rows - 1, row))
end

function Room.CameraFor(column, row)
	return column * Room.Width - Room.ScreenLeft / Room.Scale, row * Room.Height - Room.ScreenTop / Room.Scale
end

function Room.SetCamera(positionX, positionY)
	Room.camera.x = positionX
	Room.camera.y = positionY
	Camera.setScale(Room.Scale)
	Camera.setPosition(vec2(positionX, positionY))
end

function Room.SetView(column, row)
	Room.column = column
	Room.row = row
	Room.SetCamera(Room.CameraFor(column, row))
end

function Room.ConfigureFromScene()
    local canvas = SceneManager.getCanvas()
    Room.Columns = math.max(1, math.floor(canvas.width / Room.Width))
    Room.Rows = math.max(1, math.floor(canvas.height / Room.Height))
    if canvas.width % Room.Width ~= 0 or canvas.height % Room.Height ~= 0 then
        S2D_log("Scene canvas is not a whole number of rooms")
    end
end

function Room.CreateCover(x, y, width, height)
	local entity = ActorUtils.CreateUISprite("px", 4, 4, 0, 0, Room.CoverLayer, x, y, 1)
	entity:getComponent(Transform).scale = vec2(width / 4, height / 4)
	ActorUtils.SetTint(entity, 0, 0, 0, 255)
end

function Room.BuildCover()
	local viewWidth = Room.Width * Room.Scale
	local viewHeight = Room.Height * Room.Scale
	local rightEdge = Room.ScreenLeft + viewWidth
	Room.CreateCover(0, 0, S2D_WindowWidth(), Room.ScreenTop)
	Room.CreateCover(0, Room.ScreenTop, Room.ScreenLeft, viewHeight)
	Room.CreateCover(rightEdge, Room.ScreenTop, S2D_WindowWidth() - rightEdge, viewHeight)
end


function Room.Start(player)
	Room.ConfigureFromScene()
	Room.BuildCover()
	local x, y = player:GetCenter()
	Room.SetView(Room.RoomOf(x, y))
end

function Room.Contains(column, row, positionX, positionY)
	local roomColumn, roomRow = Room.RoomOf(positionX, positionY)
	return roomColumn == column and roomRow == row
end

function Room.IsActive(actor)
	if actor.bAlwaysActive then
		return true
	end

	local x, y = actor:GetCenter()
	return Room.Contains(Room.column, Room.row, x, y)
end

function Room.ExitRoom()
	for _, actor in ipairs(World.actors) do
		if actor.bTransient then
			World.Remove(actor)
		elseif Room.IsActive(actor) then
			actor:OnRoomExit()
		end
	end
end

function Room.IsScrolling()
	return Room.scroll ~= nil
end

local function Sign(value)
	if value > 0 then
		return 1
	elseif value < 0 then
		return -1
	end
	return 0
end

function Room.BeginScroll(column, row)
	World.StopBodies()
	Room.ExitRoom()
	local targetX, targetY = Room.CameraFor(column, row)
	Room.scroll =
	{
		fromX = Room.camera.x, fromY = Room.camera.y,
		toX = targetX, toY = targetY,
		directionX = Sign(column - Room.column), directionY = Sign(row - Room.row),
		column = column, row = row,
		time = 0,
	}
end

function Room.UpdateScroll(dt)
	local scroll = Room.scroll
	local player = gPlayer
	scroll.time = scroll.time + dt
	local progress = math.min(1, scroll.time / Room.ScrollDuration)
	Room.SetCamera(
		scroll.fromX + (scroll.toX - scroll.fromX) * progress,
		scroll.fromY + (scroll.toY - scroll.fromY) * progress
	)

	ActorUtils.MoveActor(
		player.entity, scroll.directionX * player.speed * dt, scroll.directionY * player.speed * dt
	)
	local frame = math.floor(scroll.time * Room.WalkFramesPerSecond) % 4
	ActorUtils.SetFrame(player.entity, frame, Player.FACING_ROWS[player.facing])

	if progress >= 1 then
		ActorUtils.StopActor(player.entity)
		ActorUtils.SetFrame(player.entity, 0, Player.FACING_ROWS[player.facing])
		Room.column = scroll.column
		Room.row = scroll.row
		Room.scroll = nil
	end
end

function Room.Update(dt)
	if Room.scroll then
		Room.UpdateScroll(dt)
		return
	end

	local x, y = gPlayer:GetCenter()
	local column, row = Room.RoomOf(x, y)
	if column ~= Room.column or row ~= Room.row then
		Room.BeginScroll(column, row)
	end
end

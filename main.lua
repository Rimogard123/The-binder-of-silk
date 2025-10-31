require"globals"
require"room"
local lib = require"lib.lib"
local camera = require"lib.camera"
local cam = camera()

function love.load()
    --DEBUGGING
    math.randomseed(os.time())
    Game.level.size = {10, 10}
    --

    generateRooms()
    local mt = Game.level.grid
    local start = Game.level.startRoom
    local playertest = {
        x = mt[start[1]][start[2]].x,
        y = mt[start[1]][start[2]].y,
        speed = 1200,
    }
    Player = playertest
    radius = 50
    print(start[1], start[2])
    print(Player.x, Player.y)
    --print(mt[Game.level.startRoom[1]][Game.level.startRoom[2]].x, mt[Game.level.startRoom[1]][Game.level.startRoom[2]].y)
end

--====--
-- TODo; Use boundZone parameter and always clamp player x and y to that
-- -level.size being interpreted as x, y instead of y, x in various parts of generation
-- -

function love.update(dt)
    movePlayer(dt)
    getActiveRoom(Player.x, Player.y)
    cam:lookAt(lib.lerp(cam.x, Game.level.activeRoom.x, 0.3), lib.lerp(cam.y, Game.level.activeRoom.y, 0.3))
    --cam:lookAt(Player.x, Player.y)
end

function love.draw()
    cam:attach()
    drawRooms()
    love.graphics.circle("fill", Player.x, Player.y, radius)
    cam:detach()

    drawMap("debug")
end

function love.keypressed(key)
    if key == "escape" then
        love.event.quit()
    end
    if key == "r" then
        Game.level.activeRoom = {}
        Game.level.validRooms = {}
        Game.level.shopRoom = {}
        Game.level.bossRoom = {}
        Game.level.sortedRooms = {
            R = {},
            S = {},
            B = {}
        }
        Game.level.visible = {}
        generateRooms()
        Player.x = Game.level.activeRoom.x
        Player.y = Game.level.activeRoom.y
    end
end

function movePlayer(dt)
    local dx, dy = 0, 0
	if love.keyboard.isDown("w") or love.keyboard.isDown("up") then dy = dy - 1 end
	if love.keyboard.isDown("s") or love.keyboard.isDown("down") then dy = dy + 1 end
	if love.keyboard.isDown("a") or love.keyboard.isDown("left") then dx = dx - 1 end
	if love.keyboard.isDown("d") or love.keyboard.isDown("right") then dx = dx + 1 end
	if dx ~= 0 and dy ~= 0 then
		dx = dx * 0.7071
		dy = dy * 0.7071
	end
    Player.x = lib.clamp(Player.x + (Player.speed * dx) *dt, Game.level.boundZone.p1[1], Game.level.boundZone.p2[1])
    Player.y = lib.clamp(Player.y + (Player.speed * dy) *dt, Game.level.boundZone.p1[2], Game.level.boundZone.p2[2])
    --print(Player.x, Player.y)
end
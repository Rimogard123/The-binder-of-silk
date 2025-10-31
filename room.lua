require"globals"
local mat2 = require"lib.mat2"

local room = {}
room.__index = room

local template = love.graphics.newImage("gfx/roomtemplate.png")
local types = {"R", "S", "B"}
local gfx = {
    ["R"] = love.graphics.newImage("gfx/room.png"),
    ["S"] = love.graphics.newImage("gfx/shop.png"),
    ["B"] = love.graphics.newImage("gfx/boss.png")
}
local offset = {template:getWidth(), template:getHeight()}

function room:new(type, index)

    local obj = {
        type = type,
        index = index,
        gfx = gfx[type],
        x = (index[2] - 1) * offset[1],
        y = (index[1] - 1) * offset[2],
        genChecked = false,
        isValid = false,
        active = false,
        seen = false
    }
    setmetatable(obj, room)
    Game.level.grid[index[1]][index[2]] = obj
    return obj
end

-- Ordered procedures to generate map
-- Fill grid with random options (could at some point use a nicer method)
function generateRooms()
    for row = 1, Game.level.size[1] do
        Game.level.grid[row] = {}
        for col = 1, Game.level.size[2] do
            local choice = types[math.random(1, #types)]
            local newRoom = room:new(choice, {row, col})

            table.insert(Game.level.sortedRooms[choice], newRoom)
            print(("Room[%d,%d] at x=%.1f, y=%.1f"):format(row, col, Game.level.grid[row][col].x, Game.level.grid[row][col].y))
        end
    end
    --Print to console
    --printMap()

    --Relevant coords to clamp player pos
    --Need changed to either be poly(not good) or individual room bounds(insanely better and can simulate doors)
    Game.level.boundZone = {
        p1 = {Game.level.grid[1][1].x - offset[1]/2, Game.level.grid[1][1].y - offset[2]/2},
        p2 = {Game.level.grid[#Game.level.grid][#Game.level.grid[#Game.level.grid]].x + offset[1]/2, Game.level.grid[#Game.level.grid][#Game.level.grid[#Game.level.grid]].y + offset[2]/2}
    }

    -- Shop layer
    decideShop()
    -- Boss layer
    decideBoss()

    -- Decides non-nil square at which to spawn player
    decideStart()
    -- Rpeatedly cycles through adjacent rooms starting from the startpos to generate a possible path for the player
    bfsSpecialRooms(Game.level.grid, Game.level.startRoom)

    --Experimental
    --createPaths(Game.level.startRoom)
    --cullExcess()

    --Printing/Debugging
    printMap()
end

function decideShop()
    local list = Game.level.sortedRooms.S
    if #list == 0 then return end
    local chosen = list[math.random(1, #list)]
    Game.level.shopRoom = chosen
    for i = 1, #list do
        local index = list[i].index
        if list[i] ~= chosen then
            Game.level.grid[index[1]][index[2]] = nil
        end
    end
end
function decideShopNEW()

end

function decideBoss()
    local list = Game.level.sortedRooms.B
    if #list == 0 then return end
    local chosen = list[math.random(1, #list)]
    Game.level.bossRoom = chosen
    for i = 1, #list do
        local index = list[i].index
        if list[i] ~= chosen then
            Game.level.grid[index[1]][index[2]] = nil
        end
    end
end
function decideBossNEW()
    
end

function decideStart()
    local chosen
    local list = Game.level.sortedRooms.R
    local chosen = list[math.random(1, #list)]
    if #list == 0 then return end
    Game.level.startRoom = {chosen.index[1], chosen.index[2]}
    Game.level.activeRoom = chosen
    Game.level.activeRoom.active = true
end

function bfsSpecialRooms(mt)
    local touchingBoss
    local touchingShop
    local queue = {}

    Game.level.activeRoom.genChecked = true
    table.insert(queue, Game.level.activeRoom)

    while #queue > 0 and not touchingBoss and not touchingShop do
        local curIndex = table.remove(queue, 1) -- pop front (BFS)
        if not curIndex then break end

        curIndex.genChecked = true
        local adj = {mat2.getAdjacent(mt, curIndex.index)}
        for _, room in ipairs(adj) do
            if room and not room.genChecked then
                room.genChecked = true
                room.isValid = true
                table.insert(Game.level.validRooms, room)
                table.insert(queue, room)

                if room.type == "B" then touchingBoss = true end
                if room.type == "S" then touchingShop = true end
            end
        end
    end
end
function createPaths(start)
    local boss = Game.level.bossRoom.index
    local distBoss = {boss[1] - start[1], boss[2] - start[2]}
    --row
    for i = 1, distBoss[1] do
        Game.level.grid[start[2]][i] = room:new("R", {start[2], i})
        Game.level.grid[start[2]][i].genChecked = true
        Game.level.grid[start[2]][i].isValid = true
    end
    --col
    for i = 1, distBoss[2] do
        Game.level.grid[i][start[1]] = room:new("R", {start[1], i})
        Game.level.grid[i][start[1]].genChecked = true
        Game.level.grid[i][start[1]].isValid = true
    end

    local shop = Game.level.shopRoom.index
    local distShop = {boss[1] -start[1], shop[2] - start[2]}
    --row
    for i = 1, distShop[1] do
        Game.level.grid[start[2]][i] = room:new("R", {start[2], i})
        Game.level.grid[start[2]][i].genChecked = true
        Game.level.grid[start[2]][i].isValid = true
    end
    --col
    for i = 1, distShop[2] do
        Game.level.grid[i][start[1]] = room:new("R", {start[1], i})
        Game.level.grid[i][start[1]].genChecked = true
        Game.level.grid[i][start[1]].isValid = true
    end
end
function cullExcess()
    for row, v in pairs(Game.level.grid) do
        for col, v in pairs(Game.level.grid[row]) do
            if v and not v.genChecked and v.isValid then
                Game.level.grid[row][col] = nil
            end
        end
    end
end
-- End of map generation

function getActiveRoom(x, y)
    for row, v in pairs(Game.level.grid) do
        for col, room in pairs(Game.level.grid[row]) do
            if x >= room.x - offset[1]/2 and x <= room.x + offset[1]/2
            and y >= room.y - offset[2]/2 and y <= room.y + offset[2]/2 then
                Game.level.activeRoom = Game.level.grid[row][col]
            end
        end
    end
    checkAdjecentRooms(Game.level.activeRoom)
end
function checkAdjecentRooms(room)
    room:seenRoom()
    local adj = {mat2.getAdjacent(Game.level.grid, room.index)}
    for _, v in pairs(adj) do
        v:seenRoom()
    end
end
-- Replace with coroutine in near future(maybe)
function room:seenRoom()
    if self ~= nil and self.seen then return end
    self.seen = true
    table.insert(Game.level.visible, self)
end

--To be replaced by state machine and load active and adjacent only
function drawRooms()
    for row, v in pairs(Game.level.grid) do
        for col, room in pairs(Game.level.grid[row]) do
            love.graphics.draw(gfx[room.type],
            room.x, room.y,
            0, 1, 1,
            gfx[room.type]:getWidth()/2, gfx[room.type]:getHeight()/2
        )
        end
    end
end
-- For debugging and ingame map
function printMap()
    for row, v in pairs(Game.level.grid) do
        local text = ""
        for col, v in pairs(Game.level.grid[row]) do
            text = text..v.type
        end
        print(text)
    end
end
function drawMap(mode)
    if mode == "debug" then
        for row, v in pairs(Game.level.grid) do
            for col, room in pairs(Game.level.grid[row]) do
                if room.seen then
                    if room == Game.level.activeRoom then
                        love.graphics.setColor(0.2, 0.2, 0.2, 1)
                        love.graphics.draw(room.gfx, (MapOffset[1] * room.index[2]), (MapOffset[2] * room.index[1]), 0, 0.065, 0.065)
                        love.graphics.setColor(1, 1, 1, 1)
                    else
                        love.graphics.setColor(0.7, 0.7, 0.7, 0.75)
                        love.graphics.draw(room.gfx, (MapOffset[1] * room.index[2]), (MapOffset[2] * room.index[1]), 0, 0.065, 0.065)
                        love.graphics.setColor(1, 1, 1, 1)
                    end
                else
                    --love.graphics.setColor(0,0,0, 0.65)
                    love.graphics.setColor(1, 1, 1, 0.75)
                    love.graphics.draw(room.gfx, (MapOffset[1] * room.index[2]), (MapOffset[2] * room.index[1]), 0, 0.065, 0.065)
                    love.graphics.setColor(1, 1, 1, 1)
                end
            end
        end
    elseif mode == "normal" then
        for i, room in pairs(Game.level.visible) do
            love.graphics.setColor(0.65, 0.65, 0.65, 0.75)
            love.graphics.draw(room.gfx, (MapOffset[1] * room.index[2]), (MapOffset[2] * room.index[1]), 0, 0.065, 0.065)
            love.graphics.setColor(1, 1, 1, 1)
        end
    else return end
end


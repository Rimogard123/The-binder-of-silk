
windowX, windowY = love.graphics.getDimensions()
--240, 135 --1080p/8
MapOffset = {
    windowX/16,
    windowY/16
}
-- User = {
--     uuid = "fbc2e2e6-deed-4442-b5fd-deebc75ec534",
--     username = "Guy",
--     progression = {}
-- }
Game = {
    window = {windowX, windowY},
    level = {
        size = {8, 8}, -- y,x size of map in rooms
        boundZone = {}, -- For player position clamp
        validRooms = {}, -- unused
        sortedRooms = {
            R = {},
            S = {},
            B = {}
        },
        startRoom = {}, -- Grid index y,x
        bossRoom = {}, -- Room object
        shopRoom = {}, -- Room object
        activeRoom = {}, -- Room object
        visible = {}, -- Revealed room objects 
        grid = {} -- Current room layout
    }
}
Player = {}

-- function setGlobals()

-- end
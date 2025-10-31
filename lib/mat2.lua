local mat2 = {}

mat2.getAdjacent = function(mt, i)
    local row, col = i[1], i[2]

    local up    = mt[row - 1] and mt[row - 1][col] or nil
    local down  = mt[row + 1] and mt[row + 1][col] or nil
    local left  = mt[row] and mt[row][col - 1] or nil
    local right = mt[row] and mt[row][col + 1] or nil

    return up, down, left, right
end

return mat2
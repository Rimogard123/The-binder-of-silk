local lib = {}

lib.distance = function(x1, y1, x2, y2)
    local dx = x2 - x1
    local dy = y2 - y1
    return math.sqrt(dx * dx + dy * dy)
end

lib.lerp = function(A, B, t)
	return A + (B - A) * t
end

lib.randomFloat = function(min, max, precision)
    local scale = 10 ^ precision
    return math.floor((min + math.random() * (max - min)) * scale + 0.5) / scale
end

lib.clamp = function(value, min, max)
    if value > max then
        return max
    elseif value < min then
        return min
    else
        return value
    end
end

return lib
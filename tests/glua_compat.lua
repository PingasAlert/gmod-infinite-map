-- Host Lua differences for the standalone tests. Keep module globals in
-- their fixture's environment, including on LuaJIT's Lua 5.1 API.
local compat = {unpack = table.unpack or unpack}

function compat.compile(source, name, env)
    return load(source, name, "t", env or _G)
end

if jit then
    compat.band = require("bit").band
    local single = require("ffi").new("float[1]")
    function compat.float32(x)
        single[0] = x
        return single[0]
    end
else
    -- Keep the 5.3+ bitwise operator out of LuaJIT's parser.
    compat.band = assert(load("return function(a,b) return a & b end"))()
    function compat.float32(x)
        return (string.unpack("f", string.pack("f", x)))
    end
end

return compat

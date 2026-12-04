-- @desc Do duong goi doi skin: theo doi method nhan vat/AccountManager va goi tin gui Host (toggle bang F5)

local KEY = "_probe_skin_restore"

-- Chay lai = go bo tat ca wrapper
if _G[KEY] then
    for _, r in ipairs(_G[KEY]) do pcall(r) end
    _G[KEY] = nil
    ShowGameTipsWithoutFilter("#cff4444Da go probe")
    return "OFF"
end

if not (CurMainPlayer and ClientCurGame and ClientCurGame:isInGame()) then
    return "Chua vao phong"
end

local restores, wrapped = {}, {}

local function plog(...)
    local t = {}
    for i = 1, select("#", ...) do t[i] = tostring((select(i, ...))) end
    local s = table.concat(t, " ")
    print(s)
    pcall(ShowGameTipsWithoutFilter, "#cffff00" .. s, 6)
end

-- Boc ham tbl[name] (tim ca trong chuoi metatable cua tolua) de log moi lan goi
local function wrap(tbl, name, label)
    local holder = tbl
    local depth = 0
    while holder and depth < 8 do
        if type(rawget(holder, name)) == "function" then break end
        holder = getmetatable(holder)
        if type(holder) ~= "table" then holder = nil end
        depth = depth + 1
    end
    if not holder then return end
    local orig = rawget(holder, name)
    holder[name] = function(...)
        local n = select("#", ...)
        local t = {}
        for i = 1, n do t[i] = tostring((select(i, ...))) end
        plog("[" .. label .. "]", name, table.concat(t, ", "))
        return orig(...)
    end
    restores[#restores + 1] = function() holder[name] = orig end
    wrapped[#wrapped + 1] = label .. "." .. name
end

-- 1) Nhan vat chinh va ActorBody (userdata tolua -> metatable chua method)
local mt = getmetatable(CurMainPlayer)
if mt then
    for _, n in ipairs({ "changePlayerModel", "GMChangeSkin", "setCustomModel", "restoreSkin",
                         "shapeShift", "tryShapeShift" }) do
        wrap(mt, n, "Player")
    end
end
local okb, body = pcall(function() return CurMainPlayer:getBody() end)
if okb and body then
    local bmt = getmetatable(body)
    if bmt then
        for _, n in ipairs({ "GMChangeSkin", "equipAvatarSkin", "setBodyColor" }) do
            wrap(bmt, n, "Body")
        end
    end
end

-- 2) AccountManager (Lua wrapper): boc moi ham co chu skin/role/model/avatar
if type(AccountManager) == "table" then
    for k, v in pairs(AccountManager) do
        if type(k) == "string" and type(v) == "function" then
            local lk = k:lower()
            if lk:find("skin") or lk:find("role") or lk:find("model") or lk:find("avatar") then
                wrap(AccountManager, k, "Account")
            end
        end
    end
end

-- 3) Goi tin gui len Host: chi log khi noi dung co skin/model/avatar
local function hasKeyword(...)
    for i = 1, select("#", ...) do
        local v = (select(i, ...))
        local s
        if type(v) == "table" then
            local ok, j = pcall(function() return JSON:encode(v) end)
            s = ok and j or ""
        else
            s = tostring(v)
        end
        s = s:lower()
        if s:find("skin") or s:find("model") or s:find("avatar") then return true end
    end
    return false
end

local function wrapSend(tbl, name, label)
    if type(tbl) ~= "table" or type(tbl[name]) ~= "function" then return end
    local orig = tbl[name]
    tbl[name] = function(...)
        if hasKeyword(...) then
            local t = {}
            for i = 1, select("#", ...) do
                local v = (select(i, ...))
                if type(v) == "table" then
                    local ok, j = pcall(function() return JSON:encode(v) end)
                    v = ok and j or tostring(v)
                end
                t[i] = tostring(v)
            end
            plog("[" .. label .. "]", name, table.concat(t, ", "))
        end
        return orig(...)
    end
    restores[#restores + 1] = function() tbl[name] = orig end
    wrapped[#wrapped + 1] = label .. "." .. name
end

wrapSend(ScriptSupportTask, "reportTaskToHost", "SST")
wrapSend(SandboxLuaMsg, "sendToHost", "SandboxLuaMsg")
wrapSend(SandboxMgr, "sendToHost", "SandboxMgr")

_G[KEY] = restores
plog("[Probe2] da boc:", table.concat(wrapped, ", "))
ShowGameTipsWithoutFilter("#c00ff88Probe duong goi skin: BAT. Hay doi skin bang UI.")
return "ON (" .. #wrapped .. " ham)"
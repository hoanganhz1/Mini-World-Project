local GameHallCacheManager = ClassEx("GameHallCacheManager")
local instance

function GameHallCacheManager:GetInst()
  if instance == nil then
    instance = ClassList.GameHallCacheManager.instance()
  end
  return instance
end

function GameHallCacheManager:Init()
  self.cache = {}
end

function GameHallCacheManager:SetData(token, key, value)
  if nil == token then
    return
  end
  if nil == value then
    value = key
    key = nil
  end
  local cache = self:_Get_Token_Cache(token)
  if key then
    cache[key] = value
  else
    getmetatable(cache).__nil_data__ = value
  end
end

function GameHallCacheManager:GetData(token, key)
  if nil == token then
    return
  end
  local cache = self:_Get_Token_Cache(token)
  if key then
    return cache[key]
  else
    return getmetatable(cache).__nil_data__
  end
end

function GameHallCacheManager:DelData(token, key)
  if nil == token then
    return
  end
  local cache = self:_Get_Token_Cache(token)
  if key then
    cache[key] = nil
  else
    getmetatable(cache).__nil_data__ = nil
  end
end

function GameHallCacheManager:_Get_Token_Cache(token)
  if token then
    if not self.cache[token] then
      local temp = {}
      local _skv
      setmetatable(temp, {__nil_data__ = nil})
      self.cache[token] = temp
    end
    return self.cache[token]
  else
    return {}
  end
end

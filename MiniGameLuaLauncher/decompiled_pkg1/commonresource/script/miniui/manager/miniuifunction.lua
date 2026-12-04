local MiniUIFunction = Class("MiniUIFunction")

function MiniUIFunction:Init()
  self.pool = {}
  self.index = 0
  self.extraData = {}
end

function MiniUIFunction:newCount()
  self.index = self.index + 1
  return self.index
end

function MiniUIFunction:setCallback(key, func, extraData)
  self.pool[key] = func
  if extraData then
    self.extraData[key] = extraData
  end
end

function MiniUIFunction:getCallback(key)
  return self.pool[key]
end

function MiniUIFunction:checkCallback(key)
  return self.pool[key] and true or false
end

function MiniUIFunction:clearCallback(key)
  if key then
    self.pool[key] = nil
    self.extraData[key] = nil
  end
end

function MiniUIFunction:runCallback(key, ...)
  local f = self.pool[key]
  if f then
    local ret = f(...)
    if self.extraData[key] and self.extraData[key] == "GList.itemProvider" and type(ret) ~= "string" then
      ret = ""
    end
    return ret
  end
end

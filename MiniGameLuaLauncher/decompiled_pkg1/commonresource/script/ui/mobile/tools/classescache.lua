local tostring = _G.tostring
local pairs = _G.pairs
local type = _G.type
local getmetatable = _G.getmetatable
local setmetatable = _G.setmetatable
local table = _G.table
getmetatable("").__add = function(a, b)
  local x, y
  if a ~= nil then
    if type(a) == "table" then
      if a.toString then
        x = a:toString()
      else
        x = table.tostring(a)
      end
    else
      x = tostring(a)
    end
  else
    x = "nil"
  end
  a = b
  y = x
  if a ~= nil then
    if type(a) == "table" then
      if a.toString then
        x = a:toString()
      else
        x = table.tostring(a)
      end
    else
      x = tostring(a)
    end
  else
    x = "nil"
  end
  return y .. x
end
local ClassesCache = {
  m_mClassArrayMap = {}
}
_G.ClassesCache = ClassesCache
local AbsRecycleClass = {
  m_szClassName = "AbsRecycleClass"
}

function AbsRecycleClass:recycle()
  local classArray = ClassesCache.m_mClassArrayMap[self.m_szClassName]
  if not classArray then
    classArray = {}
    ClassesCache.m_mClassArrayMap[self.m_szClassName] = classArray
  end
  classArray[#classArray + 1] = self
  return self
end

function AbsRecycleClass:onRecycle()
  print(self.m_szClassName .. "@" .. tostring(self) .. " has no implementation of onRecycle()")
  local keys = {}
  for k, v in pairs(self) do
    if type(v) ~= "function" then
      keys[#keys + 1] = k
    end
  end
  for i = 1, #keys do
    self[keys[i]] = nil
  end
  return self
end

function AbsRecycleClass:filterPrintMembers()
  return nil
end

function AbsRecycleClass:toString()
  local s = ""
  if self.m_szClassName then
    s = s .. self.m_szClassName .. "@" .. tostring(self) .. " = {\n"
  end
  local pairs = pairs
  local type = type
  local getmetatable = getmetatable
  local m = {}
  local class = self
  local filterPrintMembers = self:filterPrintMembers()
  for k, v in pairs(class) do
    if k ~= "__index" and type(v) ~= "function" and type(v) ~= "userdata" then
      if filterPrintMembers and filterPrintMembers[k] then
        s = s .. "    " .. k .. " = " .. tostring(v) .. ",\n"
      else
        s = s .. "    " .. k .. " = " + v .. ",\n"
      end
    end
  end
  s = s .. "},\n"
  class = getmetatable(class)
  if class then
    s = s .. "\n" + class
  end
  return s
end

function ClassesCache:__newRecycleClass(szClassName)
  local RecycleClass = {}
  szClassName = szClassName or "RecycleClass"
  AbsRecycleClass.__index = AbsRecycleClass
  RecycleClass.m_szClassName = szClassName
  setmetatable(RecycleClass, AbsRecycleClass)
  return RecycleClass
end

function ClassesCache:getCache(szClassName)
  if not szClassName then
    return nil
  end
  local class
  local classArray = self.m_mClassArrayMap[szClassName]
  if not classArray then
    classArray = {}
    self.m_mClassArrayMap[szClassName] = classArray
  end
  local length = #classArray
  if length <= 0 then
    return nil
  end
  class = table.remove(classArray, length)
  class:onRecycle()
  if class.m_szClassName == "RecycleClass" then
    print("warning: it is a class cache named \"RecycleClass\", perhaps some functions conflict.")
    assert(false)
  end
  return class
end

function ClassesCache:obtain(szClassName, clsParent)
  if not szClassName then
    print("warning: creating a class that has no names")
    assert(false)
    return {}, false
  end
  local class = self:getCache(szClassName)
  if class then
    return class, true
  end
  class = self:__newRecycleClass(szClassName)
  class.m_szClassName = szClassName
  if clsParent then
    clsParent.__index = clsParent
    self:insertSuperClass(class, clsParent)
    class:onRecycle()
  end
  return class, false
end

function ClassesCache:insertSuperClass(childClass, parentClass)
  if not parentClass then
    return
  end
  local getmetatable = _G.getmetatable
  if getmetatable(childClass) then
    local childSuperClass = getmetatable(childClass)
    if childSuperClass == parentClass then
      childClass.super = parentClass
      parentClass.__index = parentClass
      setmetatable(childClass, parentClass)
      return
    end
    local parentSuperClass = parentClass
    while getmetatable(parentSuperClass) do
      parentSuperClass = getmetatable(parentSuperClass)
    end
    if parentSuperClass ~= childSuperClass then
      parentSuperClass.super = childSuperClass
      childSuperClass.__index = childSuperClass
      setmetatable(parentSuperClass, childSuperClass)
    end
  end
  childClass.super = parentClass
  parentClass.__index = parentClass
  setmetatable(childClass, parentClass)
end

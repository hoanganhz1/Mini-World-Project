ClassList = {}

function Class(className, super)
  local curClass = {}
  curClass.className = className
  curClass.type = "class"
  curClass.super = super
  if GetClientInfo():isPC() and GetClientInfo():GetAppId() == 999 then
    local _path = debug.getinfo(2, "S").source
    local __pre = string.sub(_path, 1, 4)
    if __pre == "@res" then
      _path = string.sub(_path, 2, -1)
    elseif __pre == "res/" then
    else
      _path = "res/" .. _path
    end
    CheckMiniUiLuaLoading(className, _path)
    curClass.___classPath___ = _path
  end
  
  local function getInstance(param)
    local instance = {}
    setmetatable(instance, {__index = curClass})
    
    local function create(tempClass, param)
      if tempClass.super then
        tempClass.super = tempClass.super.new(param)
        tempClass.super.className = className
        setmetatable(tempClass, {
          __index = tempClass.super
        })
        create(tempClass.super, param)
      end
      if tempClass.Init then
        tempClass:Init(param)
      end
    end
    
    create(curClass, param)
    return instance
  end
  
  function curClass.new(param)
    if curClass.GetInst then
      print("\229\141\149\228\190\139\231\177\187\228\184\141\232\131\189\233\128\154\232\191\135NEW\231\154\132\230\150\185\229\188\143\229\136\155\229\187\186")
      return nil
    end
    return getInstance(param)
  end
  
  function curClass.instance(param)
    return getInstance(param)
  end
  
  ClassList[curClass.className] = curClass
  return curClass
end

function ClassEx(className, super)
  local curClass = {}
  curClass.className = className
  curClass.type = "class"
  curClass.super = super
  if GetClientInfo():isPC() and GetClientInfo():GetAppId() == 999 then
    local _path = debug.getinfo(2, "S").source
    local __pre = string.sub(_path, 1, 4)
    if __pre == "@res" then
      _path = string.sub(_path, 2, -1)
    elseif __pre == "res/" then
    else
      _path = "res/" .. _path
    end
    CheckMiniUiLuaLoading(className, _path)
    curClass.___classPath___ = _path
  end
  
  local function getInstance(param)
    local instance = {}
    setmetatable(instance, {__index = curClass})
    
    local function create(tempClass, param)
      if tempClass.super then
        setmetatable(tempClass, {
          __index = tempClass.super
        })
        create(tempClass.super, param)
      end
      if tempClass.Init then
        tempClass.Init(instance, param)
      end
    end
    
    create(curClass, param)
    return instance
  end
  
  function curClass.new(param)
    if curClass.GetInst then
      print("\229\141\149\228\190\139\231\177\187\228\184\141\232\131\189\233\128\154\232\191\135NEW\231\154\132\230\150\185\229\188\143\229\136\155\229\187\186")
      return nil
    end
    return getInstance(param)
  end
  
  function curClass.instance(param)
    return getInstance(param)
  end
  
  ClassList[curClass.className] = curClass
  return curClass
end

function GetInst(name)
  if name == nil then
    MiniLog("======GetInst nil =======")
    return nil
  end
  if ClassList[name] == nil then
    return nil
  end
  return ClassList[name]:GetInst()
end

function CheckMiniUiLuaLoading(className, path)
  if _G.IsServerBuild then
    return
  end
  if CheckIsNewUi(path) and ClassList[className] and GetClientInfo():isPC() and LuaInterface:getApiId() == 999 and get_game_env() == 1 then
    local filepath = path
    if filepath ~= ClassList[className].___classPath___ then
      local tipstr = filepath .. "\228\184\173" .. className .. "\231\177\187\233\135\141\229\164\141"
      ShowGameTipsWithoutFilter(tipstr)
      MiniLog("\229\138\160\232\189\189 lua \230\151\182 " .. tipstr .. " oldpath: " .. ClassList[className].___classPath___)
    else
      local tipstr = filepath .. "\228\184\173" .. className .. "\231\177\187\233\135\141\229\164\141\229\138\160\232\189\189"
      ShowGameTipsWithoutFilter(tipstr)
      MiniLog("\229\138\160\232\189\189 lua \230\151\182 " .. tipstr)
    end
  end
end

function CheckIsNewUi(path)
  local pos = string.find(path, "/miniui/")
  return pos ~= nil
end

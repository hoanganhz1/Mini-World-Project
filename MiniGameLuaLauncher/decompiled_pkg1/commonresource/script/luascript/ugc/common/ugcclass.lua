UGCClassList = {}

function GetIsSubclass(cls, base)
  if cls and cls.super and base then
    if cls.super == base then
      return true
    elseif cls.super.super then
      return GetIsSubclass(cls.super, base)
    else
      return false
    end
  end
  return false
end

function UGCClass(className, super, defineMetTb, newMetTb)
  local curClass = {}
  curClass.__className_ = className
  curClass.super = super
  if GetClientInfo():isPC() and GetClientInfo():getApiId() == 999 then
    local _path = debug.getinfo(2, "S").source
    local __pre = string.sub(_path, 1, 4)
    if __pre == "@res" then
      _path = string.sub(_path, 2, -1)
    elseif __pre == "res/" then
    else
      _path = "res/" .. _path
    end
    curClass.___classPath___ = _path
  end
  
  local function getInstance(...)
    local instance = {}
    newMetTb = newMetTb or {}
    newMetTb.__index = curClass
    setmetatable(instance, newMetTb)
    
    local function create(tempClass, ...)
      if tempClass.super then
        setmetatable(tempClass, {
          __index = tempClass.super,
          __call = function(cls, ...)
            return getInstance(...)
          end
        })
        create(tempClass.super, ...)
      end
      local initFn = rawget(tempClass, "Init")
      if initFn then
        initFn(instance, ...)
      end
    end
    
    create(curClass, ...)
    return instance
  end
  
  function curClass.instance(...)
    return getInstance(...)
  end
  
  defineMetTb = defineMetTb or {}
  defineMetTb.__call = defineMetTb.__call or function(cls, ...)
    if curClass.GetInst then
      print("\229\141\149\228\190\139\231\177\187\228\184\141\232\131\189\233\128\154\232\191\135NEW\231\154\132\230\150\185\229\188\143\229\136\155\229\187\186")
      return nil
    end
    return getInstance(...)
  end
  setmetatable(curClass, defineMetTb)
  UGCClassList[className] = curClass
  return curClass
end

function UGCGetInst(name)
  if name == nil or UGCClassList[name] == nil then
    print("======GetInst--" .. name .. " is nil =======")
    return nil
  end
  return UGCClassList[name]:GetInst()
end

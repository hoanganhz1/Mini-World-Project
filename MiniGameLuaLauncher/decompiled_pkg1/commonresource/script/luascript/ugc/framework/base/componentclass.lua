ComponentClassList = {}
ComponentClassListDev = {}

function ComponentClass(name, tb, isDev)
  tb = tb or {}
  tb.__className_ = name
  if GetClientInfo():isPC() and GetClientInfo():getApiId() == 999 then
    local _path = debug.getinfo(2, "S").source
    tb.___classPath___ = _path
  end
  setmetatable(tb, {
    __call = function(cls, gameObj, defaulData, extraparam)
      local new = {}
      local cmp = Component
      for key, value in pairs(cmp or {}) do
        new[key] = value
      end
      new.Init = nil
      for key, value in pairs(tb) do
        new[key] = value
      end
      new.propertys = nil
      new.fnArgs = nil
      new._sortPropertyKeys_ = nil
      new.name = tb.__className_
      new.gameObject = gameObj
      if cmp.Init then
        cmp.Init(new)
      end
      if not isDev and new.Init then
        new:Init(defaulData, extraparam)
      end
      if tb.propertys then
        local isNeedProperty = false
        local setList, getList
        if type(tb.propertys) == "table" then
          isNeedProperty = next(tb.propertys) ~= nil
          if isDev then
          else
            for key, value in pairs(tb.propertys) do
              if type(value) == "table" and value.isPrivate ~= true then
                if type(value.Set) == "function" then
                  if setList == nil then
                    setList = {}
                  end
                  setList[key] = value.Set
                end
                if type(value.Get) == "function" then
                  if getList == nil then
                    getList = {}
                  end
                  getList[key] = value.Get
                end
              end
            end
          end
        end
        if isNeedProperty then
          local propertysValue = {}
          local keyTime = {}
          local meta = {
            __index = function(t, key)
              if tb.propertys[key] ~= nil then
                if getList and getList[key] then
                  if keyTime[key] then
                    keyTime[key] = false
                    return propertysValue[key]
                  end
                  keyTime[key] = true
                  local v = getList[key](new)
                  keyTime[key] = false
                  return v
                end
                return propertysValue[key]
              end
            end,
            __newindex = function(t, key, val)
              if tb.propertys[key] ~= nil then
                if setList and setList[key] then
                  if keyTime[key] then
                    keyTime[key] = false
                    propertysValue[key] = val
                    return
                  end
                  keyTime[key] = true
                  setList[key](new, val)
                  keyTime[key] = false
                  new:PushActorEvent(ObjectEvent.OnPropertyChange, new.name, key, val)
                  return
                end
                propertysValue[key] = val
                if type(tb.propertys[key]) ~= "table" or tb.propertys[key].isPrivate ~= true then
                  new:PushActorEvent(ObjectEvent.OnPropertyChange, new.name, key, val)
                end
              else
                rawset(new, key, val)
              end
            end
          }
          setmetatable(new, meta)
          if type(defaulData) == "table" and tb._sortPropertyKeys_ then
            local key
            for i = 1, #tb._sortPropertyKeys_ do
              key = tb._sortPropertyKeys_[i].name
              if key and defaulData[key] ~= nil then
                propertysValue[key] = defaulData[key]
                if setList and setList[key] then
                  setList[key](new, defaulData[key])
                end
              end
            end
          end
        end
      end
      return new
    end
  })
  if isDev then
    ComponentClassListDev[name] = tb
  else
    ComponentClassList[name] = tb
  end
  return tb
end

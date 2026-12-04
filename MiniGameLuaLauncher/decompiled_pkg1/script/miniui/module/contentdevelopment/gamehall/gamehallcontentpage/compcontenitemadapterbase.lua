local CompContenItemAdapterBase = ClassEx("CompContenItemAdapterBase")

function CompContenItemAdapterBase:Init(delegate)
  self.def_empty_png = "ui/snap_empty.png"
end

function CompContenItemAdapterBase:Destory()
  self.delegate = nil
end

function CompContenItemAdapterBase:ParseNode(node, token)
  return {}
end

function CompContenItemAdapterBase:ReAddEventListener(obj, evtType, callBack)
  local customData = obj:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  local key = tostring(evtType)
  if customData[key] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(obj, customData[key])
  end
  customData[key] = nil
  if callBack then
    customData[key] = GetInst("MiniUIEventDispatcher"):addEventListener(obj, evtType, callBack)
  end
  if next(customData) then
    obj:setCustomData(customData)
  else
    obj:setCustomData(nil)
  end
end

function CompContenItemAdapterBase:GetTk(obj)
  local customData = obj:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  customData.adapter_tk = customData.adapter_tk or gen_gid()
  obj:setCustomData(customData)
  return customData.adapter_tk
end

function CompContenItemAdapterBase:Render()
  return
end

function CompContenItemAdapterBase:_TransMapTagInfo(mapTag)
  local mapTagInfo = {}
  if mapTag == 1 then
    mapTagInfo.idx = 2
    mapTagInfo.title = GetS(3843)
  elseif mapTag == 2 then
    mapTagInfo.idx = 1
    mapTagInfo.title = GetS(1304)
  else
    mapTagInfo.idx = 0
    mapTagInfo.title = ""
  end
  return mapTagInfo
end

local UIEditorFunction = Class("UIEditorFunction")
local instance

function UIEditorFunction:GetInst()
  if instance == nil then
    instance = ClassList.UIEditorFunction.instance()
  end
  return instance
end

function UIEditorFunction:Init()
  self._eventKeys = {}
  self._callBacks = {}
  self._weakRecordTab = {}
  setmetatable(self._weakRecordTab, {__mode = "k"})
  self._enterIdx = 0
  self._hotFixClassList = {}
  self._nodeStandReportEventList = {}
end

function UIEditorFunction:ClearUp()
  local eventDispatcher = GetInst("MiniUIEventDispatcher")
  for i = 1, #self._eventKeys do
    eventDispatcher:clearCallback(self._eventKeys[i])
  end
  local miniFunction = ClassList.MiniUIFunction
  local MiniUIComponents = GetInst("MiniUIComponents")
  for i = 1, #self._callBacks do
    miniFunction.clearCallback(MiniUIComponents, self._callBacks[i])
  end
  self._eventKeys = {}
  self._callBacks = {}
  self._nodeStandReportEventList = {}
end

function UIEditorFunction:ReloadFile()
  for i, v in ipairs(self._hotFixClassList) do
    if type(v) == "string" then
      self:HotFixMvcClass(v)
    end
  end
  self:HotFixMvcClass("UIEditorFunction")
  self:HotFixMvcClass("UIEditorDef")
  self:HotFixMvcClass("UIEditorModel")
  self:HotFixMvcClass("UIEditorBaseNode")
  self:HotFixMvcClass("SeceneEditorUINode")
  self:HotFixMvcClass("UIEditorCtrl")
  self:HotFixMvcClass("UIEditorMultSelectNode")
  self:HotFixMvcClass("UIEditorComponentSel")
  self:HotFixMvcClass("UIEditorNodeData")
  self:HotFixMvcClass("UIEditorZoneSel")
  self:HotFixMvcClass("UIEditorCmdMultLayerChange")
  self:HotFixMvcClass("UIEditorComponentNode")
  self:HotFixMvcClass("UIEditorInfo")
  self:HotFixMvcClass("UIEditorTipsRoot")
  self:HotFixMvcClass("UIEditorLayerTreeMenus")
  self:HotFixMvcClass("UIEditorCmdDelete")
  self:HotFixMvcClass("LayerTreeUINode")
  self:HotFixMvcClass("UIEditorNode")
  self:HotFixMvcClass("UIEditorCmdMultPaste")
  self:HotFixMvcClass("UIEditorSaveAsTemplate")
  self:HotFixMvcClass("UIEditorCmdMultDelete")
  self:HotFixMvcClass("UIEComponentMenuTips")
  self:HotFixMvcClass("UIEditorStatusMenus")
  self:HotFixMvcClass("UIEditorCmdMultVisible")
  self:HotFixMvcClass("UIEditorMsg")
  self:HotFixMvcClass("UIEditorNodeData")
  self:HotFixMvcClass("UIEditorCtrl")
  self:HotFixMvcClass("PropertyUIController")
  self:HotFixMvcClass("PropertyUIView")
  self:HotFixMvcClass("UIEditorComponentNode")
  self:HotFixMvcClass("UIEditorBrawingBoard")
  self:HotFixMvcClass("UIEditorLookComponent")
  self:HotFixMvcClass("UIEditorCmdMultDrag")
  self:HotFixMvcClass("UIEditorCmdMultAttrChange")
  self:HotFixMvcClass("PicSelectorNode")
  self:HotFixMvcClass("DevUINode")
  self:HotFixMvcClass("UIEditorQuickBtns")
  self:HotFixMvcClass("ComponentCreatorNode")
  self:HotFixMvcClass("TextureCreatorNode")
  self:HotFixMvcClass("LabelCreatorNode")
  self:HotFixMvcClass("LabelCreatorService")
  self:HotFixMvcClass("PropertyUIMain")
  self:HotFixMvcClass("UITemplateNode")
  self:HotFixMvcClass("PropertyLabelArrange")
  self:HotFixMvcClass("PropertyLabelStyle")
  self:HotFixMvcClass("UIEditorColorPanel")
  self:HotFixMvcClass("UIEditorCombobox")
  self:HotFixMvcClass("PropertyLogic")
  self:HotFixMvcClass("PropertyPictureStyle")
  self:HotFixMvcClass("UIEditorPivotSelect")
  self:HotFixMvcClass("PicSelectorController")
  self:HotFixMvcClass("UIEditorPicSelectorMgr")
  self:HotFixMvcClass("UIEditorScale9GridTips")
  self:HotFixMvcClass("ProjectPropertyNode")
end

function UIEditorFunction:AddHotFixClass(className)
  table.insert(self._hotFixClassList, className)
end

function UIEditorFunction:HotFixMvcClass(...)
  GetInst("UGCCommon"):HotFixMvcClass(...)
end

function UIEditorFunction:OpenUI(...)
  local args = {
    ...
  }
  local name = args[1]
  pcall(self.HotFixMvcClass, self, name .. "Ctrl", true)
  pcall(self.HotFixMvcClass, self, name .. "Model", true)
  pcall(self.HotFixMvcClass, self, name .. "View", true)
  pcall(self.HotFixMvcClass, self, name .. "AutoGen", true)
  GetInst("MiniUIManager"):OpenUI(unpack(args))
end

function UIEditorFunction:GetChildresIndexByIds(idsList)
  local model = GetInst("UIEditorModelManager"):getCurOpenModel()
  local idTab = {}
  for _, id in ipairs(idsList or {}) do
    idTab[id] = 1
  end
  local root = model:getUINodeData()
  local ret = {}
  local func, id, value
  
  function func(children, num)
    for idx, child in ipairs(children or {}) do
      id = child.id
      value = num + idx
      if not idsList or idTab[id] == 1 then
        ret[id] = value
      end
      func(child.children, value * 1000)
    end
  end
  
  if not idsList or idTab[root.id] == 1 then
    ret[root.id] = 0
  end
  func(root.children, 0)
  local tmp = {}
  for id, layerIndex in pairs(ret) do
    table.insert(tmp, id)
  end
  table.sort(tmp, function(a, b)
    return ret[a] < ret[b]
  end)
  return ret, tmp
end

function UIEditorFunction:GetLengthByIds(idsList)
  local model = GetInst("UIEditorModelManager"):getCurOpenModel()
  local idTab = {}
  for _, id in ipairs(idsList or {}) do
    idTab[id] = 1
  end
  local root = model:getUINodeData()
  local ret = {}
  local func, id, value
  
  function func(children, value)
    for idx, child in ipairs(children or {}) do
      id = child.id
      value = value + 1
      if not idsList or idTab[id] == 1 then
        ret[id] = value
      end
      value = func(child.children, value)
    end
    return value
  end
  
  if not idsList or idTab[root.id] == 1 then
    ret[root.id] = 0
  end
  func(root.children, 0)
  local tmp = {}
  for id, layerIndex in pairs(ret) do
    table.insert(tmp, id)
  end
  table.sort(tmp, function(a, b)
    return ret[a] < ret[b]
  end)
  return ret, tmp
end

function UIEditorFunction:GetIdsBetweenTwoId(beginId, endId)
  local model = GetInst("UIEditorModelManager"):getCurOpenModel()
  local beginData = model:getNodeById(beginId)
  local endData = model:getNodeById(endId)
  if beginData and endData then
    local _, ids = self:GetLengthByIds()
    local flg = false
    local ret = {}
    for _, id in ipairs(ids) do
      if id == beginId then
        flg = true
      end
      if flg then
        table.insert(ret, id)
      end
      if id == endId then
        break
      end
    end
    return ret
  end
end

function UIEditorFunction:GetIdsByMultSelectRect(rect, ids)
  local model = GetInst("UIEditorModelManager"):getCurOpenModel()
  local root = model:getUINodeData()
  local ret = {}
  local func, id
  
  function func(children)
    for idx, child in ipairs(children or {}) do
      id = child.id
      if not ids[id] and self:TriggerRectCheck(rect, child:GetSelectRect()) then
        table.insert(ret, id)
      end
      func(child.children)
    end
  end
  
  func(root.children)
  return ret
end

function UIEditorFunction:GetIdsForLayerCtrl()
  local model = GetInst("UIEditorModelManager"):getCurOpenModel()
  local uiEditorInfo = GetInst("UIEditorInfo")
  local multNode = uiEditorInfo:GetMultNode()
  local ogrList = multNode:GetSelectIds()
  local idsTab = self:ListToTab(ogrList)
  local ret = {}
  local root = model:getUINodeData()
  local func, id
  
  function func(children)
    for idx, child in ipairs(children or {}) do
      id = child.id
      if idsTab[id] == 1 then
        table.insert(ret, id)
      else
        func(child.children)
      end
    end
  end
  
  func(root.children)
  return ret
end

function UIEditorFunction:TriggerRectCheck(rect, rect2, offset)
  offset = offset or 0
  local pos1 = rect[1]
  local pos2 = rect[2]
  local pos3 = rect2[1]
  local pos4 = rect2[2]
  local minX = math.min(pos1.x, pos3.x)
  local minY = math.min(pos1.y, pos3.y)
  local maxX = math.max(pos2.x, pos4.x)
  local maxY = math.max(pos2.y, pos4.y)
  local allWidth = pos2.x - pos1.x + pos4.x - pos3.x + offset
  local allHeight = pos2.y - pos1.y + pos4.y - pos3.y + offset
  return allHeight >= maxY - minY and allWidth >= maxX - minX
end

function UIEditorFunction:NotVisibleIdTable()
  local model = GetInst("UIEditorModelManager"):getCurOpenModel()
  local uiEditorInfo = GetInst("UIEditorInfo")
  local root = model:getUINodeData()
  local ret = {}
  local func, id
  
  function func(children, visible)
    for idx, child in ipairs(children or {}) do
      local flg = visible and child.attrs.visible
      if not flg then
        ret[child.id] = true
      end
      func(child.children, flg)
    end
  end
  
  func(root.children, true)
  return ret
end

function UIEditorFunction:relationIdxToType(isHorizontal, index)
  assert(index and 0 <= index and index <= 3, "UIEditorDef:relationIdxToType ....index error:" .. (index or "nil"))
  local horizontalCfg = {
    -1,
    Center_Center_RelationType,
    Left_Left_RelationType,
    Right_Right_RelationType
  }
  local verticalCfg = {
    -1,
    Middle_Middle_RelationType,
    Top_Top_RelationType,
    Bottom_Bottom_RelationType
  }
  return isHorizontal and horizontalCfg[index + 1] or verticalCfg[index + 1]
end

function UIEditorFunction:relationTypeToIdx(relType)
  local relTyepCfg = {
    [Center_Center_RelationType] = 1,
    [Left_Left_RelationType] = 2,
    [Right_Right_RelationType] = 3,
    [Middle_Middle_RelationType] = 1,
    [Top_Top_RelationType] = 2,
    [Bottom_Bottom_RelationType] = 3
  }
  return relTyepCfg[relType] or 0
end

function UIEditorFunction:sizeRelationIdxToFuiType(relationType)
  local cfg = {
    -1,
    Size_RelationType,
    Width_RelationType,
    Height_RelationType
  }
  return cfg[relationType]
end

function UIEditorFunction:platformTypeIdxToType(index)
  assert(index and 0 <= index and index <= 2, "UIEditorDef:platformTypeIdxToType ....index error:" .. (index or "nil"))
  local typeCfg = {
    NODE_PLATFORM_TYPE_BOTH,
    NODE_PLATFORM_TYPE_PC,
    NODE_PLATFORM_TYPE_MOBILE
  }
  return typeCfg[index + 1]
end

function UIEditorFunction:platformTypeToIdx(pType)
  local idxCfg = {
    [NODE_PLATFORM_TYPE_BOTH] = 0,
    [NODE_PLATFORM_TYPE_PC] = 1,
    [NODE_PLATFORM_TYPE_MOBILE] = 2
  }
  return idxCfg[pType]
end

function UIEditorFunction:RegisterUIEventType()
  return true
end

function UIEditorFunction:UnRegisterUIEvent(node, eventType, tagOrKey)
  if node == nil or eventType == nil then
    return
  end
  if self:RegisterUIEventType() then
    local tag = tagOrKey
    if tag then
      node:off(eventType, tag)
    else
      node:off(eventType)
    end
  else
    local key = tagOrKey
    if key then
      GetInst("MiniUIEventDispatcher"):removeEventListener(node, key)
    end
  end
end

function UIEditorFunction:FuiRegisterEvent(node, eventType, func, tag)
  if node == nil or eventType == nil or func == nil then
    return
  end
  if self:RegisterUIEventType() then
    tag = tag or 100
    if tag ~= -1 then
      if node:hasEventListener(eventType, tag) then
        MiniLog("FuiRegisterEvent remove1 the same Event", tag, debug.traceback())
      end
      local str
      
      local function debugFunc(...)
        func(...)
      end
      
      repeat
        debugFunc = func
        do break end -- pseudo-goto
        str = debug.traceback()
      until true
      node:on(eventType, debugFunc, tag)
    else
      tag = 1000000
      while true do
        if not node:hasEventListener(eventType, tag) then
          break
        end
        tag = tag + 1
      end
      node:on(eventType, func, tag)
    end
    return tag
  else
    local tmpTag = tag or 0
    local Key = string.format("event_%d_%d_key", eventType, tmpTag)
    if node[Key] and tag ~= -1 then
      print("FuiRegisterEvent remove2 the same Event", tag, debug.traceback())
      GetInst("MiniUIEventDispatcher"):removeEventListener(node, node[Key])
    end
    
    local function tmpFunc(...)
      local a = {
        ...
      }
      if a[3] then
        a[2] = a[3]
      end
      if not a[3] then
        a[1] = a[2]
      end
      func(unpack(a))
    end
    
    node[Key] = GetInst("MiniUIEventDispatcher"):addEventListener(node, eventType, tmpFunc)
    return node[Key]
  end
end

function UIEditorFunction:RegUIEventAutoRecycle(...)
  local key = self:FuiRegisterEvent(...)
  if key then
    table.insert(self._eventKeys, key)
  end
  return key
end

function UIEditorFunction:SetCallBack(...)
  local key = GetInst("MiniUIComponents"):setCallbackNew(...)
  if key then
    table.insert(self._callBacks, key)
  end
  return key
end

function UIEditorFunction:FuiUnRegCallBack(obj, key)
  if key then
    ClassList.MiniUIFunction.clearCallback(GetInst("MiniUIComponents"), key)
  end
end

function UIEditorFunction:EnterEditor()
  self._enterIdx = self._enterIdx + 1
end

function UIEditorFunction:AddBaseNode(obj)
  self._weakRecordTab[obj] = self._enterIdx
end

function UIEditorFunction:ShowNum()
  collectgarbage()
  local retTab = {}
  for _, value in pairs(self._weakRecordTab) do
    retTab[value] = retTab[value] or 0
    retTab[value] = retTab[value] + 1
  end
  print("UIEditorFunction current baseNodeNum:", table.num_pairs(self._weakRecordTab))
  print("detail:", retTab)
end

function UIEditorFunction:NodeFollowNode(follow, target)
  if not follow or not target then
    return
  end
  if tolua.isnull(follow) or tolua.isnull(target) then
    return
  end
  follow:addRelation(target, Left_Left_RelationType)
  follow:addRelation(target, Top_Top_RelationType)
  follow:addRelation(target, Width_RelationType, true)
  follow:addRelation(target, Height_RelationType, true)
end

function UIEditorFunction:RemoveFollowNode(follow, target)
  if not follow or not target then
    return
  end
  if tolua.isnull(follow) or tolua.isnull(target) then
    return
  end
  follow:removeRelation(target, Left_Left_RelationType)
  follow:removeRelation(target, Top_Top_RelationType)
  follow:removeRelation(target, Width_RelationType)
  follow:removeRelation(target, Height_RelationType)
end

function UIEditorFunction:SwitchLocal2KeyboardType(keyboardType)
  local kbt = UGCENUM.KEYBOARDTYPE.KT_ANY
  if 0 == keyboardType then
    kbt = UGCENUM.KEYBOARDTYPE.KT_ANY
  elseif 1 == keyboardType then
    kbt = UGCENUM.KEYBOARDTYPE.KT_NUMERIC
  elseif 2 == keyboardType then
    kbt = UGCENUM.KEYBOARDTYPE.KT_LETTER
  end
  return kbt
end

function UIEditorFunction:ListToTab(oldList, val)
  val = val or 1
  local ret = {}
  for _, value in ipairs(oldList) do
    ret[value] = val
  end
  return ret
end

function UIEditorFunction:AddNodeStandReportEvent(str)
  table.insert(self._nodeStandReportEventList, str)
  if #self._nodeStandReportEventList >= 10 then
    self:SendNodeStandReportEvent()
    self._nodeStandReportEventList = {}
  end
end

function UIEditorFunction:SendNodeStandReportEvent()
  if self._nodeStandReportEventList == nil or #self._nodeStandReportEventList == 0 then
    return
  end
  local standby1 = table.concat(self._nodeStandReportEventList, "#")
  self:SendReportChangeSceneIdByMapType("MINI_UI_MAINSCENE", "AddElement", "place", {standby1 = standby1})
end

function UIEditorFunction:SendReportChangeSceneIdByMapType(...)
  local sceneid = "3402"
  if GetInst("UGCCommon"):GetIsNewUGCMap() then
    sceneid = "5015"
  end
  GetInst("UGCCommon"):UGCStandReportEvent(sceneid, ...)
end

function UIEditorFunction:GetUITypeStrName(uiType)
  local cfg = {
    [UICOMPONENT_TEXTURE] = GetS(111914),
    [UICOMPONENT_BUTTON] = GetS(101025),
    [UICOMPONENT_LABEL] = GetS(101024),
    [UICOMPONENT_INPUT] = GetS(100970)
  }
  return cfg[uiType] or GetS(111914)
end

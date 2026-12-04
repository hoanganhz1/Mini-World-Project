local ParamCheckList = ClassEx("ParamCheckList", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

function ParamCheckList:Init(params)
  self.checkListData = UgcDeepCopy(self:GetValue())
  self.listShrink = false
  self:InitData()
  self:CreateUI()
  self:RefreshValue(self.checkListData)
end

function ParamCheckList:InitData()
  self.checkListDef = {}
  for key, value in pairs(self.config.checkListDef or {}) do
    table.insert(self.checkListDef, {key = key, value = value})
    if self.checkListData[key] == nil then
      self.checkListData[key] = false
    end
  end
  table.sort(self.checkListDef, function(a, b)
    return a.value.sort < b.value.sort
  end)
end

function ParamCheckList:CreateUI()
  self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "checkList_param")
  self.title = self.uiNode:getChild("title")
  self.questionBtn = self.uiNode:getChild("questionBtn")
  self.shrinkBtn = self.uiNode:getChild("shrinkBtn")
  self.list = self.uiNode:getChild("list")
  self.controller = self.uiNode:getController("status")
  self._msgHandler = GetInst("SceneEditorMsgHandler")
  self.eventData = self:GetEvents()
  self._msgHandler:regByEventTab(self.eventData)
  self:RegisterUIEvent()
  if self.config.showTitle == true then
    self.controller:setSelectedIndex(0)
  else
    self.controller:setSelectedIndex(1)
  end
  self:RefreshList()
  self:RefreshValue(self.checkListData)
  ClassList.ParamBase.CreateUI(self)
end

function ParamCheckList:RefreshList()
  if self.listShrink then
    self.list:setHeight(0)
    return
  end
  if not self.checkListDef or #self.checkListDef == 0 then
    self.list:setHeight(0)
    return
  end
  local count = #self.checkListDef
  local num = math.ceil(count / 4)
  local height = 116 * num + 24 * (num - 1)
  self.list:setHeight(height)
  self.list:setNumItems(count)
end

function ParamCheckList:GetKey(value)
  for k, v in pairs(self.config.checkListDef or {}) do
    if v == value then
      return k
    end
  end
  return nil
end

function ParamCheckList:GetIndex(key)
  for index, value in ipairs(self.checkListDef or {}) do
    if value.key == key then
      return index
    end
  end
  return
end

function ParamCheckList:RefreshValue(checkListData)
  local children = self.list:getChildren()
  for index, child in ipairs(children) do
    local idx = child:getCustomData()
    local selectIcon = child:getChild("selectIcon")
    if selectIcon and self.checkListDef[idx] and self.checkListDef[idx].key then
      local key = self.checkListDef[idx].key
      if checkListData[key] then
        selectIcon:setVisible(true)
      else
        selectIcon:setVisible(false)
      end
    end
  end
end

function ParamCheckList:OnValueChanged(value)
  if value == nil then
    return
  end
  self.checkListData = value
  self:RefreshValue(self.checkListData)
end

function ParamCheckList:SetData(value)
  if value == nil then
    return
  end
  self:CreateModifyPropertyCmd(value)
end

function ParamCheckList:ListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  if item then
    local idx = item:getCustomData()
    if self.checkListDef[idx] then
      local key = self.checkListDef[idx].key
      self.checkListData[key] = not self.checkListData[key]
      self:SetData(self.checkListData)
    end
  end
end

function ParamCheckList:ListItemRenderer(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GButton")
  if item and self.checkListDef[idx] then
    item:setCustomData(idx)
    local title = item:getChild("title")
    local icon = item:getChild("icon")
    local data = self.checkListDef[idx]
    if data and data.value then
      title:setText(tostring(data.value.displayName or data.key))
    end
    if data and data.value then
      DEVUISetIconByResId(tolua.cast(icon, "fairygui::GLoader"), data.value.resourceId)
    end
  end
end

function ParamCheckList:RegisterUIEvent()
  self.shrinkBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.shrinkBtn, UIEventType_Click, function(obj, context)
    self.listShrink = not self.listShrink
    self:RefreshList()
  end)
  self.fisstListClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.list, UIEventType_ClickItem, function(obj, context)
    if self.ListClickItem then
      self:ListClickItem(obj, context)
    end
  end)
  self.firstListRendered = GetInst("MiniUIComponents"):setCallback(self.list, "GList.itemRenderer", function(comp, idx, obj)
    if self.ListItemRenderer then
      self:ListItemRenderer(comp, idx, obj)
    end
  end)
end

function ParamCheckList:UnRegisterUIEvent()
  if self.shrinkBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.shrinkBtn, self.shrinkBtnClick)
    self.shrinkBtnClick = nil
  end
  if self.fisstListClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.selectorFirstList, self.fisstListClick)
    self.fisstListClick = nil
  end
  if self.firstListRendered then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.selectorFirstList, self.firstListRendered)
    self.firstListRendered = nil
  end
end

function ParamCheckList:OnRemove()
  self:UnRegisterUIEvent()
  self._msgHandler:unregByEventTab(self.eventData)
end

function ParamCheckList:GetEvents()
  local events = {}
  return events
end

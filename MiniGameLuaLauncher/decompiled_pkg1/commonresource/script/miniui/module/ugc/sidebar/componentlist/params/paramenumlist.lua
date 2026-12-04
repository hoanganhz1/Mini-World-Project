local ParamEnumList = ClassEx("ParamEnumList", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

function ParamEnumList:Init(params)
  self.value = self:GetValue()
  self.listShrink = false
  self:InitData()
  self:CreateUI()
  self:RefreshValue(self.value)
end

function ParamEnumList:InitData()
  self.listData = {}
  for key, value in pairs(self.config.enumDef or {}) do
    local temp = {value = value, sort = 10000}
    local options = self:GetOptionDesc(key)
    for optKey, optValue in pairs(options or {}) do
      temp[optKey] = optValue
    end
    table.insert(self.listData, {key = key, desc = temp})
  end
  table.sort(self.listData, function(a, b)
    return a.desc.sort < b.desc.sort
  end)
end

function ParamEnumList:CreateUI()
  self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "enumMultitlp_param")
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
  self:RefreshValue(self.value)
  ClassList.ParamBase.CreateUI(self)
end

function ParamEnumList:RefreshList()
  if self.listShrink then
    self.list:setHeight(0)
    return
  end
  if not self.listData or #self.listData == 0 then
    self.list:setHeight(0)
    return
  end
  local count = #self.listData
  local num = math.ceil(count / 4)
  local height = 116 * num
  self.list:setHeight(height)
  self.list:setNumItems(count)
end

function ParamEnumList:GetOptionDesc(key)
  if not self.config.optionDesc or not key then
    return
  end
  return self.config.optionDesc[key]
end

function ParamEnumList:RefreshValue(value)
  local children = self.list:getChildren()
  for index, child in ipairs(children) do
    local idx = child:getCustomData()
    if self.listData[idx] and self.listData[idx].desc.value == value then
      child:setSelected(true)
    else
      child:setSelected(false)
    end
  end
end

function ParamEnumList:OnValueChanged(value)
  if value == nil then
    return
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Notify_Property_Change, {
    objId = self.objId,
    componentId = self.componentId,
    propertyId = self.id,
    value = value
  })
  self.value = value
  self:RefreshValue(self.value)
end

function ParamEnumList:SetData(value)
  if value == nil then
    return
  end
  self:CreateModifyPropertyCmd(value)
end

function ParamEnumList:ListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  if item then
    local idx = item:getCustomData()
    if self.listData[idx] and self.listData[idx].desc then
      self:SetData(self.listData[idx].desc.value)
    end
  end
end

function ParamEnumList:ListItemRenderer(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GButton")
  if item and self.listData[idx] then
    item:setCustomData(idx)
    local title = item:getChild("title")
    local icon = item:getChild("icon")
    local data = self.listData[idx]
    if data and data.desc then
      title:setText(data.desc.value or "")
      if data.desc.resourceId then
        DEVUISetIconByResId(tolua.cast(icon, "fairygui::GLoader"), data.desc.resourceId)
      end
    end
  end
end

function ParamEnumList:RegisterUIEvent()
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

function ParamEnumList:UnRegisterUIEvent()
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

function ParamEnumList:OnRemove()
  self:UnRegisterUIEvent()
  self._msgHandler:unregByEventTab(self.eventData)
end

function ParamEnumList:GetEvents()
  local events = {}
  return events
end

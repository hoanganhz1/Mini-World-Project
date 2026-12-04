local ParamEnumController = ClassEx("ParamEnumController", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

function ParamEnumController:Init(params)
  self.value = self:GetValue()
  self:InitData()
  self:CreateUI()
  self:RefreshValue(self.value)
end

function ParamEnumController:InitData()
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

function ParamEnumController:CreateUI()
  self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "EnumDrapdown_param")
  self.questionBtn = self.uiNode:getChild("questionBtn")
  self.selectBtn = self.uiNode:getChild("selector")
  self.icon = self.uiNode:getChild("icon")
  self.text = self.uiNode:getChild("value")
  self.controller = self.uiNode:getController("status")
  self._msgHandler = GetInst("SceneEditorMsgHandler")
  self.eventData = self:GetEvents()
  self._msgHandler:regByEventTab(self.eventData)
  self:RegisterUIEvent()
  ClassList.ParamBase.CreateUI(self)
end

function ParamEnumController:GetKey(value)
  for k, v in pairs(self.config.enumDef or {}) do
    if v == value then
      return k
    end
  end
  return nil
end

function ParamEnumController:GetIndex(value)
  for index, data in ipairs(self.listData or {}) do
    if data.desc and data.desc.value == value then
      return index
    end
  end
end

function ParamEnumController:GetOptionDesc(key)
  if not self.config.optionDesc or not key then
    return
  end
  return self.config.optionDesc[key]
end

function ParamEnumController:RefreshStatus()
  local idx = self:GetIndex(self.value)
  if not idx then
    return
  end
  for _, child in ipairs(self.children or {}) do
    child:SetVisible(false)
  end
  local data = self.listData[idx]
  if data and data.desc and data.desc.group then
    local function IsVisilbe(propertyId)
      for _, id in ipairs(data.desc.group or {}) do
        if id == propertyId then
          return true
        end
      end
      return false
    end
    
    for _, child in ipairs(self.children or {}) do
      local propertyId = child.id
      if child.config.propertyType == ParamTypeDef.PropertyType.ArrayItem then
        propertyId = child.config.ItemKey
      end
      local visible = IsVisilbe(propertyId)
      child:SetVisible(visible)
    end
  end
end

function ParamEnumController:RefreshValue(enumValue)
  local index = self:GetIndex(enumValue)
  if not index then
    self.text:setText("")
    self.icon:setURL("ui://clear")
    return
  end
  self.controller:setSelectedIndex(1)
  local option = self.listData[index].desc
  if option then
    self.text:setText(tostring(option.displayName or option.value or ""))
    if option.resourceId then
      DEVUISetIconByResId(tolua.cast(self.icon, "fairygui::GLoader"), option.resourceId)
      self.controller:setSelectedIndex(0)
    end
  end
  ClassList.ParamBase.SetValue(self)
end

function ParamEnumController:OnValueChanged(value)
  if value == nil then
    return
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Notify_Property_Change, {
    objId = self.objId,
    componentId = self.componentId,
    propertyId = self.id,
    value = value,
    itemKey = self.config.ItemKey or nil,
    arrayIdx = self.arrayIdx,
    pointIdx = self.pointIdx
  })
  self.value = value
  self:RefreshValue(self.value)
  if self.componentId == "Physics" and self.id == "physicsType" then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Notify_Physics_Type_Change, self.value)
  end
end

function ParamEnumController:SetData(value)
  if value == nil then
    return
  end
  self:CreateModifyPropertyCmd(value)
end

function ParamEnumController:RegisterUIEvent()
  self.selectClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.selectBtn, UIEventType_Click, function(obj, context)
    self:OnShowDropdown()
  end)
end

function ParamEnumController:UnRegisterUIEvent()
  if self.selectClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.selectBtn, self.selectClick)
    self.selectClick = nil
  end
end

function ParamEnumController:OnRemove()
  self:UnRegisterUIEvent()
  self._msgHandler:unregByEventTab(self.eventData)
end

function ParamEnumController:GetEvents()
  local events = {}
  return events
end

function ParamEnumController:OnTypeChanged(index)
  if self.list and self.list[index] and self.list[index].value then
    self:SetData(self.list[index].value)
  end
end

function ParamEnumController:OnShowDropdown()
  self.list = {}
  for index, data in ipairs(self.listData) do
    if data.desc and data.desc.value then
      local param = {
        value = data.desc.value,
        text = tostring(data.desc.displayName or data.desc.value or "")
      }
      if data.desc.resourceId then
        param.id = data.desc.resourceId
        param.controllerName = "camera"
        param.selectedIndex = 4
      end
      table.insert(self.list, param)
    end
  end
  if self.componentId == "ActionGroup" and self.id == "actionArray" and self.config.ItemKey == "goBackType" then
    local property = self:GetSceneNodeProperty()
    local item = property:GetItemByIndex(self.arrayIdx)
    if item and item.value then
      local typ = item.value.actionType
      if typ == Mini.Action.ActionType.Path then
        table.remove(self.list, 1)
      else
        table.remove(self.list, 4)
      end
    end
  end
  if #self.list == 0 then
    ShowGameTips(GetS(300541))
  else
    GetInst("GameBaseSettingUIInterface"):ShowCombobox(self.selectBtn, self.list, self, self.OnTypeChanged)
  end
end

local ParamEnumDrapdown = ClassEx("ParamEnumDrapdown", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

function ParamEnumDrapdown:Init(params)
  self.value = self:GetValue()
  self:CreateUI()
  self:InitData()
  self:RefreshValue(self.value)
end

function ParamEnumDrapdown:InitData()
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

function ParamEnumDrapdown:CreateUI()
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

function ParamEnumDrapdown:GetKey(value)
  for k, v in pairs(self.config.enumDef or {}) do
    if v == value then
      return k
    end
  end
  return nil
end

function ParamEnumDrapdown:GetIndex(value)
  for index, data in ipairs(self.listData or {}) do
    if data.desc and data.desc.value == value then
      return index
    end
  end
end

function ParamEnumDrapdown:GetOptionDesc(key)
  if not self.config.optionDesc or not key then
    return
  end
  return self.config.optionDesc[key]
end

function ParamEnumDrapdown:RefreshValue(enumValue)
  local index = self:GetIndex(enumValue)
  if not index then
    self.text:setText("")
    self.icon:setURL("ui://clear")
    return
  end
  local option = self.listData[index].desc
  if option then
    self.controller:setSelectedIndex(2)
    self.text:setText(tostring(option.displayName or option.value or ""))
    local size = self.text:getTextSize()
    self.text:setWidth(size.width)
    if option.resourceId then
      DEVUISetIconByResId(tolua.cast(self.icon, "fairygui::GLoader"), option.resourceId)
    end
    if option.resourceId and self.config.tips and self.config.tips ~= "" then
      self.controller:setSelectedIndex(0)
    elseif option.resourceId then
      self.controller:setSelectedIndex(2)
    elseif self.config.tips and self.config.tips ~= "" then
      self.controller:setSelectedIndex(1)
    end
  end
end

function ParamEnumDrapdown:OnValueChanged(value)
  if value == nil then
    return
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Notify_Property_Change, {
    objId = self.objId,
    componentId = self.componentId,
    propertyId = self.id,
    value = value,
    itemKey = self.config.ItemKey,
    arrayIdx = self.arrayIdx,
    pointIdx = self.pointIdx
  })
  self.value = value
  self:RefreshValue(self.value)
end

function ParamEnumDrapdown:SetData(value)
  if value == nil then
    return
  end
  self:CreateModifyPropertyCmd(value)
end

function ParamEnumDrapdown:RegisterUIEvent()
  self.selectClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.selectBtn, UIEventType_Click, function(obj, context)
    self:OnShowDropdown()
  end)
end

function ParamEnumDrapdown:UnRegisterUIEvent()
  if self.selectClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.selectBtn, self.selectClick)
    self.selectClick = nil
  end
end

function ParamEnumDrapdown:OnRemove()
  self:UnRegisterUIEvent()
  self._msgHandler:unregByEventTab(self.eventData)
end

function ParamEnumDrapdown:GetEvents()
  local events = {
    [SceneEditorUIDef.common.Notify_SceneNode_Attribute_Change] = function(eventName, param)
      if not GetInst("ParamUIHelper"):GetObjectComponentListVisible() then
        return
      end
      local keyName = self.config.ItemKey or self.key
      if self.componentId ~= "ActionGroup" or self.id ~= "actionArray" or keyName ~= "beginType" then
        return
      end
      local actionType = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "actionType")
      if actionType == Mini.Action.ActionType.Line then
        local speedX = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "speedX")
        local speedY = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "speedY")
        local speedZ = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "speedZ")
        local runTime = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "runTime")
        if type(speedX) ~= "number" or type(speedY) ~= "number" or type(speedZ) ~= "number" or type(runTime) ~= "number" then
          return
        end
        local offsetX = speedX * runTime
        local offsetY = speedY * runTime
        local offsetZ = speedZ * runTime
        local offset = Rainbow.Vector3f(offsetX, offsetY, offsetZ)
        local extraData = string.format("%d,%d", Mini.Action.ActionType.Line, self.arrayIdx)
        GetInst("SceneTreeInterface"):UpdateTransparentActor(param.objId, offset, extraData)
      elseif actionType == Mini.Action.ActionType.Circle or actionType == Mini.Action.ActionType.Pendulum then
        local centerValue = GetInst("SceneTreeInterface"):GetSceneNodeValue("ActionGroup", "center")
        local angleX = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "angleX")
        local angleY = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "angleY")
        local angleZ = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "angleZ")
        local runTime = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "runTime")
        local relativeType = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "relativeType")
        local isUseWorldPos = relativeType == Mini.Action.RelativeType.World
        if type(centerValue) ~= "table" or type(angleX) ~= "number" or type(angleY) ~= "number" or type(angleZ) ~= "number" or type(runTime) ~= "number" then
          return
        end
        local indicatorType = 1
        if math.abs(angleX) < 0.01 and math.abs(angleY) < 0.01 and math.abs(angleZ) < 0.01 then
          GetInst("SceneTreeInterface"):HideActionIndicator(indicatorType)
          return
        end
        local rotation = Rainbow.Vector3f(angleX, angleY, angleZ)
        local offset = Rainbow.Vector3f(centerValue.x, centerValue.y, centerValue.z)
        if actionType == Mini.Action.ActionType.Pendulum then
        elseif actionType == Mini.Action.ActionType.Circle then
        end
        GetInst("SceneTreeInterface"):ShowActionIndicator(self.objId, indicatorType, offset, rotation, runTime, isUseWorldPos)
      elseif actionType == Mini.Action.ActionType.Path then
        local relativeType = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "relativeType")
        local isUseWorldPos = relativeType == Mini.Action.RelativeType.World
        local paths = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "paths")
        local lastPathsOffset = Rainbow.Vector3f(0, 0, 0)
        for index, path in ipairs(paths or {}) do
          local pathValue = path:GetValue()
          if pathValue and type(pathValue.pos) == "table" then
            local time = pathValue.time
            local pos = pathValue.pos
            local displayName = pathValue.displayName
            local offset = Rainbow.Vector3f(lastPathsOffset.x, lastPathsOffset.y, lastPathsOffset.z)
            if type(pos.x) == "number" then
              offset.x = offset.x + pos.x
            end
            if type(pos.y) == "number" then
              offset.y = offset.y + pos.y
            end
            if type(pos.z) == "number" then
              offset.z = offset.z + pos.z
            end
            local extraData = string.format("%d,%d,%d", Mini.Action.ActionType.Path, self.arrayIdx, index)
            GetInst("SceneTreeInterface"):UpdateTransparentActor(param.objId, offset, extraData, displayName, isUseWorldPos)
            lastPathsOffset = offset
          end
        end
      end
    end
  }
  return events
end

function ParamEnumDrapdown:OnTypeChanged(index)
  if self.list and self.list[index] and self.list[index].value then
    self:SetData(self.list[index].value)
  end
end

function ParamEnumDrapdown:OnShowDropdown()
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

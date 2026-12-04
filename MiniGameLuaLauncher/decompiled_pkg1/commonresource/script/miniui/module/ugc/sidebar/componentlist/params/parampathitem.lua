local ParamPathItem = ClassEx("ParamPathItem", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

function ParamPathItem:Init(params)
  self.value = 0
  local path = self:GetPath()
  if path and path.value then
    self.value = path.value.time or 0
  end
  self.config = params.cfg
  self.arrayIdx = self.config.arrayIdx
  self.pointIdx = self.config.pointIdx
  self.openNumberInput = false
  self:CreateUI()
end

function ParamPathItem:CreateUI()
  self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "path_item")
  self.remove = self.uiNode:getChild("remove")
  self.edit = self.uiNode:getChild("jump")
  self.input_txt = self.uiNode:getChild("input_txt")
  self.controller = self.uiNode:getController("status")
  self.valueBtn = self.uiNode:getChild("valueBtn")
  self.sub_btn = self.uiNode:getChild("sub_btn")
  self.add_btn = self.uiNode:getChild("add_btn")
  self._msgHandler = GetInst("SceneEditorMsgHandler")
  self.eventData = self:GetEvents()
  self._msgHandler:regByEventTab(self.eventData)
  self:RegisterUIEvent()
  ClassList.ParamBase.CreateUI(self)
  self.edit:addEventListener(UIEventType_Click, function(context)
    self:OnEditor()
  end)
  self.uiNode:addEventListener(UIEventType_Click, function(context)
    local pointIdx = self.pointIdx
  end)
  self.remove:addEventListener(UIEventType_Click, function(context)
    local param = {
      rihtCallback = function(data)
        if self.config.parent then
          self.config.parent:RemoveItem(self)
        end
      end,
      rihtIconUrl = "ui://ugc_common/image/btnDel",
      leftCallback = function(data)
      end,
      showText = GetS(300649)
    }
    GetInst("ComDiaLogMgr"):ShowDialog(param)
  end)
  self.valueBtn:addEventListener(UIEventType_Click, function(context)
    self:OpenNumberInputPanel()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Preview_Notify_Stop_Action)
  end)
  self:RefreshUI()
  if self.config.isRemove then
    self:OnUpdateStatus(self.config.isRemove)
  end
  self:SetButtonKeepDrag(self.valueBtn)
  self:SetButtonKeepPressing(self.sub_btn, -1)
  self:SetButtonKeepPressing(self.add_btn, 1)
end

function ParamPathItem:OnValueChanged(value)
  self.value = self:MyClamp(value)
  self:RefreshValue(self.value)
end

function ParamPathItem:SetData(value)
end

function ParamPathItem:RefreshName(name)
  if self.scrollText and self.scrollText.SetText then
    self.scrollText:SetText(name)
  end
end

function ParamPathItem:RefreshValue(value)
  if self.input_txt then
    self.input_txt:setText(string.format(self.config.format, value))
  end
end

function ParamPathItem:RefreshUI()
  self:RefreshName(self.config.displayName)
  local path = self:GetPath(self.arrayIdx, self.pointIdx)
  if path then
    self:RefreshValue(path.value.time or 0)
  end
end

function ParamPathItem:RegisterUIEvent()
end

function ParamPathItem:UnRegisterUIEvent()
end

function ParamPathItem:OnRemove()
  self:UnRegisterUIEvent()
  self.curIndex = nil
  self._msgHandler:unregByEventTab(self.eventData)
end

function ParamPathItem:OnEditor()
  local children = {
    propertyType = ParamTypeDef.PropertyType.PathPoint,
    componentId = self.componentId,
    propertyId = self.id,
    arrayIdx = self.arrayIdx,
    ItemKey = self.config.ItemKey,
    pointIdx = self.pointIdx,
    pointKey = "pos",
    style = ComponentUIStyle.Vector3Input,
    type = "Vector3",
    value = Mini.Vec3(0, 0, 0),
    minValue = {
      x = -(math.pow(2, 31) - 1),
      y = 0,
      z = -(math.pow(2, 31) - 1)
    },
    maxValue = {
      x = math.pow(2, 31) - 1,
      y = math.pow(2, 31) - 1,
      z = math.pow(2, 31) - 1
    },
    stride = 0.1,
    format = "%.1f",
    displayName = UGCTools.GetS(14523)
  }
  local property = self:GetSceneNodeProperty()
  local item = property:GetItemByIndex(self.arrayIdx)
  if not item or not item.value then
    return
  end
  local path = item:GetPathByIndex(self.pointIdx)
  if not path or not path.value then
    return
  end
  local data = {}
  data.components = {
    {
      id = self.componentId,
      componentId = self.componentId,
      children = {children}
    }
  }
  data.displayName = path.value.displayName or ""
  
  function data.callBack()
    local displayName = path.value.displayName or ""
    GetInst("ParamUIHelper"):GotoActionPropertysPage(self.arrayIdx, self.componentId, self.id, displayName, function()
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Preview_Notify_Stop_Action)
      if tolua.isnull(self.uiNode) then
        return
      end
      self:RefreshUI()
    end)
  end
  
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Preview_Notify_Stop_Action)
  GetInst("ParamUIHelper"):SetLayer2Data(self.componentId, self.id, self.arrayIdx, self.config.ItemKey, self.pointIdx)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.show_scenenode_params_layer2, data)
end

function ParamPathItem:OnUpdateStatus(isRemove)
  if self.controller then
    if not isRemove then
      self.controller:setSelectedIndex(0)
    else
      self.controller:setSelectedIndex(1)
    end
  end
end

function ParamPathItem:SetPathIdx(idx)
  self.pointIdx = idx
end

function ParamPathItem:GetEvents()
  local events = {
    [SceneEditorUIDef.common.NUMBER_INPUT_RES] = function(eventName, param)
      if not self.openNumberInput then
        return
      end
      if tolua.isnull(self.uiNode) then
        return
      end
      if not param or not param.result then
        return
      end
      self.value = self:MyClamp(tonumber(param.result))
      self:CreateModifyPropertyCmd(self.value)
    end,
    [SceneEditorUIDef.common.OnHide_NumberInput_View] = function(eventName, param)
      self.openNumberInput = false
    end
  }
  return events
end

function ParamPathItem:OpenNumberInputPanel()
  local node = self.input_txt
  local gpos = node:localToGlobal({
    x = node:getWidth() / 2,
    y = node:getHeight() / 2
  })
  local decNumber = 1
  local enablePoint = false
  local hasPoint = false
  local defualtValue = tonumber(self.value)
  if self.config.format then
    for i = 1, 2 do
      local flag = "%." .. i .. "f"
      local startIdx, endIdx = string.find(self.config.format, flag)
      if startIdx and endIdx then
        enablePoint = true
        hasPoint = true
        decNumber = i
        defualtValue = tonumber(string.format(self.config.format, self.value))
      end
    end
  else
    enablePoint = true
    hasPoint = true
  end
  if tostring(defualtValue) == "-0" then
    defualtValue = 0
  end
  local cfg = {
    minValue = self.config.minValue,
    maxValue = self.config.maxValue,
    enablePoint = enablePoint,
    hasPoint = hasPoint,
    decNumber = decNumber,
    defaultValue = defualtValue,
    minValueClamp = true
  }
  self.openNumberInput = true
  self._msgHandler:dispatcher(SceneEditorUIDef.common.Open_NumberInput_View, {
    cfg = cfg,
    gpos = gpos,
    uiNode = node
  })
end

function ParamPathItem:MyClamp(value)
  if not value then
    return 0
  end
  if self.config.minValue and self.config.maxValue then
    return clamp(value, self.config.minValue, self.config.maxValue)
  end
  return 0
end

function ParamPathItem:GetActionData(arrayIdx)
  local property = self:GetSceneNodeProperty()
  if property and arrayIdx then
    local action = property:GetItemByIndex(arrayIdx)
    return action
  end
end

function ParamPathItem:GetPath(itemIdx, pointIdx)
  local property = self:GetSceneNodeProperty()
  if property and itemIdx then
    local item = property:GetItemByIndex(itemIdx)
    if item and item.value and item.value.paths then
      return item.value.paths[pointIdx]
    end
  end
end

function ParamPathItem:SetButtonKeepPressing(btn, negative)
  local stride = self.config.stride
  stride = stride or 1
  GetInst("ParamUIHelper"):SetButtonKeepPressing(btn, function(times, eventType)
    if eventType == UIEventType_TouchBegin then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Preview_Notify_Stop_Action)
      self.oldData = self:GetValue()
      self.value = self.oldData + times * stride * negative
      self.value = self:MyClamp(self.value)
      self:SetComponentValue(self.value)
      self:RefreshValue(self.value)
    elseif eventType == UIEventType_TouchMove then
      self.value = self:GetValue() + times * stride * negative
      self.value = self:MyClamp(self.value)
      self:SetComponentValue(self.value)
      self:RefreshValue(self.value)
    elseif eventType == UIEventType_TouchEnd then
      local newData = self:GetValue()
      newData = self:MyClamp(newData)
      self:CreateModifyPropertyCmd(newData, self.oldData)
    end
  end)
end

function ParamPathItem:SetButtonKeepDrag(btn)
  local stride = self.config.stride
  stride = stride or 1
  GetInst("ParamUIHelper"):SetButtonKeepDrag(btn, function(times, eventType)
    if eventType == UIEventType_TouchBegin then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Preview_Notify_Stop_Action)
      self.oldData = self:GetValue()
      self.value = self.oldData + times * stride
      self.value = self:MyClamp(self.value)
      self:SetComponentValue(self.value)
      self:RefreshValue(self.value)
    elseif eventType == UIEventType_TouchMove then
      self.value = self:GetValue() + times * stride
      self.value = self:MyClamp(self.value)
      self:SetComponentValue(self.value)
      self:RefreshValue(self.value)
    elseif eventType == UIEventType_TouchEnd then
      local newData = self:GetValue()
      newData = self:MyClamp(newData)
      self:CreateModifyPropertyCmd(newData, self.oldData)
    elseif eventType == UIEventType_Click then
      self:OpenNumberInputPanel()
    end
  end)
end

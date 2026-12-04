local ParamValue = ClassEx("ParamValue", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

function ParamValue:Init(params)
  local value = self:GetValue()
  self.value = self:MyClamp(value)
  self.openNumberInput = false
  if not self.config.stride then
    self.stepCount = 100
  elseif not (self.config.minValue and self.config.maxValue) or self.config.minValue >= self.config.maxValue then
    self.stepCount = 100
  else
    self.stepCount = (self.config.maxValue - self.config.minValue) / self.config.stride
  end
  self:CreateUI()
end

function ParamValue:CreateUI()
  self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "value_param")
  self.title = self.uiNode:getChild("title")
  self.valueBtn = self.uiNode:getChild("valueBtn")
  self.textValue = self.uiNode:getChild("value")
  self.questionBtn = self.uiNode:getChild("questionBtn")
  self.sub_btn = self.uiNode:getChild("sub_btn")
  self.add_btn = self.uiNode:getChild("add_btn")
  self.input_txt = self.uiNode:getChild("input_txt")
  self.slider = self.uiNode:getChild("slider")
  self.sliderGrip = self.slider:getChild("grip")
  self.controller = self.uiNode:getController("status")
  self._msgHandler = GetInst("SceneEditorMsgHandler")
  self.eventData = self:GetEvents()
  self._msgHandler:regByEventTab(self.eventData)
  self:RegisterUIEvent()
  ClassList.ParamBase.CreateUI(self)
  local titlePanel = self.uiNode:getChild("title")
  titlePanel:setSize(112, 32)
  GetInst("UGCCommon"):SetSliderOperateOffset(self.slider)
end

function ParamValue:RefreshValue()
  local result = tostring(self.value)
  if result == "-0" then
    result = "0"
  end
  if self.config.style == ComponentUIStyle.NumberSlider then
    self.controller:setSelectedIndex(0)
    if self.value and self.textValue then
      if self.config.format then
        self.textValue:setText(string.format(self.config.format, tonumber(result)))
      else
        self.textValue:setText(result)
      end
    end
    if self.value and self.stepCount then
      self.slider:setUseNewCalpre(true)
      local progress = self:GetProgressByValue(self.value)
      self.slider:setValue(progress)
    end
  elseif self.config.style == ComponentUIStyle.NumberButton then
    self.controller:setSelectedIndex(1)
    if self.value and self.input_txt then
      if self.config.format then
        self.input_txt:setText(string.format(self.config.format, tonumber(result)))
      else
        self.input_txt:setText(result)
      end
    end
  end
  if self.layerNumber == ParamTypeDef.paramLayer.two then
    self.config.value = self.value
  end
end

function ParamValue:RefreshStatus()
  self:RefreshValue()
  if self.config.style == ComponentUIStyle.NumberSlider and self.stepCount then
    self.slider:setMin(0)
    self.slider:setMax(self.stepCount)
    self.slider:setUseNewCalpre(true)
    local progress = self:GetProgressByValue(self.value)
    self.slider:setValue(progress)
  end
end

function ParamValue:GetProgressByValue(value)
  if not value then
    return 0
  end
  if value >= self.config.maxValue then
    return self.stepCount
  end
  if value <= self.config.minValue then
    return 0
  end
  local total = self.config.maxValue - self.config.minValue
  local cur = value - self.config.minValue
  local percent = cur / total
  local progress = math.ceil(percent * self.stepCount)
  return progress
end

function ParamValue:GetValueByProgress(progress)
  if not progress or progress < 0 then
    return self.config.minValue
  end
  if progress > self.stepCount then
    return self.config.maxValue
  end
  local total = self.config.maxValue - self.config.minValue
  local cur = total * (progress / self.stepCount)
  return self.config.minValue + cur
end

function ParamValue:MyClamp(value)
  if not value then
    return 0
  end
  if self.config.minValue and self.config.maxValue then
    return clamp(value, self.config.minValue, self.config.maxValue)
  end
  return 0
end

function ParamValue:OnValueChanged(value)
  if tolua.isnull(self.uiNode) then
    return
  end
  self.value = value
  self:RefreshValue()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Notify_Property_Change, {
    objId = self.objId,
    componentId = self.componentId,
    propertyId = self.id,
    value = self.value,
    itemKey = self.config.ItemKey or key,
    arrayIdx = self.arrayIdx,
    pointIdx = self.pointIdx
  })
end

function ParamValue:SliderChange()
  local progress = self.slider:getValue()
  local curValue = self:GetValueByProgress(progress)
  self.value = self:MyClamp(curValue)
  self:SetComponentValue(self.value)
  self:RefreshValue()
end

function ParamValue:OnSliderTouchBegin()
  self.touchBegin = true
  self.oldValue = self:GetValue()
end

function ParamValue:OnSliderTouchEnd()
  if not self.touchBegin then
    return
  end
  self.touchBegin = false
  local progress = self.slider:getValue()
  local curValue = self:GetValueByProgress(progress)
  self.value = self:MyClamp(curValue)
  if self.value ~= self.oldValue then
    self:CreateModifyPropertyCmd(self.value, self.oldValue)
  end
  self.oldValue = nil
end

function ParamValue:SetButtonKeepPressing(btn, negative)
  local stride = self.config.stride
  stride = stride or 1
  GetInst("ParamUIHelper"):SetButtonKeepPressing(btn, function(times, eventType)
    if eventType == UIEventType_TouchBegin then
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

function ParamValue:SetButtonKeepDrag(btn)
  local stride = self.config.stride
  stride = stride or 1
  GetInst("ParamUIHelper"):SetButtonKeepDrag(btn, function(times, eventType)
    if eventType == UIEventType_TouchBegin then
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

function ParamValue:RegisterUIEvent()
  self:SetButtonKeepDrag(self.valueBtn)
  self:SetButtonKeepPressing(self.sub_btn, -1)
  self:SetButtonKeepPressing(self.add_btn, 1)
  self.sliderChange = GetInst("MiniUIEventDispatcher"):addEventListener(self.slider, UIEventType_Changed, function(obj, context)
    self:SliderChange()
  end)
  self.sliderTouchBegin = GetInst("MiniUIEventDispatcher"):addEventListener(self.sliderGrip, UIEventType_TouchBegin, function(obj, context)
    self:OnSliderTouchBegin()
  end)
  self.sliderTouchEnd = GetInst("MiniUIEventDispatcher"):addEventListener(self.sliderGrip, UIEventType_TouchEnd, function(obj, context)
    self:OnSliderTouchEnd()
  end)
end

function ParamValue:UnRegisterUIEvent()
  if self.sliderChange then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.slider, self.sliderChange)
    self.sliderChange = nil
  end
  if self.sliderTouchEnd then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.sliderGrip, self.sliderTouchEnd)
    self.sliderTouchEnd = nil
  end
  if self.sliderTouchBegin then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.sliderGrip, self.sliderTouchBegin)
    self.sliderTouchBegin = nil
  end
end

function ParamValue:OnRemove()
  self:UnRegisterUIEvent()
  self._msgHandler:unregByEventTab(self.eventData)
end

function ParamValue:GetEvents()
  local events = {
    [SceneEditorUIDef.common.NUMBER_INPUT_RES] = function(eventName, param)
      if not self.openNumberInput then
        return
      end
      if tolua.isnull(self.uiNode) then
        return
      end
      self.value = self:MyClamp(param.result)
      self:RefreshValue()
    end,
    [SceneEditorUIDef.common.OnHide_NumberInput_View] = function(eventName, param)
      if not self.openNumberInput then
        return
      end
      if tolua.isnull(self.uiNode) then
        return
      end
      self.openNumberInput = false
      if self.originValue ~= self.value then
        self:CreateModifyPropertyCmd(self.value)
      end
      self.originValue = nil
    end
  }
  return events
end

function ParamValue:OpenNumberInputPanel()
  local node = self.textValue
  if self.config.style == ComponentUIStyle.NumberSlider then
    node = self.textValue
  elseif self.config.style == ComponentUIStyle.NumberButton then
    node = self.input_txt
  end
  local gpos = node:localToGlobal({
    x = node:getWidth() / 2,
    y = node:getHeight() / 2
  })
  local decNumber = 2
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
  self.originValue = self.value
  self._msgHandler:dispatcher(SceneEditorUIDef.common.Open_NumberInput_View, {
    cfg = cfg,
    gpos = gpos,
    uiNode = node
  })
end

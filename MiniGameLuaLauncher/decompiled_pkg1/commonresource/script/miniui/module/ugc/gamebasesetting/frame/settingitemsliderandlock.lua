local SettingItemSliderAndLock = ClassEx("SettingItemSliderAndLock", ClassList.SettingItemBase)

function SettingItemSliderAndLock:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
  end
  self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
  self._EventList = self:EventTab()
  self.msgHandler:regByEventTab(self._EventList)
  self:Refresh()
end

function SettingItemSliderAndLock:Refresh()
  if self.root and self.config then
    self:ReinitUI()
  end
end

function SettingItemSliderAndLock:InitView()
  self:LinkUI()
  self:RegisterEvent()
end

function SettingItemSliderAndLock:LinkUI()
  self.widgets = {}
  self.widgets.slider = self.root:getChild("slider")
  self.widgets.titleText = self.root:getChild("title")
  self.widgets.valueBtn = self.root:getChild("valueBtn")
  self.widgets.valueText = self.root:getChild("value")
  self.widgets.lockCheck = self.root:getChild("buttonLock")
  self.bgColor = {}
  self.bgColor[1] = {
    r = 255,
    g = 255,
    b = 255
  }
  self.bgColor[2] = {
    r = 234,
    g = 234,
    b = 234
  }
  self.bgColor[3] = {
    r = 223,
    g = 223,
    b = 223
  }
  GetInst("UGCCommon"):SetSliderOperateOffset(self.widgets.slider)
end

function SettingItemSliderAndLock:ReinitUI()
  local isLock = false
  if self.config.getlock then
    isLock = self.config:getlock()
  end
  if self.widgets.slider then
    if self.deep and self.deep > 1 and self.deep < 5 then
      local bgLayer = self.deep - 1
      local mask = self.widgets.slider:getChild("mask")
      local maskImage = tolua.cast(mask, "miniui.GImage")
      if maskImage and self.bgColor[bgLayer] then
        maskImage:setColor(self.bgColor[bgLayer])
        if self.parent and self.parent.config and self.parent.config.uiType == "SwitchButtonList" and self.parent.config.margins == false then
          bgLayer = bgLayer - 1
          if bgLayer < 1 then
            bgLayer = 1
          end
          maskImage:setColor(self.bgColor[bgLayer])
        end
      end
    end
    local minVal = self.config.minValue
    local maxVal = self.config.maxValue
    self.isNumber = false
    self.widgets.slider:setWholeNumbers(self.isNumber)
    if self.widgets.slider.setUseNewCalpre then
      self.widgets.slider:setUseNewCalpre(true)
    end
    if minVal and maxVal then
      self.widgets.slider:setMin(minVal)
      self.widgets.slider:setMax(maxVal)
      local stepVal = self.config.stepValue
      if stepVal and 0 < maxVal - minVal then
        self.isNumber = 1 <= stepVal
        stepVal = stepVal / (maxVal - minVal)
      else
        stepVal = 0.01
      end
      self.widgets.slider:setWholeNumbers(self.isNumber)
    end
    if self.config.getValue then
      local curVal = self.config:getValue(self.param.teamid)
      if curVal and curVal.value then
        local valClamped = clamp(curVal.value, minVal, maxVal)
        self.widgets.slider:setValue(valClamped)
        self:UpdateValueText(valClamped)
      end
    end
    self:AdjustValueBtn()
  end
  if self.widgets.titleText and self.config.text then
    self.widgets.titleText:setText(self.config.text)
  end
  if self.widgets.lockCheck then
    self.widgets.lockCheck:setSelected(isLock)
  end
end

function SettingItemSliderAndLock:RegisterEvent()
  self.evKeyLockCheck = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.lockCheck, UIEventType_Click, function(obj, context)
    self:OnLockBtnClicked(obj, context)
  end)
  self.evKeyValueBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.valueBtn, UIEventType_Click, function(obj, context)
    self:OnValueBtnClicked(obj, context)
  end)
  self.evKeySliderChanged = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.slider, UIEventType_Changed, function(obj, context)
    self:OnSliderValueChanged(obj, context)
  end)
end

function SettingItemSliderAndLock:OnRemove()
  if self.evKeyLockCheck then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.lockCheck, self.evKeyLockCheck)
    self.evKeyLockCheck = nil
  end
  if self.evKeyValueBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.valueBtn, self.evKeyValueBtn)
    self.evKeyValueBtn = nil
  end
  if self.evKeySliderChanged then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.slider, self.evKeySliderChanged)
    self.evKeySliderChanged = nil
  end
  self.msgHandler:unregByEventTab(self._EventList)
end

function SettingItemSliderAndLock:EventTab()
  local switch = {
    [GameBaseSettingUIDef.common.NUMBER_INPUT_RES] = function(eventName, param)
      if param.uiNode == self.root then
        self:OnNumberInputSetResult(param.result)
      end
    end
  }
  return switch
end

function SettingItemSliderAndLock:OnLockBtnClicked(obj, context)
  local isSelected = self.widgets.lockCheck:isSelected()
  if self.config and self.config.setlock then
    self.config:setlock(isSelected)
  end
  self:OnSliderValueChanged()
  self:CloseNumberInput()
end

function SettingItemSliderAndLock:OnSliderValueChanged(obj, context)
  local value = self.widgets.slider:getValue()
  self:UpdateValueText(value)
  if self.config and self.config.setValue then
    self.config:setValue({value = value}, self.param.teamid)
  end
  self:CloseNumberInput()
end

function SettingItemSliderAndLock:UpdateValueText(value)
  local suffix = self:GetValueTextSuffix()
  local valueStr = ""
  if self.widgets.valueText then
    if self.isNumber then
      valueStr = string.format("%d", value)
    else
      valueStr = string.format("%.1f", value)
    end
    self.widgets.valueText:setText(valueStr .. suffix)
  end
end

function SettingItemSliderAndLock:OnValueBtnClicked(obj, context)
  local basePos = self.root:localToGlobal({x = 0, y = 0})
  local pos = self.widgets.valueBtn:getPosition()
  pos.x = pos.x + self.widgets.valueBtn:getWidth() / 2 + basePos.x
  pos.y = pos.y + self.widgets.valueBtn:getHeight() / 2 + basePos.y
  local defVal = 0
  if self.config and self.config.getValue then
    local curVal = self.config:getValue(self.param.teamid)
    if curVal and curVal.value then
      if self.isNumber then
        defVal = string.format("%d", tostring(curVal.value))
      else
        defVal = string.format("%.1f", tostring(curVal.value))
      end
    end
  end
  local cfg = {
    minValue = self.config.minValue,
    maxValue = self.config.maxValue,
    enablePoint = not self.isNumber,
    defaultValue = defVal
  }
  self.msgHandler:dispatcher(GameBaseSettingUIDef.common.TOGGLE_NUMBER_INPUT, {
    cfg = cfg,
    pos = pos,
    uiNode = self.root
  })
end

function SettingItemSliderAndLock:CloseNumberInput()
  self.msgHandler:dispatcher(GameBaseSettingUIDef.common.CLOSE_NUMBER_INPUT)
end

function SettingItemSliderAndLock:OnNumberInputSetResult(result)
  if not (self.config and self.config.minValue) or not self.config.maxValue then
    return
  end
  local value = clamp(result, self.config.minValue, self.config.maxValue)
  if self.widgets.slider then
    self.widgets.slider:setValue(value)
  end
  self:UpdateValueText(value)
  if self.config.setValue then
    self.config:setValue({value = value}, self.param.teamid)
  end
end

function SettingItemSliderAndLock:GetValueTextSuffix()
  if not self.config or not self.config.id then
    return ""
  end
  if self.config.id == GameBaseSettingUtils.RuleId.GameTime then
    return GetS(102060)
  else
    return ""
  end
end

function SettingItemSliderAndLock:HasSuffix()
  if not self.config or not self.config.id then
    return false
  end
  if self.config.id == GameBaseSettingUtils.RuleId.GameTime then
    return true
  end
  return false
end

function SettingItemSliderAndLock:AdjustValueBtn()
  if not self.widgets.valueBtn then
    return
  end
  if self:HasSuffix() then
    self.widgets.valueBtn:setWidth(64)
  else
    self.widgets.valueBtn:setWidth(54)
  end
end

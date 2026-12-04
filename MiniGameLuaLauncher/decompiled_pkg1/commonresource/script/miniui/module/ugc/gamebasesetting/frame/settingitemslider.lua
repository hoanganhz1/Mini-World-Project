local SettingItemSlider = ClassEx("SettingItemSlider", ClassList.SettingItemBase)

function SettingItemSlider:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
    self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
    self._EventList = self:EventTab()
    self.msgHandler:regByEventTab(self._EventList)
  end
  self:Refresh()
end

function SettingItemSlider:Refresh()
  if self.root and self.config then
    self:ReinitUI()
  end
end

function SettingItemSlider:InitView()
  self:LinkUI()
  self:RegisterEvent()
end

function SettingItemSlider:LinkUI()
  self.widgets = {}
  self.widgets.bg = self.root:getChild("bg")
  self.widgets.slider = self.root:getChild("slider")
  self.widgets.titleText = self.root:getChild("title")
  self.widgets.valueBtn = self.root:getChild("valueBtn")
  self.widgets.valueText = self.root:getChild("value")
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
  if self.config and self.config.id == "GameExpSlider" and self.param and self.param.level then
    self.level = self.param.level
  end
end

function SettingItemSlider:ReinitUI()
  local isLock = false
  if self.config.getLock then
    isLock = self.config:getLock()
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
    local minVal, maxVal = self:GetMinAndMax()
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
      if self.config.id == GameBaseSettingUtils.RuleId.GameTeamPlayerNum then
        self.isNumber = true
      end
      self.widgets.slider:setWholeNumbers(self.isNumber)
    end
    if self.config.getValue then
      local curVal = self.config:getValue(self:GetValIndex())
      if curVal and curVal.value then
        local valClamped = clamp(curVal.value, minVal, maxVal)
        self:UpdateValue(valClamped)
      end
    end
    self:AdjustValueBtn()
    self.widgets.slider:setTouchable(not isLock)
  end
  if self.widgets.titleText and self.config.text then
    self.widgets.titleText:setText(self.config.text)
    if self.config and self.config.id == "GameExpSlider" and self.level then
      self.widgets.titleText:setText(self.config.text .. tostring(self.level))
    end
  end
end

function SettingItemSlider:RegisterEvent()
  self.evKeySliderChanged = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.slider, UIEventType_Changed, function(obj, context)
    self:OnSliderValueChanged(obj, context)
  end)
  self.evKeyValueBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.valueBtn, UIEventType_Click, function(obj, context)
    self:OnValueBtnClicked(obj, context)
  end)
end

function SettingItemSlider:OnRemove()
  if self.evKeySliderChanged then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.slider, self.evKeySliderChanged)
    self.evKeySliderChanged = nil
  end
  if self.evKeyValueBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.valueBtn, self.evKeyValueBtn)
    self.evKeyValueBtn = nil
  end
  self.msgHandler:unregByEventTab(self._EventList)
end

function SettingItemSlider:EventTab()
  local switch = {
    [GameBaseSettingUIDef.common.NUMBER_INPUT_RES] = function(eventName, param)
      if param.uiNode == self.root then
        self:OnNumberInputSetResult(param.result)
      end
    end,
    [GameBaseSettingUIDef.common.SKY_CHANGE_TIME_NODE] = function(eventName, param)
      if self.config and self.config.refreshForChangeTime then
        self:Refresh()
      end
    end,
    [GameBaseSettingUIDef.common.SKY_CHANGE_TEMPLATE] = function(eventName, param)
      if self.config and self.config.refreshForSkyTemplate then
        self:Refresh()
      end
    end,
    [GameBaseSettingUIDef.common.POSTPROCESS_CHANGE_TEMPLATE] = function(eventName, param)
      if self.config and self.config.refreshForPostProcessTemplate then
        self:Refresh()
      end
    end
  }
  return switch
end

function SettingItemSlider:OnSliderValueChanged(obj, context)
  local value = self.widgets.slider:getValue()
  if self.config.id == GameBaseSettingUtils.RuleId.GameSkyTime then
    local timeNodes = EnvSetData:GetTimeNodeTimes()
    value = (value - 2) % #timeNodes + 1
  end
  self:UpdateValueText(value)
  if self.config and self.config.setValue then
    self:SetConfigValue(value)
  end
  self:ProcessEnvSetting(value)
  self:CloseNumberInput()
end

function SettingItemSlider:ProcessEnvSetting(value)
  if self.config.id == GameBaseSettingUtils.RuleId.GameSkyTime then
    local timeNodes = EnvSetData:GetTimeNodeTimes()
    if timeNodes[value] then
      CurWorld:setGameRule(GMRULE_CURTIME, 8, timeNodes[value])
    end
    self.msgHandler:dispatcher(GameBaseSettingUIDef.common.SKY_CHANGE_TIME_NODE)
  elseif self.config.refreshForSkyTemplate and EnvSetData:IsSkyTemplateNotModify() then
    self.msgHandler:dispatcher(GameBaseSettingUIDef.common.SKY_PARAM_CHANGE)
  elseif self.config.refreshForPostProcessTemplate and EnvSetData:IsPostProcessTemplateNotModify() then
    self.msgHandler:dispatcher(GameBaseSettingUIDef.common.POSTPROCESS_PARAM_CHANGE)
  end
end

function SettingItemSlider:UpdateValue(value)
  self:UpdateValueText(value)
  if self.config.id == GameBaseSettingUtils.RuleId.GameSkyTime then
    local timeNodes = EnvSetData:GetTimeNodeTimes()
    value = value % #timeNodes + 1
  end
  self.widgets.slider:setValue(value)
end

function SettingItemSlider:UpdateValueText(value)
  local suffix = self:GetValueTextSuffix()
  local valueStr = ""
  if self.widgets.valueText then
    if self.config.id == GameBaseSettingUtils.RuleId.GameSkyTime then
      local timeNodes = EnvSetData:GetTimeNodeTimes()
      if timeNodes[value] then
        valueStr = tostring(timeNodes[value])
      end
    elseif self.isNumber then
      valueStr = string.format("%d", value)
    else
      valueStr = string.format("%.1f", value)
    end
    self.widgets.valueText:setText(valueStr .. suffix)
  end
end

function SettingItemSlider:OnValueBtnClicked(obj, context)
  local basePos = self.root:localToGlobal({x = 0, y = 0})
  local pos = self.widgets.valueBtn:getPosition()
  pos.x = pos.x + self.widgets.valueBtn:getWidth() / 2 + basePos.x
  pos.y = pos.y + self.widgets.valueBtn:getHeight() / 2 + basePos.y
  local defVal = 0
  if self.config and self.config.getValue then
    local curVal = self.config:getValue(self:GetValIndex())
    if curVal and curVal.value then
      if self.isNumber then
        defVal = string.format("%d", tostring(curVal.value))
      else
        defVal = string.format("%.1f", tostring(curVal.value))
      end
    end
  end
  local minVal, maxVal = self:GetMinAndMax()
  local cfg = {
    minValue = minVal,
    maxValue = maxVal,
    enablePoint = not self.isNumber,
    defaultValue = defVal
  }
  self.msgHandler:dispatcher(GameBaseSettingUIDef.common.TOGGLE_NUMBER_INPUT, {
    cfg = cfg,
    pos = pos,
    uiNode = self.root,
    btn = self.widgets.valueBtn
  })
end

function SettingItemSlider:CloseNumberInput()
  self.msgHandler:dispatcher(GameBaseSettingUIDef.common.CLOSE_NUMBER_INPUT)
end

function SettingItemSlider:OnNumberInputSetResult(result)
  if not (self.config and self.config.minValue) or not self.config.maxValue then
    return
  end
  local minVal, maxVal = self:GetMinAndMax()
  local value = clamp(result, minVal, maxVal)
  if self.widgets.slider then
    self.widgets.slider:setValue(value)
  end
  if self.config.id == GameBaseSettingUtils.RuleId.GameSkyTime then
    local timeNodes = EnvSetData:GetTimeNodeTimes()
    value = (value - 2) % #timeNodes + 1
  end
  self:UpdateValueText(value)
  if self.config and self.config.setValue then
    self:SetConfigValue(value)
  end
  self:ProcessEnvSetting(value)
end

function SettingItemSlider:GetValueTextSuffix()
  if not self.config or not self.config.id then
    return ""
  end
  if self.config.id == GameBaseSettingUtils.RuleId.GameEndTime then
    return GetS(102059)
  elseif self.config.id == GameBaseSettingUtils.RuleId.GameReviewMode or self.config.id == GameBaseSettingUtils.RuleId.GameReviewInvulnerable or self.config.id == GameBaseSettingUtils.RuleId.GameGpoisonSafeTime or self.config.id == GameBaseSettingUtils.RuleId.GameRuleCountDown then
    return GetS(6283)
  elseif self.config.id == GameBaseSettingUtils.RuleId.GameGpoisonSafe then
    return GetS(8005)
  else
    return ""
  end
end

function SettingItemSlider:GetValIndex()
  local index = self.param.teamid
  if self.config and self.config.id == "GameExpSlider" and self.level then
    index = self.level
  end
  return index
end

function SettingItemSlider:SetConfigValue(val)
  local index = self:GetValIndex()
  local param = {value = val, slider = self}
  local ret = self.config:setValue(param, index or -1)
  if ret == 1 and self.config.id == GameBaseSettingUtils.RuleId.GamePlayerLimitNum then
    self:UpdateValue(20)
  end
end

function SettingItemSlider:HasSuffix()
  if not self.config or not self.config.id then
    return false
  end
  if self.config.id == GameBaseSettingUtils.RuleId.GameEndTime or self.config.id == GameBaseSettingUtils.RuleId.GameReviewMode or self.config.id == GameBaseSettingUtils.RuleId.GameReviewInvulnerable or self.config.id == GameBaseSettingUtils.RuleId.GameGpoisonSafeTime or self.config.id == GameBaseSettingUtils.RuleId.GameRuleCountDown or self.config.id == GameBaseSettingUtils.RuleId.GameGpoisonSafe then
    return true
  end
  return false
end

function SettingItemSlider:AdjustValueBtn()
  if not self.widgets.valueBtn then
    return
  end
  if self:HasSuffix() then
    self.widgets.valueBtn:setWidth(64)
  else
    self.widgets.valueBtn:setWidth(54)
  end
end

function SettingItemSlider:GetMinAndMax()
  local minVal = 0
  local maxVal = 0
  if self.config and self.config.getValue then
    local curVal = self.config:getValue(self:GetValIndex())
    minVal = self.config.minValue
    maxVal = self.config.maxValue
    if self.config.id == GameBaseSettingUtils.RuleId.GameTeamPlayerNum then
      if self.config.nextplayer then
        if 0 == self.config.nextplayer and 0 == curVal.value then
          minVal = 0
          maxVal = 0
        else
          minVal = self.config.minValue
          if 0 == curVal.value then
            minVal = 0
          end
          maxVal = self.config.nextplayer + curVal.value
          if maxVal > self.config.maxValue then
            maxVal = self.config.maxValue
          end
        end
      end
    elseif self.config.id == GameBaseSettingUtils.RuleId.GamePlayerLimitNum and self.config.getMaxValue then
      maxVal = self.config:getMaxValue()
    end
  end
  return minVal, maxVal
end

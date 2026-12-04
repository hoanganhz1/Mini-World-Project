local SettingItemMinAndMax = ClassEx("SettingItemMinAndMax", ClassList.SettingItemBase)

function SettingItemMinAndMax:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
    self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
    self._EventList = self:EventTab()
    self.msgHandler:regByEventTab(self._EventList)
  end
  self:Refresh()
end

function SettingItemMinAndMax:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.title = self.root:getChild("title")
    self.widgets.minValueBtn = self.root:getChild("minValueBtn")
    self.widgets.minValueText = self.root:getChild("minValue")
    self.widgets.maxValueBtn = self.root:getChild("maxValueBtn")
    self.widgets.maxValueText = self.root:getChild("maxValue")
    self.evKeyMinValueBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.minValueBtn, UIEventType_Click, function(obj, context)
      self:OnValueBtnClicked(1)
    end)
    self.evKeyMaxValueBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.maxValueBtn, UIEventType_Click, function(obj, context)
      self:OnValueBtnClicked(2)
    end)
  end
end

function SettingItemMinAndMax:Refresh()
  if self.config then
    self.widgets.title:setText(self.config.text or "")
    local value = self.config.getValue()
    if value then
      self.valueMin = value.min
      self.valueMax = value.max
      self.widgets.minValueText:setText(value.min)
      self.widgets.maxValueText:setText(value.max)
    end
  end
end

function SettingItemMinAndMax:OnRemove()
  if self.evKeyMinValueBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.minValueBtn, self.evKeyMinValueBtn)
    self.evKeyMinValueBtn = nil
  end
  if self.evKeyMaxValueBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.maxValueBtn, self.evKeyMaxValueBtn)
    self.evKeyMaxValueBtn = nil
  end
  self.msgHandler:unregByEventTab(self._EventList)
end

function SettingItemMinAndMax:EventTab()
  local switch = {
    [GameBaseSettingUIDef.common.NUMBER_INPUT_RES] = function(eventName, param)
      if param.uiNode == self.root then
        self:OnNumberInputSetResult(param.result)
      end
    end,
    [GameBaseSettingUIDef.common.NUMBER_CLOSE_RES] = function(eventName, param)
      if param.uiNode == self.root and (self.config.id == "GameExpLevelZoom" or self.config.id == "GameExpZoom") then
        self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_ExpSetQuickSet)
      end
    end
  }
  return switch
end

function SettingItemMinAndMax:OnButtonClick(obj, context)
  if not self.widgets.button or self.config then
  end
end

function SettingItemMinAndMax:OnValueBtnClicked(type)
  if not self.config then
    return
  end
  self.curType = type
  local btn = self.widgets.minValueBtn
  if type == 1 then
    btn = self.widgets.minValueBtn
  elseif type == 2 then
    btn = self.widgets.maxValueBtn
  end
  if not (btn and self.config) or not self.config.getValue then
    return
  end
  local basePos = self.root:localToGlobal({x = 0, y = 0})
  local pos = btn:getPosition()
  pos.x = pos.x + btn:getWidth() / 2 + basePos.x
  pos.y = pos.y + btn:getHeight() / 2 + basePos.y
  local cfg = {
    minValue = 0,
    maxValue = 50,
    enablePoint = false,
    defaultValue = 0
  }
  if self.config.getMinSize then
    cfg.minValue = self.config:getMinSize()
  end
  if self.config.getMaxSize then
    cfg.maxValue = self.config:getMaxSize()
  end
  local value = self.config.getValue()
  if value then
    if type == 1 then
      cfg.defaultValue = value.min
    elseif type == 2 then
      cfg.defaultValue = value.max
    end
  end
  self.msgHandler:dispatcher(GameBaseSettingUIDef.common.TOGGLE_NUMBER_INPUT, {
    cfg = cfg,
    pos = pos,
    uiNode = self.root
  })
end

function SettingItemMinAndMax:CloseNumberInput()
  self.msgHandler:dispatcher(GameBaseSettingUIDef.common.CLOSE_NUMBER_INPUT)
end

function SettingItemMinAndMax:OnNumberInputSetResult(result)
  local value = result
  if self.curType == 1 then
    self.valueMin = value
    self.widgets.minValueText:setText(value)
  elseif self.curType == 2 then
    self.valueMax = value
    self.widgets.maxValueText:setText(value)
  end
  if self.valueMin >= self.valueMax then
    SceneEditorShowCenterTip(GetS(34274), false, nil, true)
  end
  if self.config.setValue then
    self.config:setValue(self.valueMin, self.valueMax)
  end
end

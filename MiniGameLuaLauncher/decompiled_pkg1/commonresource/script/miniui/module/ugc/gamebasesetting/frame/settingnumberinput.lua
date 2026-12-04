local SettingNumberInput = ClassEx("SettingNumberInput")

function SettingNumberInput:Init(param)
  if not param.parent then
    return
  end
  self.parent = param.parent
  self.mask = param.mask
  self.result = nil
  self.decNumber = 1
  self.minValue = 0
  self.maxValue = 1000
  self.hasPoint = false
  self.isNegetive = false
  self.isEnablePoint = false
  self.isEnableNegative = true
  self.result = "0"
  self:CreateFuiNode()
  self:LinkUI()
  self.numberStringList = {
    "1",
    "2",
    "3",
    "4",
    "5",
    "6",
    "7",
    "8",
    "9",
    "-",
    "0",
    "."
  }
  self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
  self._EventList = self:EventTab()
  self.msgHandler:regByEventTab(self._EventList)
end

function SettingNumberInput:OnShow(param)
  if not param or not param.cfg then
    return
  end
  if self.mainPanel then
    self.mainPanel:setVisible(true)
  end
  self.isPreClearState = false
  self:UnRegisterEvent()
  self:RegisterEvent()
  self.paramData = param.cfg
  self.callUINode = param.uiNode
  self.btn = param.btn
  if param.pos then
    self:UpdateUI(param.pos)
  end
  self.hasPoint = false
  self.isNegetive = false
  self:UpdateSetting()
  self:UpdateResult()
  self.widgets.numberBtnList:setNumItems(#self.numberStringList)
  if self.mask then
    self.mask:setVisible(true)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.mainPanel, UIEventType_Exit, function()
    if self.regKey then
      GetInst("MiniUIScheduler"):unreg(self.regKey)
      self.regKey = nil
    end
  end)
  if self.regKey then
    GetInst("MiniUIScheduler"):unreg(self.regKey)
    self.regKey = nil
  end
  if self.btn then
    self.regKey = GetInst("MiniUIScheduler"):regGloabel(function()
      local basePos = self.callUINode:localToGlobal({x = 0, y = 0})
      local pos = self.btn:getPosition()
      pos.x = pos.x + self.btn:getWidth() / 2 + basePos.x
      pos.y = pos.y + self.btn:getHeight() / 2 + basePos.y
      self:UpdateUI(pos)
    end, 0.1, 36000, 0, false)
  end
end

function SettingNumberInput:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
  if self.mask then
    self.mask:setVisible(false)
  end
  self:UnRegisterEvent()
  if self.regKey then
    GetInst("MiniUIScheduler"):unreg(self.regKey)
    self.regKey = nil
  end
end

function SettingNumberInput:OnToggleShowState(param)
  if not self.mainPanel:isVisible() then
    self:OnShow(param)
  else
    self:OnHide()
  end
end

function SettingNumberInput:OnRemove()
  self:UnRegisterEvent()
  self.msgHandler:unregByEventTab(self._EventList)
  if self.regKey then
    GetInst("MiniUIScheduler"):unreg(self.regKey)
    self.regKey = nil
  end
end

function SettingNumberInput:LinkUI()
  self.widgets = {}
  if not self.mainPanel then
    return
  end
  self.widgets.numberBtnList = self.mainPanel:getChild("btnList")
  self.widgets.resText = self.mainPanel:getChild("numText")
  self.widgets.backBtn = self.mainPanel:getChild("backBtn")
  self.widgets.triImg = self.mainPanel:getChild("triImg")
end

function SettingNumberInput:RegisterEvent()
  self.evKeyBackBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.backBtn, UIEventType_Click, function(obj, context)
    self:OnBackBtnClicked(obj, context)
  end)
  self.evKeyNumberBtnListClickItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.numberBtnList, UIEventType_ClickItem, function(obj, context)
    self:OnNumberListItemClicked(obj, context)
  end)
  GetInst("MiniUIComponents"):setCallback(self.widgets.numberBtnList, "GList.itemRenderer", function(comp, idx, obj)
    self:OnNumberListItemRenderer(comp, idx, obj)
  end)
  local keys = {
    InputKeyCode.SDLK_0,
    InputKeyCode.SDLK_1,
    InputKeyCode.SDLK_2,
    InputKeyCode.SDLK_3,
    InputKeyCode.SDLK_4,
    InputKeyCode.SDLK_5,
    InputKeyCode.SDLK_6,
    InputKeyCode.SDLK_7,
    InputKeyCode.SDLK_8,
    InputKeyCode.SDLK_9,
    InputKeyCode.SDLK_KP0,
    InputKeyCode.SDLK_KP1,
    InputKeyCode.SDLK_KP2,
    InputKeyCode.SDLK_KP3,
    InputKeyCode.SDLK_KP4,
    InputKeyCode.SDLK_KP5,
    InputKeyCode.SDLK_KP6,
    InputKeyCode.SDLK_KP7,
    InputKeyCode.SDLK_KP8,
    InputKeyCode.SDLK_KP9,
    InputKeyCode.SDLK_PERIOD,
    InputKeyCode.SDLK_KP_PERIOD,
    InputKeyCode.SDLK_MINUS,
    InputKeyCode.SDLK_KP_MINUS,
    InputKeyCode.SDLK_BACKSPACE
  }
  if self.keyCodeEventKey then
    GetInst("UGCCommon"):unRegKeyboradEvent(self.keyCodeEventKey)
  end
  self.keyCodeEventKey = GetInst("UGCCommon"):AutoRegKeyboardEvents(self.mainPanel, keys, function(keyCode, isDown, param)
    self:OnKeyDown(keyCode, isDown)
  end)
end

function SettingNumberInput:UnRegisterEvent()
  if self.evKeyBackBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.backBtn, self.evKeyBackBtn)
    self.evKeyBackBtn = nil
  end
  if self.evKeyNumberBtnListClickItem then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.numberBtnList, self.evKeyNumberBtnListClickItem)
    self.evKeyNumberBtnListClickItem = nil
  end
  if self.keyCodeEventKey then
    GetInst("UGCCommon"):unRegKeyboradEvent(self.keyCodeEventKey)
    self.keyCodeEventKey = nil
  end
end

function SettingNumberInput:EventTab()
  local switch = {
    [GameBaseSettingUIDef.common.TOGGLE_NUMBER_INPUT] = function(eventName, param)
      self:OnToggleShowState(param)
    end,
    [GameBaseSettingUIDef.common.OPEN_NUMBER_INPUT] = function(eventName, param)
      self:OnShow(param)
    end,
    [GameBaseSettingUIDef.common.CLOSE_NUMBER_INPUT] = function(eventName, param)
      self:OnHide(param)
    end
  }
  return switch
end

function SettingNumberInput:OnNumberListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    if self.numberStringList[idx + 1] then
      item:setText(self.numberStringList[idx + 1])
      item:setTitleFontSize(32)
    end
    if self.numberStringList[idx + 1] == "." then
      self:SetItemEnabled(item, self.isEnablePoint)
    elseif self.numberStringList[idx + 1] == "-" then
      self:SetItemEnabled(item, self.isEnableNegative)
    end
  end
end

function SettingNumberInput:OnNumberListItemClicked(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local text = item:getTitle()
  self:OnNumberKeyInput(text)
end

function SettingNumberInput:OnBackBtnClicked(context)
  self:OnBackKeyInput()
end

function SettingNumberInput:OnNumberKeyInput(text)
  if not self.result or self.isPreClearState then
    self.result = "0"
    self.isPreClearState = false
  end
  local firstChar = string.sub(self.result, 1, 1)
  local secondChar = string.sub(self.result, 2)
  local isNegZero = firstChar == "-" and secondChar and secondChar == "0"
  local lenPrevResult = #self.result
  local isOneCharZero = lenPrevResult <= 1 and firstChar == "0"
  local toNum = tonumber(text)
  if toNum then
    if isOneCharZero then
      self.result = text
    elseif isNegZero then
      self.result = "-" .. text
    else
      self.result = self.result .. text
    end
  elseif text == "." then
    local maxResLen = self:GetRealmaxValue(true)
    if lenPrevResult < maxResLen and not self.hasPoint then
      self.result = self.result .. text
      self.hasPoint = true
    end
  elseif text == "-" then
    if firstChar == text then
      if #self.result >= 2 then
        self.result = string.sub(self.result, 2)
      else
        self.result = "0"
      end
      self.isNegetive = false
    else
      self.result = text .. self.result
      self.isNegetive = true
    end
  end
  local maxResLen = self:GetRealmaxValue()
  local newLen = maxResLen
  if self.hasPoint then
    local resList = StringSplit(self.result, "%.")
    if type(resList) == "table" and 2 <= #resList then
      newLen = #resList[1] + 1 + self.decNumber
    end
    if self.paramData.decNumber and self.paramData.decNumber > 0 then
      self.result = string.sub(self.result, 1, newLen)
    else
      self.result = string.sub(self.result, 1, math.min(maxResLen, newLen))
    end
  elseif maxResLen < #self.result then
    self.result = string.sub(self.result, 1, maxResLen)
  end
  self:ClampValue()
  self:SetResultText(self.result, true)
end

function SettingNumberInput:OnBackKeyInput()
  if not self.result or #self.result <= 1 then
    self.result = "0"
    self.isNegetive = false
    self.hasPoint = false
    self:ClampValue()
    self:SetResultText(self.result, true)
    return
  end
  local lenResult = #self.result
  local lastChar = string.sub(self.result, lenResult)
  if not lastChar then
    return
  end
  if lastChar == "." then
    self.hasPoint = false
  end
  local firstChar = string.sub(self.result, 1, 1)
  local secondChar = string.sub(self.result, 2)
  local isNegSingleDigit = firstChar == "-" and secondChar and lenResult == 2
  if not isNegSingleDigit then
    self.result = string.sub(self.result, 1, lenResult - 1)
  else
    self.result = "0"
  end
  self:SetResultText(self.result, true)
end

function SettingNumberInput:OnKeyDown(keyCode, isDown)
  if isDown then
    if keyCode >= InputKeyCode.SDLK_0 and keyCode <= InputKeyCode.SDLK_9 then
      self:OnNumberKeyInput(tostring(keyCode - InputKeyCode.SDLK_0))
    elseif keyCode >= InputKeyCode.SDLK_KP0 and keyCode <= InputKeyCode.SDLK_KP9 then
      self:OnNumberKeyInput(tostring(keyCode - InputKeyCode.SDLK_KP0))
    elseif keyCode == InputKeyCode.SDLK_PERIOD or keyCode == InputKeyCode.SDLK_KP_PERIOD then
      if self.isEnablePoint then
        self:OnNumberKeyInput(".")
      end
    elseif keyCode == InputKeyCode.SDLK_MINUS or keyCode == InputKeyCode.SDLK_KP_MINUS then
      if self.isEnableNegative then
        self:OnNumberKeyInput("-")
      end
    elseif keyCode == InputKeyCode.SDLK_BACKSPACE then
      self:OnBackKeyInput()
    end
  end
end

function SettingNumberInput:ClampValue()
  local resNum = tonumber(self.result)
  if self.minValueClamp and resNum < self.minValue then
    resNum = self.minValue
  end
  if resNum > self.maxValue then
    resNum = self.maxValue
  end
  if resNum ~= tonumber(self.result) then
    if self.hasPoint then
      if resNum > math.floor(resNum) then
        self.result = string.format("%.1f", resNum)
      else
        self.result = resNum .. "."
      end
    else
      self.result = string.format("%d", resNum)
    end
  end
end

function SettingNumberInput:GetRealmaxValue(forcePoint)
  local strMax = tostring(self.maxValue)
  local maxResLen = #strMax
  if self.hasPoint or forcePoint then
    maxResLen = maxResLen + 2
  end
  if self.isNegetive then
    maxResLen = maxResLen + 1
  end
  return maxResLen
end

function SettingNumberInput:SetItemEnabled(item, state)
  if not item then
    return
  end
  if state then
    item:setGrayed(false)
    item:setTitleColor({
      r = 0,
      g = 0,
      b = 0
    })
    item:setTouchable(true)
  else
    item:setTitleColor({
      r = 153,
      g = 153,
      b = 153
    })
    item:setTouchable(false)
  end
end

function SettingNumberInput:SetResultText(resText, isSendMsg)
  self.widgets.resText:setColor({
    r = 44,
    g = 44,
    b = 44
  })
  self.widgets.resText:setText(resText)
  if isSendMsg then
    self.msgHandler:dispatcher(GameBaseSettingUIDef.common.NUMBER_INPUT_RES, {
      result = tonumber(resText),
      uiNode = self.callUINode
    })
  end
  self.result = resText
end

function SettingNumberInput:SetResultPreClear()
  self.isPreClearState = true
  self.widgets.resText:setColor({
    r = 202,
    g = 202,
    b = 202
  })
end

function SettingNumberInput:UpdateSetting()
  if not self.paramData then
    self.minValue = 0
    self.maxValue = 999
    self.isEnablePoint = true
    self.isEnableNegative = true
  end
  if self.paramData.minValue then
    self.minValue = self.paramData.minValue
  else
    self.minValue = 0
  end
  if self.paramData.maxValue then
    self.maxValue = self.paramData.maxValue
  else
    self.maxValue = 999
  end
  if self.maxValue < self.minValue then
    self.maxValue = self.minValue + 1
  end
  if self.paramData.enablePoint then
    self.isEnablePoint = true
  else
    self.isEnablePoint = false
  end
  if self.paramData.minValue < 0 then
    self.isEnableNegative = true
  else
    self.isEnableNegative = false
  end
  if self.paramData.decNumber and 0 < self.paramData.decNumber then
    self.decNumber = self.paramData.decNumber
  end
  if self.paramData then
    self.minValueClamp = self.paramData.minValueClamp
  end
end

function SettingNumberInput:UpdateUI(pos)
  local size = self.mainPanel:getSize()
  local triSize = self.widgets.triImg:getSize()
  local padding = 10
  local top = pos.y - size.height - triSize.height - padding
  local halfTop = pos.y - (size.height + triSize.height) / 2 - padding
  local left = pos.x - size.width - triSize.width - padding
  local resPos = {x = 0, y = 0}
  local resTriPos = {x = 0, y = 0}
  if 0 < top then
    resPos = {
      x = pos.x - (size.width + triSize.width) / 2,
      y = top
    }
    resTriPos = {
      x = size.width / 2,
      y = size.height - triSize.height / 2
    }
    self.widgets.triImg:setRotation(90)
  elseif 0 < left and 0 < halfTop then
    resPos = {
      x = pos.x - size.width - triSize.width - padding,
      y = pos.y - (size.height + triSize.height) / 2
    }
    resTriPos = {
      x = size.width,
      y = size.height / 2
    }
    self.widgets.triImg:setRotation(0)
  else
    resPos = {
      x = pos.x - (size.width + triSize.width) / 2,
      y = pos.y + padding + triSize.height / 2
    }
    resTriPos = {
      x = size.width / 2,
      y = -triSize.height / 2
    }
    self.widgets.triImg:setRotation(270)
  end
  if self.parent then
    local pivotFlag = self.parent:isPivotAsAnchor()
    if pivotFlag then
      self.parent:setPivotAsAnchor(false)
    end
    resPos = self.parent:globalToLocal(resPos)
    self.parent:setPivotAsAnchor(pivotFlag)
  end
  self.mainPanel:setPosition(resPos.x, resPos.y)
  self.widgets.triImg:setPosition(resTriPos.x, resTriPos.y)
end

function SettingNumberInput:UpdateResult()
  if self.paramData.defaultValue then
    local toNumberRes = tonumber(self.paramData.defaultValue)
    if type(self.paramData.defaultValue) == "number" or toNumberRes then
      self:SetResultText(tostring(self.paramData.defaultValue), false)
    end
    if toNumberRes ~= 0 then
      self:SetResultPreClear()
    end
  else
    self:SetResultText("0")
  end
end

function SettingNumberInput:IsVisible()
  return self.mainPanel:isVisible()
end

function SettingNumberInput:CreateFuiNode()
  local numberInput = UIPackage:createObject("ugc_resourcesidebar", "SettingNumberInput")
  self.mainPanel = numberInput
  if self.parent then
    self.parent:addChild(numberInput)
  end
  self.mainPanel:setName("settingNumberInput")
  self.mainPanel:setVisible(false)
end

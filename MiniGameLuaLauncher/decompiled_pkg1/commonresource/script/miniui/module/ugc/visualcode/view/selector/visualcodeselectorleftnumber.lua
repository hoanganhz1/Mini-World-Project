local VisualCodeSelectorLeftNumber = ClassEx("VisualCodeSelectorLeftNumber", ClassList.VisualCodeSelectorLeftCommon)

function VisualCodeSelectorLeftNumber:Init(param)
  if not param.root then
    return
  end
  self.mainPanel = param.root
  self.maxLen = 10
  self.hasPoint = false
  self.isNegetive = false
  self.isEnablePoint = false
  self.isEnableNegative = true
  self.result = "0"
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
end

function VisualCodeSelectorLeftNumber:OnShow(paramData, isInit)
  if self.mainPanel then
    self.mainPanel:setVisible(true)
  end
  self.isPreClearState = false
  self:RegisterEvent()
  if isInit then
    if paramData then
      self.paramData = paramData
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
    else
      self:SetResultText("0")
    end
    self.hasPoint = false
    self.isNegetive = false
    self:UpdatePoint()
    self.isEnableNegative = true
    self.widgets.numberBtnList:setNumItems(#self.numberStringList)
  end
end

function VisualCodeSelectorLeftNumber:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
  self:UnRegisterEvent()
end

function VisualCodeSelectorLeftNumber:OnRemove()
  self:UnRegisterEvent()
end

function VisualCodeSelectorLeftNumber:LinkUI()
  self.widgets = {}
  if not self.mainPanel then
    return
  end
  self.widgets.numberBtnList = self.mainPanel:getChild("btnList")
  self.widgets.resText = self.mainPanel:getChild("numText")
  self.widgets.backBtn = self.mainPanel:getChild("backBtn")
end

function VisualCodeSelectorLeftNumber:RegisterEvent()
  self.evKeyBackBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.backBtn, UIEventType_Click, function(obj, context)
    self:OnBackBtnClicked(context)
  end)
  self.evKeyNumberBtnListClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.numberBtnList, UIEventType_ClickItem, function(obj, context)
    self:OnNumberListItemClicked(context)
  end)
  FuiRegCallBack(self.widgets.numberBtnList, "GList.itemRenderer", function(comp, idx, obj)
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
  self.keyCodeEventKey = GetInst("UGCCommon"):RegKeyboardEvents(keys, cc.handler(self, function(this, keyCode, isDown)
    self:OnKeyDown(keyCode, isDown)
  end))
end

function VisualCodeSelectorLeftNumber:UnRegisterEvent()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.backBtn, self.evKeyBackBtnClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.numberBtnList, self.evKeyNumberBtnListClick)
  if self.keyCodeEventKey then
    GetInst("UGCCommon"):unRegKeyboradEvent(self.keyCodeEventKey)
    self.keyCodeEventKey = nil
  end
end

function VisualCodeSelectorLeftNumber:GetResult()
  return self.result
end

function VisualCodeSelectorLeftNumber:OnNumberListItemRenderer(comp, idx, obj)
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

function VisualCodeSelectorLeftNumber:OnNumberListItemClicked(context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local text = item:getTitle()
  self:OnNumberKeyInput(text)
end

function VisualCodeSelectorLeftNumber:OnBackBtnClicked(context)
  self:OnBackKeyInput()
end

function VisualCodeSelectorLeftNumber:OnNumberKeyInput(text)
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
    local maxResLen = self:GetRealMaxLen()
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
  local maxResLen = self:GetRealMaxLen()
  if maxResLen < #self.result then
    self.result = string.sub(self.result, 1, maxResLen)
  end
  self:SetResultText(self.result, true)
end

function VisualCodeSelectorLeftNumber:OnBackKeyInput()
  if not self.result or #self.result <= 1 then
    self.result = "0"
    self.isNegetive = false
    self.hasPoint = false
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

function VisualCodeSelectorLeftNumber:OnKeyDown(keyCode, isDown)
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

function VisualCodeSelectorLeftNumber:GetRealMaxLen()
  local maxResLen = self.maxLen
  if self.hasPoint then
    maxResLen = maxResLen + 1
  end
  if self.isNegetive then
    maxResLen = maxResLen + 1
  end
  return maxResLen
end

function VisualCodeSelectorLeftNumber:SetItemEnabled(item, state)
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

function VisualCodeSelectorLeftNumber:SetState(enablePoint, enableNegative)
  self.isEnablePoint = enablePoint
  self.isEnableNegative = enableNegative
  self.widgets.numberBtnList:setNumItems(#self.numberStringList)
end

function VisualCodeSelectorLeftNumber:SetResultText(resText, isSendMsg)
  self.widgets.resText:setColor({
    r = 44,
    g = 44,
    b = 44
  })
  self.widgets.resText:setText(resText)
  if isSendMsg then
    local paramList = {
      valuetype = self.paramData.valueType,
      value = tonumber(resText)
    }
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SET_BLOCK_PARAMS, paramList)
  end
  self.result = resText
end

function VisualCodeSelectorLeftNumber:SetResultPreClear()
  self.isPreClearState = true
  self.widgets.resText:setColor({
    r = 202,
    g = 202,
    b = 202
  })
end

function VisualCodeSelectorLeftNumber:UpdatePoint()
  if not self.paramData or not self.paramData.itype then
    self.isEnablePoint = true
  end
  if self.paramData.itype == VisualCodeDef.InputSelectorSubType.Number then
    self.isEnablePoint = false
  else
    self.isEnablePoint = true
  end
end

function VisualCodeSelectorLeftNumber:IsVisible()
  return self.mainPanel:isVisible()
end

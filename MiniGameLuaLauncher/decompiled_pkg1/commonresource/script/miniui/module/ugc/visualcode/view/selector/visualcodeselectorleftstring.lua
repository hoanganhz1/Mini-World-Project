local VisualCodeSelectorLeftString = ClassEx("VisualCodeSelectorLeftString", ClassList.VisualCodeSelectorLeftCommon)

function VisualCodeSelectorLeftString:Init(param)
  if not param.root then
    return
  end
  self.mainPanel = param.root
  self.result = nil
  self:LinkUI()
  self:RegisterEvent()
end

function VisualCodeSelectorLeftString:OnShow(paramData, isInit)
  if self.mainPanel then
    self.mainPanel:setVisible(true)
  end
  if isInit then
    self.result = " "
    if paramData then
      self.paramData = paramData
      if self.paramData.defaultValue then
        self:SetResultText(self.paramData.defaultValue, false)
      else
        self:SetResultText("", false)
      end
    end
  end
end

function VisualCodeSelectorLeftString:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
end

function VisualCodeSelectorLeftString:OnRemove()
  self:UnRegisterEvent()
end

function VisualCodeSelectorLeftString:RegisterEvent()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.inputText, UIEventType_GainFocus, function(obj, context)
    self:onInputTextGainFocus(context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.inputText, UIEventType_LostFocus, function(obj, context)
    self:onInputTextLostFocus(context)
  end)
  FuiRegEventAutoRecycle(self.widgets.inputText, UIEventType_TextChange, cc.handler(self, function(this, context)
    self:OnInputTextChanged()
  end))
end

function VisualCodeSelectorLeftString:UnRegisterEvent()
  UnFuiRegisterEvent(self.widgets.inputText, UIEventType_GainFocus)
  UnFuiRegisterEvent(self.widgets.inputText, UIEventType_TextChange)
end

function VisualCodeSelectorLeftString:LinkUI()
  self.widgets = {}
  if not self.mainPanel then
    return
  end
  self.widgets.inputText = self.mainPanel:getChild("inputField")
end

function VisualCodeSelectorLeftString:GetResult()
  return self:FilterString(self.widgets.inputText:getText())
end

function VisualCodeSelectorLeftString:SetResultText(resText, isSendMsg)
  resText = string.gsub(resText, "[\r\n]+", "")
  if self.paramData.paramId == 1056 then
    if string.sub(resText, 1, 1) == "#" then
      resText = "0x" .. string.sub(resText, 2)
    end
    if not tonumber(resText) or resText == "" then
      resText = "0xF44336"
    end
    if not string.find(resText, "0x") and not string.find(resText, "0X") then
      resText = string.format("0x%X", resText)
    end
  end
  self.widgets.inputText:setText(resText)
  if isSendMsg then
    local paramList = {
      paramid = self.paramData.paramId,
      valuetype = self.paramData.valueType,
      value = resText
    }
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SET_BLOCK_PARAMS, paramList)
  end
end

function VisualCodeSelectorLeftString:onInputTextGainFocus(context)
  self.lastText = self.widgets.inputText:getText()
end

function VisualCodeSelectorLeftString:onInputTextLostFocus(context)
  if AdvancedCreationPlayInputDisabled("") then
    if self.lastText then
      self.widgets.inputText:setText(self.lastText)
    end
    return
  end
  self.widgets.inputText:getText()
  self:SetResultText(self:GetResult(), true)
end

function VisualCodeSelectorLeftString:IsVisible()
  return self.mainPanel:isVisible()
end

function VisualCodeSelectorLeftString:OnInputTextChanged()
  local text = self.widgets.inputText:getText()
  local subText = string.gsub(text, "[\r\n]+", "")
  if subText ~= text then
    self.widgets.inputText:setText(subText)
  end
end

function VisualCodeSelectorLeftString:FilterString(inText)
  local text = inText
  if self:IsFilterString() then
    text = DefMgr:filterString(text, false)
  end
  return text
end

function VisualCodeSelectorLeftString:IsFilterString()
  local blockCfgID = self.paramData.blockCfgID
  if type(blockCfgID) == "number" and (blockCfgID == 3200007 or blockCfgID == 3200002 or blockCfgID == 3160004) then
    return false
  end
  return true
end

local AIEditorSelectorLeftString = ClassEx("AIEditorSelectorLeftString", ClassList.AIEditorSelectorLeftCommon)

function AIEditorSelectorLeftString:Init(param)
  if not param.root then
    return
  end
  self.mainPanel = param.root
  self.result = nil
  self:LinkUI()
  self:RegisterEvent()
end

function AIEditorSelectorLeftString:OnShow(paramData, isInit)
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

function AIEditorSelectorLeftString:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
end

function AIEditorSelectorLeftString:OnRemove()
  self:UnRegisterEvent()
end

function AIEditorSelectorLeftString:RegisterEvent()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.inputText, UIEventType_GainFocus, function(obj, context)
    self:onInputTextGainFocus(context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.inputText, UIEventType_LostFocus, function(obj, context)
    self:onInputTextLostFocus(context)
  end)
  self.widgets.inputText:addEventListener(UIEventType_TextChange, function(context)
    self:OnInputTextChanged()
  end)
end

function AIEditorSelectorLeftString:UnRegisterEvent()
end

function AIEditorSelectorLeftString:LinkUI()
  self.widgets = {}
  if not self.mainPanel then
    return
  end
  self.widgets.inputText = self.mainPanel:getChild("inputField")
end

function AIEditorSelectorLeftString:GetResult()
  return self:FilterString(self.widgets.inputText:getText())
end

function AIEditorSelectorLeftString:SetResultText(resText, isSendMsg)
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
    GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.SET_BLOCK_PARAMS, paramList)
  end
end

function AIEditorSelectorLeftString:onInputTextGainFocus(context)
  self.lastText = self.widgets.inputText:getText()
end

function AIEditorSelectorLeftString:onInputTextLostFocus(context)
  if AdvancedCreationPlayInputDisabled("") then
    if self.lastText then
      self.widgets.inputText:setText(self.lastText)
    end
    return
  end
  self.widgets.inputText:getText()
  self:SetResultText(self:GetResult(), true)
end

function AIEditorSelectorLeftString:IsVisible()
  return self.mainPanel:isVisible()
end

function AIEditorSelectorLeftString:OnInputTextChanged()
  local text = self.widgets.inputText:getText()
  local subText = string.gsub(text, "[\r\n]+", "")
  if subText ~= text then
    self.widgets.inputText:setText(subText)
  end
end

function AIEditorSelectorLeftString:FilterString(inText)
  local text = inText
  if self:IsFilterString() then
    text = DefMgr:filterString(text, false)
  end
  return text
end

function AIEditorSelectorLeftString:IsFilterString()
  local blockCfgID = self.paramData.blockCfgID
  if type(blockCfgID) == "number" and (blockCfgID == 3200007 or blockCfgID == 3200002 or blockCfgID == 3160004) then
    return false
  end
  return true
end

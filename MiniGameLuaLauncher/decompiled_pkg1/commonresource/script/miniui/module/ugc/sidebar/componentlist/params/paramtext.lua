local ParamText = ClassEx("ParamText", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

function ParamText:Init(params)
  self.value = self:GetValue()
  if self.config.maxLength then
    self.value = Utf8StringSub(self.value, self.config.maxLength)
  end
  self.multiLine = self.config.multiLine or false
  self:CreateUI()
end

function ParamText:CreateUI()
  if self.multiLine then
    self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "textArea_param")
    self.title = self.uiNode:getChild("title")
    self.textView = self.uiNode:getChild("inputView")
    self.questionBtn = self.uiNode:getChild("questionBtn")
    self.inputText = self.uiNode:getChildByPath("inputView.input")
    self.inputHint = self.uiNode:getChildByPath("inputView.hint")
    self.contentController = self.textView:getController("content")
  else
    self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "text_param")
    self.title = self.uiNode:getChild("title")
    self.editBtn = self.uiNode:getChild("editBtn")
    self.textValue = self.uiNode:getChild("text")
    self.questionBtn = self.uiNode:getChild("questionBtn")
    self.input_txt = self.uiNode:getChild("input")
    self.modeController = self.uiNode:getController("controller")
  end
  self:RegisterUIEvent()
  ClassList.ParamBase.CreateUI(self)
end

function ParamText:RefreshValue()
  if self.multiLine then
    if self.value and self.value ~= "" and self.inputText then
      if self.contentController and GetClientInfo():isPC() then
        self.contentController:setSelectedIndex(1)
      end
      self.inputText:setText(self.value)
    else
      if self.contentController and GetClientInfo():isPC() then
        self.contentController:setSelectedIndex(0)
      end
      self.inputText:setText("")
    end
  else
    if self.modeController and GetClientInfo():isPC() then
      self.modeController:setSelectedIndex(0)
    end
    if self.value and self.input_txt then
      self.input_txt:setText(self.value)
    end
    if self.value and self.textValue then
      self.textValue:setText(self.value)
    end
  end
end

function ParamText:RefreshStatus()
  self:RefreshValue()
  if self.multiLine then
    if self.value and self.value ~= "" then
      if self.contentController then
        self.contentController:setSelectedIndex(1)
      end
    elseif self.contentController then
      self.contentController:setSelectedIndex(0)
    end
  elseif self.modeController then
    self.modeController:setSelectedIndex(0)
  end
end

function ParamText:OnValueChanged(value)
  self.value = value
  self:RefreshValue()
end

function ParamText:clickEditBtn(obj, context)
  if self.modeController then
    self.modeController:setSelectedIndex(1)
  end
  if self.input_txt then
    self.input_txt:setFocus(true)
  end
end

function ParamText:clickHint(obj, context)
  if self.contentController then
    self.contentController:setSelectedIndex(1)
  end
  if self.inputText then
    self.inputText:setFocus(true)
  end
end

function ParamText:SetNewValue(value)
  local data = DefMgr:filterString(value, false)
  if Utf8StringLen(value) > self.config.maxLength then
    ShowGameTips(GetS(307012, self.config.maxLength))
    data = Utf8StringSub(value, self.config.maxLength)
  end
  self:CreateModifyPropertyCmd(data)
end

function ParamText:InputTextChange(obj, context)
  if not GetClientInfo():isPC() and self.input_txt then
    local value = self.input_txt:getText()
    self:SetNewValue(value)
  end
end

function ParamText:InputLostFocus(obj, context)
  if GetClientInfo():isPC() and self.input_txt then
    local value = self.input_txt:getText()
    self:SetNewValue(value)
  end
end

function ParamText:InputKeyReturn(obj, context)
  if self.input_txt then
    self.input_txt:setFocus(false)
  end
end

function ParamText:InputSubmit(obj, context)
  if self.modeController then
    self.modeController:setSelectedIndex(0)
  end
end

function ParamText:MultiInputTextChange(obj, context)
  if not GetClientInfo():isPC() and self.inputText then
    local value = self.inputText:getText()
    self:SetNewValue(value)
  end
end

function ParamText:MultiInputLostFocus(obj, context)
  if GetClientInfo():isPC() and self.inputText then
    local value = self.inputText:getText()
    self:SetNewValue(value)
  end
end

function ParamText:MultiInputSubmit(obj, context)
  if self.contentController then
    if self.value and self.value ~= "" then
      self.contentController:setSelectedIndex(1)
    else
      self.contentController:setSelectedIndex(0)
    end
  end
end

function ParamText:RegisterUIEvent()
  if self.editBtn then
    self.editBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.editBtn, UIEventType_Click, function(obj, context)
      if self.clickEditBtn then
        self:clickEditBtn(obj, context)
      end
    end)
  end
  if self.inputHint then
    self.inputHintClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.inputHint, UIEventType_Click, function(obj, context)
      if self.clickHint then
        self:clickHint(obj, context)
      end
    end)
  end
  if self.input_txt then
    self.evKeyInputTextChange = GetInst("MiniUIEventDispatcher"):addEventListener(self.input_txt, UIEventType_TextChange, function(obj, context)
      if self.InputTextChange then
        self:InputTextChange(obj, context)
      end
    end)
    if GetClientInfo():isPC() then
      self.evInputLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.input_txt, UIEventType_LostFocus, function(obj, context)
        if self.InputLostFocus then
          self:InputLostFocus(obj, context)
        end
      end)
      self.evInputKeyReturn = GetInst("MiniUIEventDispatcher"):addEventListener(self.input_txt, UIEventType_KeyReturn, function(obj, context)
        if self.InputKeyReturn then
          self:InputKeyReturn(obj, context)
        end
      end)
    else
      self.evKeySubmit = GetInst("MiniUIEventDispatcher"):addEventListener(self.input_txt, UIEventType_Submit_with_KeyBoard, function(obj, context)
        if self.InputSubmit then
          self:InputSubmit(obj, context)
        end
      end)
    end
  end
  if self.inputText then
    self.evMultiInputTextChange = GetInst("MiniUIEventDispatcher"):addEventListener(self.inputText, UIEventType_TextChange, function(obj, context)
      if self.MultiInputTextChange then
        self:MultiInputTextChange(obj, context)
      end
    end)
    if GetClientInfo():isPC() then
      self.evMultiInputLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.inputText, UIEventType_LostFocus, function(obj, context)
        if self.MultiInputLostFocus then
          self:MultiInputLostFocus(obj, context)
        end
      end)
    else
      self.evMultiSubmit = GetInst("MiniUIEventDispatcher"):addEventListener(self.inputText, UIEventType_Submit_with_KeyBoard, function(obj, context)
        if self.MultiInputSubmit then
          self:MultiInputSubmit(obj, context)
        end
      end)
    end
  end
end

function ParamText:UnRegisterUIEvent()
  if self.editBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.editBtn, self.editBtnClick)
    self.editBtnClick = nil
  end
  if self.inputHintClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.inputHint, self.inputHintClick)
    self.inputHintClick = nil
  end
  if self.evKeyInputTextChange then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.input_txt, self.evKeyInputTextChange)
    self.evKeyInputTextChange = nil
  end
  if self.evInputLostFocus then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.input_txt, self.evInputLostFocus)
    self.evInputLostFocus = nil
  end
  if self.evInputKeyReturn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.input_txt, self.evInputKeyReturn)
    self.evInputKeyReturn = nil
  end
  if self.evKeySubmit then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.input_txt, self.evKeySubmit)
    self.evKeySubmit = nil
  end
  if self.evMultiInputLostFocus then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.inputText, self.evMultiInputLostFocus)
    self.evMultiInputLostFocus = nil
  end
  if self.evMultiInputTextChange then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.inputText, self.evMultiInputTextChange)
    self.evMultiInputTextChange = nil
  end
  if self.evMultiSubmit then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.inputText, self.evMultiSubmit)
    self.evMultiSubmit = nil
  end
end

function ParamText:OnRemove()
  self:UnRegisterUIEvent()
end

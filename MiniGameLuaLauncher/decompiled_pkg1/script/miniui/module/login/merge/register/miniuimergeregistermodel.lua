local MiniUIMergeRegisterView = Class("MiniUIMergeRegisterView")

function MiniUIMergeRegisterView:onLoad()
  print("MiniUIMergeRegisterView onLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.closeBtn = self.rootNode:getChildByPath("n27.n5")
  self.btn_return = self.rootNode:getChildByPath("n27.n6")
  self.input_account = self.rootNode:getChild("input_account")
  self.input_password = self.rootNode:getChild("input_password")
  self.input_password2 = self.rootNode:getChild("input_password2")
  self.btn_confirm = self.rootNode:getChild("btn_confirm")
  self.control_register = self.rootNode:getController("c1")
  self.control_register:setSelectedIndex(0)
  self.btn_save = self.rootNode:getChildByPath("n139")
  self.btn_no_save = self.rootNode:getChildByPath("n140")
  self.text_desc = self.rootNode:getChildByPath("n93")
  self.text_uin = self.rootNode:getChildByPath("ndesc_1")
  self.text_password = self.rootNode:getChildByPath("ndesc_2")
  self:registerEventCallbacks()
  if NeedResizeFontByLanguage() then
    self.input_account:setFontSize(16)
    self.input_password:setFontSize(16)
    self.input_password2:setFontSize(16)
  else
    self.input_account:setFontSize(20)
    self.input_password:setFontSize(20)
    self.input_password2:setFontSize(20)
  end
end

function MiniUIMergeRegisterView:init()
  self.input_account:setMaxLength(16)
  self.input_password:setMaxLength(16)
  self.input_password2:setMaxLength(16)
end

function MiniUIMergeRegisterView:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.closeBtn, UIEventType_Click, function(obj, context)
    self.owner:onClickButtonClose(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_return, UIEventType_Click, function(obj, context)
    self.owner:onBtnReturnClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_confirm, UIEventType_Click, function(obj, context)
    self.owner:onBtnSubmitClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_save, UIEventType_Click, function(obj, context)
    self.owner:onBtnO2Click(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_no_save, UIEventType_Click, function(obj, context)
    self.owner:onBtnWClick(obj, context)
  end)
end

function MiniUIMergeRegisterView:showTips(id, text)
  if text ~= nil and text ~= "" then
    ShowGameTips(GetS(text), 3)
  end
end

function MiniUIMergeRegisterView:getAccountText()
  return self.input_account:getText()
end

function MiniUIMergeRegisterView:getPasswordText()
  return self.input_password:getText()
end

function MiniUIMergeRegisterView:getPasswordText2()
  return self.input_password2:getText()
end

function MiniUIMergeRegisterView:updateSelectdIndex(index)
  self.control_register:setSelectedIndex(index)
end

function MiniUIMergeRegisterView:getSelectdIndex()
  return self.c1Controller:getSelectedIndex()
end

function MiniUIMergeRegisterView:updateTitleText(showType)
  if showType == "MinilobbyRegister" then
    self.title_1:setText(GetS(1000086))
    self.title_2:setText(GetS(1000086))
    self.title_3:setText(GetS(41373))
  elseif showType == "MinilobbySetting" then
    self.title_1:setText(GetS(1000087))
    self.title_2:setText(GetS(1000088))
    self.title_3:setText(GetS(1000089))
  end
end

function MiniUIMergeRegisterView:updateSuccessText(textTitle, textInfo, showType)
  if showType == "MinilobbyRegister" then
    self.text_desc:setText(textTitle)
  elseif showType == "MinilobbySetting" then
    self.text_desc:setText(GetS(1000085))
  end
  self.text_uin:setText(textInfo.uin or "")
  self.text_password:setText(textInfo.password or "")
end

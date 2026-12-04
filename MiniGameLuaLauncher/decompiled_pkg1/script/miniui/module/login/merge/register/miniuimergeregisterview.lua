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
end

function MiniUIMergeRegisterView:init()
  self.input_account:setMaxLength(16)
  self.input_password:setMaxLength(12)
  self.input_password:setMaxLength(12)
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

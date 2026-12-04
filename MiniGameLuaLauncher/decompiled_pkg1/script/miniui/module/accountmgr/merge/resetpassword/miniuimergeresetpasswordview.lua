local MiniUIMergeResetPasswordView = Class("MiniUIMergeResetPasswordView")

function MiniUIMergeResetPasswordView:onLoad()
  if not self.rootNode then
    return
  end
  self.text_uin = self.rootNode:getChildByPath("n61")
  self.text_uin:setText(getShortUin(AccountManager:getUin() .. ""))
  self.text_email = self.rootNode:getChildByPath("n62")
  self.text_email:setText("")
  self.enable_save_input = false
  self.tips_1 = self.rootNode:getChildByPath("n45")
  self.tips_1:setVisible(false)
  self.text_tips_1 = self.rootNode:getChildByPath("n44")
  self.tips_2 = self.rootNode:getChildByPath("n66")
  self.tips_2:setVisible(false)
  self.node_base_info = self.rootNode:getChildByPath("n58")
  self:registerEventCallbacks()
end

function MiniUIMergeResetPasswordView:init(param)
  if param then
    if param.cur_bind_email then
      self.text_email:setText(param.cur_bind_email)
    end
    if not param.is_in_game then
      self.node_base_info:setVisible(false)
    end
  end
end

function MiniUIMergeResetPasswordView:registerEventCallbacks()
  self.btn_close = self.rootNode:getChildByPath("frame.closeButton")
  self.btn_back = self.rootNode:getChildByPath("frame.btn_return")
  self.btn_save = self.rootNode:getChildByPath("btn_o")
  self.input_first_password = self.rootNode:getChildByPath("input_1")
  self.input_second_password = self.rootNode:getChildByPath("input_2")
  if NeedResizeFontByLanguage() then
    self.input_first_password:setFontSize(16)
    self.input_second_password:setFontSize(16)
  else
    self.input_first_password:setFontSize(20)
    self.input_second_password:setFontSize(20)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_close, UIEventType_Click, function(obj, context)
    self.owner:onClosePanel()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_back, UIEventType_Click, function(obj, context)
    self.owner:onClosePanel()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_save, UIEventType_Click, function(obj, context)
    self.owner:onConfirm()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.input_first_password, UIEventType_GainFocus, function(obj, context)
    self.enable_save_input = true
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.input_first_password, UIEventType_LostFocus, function(obj, context)
    if self.enable_save_input then
      self.owner:onInputPassword(self.input_first_password:getText())
      self.owner:CheckPasswordValid(self.input_first_password:getText())
    end
    self.enable_save_input = false
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.input_second_password, UIEventType_GainFocus, function(obj, context)
    self.enable_save_input = true
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.input_second_password, UIEventType_LostFocus, function(obj, context)
    if self.enable_save_input then
      self.owner:onInputConfirmPassword(self.input_second_password:getText())
      self.owner:CheckPasswordValid(self.input_second_password:getText())
    end
    self.enable_save_input = false
  end)
end

function MiniUIMergeResetPasswordView:displayErrorTips(type, enable, tips_id)
  if type == 1 then
    self.tips_1:setVisible(enable)
    if enable then
      self.text_tips_1:setText(GetS(tips_id))
    end
  elseif type == 2 then
    self.tips_2:setVisible(enable)
  end
end

function MiniUIMergeResetPasswordView:clearData()
  self.text_email:setText("")
  self.text_uin:setText("")
  self.enable_save_input = false
end

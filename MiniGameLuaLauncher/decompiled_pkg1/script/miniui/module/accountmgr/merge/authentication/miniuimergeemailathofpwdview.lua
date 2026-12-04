local MiniUIMergeEmailAthOfPwdView = Class("MiniUIMergeEmailAthOfPwdView")

function MiniUIMergeEmailAthOfPwdView:onLoad()
  print("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.enable_save_input = false
  self.input_email = self.rootNode:getChildByPath("input_email")
  self.input_verCode = self.rootNode:getChildByPath("input_email_vercode")
  self.btn_close = self.rootNode:getChildByPath("frame.closeButton")
  self.btn_back = self.rootNode:getChildByPath("frame.btn_return")
  self.btn_getVerCode = self.rootNode:getChildByPath("btn_vercode")
  self.btn_getVerCode:setText(GetS(3430))
  self.btn_confirm = self.rootNode:getChildByPath("btn_confirm")
  self.text_title_safe = self.rootNode:getChildByPath("text_title_2")
  self.text_desc_safe = self.rootNode:getChildByPath("text_desc_2")
  self.controller_safe = self.rootNode:getController("control_safe")
  self.controller_safe:setSelectedIndex(0)
  self:registerEventCallbacks()
end

function MiniUIMergeEmailAthOfPwdView:init(param)
end

function MiniUIMergeEmailAthOfPwdView:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_close, UIEventType_Click, function(obj, context)
    self.owner:onClosePanel()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_back, UIEventType_Click, function(obj, context)
    self.owner:onClosePanel()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_getVerCode, UIEventType_Click, function(obj, context)
    self.owner:onSendVerCode()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_confirm, UIEventType_Click, function(obj, context)
    self.owner:onConfirm()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.input_email, UIEventType_GainFocus, function(obj, context)
    self.enable_save_input = true
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.input_email, UIEventType_LostFocus, function(obj, context)
    if self.enable_save_input then
      self.owner:onInputEmail(self.input_email:getText())
    end
    self.enable_save_input = false
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.input_verCode, UIEventType_GainFocus, function(obj, context)
    self.enable_save_input = true
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.input_verCode, UIEventType_LostFocus, function(obj, context)
    if self.enable_save_input then
      self.owner:onInputVerCode(self.input_verCode:getText())
    end
    self.enable_save_input = false
  end)
end

function MiniUIMergeEmailAthOfPwdView:updateDisplay(ui_info)
  if not ui_info then
    return
  end
  if ui_info.safe_email_ath_type and ui_info.safe_email_ath_type > 0 then
    self.controller_safe:setSelectedIndex(1)
    if 4 == safe_email_ath_type then
      self.text_title_safe:setText(GetS(100228))
      self.text_desc_safe:setText(GetS(100229))
      self.btn_confirm:setText(GetS(969))
    elseif 3 == safe_email_ath_type then
      self.text_title_safe:setText(GetS(100205))
      self.text_desc_safe:setText(GetS(100206))
      self.btn_confirm:setText(GetS(3565))
    end
  else
    self.controller_safe:setSelectedIndex(0)
  end
end

function MiniUIMergeEmailAthOfPwdView:setBtnCoolDown(isCool)
  if isCool then
    self.btn_getVerCode:setTouchable(false)
    self.btn_getVerCode:getChild("n0"):setGrayed(true)
    self.btn_getVerCode:getChild("title"):setColor({
      r = 180,
      g = 180,
      b = 180
    })
  else
    self.btn_getVerCode:setTouchable(true)
    self.btn_getVerCode:getChild("n0"):setGrayed(false)
    self.btn_getVerCode:getChild("title"):setColor({
      r = 246,
      g = 148,
      b = 32
    })
    self.btn_getVerCode:setTitle(GetS(3430))
  end
end

function MiniUIMergeEmailAthOfPwdView:setCoolDownTime(time)
  self.btn_getVerCode:setTitle(GetS(3418) .. "(" .. time .. ")")
end

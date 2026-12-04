local MiniUIMergeEmailBindingView = Class("MiniUIMergeEmailBindingView")

function MiniUIMergeEmailBindingView:onLoad()
  print("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.btn_close = self.rootNode:getChildByPath("frame.closeButton")
  self.btn_return = self.rootNode:getChildByPath("frame.btn_return")
  self.input_email = self.rootNode:getChildByPath("input_1")
  self.text_cur_bind_email = self.rootNode:getChildByPath("text_cur_bind_email")
  self.input_verCode = self.rootNode:getChildByPath("input_2")
  self.btn_confirm = self.rootNode:getChildByPath("btn_o")
  self.btn_get_code = self.rootNode:getChildByPath("n11")
  self.btn_get_code:setTitle(GetS(3430))
  self.controller_bind = self.rootNode:getController("c1")
  self.controller_bind:setSelectedIndex(0)
  self:registerEventCallbacks()
end

function MiniUIMergeEmailBindingView:init(param)
  if self.btn_close then
    if param and param.closeCan == false then
      self.btn_close:setVisible(false)
    else
      self.btn_close:setVisible(true)
    end
  end
  self.btn_get_code:setTitle(GetS(3430))
  self.is_bind_view = self.owner.model:IsGotoBind()
  if not self.is_bind_view then
    self.controller_bind:setSelectedIndex(1)
    self.input_email:setVisible(false)
    self.text_cur_bind_email:setVisible(true)
    if param and param.cur_bind_email then
      self.text_cur_bind_email:setText(param.cur_bind_email)
    end
  else
    self.controller_bind:setSelectedIndex(0)
    self.input_email:setVisible(true)
    self.text_cur_bind_email:setVisible(false)
  end
end

function MiniUIMergeEmailBindingView:setBtnCoolDown(isCool)
  if isCool then
    self.btn_get_code:setTouchable(false)
    self.btn_get_code:getChild("n0"):setGrayed(true)
    self.btn_get_code:getChild("title"):setColor({
      r = 180,
      g = 180,
      b = 180
    })
  else
    self.btn_get_code:setTouchable(true)
    self.btn_get_code:getChild("n0"):setGrayed(false)
    self.btn_get_code:getChild("title"):setColor({
      r = 246,
      g = 148,
      b = 32
    })
    self.btn_get_code:setTitle(GetS(3430))
  end
end

function MiniUIMergeEmailBindingView:setCoolDownTime(time)
  self.btn_get_code:setTitle(GetS(3418) .. "(" .. time .. ")")
end

function MiniUIMergeEmailBindingView:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_close, UIEventType_Click, function(obj, context)
    self.owner:onClosePanel()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_return, UIEventType_Click, function(obj, context)
    self.owner:onClosePanel()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.input_email, UIEventType_GainFocus, function(obj, context)
    self.enable_save_input = true
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.input_email, UIEventType_LostFocus, function(obj, context)
    if self.enable_save_input then
      self.owner:inputEmail(self.input_email:getText())
    end
    self.enable_save_input = false
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.input_verCode, UIEventType_GainFocus, function(obj, context)
    self.enable_save_input = true
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.input_verCode, UIEventType_LostFocus, function(obj, context)
    if self.enable_save_input then
      self.owner:inputVerCode(self.input_verCode:getText())
    end
    self.enable_save_input = false
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_get_code, UIEventType_Click, function(obj, context)
    self.owner:onClickGetCode()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_confirm, UIEventType_Click, function(obj, context)
    self.owner:onConfirm()
  end)
end

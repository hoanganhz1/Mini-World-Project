local MiniUIMergeSetPwdTipsView = Class("MiniUIMergeSetPwdTipsView")

function MiniUIMergeSetPwdTipsView:onLoad()
  if not self.rootNode then
    return
  end
  self.node_uin = self.rootNode:getChildByPath("n52")
  self.text_uin = self.rootNode:getChildByPath("text_uin")
  self.node_email = self.rootNode:getChildByPath("n57")
  self.text_email = self.rootNode:getChildByPath("text_email")
  self.text_password = self.rootNode:getChildByPath("text_password")
  self.btn_save = self.rootNode:getChildByPath("btn_o1")
  self.btn_close = self.rootNode:getChildByPath("frame.closeButton")
  self:registerEventCallbacks()
end

function MiniUIMergeSetPwdTipsView:init(param)
  self.text_uin:setText("")
  self.text_email:setText("")
  self.text_password:setText("")
  if param then
    if param.is_in_game and param.uin then
      self.text_uin:setText(param.uin)
    end
    if param.cur_bind_email then
      self.text_email:setText(param.cur_bind_email)
    end
    if param.password then
      self.text_password:setText(param.password)
    end
  end
end

function MiniUIMergeSetPwdTipsView:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_close, UIEventType_Click, function(obj, context)
    self.owner:onClosePanel()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_save, UIEventType_Click, function(obj, context)
    self.owner:onSavePassword()
  end)
end

function MiniUIMergeSetPwdTipsView:clearData()
  self.text_uin:setText("")
  self.text_email:setText("")
  self.text_password:setText("")
end

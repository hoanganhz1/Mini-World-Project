local MiniUIMergeAccountMainView = Class("MiniUIMergeAccountMainView")

function MiniUIMergeAccountMainView:onLoad()
  print("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.text_uin = self.rootNode:getChildByPath("text_uin")
  if self.text_uin then
    self.text_uin:setText(getShortUin(AccountManager:getUin() .. ""))
  end
  self:registerEventCallbacks()
end

function MiniUIMergeAccountMainView:init(param)
end

function MiniUIMergeAccountMainView:registerEventCallbacks()
  self.btn_close = self.rootNode:getChildByPath("frame_account.closeButton")
  self.btn_switch = self.rootNode:getChildByPath("btn_switch")
  self.btn_password = self.rootNode:getChildByPath("n17")
  self.btn_find = self.rootNode:getChildByPath("n19")
  self.btn_bind = self.rootNode:getChildByPath("n21")
  if self.btn_switch.getTextField then
    if NeedResizeFontByLanguage() then
      self.btn_switch:getTextField():setFontSize(16)
    else
      self.btn_switch:getTextField():setFontSize(20)
    end
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_close, UIEventType_Click, function(obj, context)
    self.owner:onClosePanel()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_switch, UIEventType_Click, function(obj, context)
    self.owner:onSwitchAccount()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_password, UIEventType_Click, function(obj, context)
    self.owner:onSetPassword()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_find, UIEventType_Click, function(obj, context)
    self.owner:onFindAccount()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_bind, UIEventType_Click, function(obj, context)
    self.owner:onBindAccount()
  end)
end

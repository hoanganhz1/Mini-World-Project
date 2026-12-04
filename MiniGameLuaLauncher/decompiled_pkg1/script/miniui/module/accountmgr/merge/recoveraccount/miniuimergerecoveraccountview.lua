local MiniUIMergeRecoverAccountView = Class("MiniUIMergeRecoverAccountView")

function MiniUIMergeRecoverAccountView:onLoad()
  print("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self:registerEventCallbacks()
end

function MiniUIMergeRecoverAccountView:init(param)
end

function MiniUIMergeRecoverAccountView:registerEventCallbacks()
  self.btn_close = self.rootNode:getChildByPath("frame.closeButton")
  self.btn_back = self.rootNode:getChildByPath("frame.btn_return")
  self.btn_recover_from_email = self.rootNode:getChildByPath("n29")
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_close, UIEventType_Click, function(obj, context)
    self.owner:onClosePanel()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_back, UIEventType_Click, function(obj, context)
    self.owner:onClosePanel()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_recover_from_email, UIEventType_Click, function(obj, context)
    self.owner:onRecoverFromEmail()
  end)
end

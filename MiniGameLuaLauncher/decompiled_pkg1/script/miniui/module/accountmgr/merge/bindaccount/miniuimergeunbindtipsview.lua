local MiniUIMergeUnbindTipsView = Class("MiniUIMergeUnbindTipsView")

function MiniUIMergeUnbindTipsView:onLoad()
  print("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.btn_close = self.rootNode:getChildByPath("frame.closeButton")
  self.btn_cancel = self.rootNode:getChildByPath("btn_w")
  self.btn_confirm = self.rootNode:getChildByPath("btn_o")
  self.text_title = self.rootNode:getChildByPath("title_1")
  self.text_title:setText(GetS(50616, getShortUin(AccountManager:getUin() .. "")))
  self:registerEventCallbacks()
end

function MiniUIMergeUnbindTipsView:init(param)
end

function MiniUIMergeUnbindTipsView:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_close, UIEventType_Click, function(obj, context)
    self.owner:onClosePanel()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_cancel, UIEventType_Click, function(obj, context)
    self.owner:onClosePanel()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_confirm, UIEventType_Click, function(obj, context)
    self.owner:onConfirm()
  end)
end

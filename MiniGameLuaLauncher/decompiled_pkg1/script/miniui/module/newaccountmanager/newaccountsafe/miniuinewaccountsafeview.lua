local MiniUINewAccountSafeView = Class("MiniUINewAccountSafeView")

function MiniUINewAccountSafeView:onLoad()
  if not self.rootNode then
    return
  end
  self.closeBtn = self.rootNode:getChildByPath("frame.closeButton")
  self.btn_return = self.rootNode:getChildByPath("frame.btn_return")
  self.bt_loginoff = self.rootNode:getChildByPath("n33")
end

function MiniUINewAccountSafeView:init(param)
end

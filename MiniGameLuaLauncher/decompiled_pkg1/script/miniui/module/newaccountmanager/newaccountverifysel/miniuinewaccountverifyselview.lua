local MiniUINewAccountVerifySelView = Class("MiniUINewAccountVerifySelView")

function MiniUINewAccountVerifySelView:onLoad()
  if not self.rootNode then
    return
  end
  self.closeBtn = self.rootNode:getChildByPath("frame.closeButton")
  self.btn_return = self.rootNode:getChildByPath("frame.btn_return")
  self.bt_phone_verify = self.rootNode:getChildByPath("n35")
  self.bt_mail_verify = self.rootNode:getChildByPath("n34")
end

function MiniUINewAccountVerifySelView:init(param)
end

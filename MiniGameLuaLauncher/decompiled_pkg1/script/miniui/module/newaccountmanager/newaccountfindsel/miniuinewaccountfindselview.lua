local MiniUINewAccountFindSelView = Class("MiniUINewAccountFindSelView")

function MiniUINewAccountFindSelView:onLoad()
  if not self.rootNode then
    return
  end
  self.closeBtn = self.rootNode:getChildByPath("frame.closeButton")
  self.btn_return = self.rootNode:getChildByPath("frame.btn_return")
  self.bt_phone_find = self.rootNode:getChildByPath("n27")
  self.bt_mail_find = self.rootNode:getChildByPath("n29")
  self.bt_mail_complaint = self.rootNode:getChildByPath("n31")
end

function MiniUINewAccountFindSelView:init(param)
  self:updateItemView(param.switchs)
end

function MiniUINewAccountFindSelView:updateItemView(switchs)
  self.bt_phone_find:setVisible(switchs.phone or false)
  self.bt_mail_find:setVisible(switchs.email or false)
  self.bt_mail_complaint:setVisible(switchs.complaint or false)
end

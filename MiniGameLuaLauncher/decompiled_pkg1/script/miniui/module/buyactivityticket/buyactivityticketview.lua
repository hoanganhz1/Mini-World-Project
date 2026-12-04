local buyActivityTicketView = Class("buyActivityTicketView", ClassList.UIBaseView)

function buyActivityTicketView:Create(param)
  return ClassList.buyActivityTicketView.new(param)
end

function buyActivityTicketView:Init(param)
  self.super:Init(param)
  self.txt_title = self.root:getChild("txt_title")
  self.txt_ticket = self.root:getChild("txt_ticket")
  self.txt_ticketTips = self.root:getChild("txt_ticketTips")
  self.txt_gift = self.root:getChild("txt_gift")
  self.txt_auto = self.root:getChild("txt_auto")
  self.edit_num = self.root:getChild("edit_num")
  self.edit_num:setKeyboardType(8192)
  self.txt_price = self.root:getChild("btn_buy"):getChild("txt_price")
  self.icon_ticket = self.root:getChild("icon_ticket")
  self.icon_yanhua = self.root:getChild("icon_yanhua")
  self.img_check = self.root:getChild("btn_autoBuy"):getChild("img_check")
end

function buyActivityTicketView:RefreshFrame(param, swichTickVisible, frameType)
  self.txt_title:setText(param.head_title)
  self.icon_ticket:setIcon(param.center_miniIcon)
  self.icon_yanhua:setIcon(param.center_tipsIcon)
  self.txt_ticket:setText(param.center_name)
  self.txt_ticketTips:setText(param.center_desc)
  self.txt_auto:setText(param.autobuyText)
  if swichTickVisible then
    self.img_check:setVisible(true)
  else
    self.img_check:setVisible(false)
  end
  self:showEditText(param)
  if param.act == "buy_mount_lotterites" then
    self.txt_auto:setVisible(true)
    self.root:getChild("btn_autoBuy"):setVisible(true)
  else
    self.txt_auto:setVisible(false)
    self.root:getChild("btn_autoBuy"):setVisible(false)
  end
end

function buyActivityTicketView:showEditText(param)
  self.edit_num:setText(param.buyMoreTimes)
  self.txt_price:setText(param.price * param.buyMoreTimes)
  self.txt_gift:setText(param.center_tips .. param.buyMoreTimes)
end

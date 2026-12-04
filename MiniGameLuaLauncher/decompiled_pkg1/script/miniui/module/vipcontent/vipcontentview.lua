local VipContentView = Class("VipContentView", ClassList.UIBaseView)

function VipContentView:Create(param)
  return ClassList.VipContentView.new(param)
end

function VipContentView:Init(param)
  self.super:Init(param)
end

function VipContentView:UpdateView()
  self:initLoader()
  local item1Strs = {
    70773,
    70774,
    70775
  }
  for i, v in ipairs(self.widgets.getItems1) do
    v:setText("")
    if item1Strs[i] then
      v:setText(i .. "." .. GetS(item1Strs[i]))
    end
  end
  local item2Strs = {
    70777,
    70778,
    70779,
    70780
  }
  for i, v in ipairs(self.widgets.getItems2) do
    v:setText("")
    if item2Strs[i] then
      v:setText(i .. "." .. GetS(item2Strs[i]))
    end
  end
  self.widgets.title1:setText(GetS(70772))
  self.widgets.title2:setText(GetS(70776))
end

function VipContentView:initLoader()
  self.widgets.backloader:setURL("ui://c_OrderSwitch/board_hy")
  self.widgets.roleloader:setURL("ui://c_OrderSwitch/img_skin_hy")
end

function VipContentView:SetHasBuyTitleVisible(isMember, date)
  self.widgets.hasBuyTitle:setVisible(isMember)
  self.widgets.title:setText(GetS(70785))
  self.widgets.timeText:setText(date or "")
end

function VipContentView:SetBuyBtnVisible(bShow, price)
  self.widgets.BuyBtn:setVisible(bShow)
  self.widgets.BuyBtnPrice:setText(price or "")
end

function VipContentView:SetCloseBtnVisible(bVisible)
  self.widgets.closeBtn:setVisible(bVisible)
end

function VipContentView:SetBuyBtnContent(isRenew)
  local str = GetS(70787)
  if isRenew then
    str = GetS(70786)
  end
  self.widgets.BuyBtnContent:setText(str)
end

function VipContentView:CreateAwardView(date)
  if self.widgets.awardWidget then
    self.widgets.awardWidget.timeTitle:setText(GetS(70785) .. date)
    self.widgets.awardWidget.view:setVisible(true)
    return
  end
  self.widgets.awardWidget = {}
  self.widgets.awardWidget.view = UIPackage:createObject("OrderSwitch", "VipAward")
  self.widgets.awardWidget.closeBtn = self.widgets.awardWidget.view:getChild("close")
  self.widgets.awardWidget.timeTitle = self.widgets.awardWidget.view:getChild("time")
  self.widgets.awardWidget.timeTitle:setText(GetS(70785) .. date)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.awardWidget.closeBtn, UIEventType_Click, function(obj, context)
    self.widgets.awardWidget.view:setVisible(false)
  end)
  self.root:addChild(self.widgets.awardWidget.view)
end

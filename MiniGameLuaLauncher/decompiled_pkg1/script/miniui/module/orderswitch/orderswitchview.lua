local OrderSwitchView = Class("OrderSwitchView", ClassList.UIBaseView)

function OrderSwitchView:Create(param)
  return ClassList.OrderSwitchView.new(param)
end

function OrderSwitchView:Init(param)
  self.super:Init(param)
end

function OrderSwitchView:InitUi(ctrl)
  self:InitBack()
  self:InitButtons(ctrl)
end

function OrderSwitchView:InitBack()
  self.widgets.backloader:setURL("ui://c_OrderSwitch/board_dy")
end

function OrderSwitchView:InitButtons(ctrl)
  local subsBtn = UIPackage:createObject("OrderSwitch", "btnMini")
  subsBtn:setPosition(349, 178)
  self.root:addChild(subsBtn)
  GetInst("MiniUIEventDispatcher"):addEventListener(subsBtn, UIEventType_Click, function(obj, context)
    if ctrl.SubscriptionBtnClick then
      ctrl:SubscriptionBtnClick(obj, context)
    end
  end)
  self.widgets.subsBtn = subsBtn
  local vipBtn = UIPackage:createObject("OrderSwitch", "btnVip")
  vipBtn:setPosition(796, 178)
  self.root:addChild(vipBtn)
  GetInst("MiniUIEventDispatcher"):addEventListener(vipBtn, UIEventType_Click, function(obj, context)
    if ctrl.VipBtnClick then
      ctrl:VipBtnClick(obj, context)
    end
  end)
  self.widgets.vipBtn = vipBtn
end

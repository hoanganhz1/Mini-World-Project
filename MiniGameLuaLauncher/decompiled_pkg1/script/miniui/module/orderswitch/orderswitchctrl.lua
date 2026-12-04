local OrderSwitchCtrl = Class("OrderSwitchCtrl", ClassList.UIBaseCtrl)

function OrderSwitchCtrl:Create(param)
  return ClassList.OrderSwitchCtrl.new(param)
end

function OrderSwitchCtrl:Init(param)
  self.super:Init(param)
end

function OrderSwitchCtrl:Start()
  self.super:Start()
end

function OrderSwitchCtrl:Refresh()
  self.super:Refresh()
  local bSubOpen = if_show_shop_subscription()
  local bVipOpen = ns_business_config.vip_open_status
  if not bSubOpen and bVipOpen then
    self:ToVipContent()
    GetInst("MiniUIManager"):GetCtrl("VipContent2"):SetCloseBtnVisible(false)
    self:HideView()
  elseif not bVipOpen and bSubOpen then
    GetInst("UIManager"):Open("ShopSubscription")
    self:HideView()
  else
    self:InitUi()
    standReportEvent("22", "SHOP_VIP", "-", "view")
    standReportEvent("22", "SHOP_VIP", "Subscribe", "view")
    standReportEvent("22", "SHOP_VIP", "MiniVipButton", "view")
  end
end

function OrderSwitchCtrl:Reset()
  GetInst("UIManager"):Close("ShopSubscription")
  GetInst("MiniUIManager"):CloseUI("VipContent2AutoGen")
  GetInst("MiniUIManager"):CloseUI("VipPaymentAutoGen")
  self.super:Reset()
end

function OrderSwitchCtrl:FGUIHandleEvent(eventName)
end

function OrderSwitchCtrl:InitUi()
  self.view:InitUi(self)
end

function OrderSwitchCtrl:SubscriptionBtnClick(obj, context)
  local isshow = if_show_shop_subscription()
  if not isshow then
    ShowGameTipsWithoutFilter(GetS(100264))
    return
  end
  if self.model:GetSubInit() then
    GetInst("UIManager"):Show("ShopSubscription")
    local curTabCtrl = GetInst("UIManager"):GetCtrl("ShopSubscription")
    if curTabCtrl and curTabCtrl.Show then
      curTabCtrl:Show()
    end
  else
    GetInst("UIManager"):Open("ShopSubscription")
    self.model:SetSubInit()
  end
  GetInst("UIManager"):GetCtrl("ShopSubscription"):SetBackBtnCall(function()
    GetInst("UIManager"):Close("ShopSubscription")
    GetInst("MiniUIManager"):ShowUI("OrderSwitchAutoGen")
  end)
  self:HideView()
  standReportEvent("22", "SHOP_VIP", "Subscribe", "click")
end

function OrderSwitchCtrl:VipBtnClick(obj, context)
  if not ns_business_config.vip_open_status then
    ShowGameTipsWithoutFilter(GetS(100264))
    return
  end
  self:ToVipContent()
  self:HideView()
  standReportEvent("22", "SHOP_VIP", "MiniVipButton", "click")
end

function OrderSwitchCtrl:ToVipContent(call)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/VipContent2"
  })
  GetInst("MiniUIManager"):OpenUI("VipContent2", "miniui/miniworld/VipContent2", "VipContent2AutoGen", {call = call})
end

function OrderSwitchCtrl:HideView()
  GetInst("MiniUIManager"):HideUI("OrderSwitchAutoGen")
end

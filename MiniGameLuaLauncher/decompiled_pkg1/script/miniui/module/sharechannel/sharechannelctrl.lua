local ShareChannelCtrl = Class("ShareChannelCtrl", ClassList.UIBaseCtrl)

function ShareChannelCtrl:Create(param)
  return ClassList.ShareChannelCtrl.new(param)
end

function ShareChannelCtrl:Init(param)
  self.super:Init(param)
end

function ShareChannelCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function ShareChannelCtrl:Refresh()
  self.super:Refresh()
end

function ShareChannelCtrl:Reset()
  self.super:Reset()
end

function ShareChannelCtrl:FGUIHandleEvent(eventName)
end

function ShareChannelCtrl:Btn_wechatClick()
  print("qiwi Btn_wechatClick")
  GetInst("ShopAskForPay"):OnAskForShare("fx_wx")
end

function ShareChannelCtrl:Btn_qqClick()
  print("qiwi Btn_qqClick")
  GetInst("ShopAskForPay"):OnAskForShare("fx_qq")
end

function ShareChannelCtrl:Btn_closeClick()
  GetInst("MiniUIManager"):CloseUI("ShareChannelAutoGen", true)
end

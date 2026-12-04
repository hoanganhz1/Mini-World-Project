local mian_cardActivateCtrl = Class("mian_cardActivateCtrl", ClassList.UIBaseCtrl)

function mian_cardActivateCtrl:Create(param)
  return ClassList.mian_cardActivateCtrl.new(param)
end

function mian_cardActivateCtrl:Init(param)
  self.super:Init(param)
end

function mian_cardActivateCtrl:Start()
  self.super:Start()
  self.view.root:SetFrameStrata(FS_HIGH)
  self.view.root:SetFrameLevel(5001)
  self.view.root:makeFullScreen()
  local msg = self.model:GetIncomingParam()
  self.view:InitView(msg.activeType)
end

function mian_cardActivateCtrl:Refresh()
  self.super:Refresh()
end

function mian_cardActivateCtrl:Reset()
  self.super:Reset()
end

function mian_cardActivateCtrl:FGUIHandleEvent(eventName)
end

function mian_cardActivateCtrl:Btn_gotoClick()
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.recharge)
  local msg = self.model:GetIncomingParam()
  GetInst("YinxiangCardManager"):OpenYXCardView(msg.activeType)
  GetInst("MiniUIManager"):CloseUI("mian_cardActivateAutoGen", true)
end

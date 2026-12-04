local SkinDiscountTipsCtrl = Class("SkinDiscountTipsCtrl", ClassList.UIBaseCtrl)

function SkinDiscountTipsCtrl:Create(param)
  return ClassList.SkinDiscountTipsCtrl.new(param)
end

function SkinDiscountTipsCtrl:Init(param)
  self.super:Init(param)
end

function SkinDiscountTipsCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function SkinDiscountTipsCtrl:Refresh()
  self.super:Refresh()
  GetInst("MiniUIScheduler"):regPrivate(self.view.root, function()
    GetInst("MiniUIManager"):CloseUI("SkinDiscountTipsAutoGen")
  end, 0, 0, 30, false)
  local uin = AccountManager and AccountManager:getUin() or 0
  local todayShowNum = getkv("SkinDiscountTipsShowCounts" .. uin) or 0
  setkv("SkinDiscountTipsShowTime" .. uin, getServerTime())
  setkv("SkinDiscountTipsShowCounts" .. uin, todayShowNum + 1)
end

function SkinDiscountTipsCtrl:Reset()
  self.super:Reset()
end

function SkinDiscountTipsCtrl:FGUIHandleEvent(eventName)
end

function SkinDiscountTipsCtrl:BtnClick()
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.skinLib)
  GetInst("MiniUIManager"):CloseUI("SkinDiscountTipsAutoGen")
end

function SkinDiscountTipsCtrl:BgClick()
  GetInst("MiniUIManager"):CloseUI("SkinDiscountTipsAutoGen")
end

function SkinDiscountTipsCtrl:CloseBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("SkinDiscountTipsAutoGen")
end

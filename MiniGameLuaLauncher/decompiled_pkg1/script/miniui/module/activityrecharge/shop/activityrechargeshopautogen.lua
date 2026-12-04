local activityRechargeShopAutoGen = Class("activityRechargeShopAutoGen", ClassList.MiniUICommonNodeClass)

function activityRechargeShopAutoGen:init(param)
  self.super:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activityRechargeShopAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:Start()
    self.ctrl:RegisterUIEvents()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.ctrl:OnShow()
  self.firstInit = 0
end

function activityRechargeShopAutoGen:onShow()
  self.super:onShow()
  self.ctrl:Refresh()
  self.ctrl:OnShow()
end

function activityRechargeShopAutoGen:onHide()
  self.super:onHide()
  self.ctrl:Reset()
end

function activityRechargeShopAutoGen:onRemove()
  self.super:onRemove()
  self.ctrl:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

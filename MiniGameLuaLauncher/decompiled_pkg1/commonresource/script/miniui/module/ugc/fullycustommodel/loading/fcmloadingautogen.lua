local FCMLoadingAutoGen = Class("FCMLoadingAutoGen", ClassList.MiniUICommonNodeClass)
local FCMLoadingCtrl, FCMLoadingModel, FCMLoadingView = GetInst("MiniUIManager"):GetMVC("FCMLoadingAutoGen")

function FCMLoadingAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("FCMLoadingAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function FCMLoadingAutoGen:onShow()
  self.ctrl:Refresh()
end

function FCMLoadingAutoGen:onHide()
  self.ctrl:Reset()
end

function FCMLoadingAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

local FCMSelectAutoGen = Class("FCMSelectAutoGen", ClassList.MiniUICommonNodeClass)
local FCMModelSelectCtrl, FCMModelSelectModel, FCMModelSelectView = GetInst("MiniUIManager"):GetMVC("FCMSelectAutoGen")

function FCMSelectAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("FCMSelectAutoGen", {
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

function FCMSelectAutoGen:onShow()
  self.ctrl:Refresh()
end

function FCMSelectAutoGen:onHide()
  self.ctrl:Reset()
end

function FCMSelectAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

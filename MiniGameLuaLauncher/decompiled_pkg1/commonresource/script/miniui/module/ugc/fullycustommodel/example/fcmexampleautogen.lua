local FCMExampleAutoGen = Class("FCMExampleAutoGen", ClassList.MiniUICommonNodeClass)
local FCMExampleCtrl, FCMExampleModel, FCMExampleView = GetInst("MiniUIManager"):GetMVC("FCMExampleAutoGen")

function FCMExampleAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("FCMExampleAutoGen", {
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

function FCMExampleAutoGen:onShow()
  self.ctrl:Refresh()
end

function FCMExampleAutoGen:onHide()
  self.ctrl:Reset()
end

function FCMExampleAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

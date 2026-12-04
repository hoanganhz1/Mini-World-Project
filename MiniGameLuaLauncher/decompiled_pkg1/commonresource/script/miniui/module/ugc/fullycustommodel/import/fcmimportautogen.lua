local FCMImportAutoGen = Class("FCMImportAutoGen", ClassList.MiniUICommonNodeClass)
local FCMImportCtrl, FCMImportModel, FCMImportView = GetInst("MiniUIManager"):GetMVC("FCMImportAutoGen")

function FCMImportAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("FCMImportAutoGen", {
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

function FCMImportAutoGen:onShow()
  self.ctrl:Refresh()
end

function FCMImportAutoGen:onHide()
  self.ctrl:Reset()
end

function FCMImportAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

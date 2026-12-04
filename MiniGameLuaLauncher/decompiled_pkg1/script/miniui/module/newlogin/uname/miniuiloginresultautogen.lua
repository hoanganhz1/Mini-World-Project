local MiniUILoginResultAutoGen = Class("MiniUILoginResultAutoGen", ClassList.MiniUICommonNodeClass)

function MiniUILoginResultAutoGen:init(param)
  print("[MiniUILoginResultAutoGen]\231\187\147\230\158\156=", param)
  self.super:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC(self.className, {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = true
  self.enableEscapeClose = true
end

function MiniUILoginResultAutoGen:onShow()
  self.super:onShow()
  self.ctrl:Refresh()
  self.ctrl:OnShow()
end

function MiniUILoginResultAutoGen:onHide()
  self.super:onHide()
  self.ctrl:Reset()
end

function MiniUILoginResultAutoGen:onRemove()
  self.super:onRemove()
  self.ctrl:OnRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

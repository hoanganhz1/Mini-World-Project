local MiniUIRegisterResultAutoGen = Class("MiniUIRegisterResultAutoGen", ClassList.MiniUICommonNodeClass)

function MiniUIRegisterResultAutoGen:init(param)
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

function MiniUIRegisterResultAutoGen:onShow()
  self.super:onShow()
  self.ctrl:Refresh()
  self.ctrl:OnShow()
end

function MiniUIRegisterResultAutoGen:onHide()
  self.super:onHide()
  self.ctrl:Reset()
end

function MiniUIRegisterResultAutoGen:onRemove()
  self.super:onRemove()
  self.ctrl:OnRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

local MiniUILoginTipsAutoGen = Class("MiniUILoginTipsAutoGen", ClassList.MiniUICommonNodeClass)

function MiniUILoginTipsAutoGen:init(param)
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

function MiniUILoginTipsAutoGen:onShow()
  self.super:onShow()
  self.ctrl:Refresh()
  self.ctrl:OnShow()
end

function MiniUILoginTipsAutoGen:onHide()
  self.super:onHide()
  self.ctrl:Reset()
end

function MiniUILoginTipsAutoGen:onRemove()
  self.super:onRemove()
  self.ctrl:OnRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

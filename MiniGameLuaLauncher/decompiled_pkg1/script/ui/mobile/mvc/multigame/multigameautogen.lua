local autoGen = Class("multiGameAutoGen", ClassList.MiniUICommonNodeClass)

function autoGen:init(param)
  self.super:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC(self.className, {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self:onInit()
  self.firstInit = 0
end

function autoGen:onInit()
  self.ctrl:OnInit()
end

function autoGen:onShow()
  self.super:onShow()
  self.ctrl:Refresh()
  self.ctrl:OnShow()
end

function autoGen:onHide()
  self.super:onHide()
  self.ctrl:Reset()
end

function autoGen:onRemove()
  self.super:onRemove()
  self.ctrl:OnRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

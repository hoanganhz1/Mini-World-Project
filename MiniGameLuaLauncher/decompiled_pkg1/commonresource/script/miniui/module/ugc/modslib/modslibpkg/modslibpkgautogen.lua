local ModsLibPkgAutoGen = ClassEx("ModsLibPkgAutoGen", ClassList.MiniUICommonNodeClass)

function ModsLibPkgAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ModsLibPkgAutoGen", {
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

function ModsLibPkgAutoGen:onShow()
  self.ctrl:Refresh()
end

function ModsLibPkgAutoGen:onHide()
  self.ctrl:Reset()
end

function ModsLibPkgAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

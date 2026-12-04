local ModsLibAutoGen = ClassEx("ModsLibAutoGen", ClassList.MiniUICommonNodeClass)

function ModsLibAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ModsLibAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  else
    if param then
      self.ctrl.model:SetIncomingParam(param)
    end
    self.ctrl:Refresh()
  end
  self.firstInit = 0
end

function ModsLibAutoGen:onShow()
  self.ctrl:Refresh()
end

function ModsLibAutoGen:onHide()
  self.ctrl:Reset()
end

function ModsLibAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

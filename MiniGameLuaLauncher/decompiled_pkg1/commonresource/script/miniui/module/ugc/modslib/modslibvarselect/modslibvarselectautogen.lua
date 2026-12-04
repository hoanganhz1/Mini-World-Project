local ModsLibVarSelectAutoGen = ClassEx("ModsLibVarSelectAutoGen", ClassList.MiniUICommonNodeClass)

function ModsLibVarSelectAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ModsLibVarSelectAutoGen", {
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

function ModsLibVarSelectAutoGen:onShow()
  self.ctrl:Refresh()
end

function ModsLibVarSelectAutoGen:onHide()
  self.ctrl:Reset()
end

function ModsLibVarSelectAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

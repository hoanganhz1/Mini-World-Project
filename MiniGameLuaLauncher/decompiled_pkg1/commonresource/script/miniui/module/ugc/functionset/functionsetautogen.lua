local FunctionSetAutoGen = ClassEx("FunctionSetAutoGen", ClassList.MiniUICommonNodeClass)

function FunctionSetAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("FunctionSetAutoGen", {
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

function FunctionSetAutoGen:onShow()
  self.ctrl:Refresh()
end

function FunctionSetAutoGen:onHide()
  self.ctrl:Reset()
end

function FunctionSetAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

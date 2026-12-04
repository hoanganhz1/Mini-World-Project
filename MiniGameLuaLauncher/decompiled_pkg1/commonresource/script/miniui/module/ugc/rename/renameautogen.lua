local RenameAutoGen = ClassEx("RenameAutoGen", ClassList.MiniUICommonNodeClass)

function RenameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("RenameAutoGen", {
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

function RenameAutoGen:onShow()
  self.ctrl:Refresh()
end

function RenameAutoGen:onHide()
  self.ctrl:Reset()
end

function RenameAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

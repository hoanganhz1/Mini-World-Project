local NpcTaskAutoGen = ClassEx("NpcTaskAutoGen", ClassList.MiniUICommonNodeClass)

function NpcTaskAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("NpcTaskAutoGen", {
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

function NpcTaskAutoGen:onShow()
  self.ctrl:Refresh()
end

function NpcTaskAutoGen:onHide()
  self.ctrl:Reset()
end

function NpcTaskAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

local AdvantureNoteAutoGen = ClassEx("AdvantureNoteAutoGen", ClassList.MiniUICommonNodeClass)

function AdvantureNoteAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("AdvantureNoteAutoGen", {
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

function AdvantureNoteAutoGen:onShow()
  self.ctrl:Refresh()
end

function AdvantureNoteAutoGen:onHide()
  self.ctrl:Reset()
end

function AdvantureNoteAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

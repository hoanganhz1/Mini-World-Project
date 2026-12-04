local NpcTalkAutoGen = ClassEx("NpcTalkAutoGen", ClassList.MiniUICommonNodeClass)

function NpcTalkAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("NpcTalkAutoGen", {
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

function NpcTalkAutoGen:onShow()
  self.ctrl:Refresh()
end

function NpcTalkAutoGen:onHide()
  self.ctrl:Reset()
end

function NpcTalkAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

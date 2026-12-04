local npcDialogueFrameAutoGen = ClassEx("npcDialogueFrameAutoGen", ClassList.MiniUICommonNodeClass)
local npcDialogueFrameCtrl, npcDialogueFrameModel, npcDialogueFrameView = GetInst("MiniUIManager"):GetMVC("npcDialogueFrameAutoGen")

function npcDialogueFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("npcDialogueFrameAutoGen", {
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

function npcDialogueFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function npcDialogueFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function npcDialogueFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

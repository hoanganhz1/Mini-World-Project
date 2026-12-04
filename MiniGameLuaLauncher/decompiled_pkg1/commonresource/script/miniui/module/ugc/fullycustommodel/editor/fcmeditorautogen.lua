local FCMEditorAutoGen = Class("FCMEditorAutoGen", ClassList.MiniUICommonNodeClass)
local FCMEditorCtrl, FCMEditorModel, FCMEditorView = GetInst("MiniUIManager"):GetMVC("FCMEditorAutoGen")

function FCMEditorAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("FCMEditorAutoGen", {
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

function FCMEditorAutoGen:onShow()
  self.ctrl:Refresh()
end

function FCMEditorAutoGen:onHide()
  if not self.ctrl.isClosing then
    self.ctrl:CloseBtnClicked()
    return
  end
  self.ctrl:Reset()
end

function FCMEditorAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

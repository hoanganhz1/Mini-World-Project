local TipsDialogAutoGen = Class("TipsDialogAutoGen", ClassList.MiniUICommonNodeClass)
local TipsDialogCtrl, TipsDialogModel, TipsDialogView = GetInst("MiniUIManager"):GetMVC("TipsDialogAutoGen")

function TipsDialogAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TipsDialogAutoGen", {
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

function TipsDialogAutoGen:onShow()
  self.ctrl:Refresh()
end

function TipsDialogAutoGen:onHide()
  self.ctrl:Reset()
end

function TipsDialogAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TipsDialogCtrl:RegisterUIEvents()
end

function TipsDialogView:GetHandleNodes()
  self.widgets = {}
end

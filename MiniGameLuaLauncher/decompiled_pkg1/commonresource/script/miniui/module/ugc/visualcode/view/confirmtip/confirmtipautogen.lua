local confirmTipAutoGen = Class("confirmTipAutoGen", ClassList.MiniUICommonNodeClass)
local confirmTipCtrl, confirmTipModel, confirmTipView = GetInst("MiniUIManager"):GetMVC("confirmTipAutoGen")

function confirmTipAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("confirmTipAutoGen", {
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

function confirmTipAutoGen:onShow()
  self.ctrl:Refresh()
end

function confirmTipAutoGen:onHide()
  self.ctrl:Reset()
end

function confirmTipAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function confirmTipCtrl:RegisterUIEvents()
end

function confirmTipView:GetHandleNodes()
  self.widgets = {}
  self.widgets.cancelBtn = self.root:getChild("cancelBtn")
  self.widgets.okBtn = self.root:getChild("okBtn")
end

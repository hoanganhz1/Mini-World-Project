local deleteFunctionTipAutoGen = Class("deleteFunctionTipAutoGen", ClassList.MiniUICommonNodeClass)
local deleteFunctionTipCtrl, deleteFunctionTipModel, deleteFunctionTipView = GetInst("MiniUIManager"):GetMVC("deleteFunctionTipAutoGen")

function deleteFunctionTipAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("deleteFunctionTipAutoGen", {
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

function deleteFunctionTipAutoGen:onShow()
  self.ctrl:Refresh()
end

function deleteFunctionTipAutoGen:onHide()
  self.ctrl:Reset()
end

function deleteFunctionTipAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function deleteFunctionTipCtrl:RegisterUIEvents()
end

function deleteFunctionTipView:GetHandleNodes()
  self.widgets = {}
  self.widgets.list = self.root:getChild("list")
  self.widgets.cancelBtn = self.root:getChild("cancelBtn")
  self.widgets.okBtn = self.root:getChild("okBtn")
end

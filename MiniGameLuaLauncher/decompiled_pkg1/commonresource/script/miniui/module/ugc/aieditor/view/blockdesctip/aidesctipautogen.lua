local AIDescTipAutoGen = Class("AIDescTipAutoGen", ClassList.MiniUICommonNodeClass)
local AIDescTipCtrl, AIDescTipModel, AIDescTipView = GetInst("MiniUIManager"):GetMVC("AIDescTipAutoGen")

function AIDescTipAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("AIDescTipAutoGen", {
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

function AIDescTipAutoGen:onShow()
  self.ctrl:Refresh()
end

function AIDescTipAutoGen:onHide()
  self.ctrl:Reset()
end

function AIDescTipAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function AIDescTipCtrl:RegisterUIEvents()
end

function AIDescTipView:GetHandleNodes()
  self.widgets = {}
end

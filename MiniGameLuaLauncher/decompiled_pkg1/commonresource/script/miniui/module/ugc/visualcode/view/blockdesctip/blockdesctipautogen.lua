local BlockDescTipAutoGen = Class("BlockDescTipAutoGen", ClassList.MiniUICommonNodeClass)
local BlockDescTipCtrl, BlockDescTipModel, BlockDescTipView = GetInst("MiniUIManager"):GetMVC("BlockDescTipAutoGen")

function BlockDescTipAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("BlockDescTipAutoGen", {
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

function BlockDescTipAutoGen:onShow()
  self.ctrl:Refresh()
end

function BlockDescTipAutoGen:onHide()
  self.ctrl:Reset()
end

function BlockDescTipAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function BlockDescTipCtrl:RegisterUIEvents()
end

function BlockDescTipView:GetHandleNodes()
  self.widgets = {}
end

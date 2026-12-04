local UGCSelectorDescTipAutoGen = Class("UGCSelectorDescTipAutoGen", ClassList.MiniUICommonNodeClass)
local UGCSelectorDescTipCtrl, UGCSelectorDescTipModel, UGCSelectorDescTipView = GetInst("MiniUIManager"):GetMVC("UGCSelectorDescTipAutoGen")

function UGCSelectorDescTipAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("UGCSelectorDescTipAutoGen", {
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

function UGCSelectorDescTipAutoGen:onShow()
  self.ctrl:Refresh()
end

function UGCSelectorDescTipAutoGen:onHide()
  self.ctrl:Reset()
end

function UGCSelectorDescTipAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function UGCSelectorDescTipCtrl:RegisterUIEvents()
end

function UGCSelectorDescTipView:GetHandleNodes()
  self.widgets = {}
end

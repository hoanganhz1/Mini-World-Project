local RankAutoGen = Class("RankAutoGen", ClassList.MiniUICommonNodeClass)
local RankCtrl, MaskModel, RankView = GetInst("MiniUIManager"):GetMVC("RankAutoGen")

function RankAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("RankAutoGen", {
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

function RankAutoGen:onShow()
  self.ctrl:Refresh()
end

function RankAutoGen:onHide()
  self.ctrl:Reset()
end

function RankAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function RankCtrl:RegisterUIEvents()
end

function RankView:GetHandleNodes()
  self.widgets = {}
end

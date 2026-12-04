local TopTipLayerAutoGen = Class("TopTipLayerAutoGen", ClassList.MiniUICommonNodeClass)
local TopTipLayerCtrl, TopTipLayerModel, TopTipLayerView = GetInst("MiniUIManager"):GetMVC("TopTipLayerAutoGen")

function TopTipLayerAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TopTipLayerAutoGen", {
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

function TopTipLayerAutoGen:onShow()
  self.ctrl:Refresh()
end

function TopTipLayerAutoGen:onHide()
  self.ctrl:Reset()
  self.ctrl:onHide()
end

function TopTipLayerAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TopTipLayerCtrl:RegisterUIEvents()
end

function TopTipLayerView:GetHandleNodes()
  self.widgets = {}
  self.widgets.mask = self.root:getChild("mask")
  self.widgets.adsorbPop = self.root:getChild("adsorbPop")
  self.widgets.xyzModeList = self.root:getChild("xyzModeList")
end

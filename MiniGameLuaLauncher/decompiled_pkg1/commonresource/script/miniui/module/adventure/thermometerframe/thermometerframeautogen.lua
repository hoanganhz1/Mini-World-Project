local thermometerFrameAutoGen = ClassEx("thermometerFrameAutoGen", ClassList.MiniUICommonNodeClass)
local thermometerFrameCtrl, thermometerFrameModel, thermometerFrameView = GetInst("MiniUIManager"):GetMVC("thermometerFrameAutoGen")

function thermometerFrameAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("thermometerFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.ctrl.HotTemp = LuaConstants.m_ConstTempHeat or 3
  self.ctrl.ColdTemp = LuaConstants.m_ConstTempIce or -3
  self.ctrl.HotTemp = self.ctrl.HotTemp * 14
  self.ctrl.ColdTemp = self.ctrl.ColdTemp * 14
  self.ctrl:InitView()
  self.ctrl.view.root:SetFrameLevel(0)
  self.ctrl.tick = 0
  self.leaveWorld = false
  self.firstInit = 0
end

function thermometerFrameCtrl:onShow()
  self:InitView()
end

function thermometerFrameAutoGen:onHide()
end

function thermometerFrameAutoGen:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function thermometerFrameCtrl:RegisterUIEvents()
end

function thermometerFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.thermometerFrame = self.root:getChild("mainFrame")
  self.widgets.white_needle = self.widgets.thermometerFrame:getChild("white_needle")
  self.widgets.black_needle = self.widgets.thermometerFrame:getChild("black_needle")
  self.widgets.right_png = self.widgets.thermometerFrame:getChild("right_png")
  self.widgets.left_png = self.widgets.thermometerFrame:getChild("left_png")
  self.mainFrameCtrl = self.root:getController("c1")
  self.widgets.thermometerFrame:setVisible(false)
  self.widgets.thermometerFrame:setAlpha(0)
end

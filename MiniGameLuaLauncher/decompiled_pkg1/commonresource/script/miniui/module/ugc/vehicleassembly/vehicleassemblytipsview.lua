local VehicleAssemblyTipsView = Class("VehicleAssemblyTipsView", ClassList.UIBaseView)

function VehicleAssemblyTipsView:Create(param)
  return ClassList.VehicleAssemblyTipsView.new(param)
end

function VehicleAssemblyTipsView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_BACKGROUND)
    self.root:SetFrameLevel(1)
  end
end

function VehicleAssemblyTipsView:Reset()
end

function VehicleAssemblyTipsView:InitView()
  self.widgets = {}
  self.widgets.tipsFrame = self.root:getChildByPath("tips")
  self.widgets.tipsFrameHpText = self.widgets.tipsFrame:getChildByPath("hpText")
  self.widgets.tipsFrameElecText = self.widgets.tipsFrame:getChildByPath("elecText")
  self.widgets.tipsFrameWeightText = self.widgets.tipsFrame:getChildByPath("weightText")
  self.widgets.tipsFrameBlockText = self.widgets.tipsFrame:getChildByPath("blockText")
  self.widgets.tipsFrameOpenBtn = self.widgets.tipsFrame:getChildByPath("openBtn")
  self.widgets.tipsFrameSwitchBtn = self.widgets.tipsFrame:getChildByPath("switchBtn")
  self.tipsFrameController = self.widgets.tipsFrame:getController("panelState")
end

function VehicleAssemblyTipsView:SetVisible(flag)
  self.root:setVisible(flag)
end

function VehicleAssemblyTipsView:Refresh()
  self:SetVisible(true)
end

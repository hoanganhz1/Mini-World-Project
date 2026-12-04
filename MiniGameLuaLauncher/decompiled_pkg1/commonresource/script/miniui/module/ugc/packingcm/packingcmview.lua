local PackingCMView = Class("PackingCMView", ClassList.UIBaseView)

function PackingCMView:Create(param)
  return ClassList.PackingCMView.new(param)
end

function PackingCMView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
  end
end

function PackingCMView:Reset()
  self.widgets.createPanel:setVisible(false)
  self.widgets.adjustPanel:setVisible(false)
end

function PackingCMView:InitView()
  self.widgets = {}
  self.widgets.packingCM = self.root:getChildByPath("main")
  self.widgets.createPanel = self.root:getChildByPath("create")
  self.widgets.adjustPanel = self.root:getChildByPath("adjust")
  self.widgets.createPanel:setVisible(false)
  self.widgets.adjustPanel:setVisible(false)
  self.widgets.closeBtn = self.widgets.packingCM:getChildByPath("exitBtn")
  self.widgets.modeName = self.widgets.packingCM:getChildByPath("ModeText")
  self.widgets.adjustmentBarPanel = self.widgets.packingCM:getChildByPath("adjustmentBar")
  self.widgets.adjustmentBar = self.widgets.adjustmentBarPanel:getChildByPath("slider")
  self.widgets.adjustmentBarMapNum = self.widgets.adjustmentBarPanel:getChildByPath("numText")
  self.widgets.blockCMCheck = self.widgets.packingCM:getChildByPath("blockCMCheck")
  self.widgets.CombinationCMCheck = self.widgets.packingCM:getChildByPath("CombinationCMCheck")
  if GetClientInfo():isMobile() then
    self.widgets.blockCMCheck:getController("cPlatform"):setSelectedIndex(1)
    self.widgets.CombinationCMCheck:getController("cPlatform"):setSelectedIndex(1)
    self.widgets.closeBtn:getController("cPlatform"):setSelectedIndex(1)
  else
    self.widgets.blockCMCheck:getController("cPlatform"):setSelectedIndex(0)
    self.widgets.CombinationCMCheck:getController("cPlatform"):setSelectedIndex(0)
    self.widgets.closeBtn:getController("cPlatform"):setSelectedIndex(0)
  end
end

function PackingCMView:SetVisible(flag)
  self.root:setVisible(flag)
end

function PackingCMView:UpdateFunctionBtnState(mode)
  if mode == PACKING_CM_MODE_BLOCK then
    self.widgets.blockCMCheck:setSelected(true)
    self.widgets.CombinationCMCheck:setSelected(false)
    self.widgets.modeName:setText(GetS(16000))
  else
    self.widgets.blockCMCheck:setSelected(false)
    self.widgets.CombinationCMCheck:setSelected(true)
    self.widgets.modeName:setText(GetS(16001))
  end
end

function PackingCMView:SetAdjustmentBarPro(value)
  if not value then
    return
  end
  local maxValue = self.widgets.adjustmentBar:getMax()
  local minValue = self.widgets.adjustmentBar:getMin()
  if value > maxValue or value < minValue then
    return
  end
  self.widgets.adjustmentBarMapNum:setText(value)
  self.widgets.adjustmentBar:setValue(value)
  CustomModelPacking:setOperateDistance(value)
end

function PackingCMView:WheelSetAdjustmentBar(value)
  if self.widgets.adjustmentBar:isVisible() then
    local curValue = self.widgets.adjustmentBar:getValue()
    self:SetAdjustmentBarPro(curValue + value)
  end
end

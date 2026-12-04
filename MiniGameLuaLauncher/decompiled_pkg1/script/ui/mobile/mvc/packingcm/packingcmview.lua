local PackingCMView = Class("PackingCMView", ClassList.UIBaseView)

function PackingCMView:Create(param)
  return ClassList.PackingCMView.new(param)
end

function PackingCMView:Init()
  self.adjustmentBar = getglobal("PackingCMRightFunctionFrameAdjustmentBar")
  self.adjustmentBarMapPro = getglobal("PackingCMRightFunctionFrameAdjustmentBarPro")
  self.adjustmentBarMapNum = getglobal("PackingCMRightFunctionFrameAdjustmentBarNum")
  self.modeNameUI = getglobal("PackingCMModeText")
  self.functionBtnControl = {
    Btn = {
      [PACKING_CM_MODE_BLOCK] = getglobal("PackingCMFunctionBtnsBlockCMBtn"),
      [PACKING_CM_MODE_CM] = getglobal("PackingCMFunctionBtnsCombinationCMBtn")
    },
    Checked = {
      [PACKING_CM_MODE_BLOCK] = getglobal("PackingCMFunctionBtnsBlockCMBtnChecked"),
      [PACKING_CM_MODE_CM] = getglobal("PackingCMFunctionBtnsCombinationCMBtnChecked")
    }
  }
end

function PackingCMView:UpdateFunctionBtnState(mode)
  for k, v in pairs(self.functionBtnControl.Checked) do
    if k == mode then
      v:Show()
    else
      v:Hide()
    end
  end
end

function PackingCMView:UpdateModeNameUI(mode)
  if mode == PACKING_CM_MODE_BLOCK then
    self.modeNameUI:SetText(GetS(16000))
  else
    self.modeNameUI:SetText(GetS(16001))
  end
end

function PackingCMView:SetAdjustmentBarPro(value)
  if not value then
    return
  end
  local maxValue = self.adjustmentBar:GetMaxValue()
  local minValue = self.adjustmentBar:GetMinValue()
  if value > maxValue or value < minValue then
    return
  end
  self.adjustmentBarMapNum:SetText(value)
  self.adjustmentBar:SetValue(value)
  local maxValue = self.adjustmentBar:GetMaxValue()
  local minValue = self.adjustmentBar:GetMinValue()
  local height = math.floor(self.define.adjustmentBarConfig.adjustmentBarHeight * ((value - minValue) / (maxValue - minValue)))
  height = height <= 0 and 1 or height
  self.adjustmentBarMapPro:SetHeight(height)
end

function PackingCMView:WheelSetAdjustmentBar(value)
  if self.adjustmentBar:IsShown() then
    local curValue = self.adjustmentBar:GetValue()
    self:SetAdjustmentBarPro(curValue + value)
  end
end

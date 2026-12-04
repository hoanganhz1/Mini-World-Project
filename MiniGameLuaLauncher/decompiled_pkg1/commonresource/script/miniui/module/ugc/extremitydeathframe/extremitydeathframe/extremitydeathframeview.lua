local ExtremityDeathFrameView = Class("ExtremityDeathFrameView", ClassList.UIBaseView)

function ExtremityDeathFrameView:Create(param)
  return ClassList.ExtremityDeathFrameView.new(param)
end

function ExtremityDeathFrameView:Init(param)
  if self.root then
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(5000)
  end
end

function ExtremityDeathFrameView:OnStart(param)
  self.root:setVisible(false)
  self.widgets.extremityDeathFrameDescTitle:setVisible(false)
  self.widgets.extremityDeathFrameDescTips:setVisible(false)
  self.widgets.extremityDeathFrameCause:setVisible(false)
  self.widgets.extremityDeathFrameTheScore:setVisible(false)
  self.widgets.extremityDeathFrameHighestScore:setVisible(false)
  self.widgets.extremityDeathFrameRemainTime:setVisible(false)
end

function ExtremityDeathFrameView:Hide()
  self.root:setVisible(false)
end

function ExtremityDeathFrameView:Refresh(param)
  param = param or {}
  if param.textCause then
    self.widgets.extremityDeathFrameCause:setText(param.textCause)
    self.widgets.extremityDeathFrameCause:setVisible(true)
  else
    self.widgets.extremityDeathFrameCause:setVisible(false)
  end
  if param.textTheScore then
    self.widgets.extremityDeathFrameTheScore:setText(param.textTheScore)
    self.widgets.extremityDeathFrameTheScore:setVisible(true)
  else
    self.widgets.extremityDeathFrameTheScore:setVisible(false)
  end
  if param.textHighestScore then
    self.widgets.extremityDeathFrameHighestScore:setText(param.textHighestScore)
    self.widgets.extremityDeathFrameHighestScore:setVisible(true)
  else
    self.widgets.extremityDeathFrameHighestScore:setVisible(false)
  end
  if param.bShowDescTitle then
    self.widgets.extremityDeathFrameDescTitle:setVisible(true)
  else
    self.widgets.extremityDeathFrameDescTitle:setVisible(false)
  end
  if param.BackMainMenuBtnName then
    self.widgets.extremityDeathFrameBackMainMenuBtn:setText(param.BackMainMenuBtnName)
  end
end

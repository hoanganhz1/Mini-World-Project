local PreviewStateView = {}
_G.PreviewStateView = PreviewStateView

function PreviewStateView:Refresh()
  print("PreviewStateView:Refresh(): ")
  self.mvPreview:Show()
  self.texBg:Show()
  self.SaveBtn:Show()
  self.PreviewFun:Show()
  self.mvRecord:Hide()
  self.RecordBtn:Hide()
  self.btnModelDrag:Hide()
  self.btnModelReplace:Hide()
  self.CusActionsBtn:Hide()
  self.ProgressTime:SetText("00:00")
  self.btnModelRotate:SetSize(self.mvPreview:GetRealWidth2(), self.mvPreview:GetRealHeight2())
  self.btnModelRotate:SetPoint("center", self.mvPreview:GetName(), "center", 0, 0)
  self.m_clsModelDragger:disable()
  self.m_clsModelRotator:setModelView(self.mvPreview)
  local canEdit = true
  if checkSafetyCustomSkinEdit and not checkSafetyCustomSkinEdit() then
    canEdit = false
  end
  if canEdit then
    self.frameMotionName:Show()
  else
    self.frameMotionName:Hide()
  end
  self:UpdateChangePanel()
  self:UpdatePlayProgress(0)
  self:attachUIModelView(self.mvPreview)
  AbsAREngine:bindModelViewLeft(self.mvPreview:GetName())
end

function PreviewStateView:onPreviewFinish()
  local Normal = self:GetChild("Normal", self.PreviewFunPlayBtn)
  local PushedBG = self:GetChild("PushedBG", self.PreviewFunPlayBtn)
  Normal:SetTexUV("icon_play_blue")
  PushedBG:SetTexUV("icon_play_blue")
  Normal:SetAnchorOffset(10, 0)
  PushedBG:SetAnchorOffset(10, 0)
  self:UpdatePlayProgress(0)
  self.ProgressTime:SetText("00:00")
  self.ProgressBarShade:SetWidth(0)
  self.ProgressBarProgress:SetWidth(0)
end

function PreviewStateView:startPlayingPreviewData()
  local Normal = self:GetChild("Normal", self.PreviewFunPlayBtn)
  local PushedBG = self:GetChild("PushedBG", self.PreviewFunPlayBtn)
  Normal:SetTexUV("icon_stop_blue")
  PushedBG:SetTexUV("icon_stop_blue")
  Normal:SetAnchorOffset(0, 0)
  PushedBG:SetAnchorOffset(0, 0)
  self.ProgressBar:SetValue(0)
  self.ProgressTime:SetText("00:00")
  self.ProgressBarShade:SetWidth(0)
  self.ProgressBarProgress:SetWidth(0)
end

function PreviewStateView:setBottomTipsVisibility(visible)
  self.super.setBottomTipsVisibility(self, visible)
  if visible then
    self.texBottomTipsBg:SetPoint("bottom", self.frameBottom:GetName(), "top", 0, -100)
  end
end

function PreviewStateView:onGuidePage(index)
  if index == 1 then
    self:onFirstPageGuide()
  elseif index == 2 then
    self:onSecondPageGuide()
  elseif index == 3 then
    self:onThirdPageGuide()
  elseif index == 4 then
    self:onFourthPageGuide()
  else
    self:onGuidanceSkip()
  end
end

function PreviewStateView:onFirstPageGuide()
  local uiModelView = self:getModelView()
  self.frameGuidance:SetFrameLevel(10020)
  uiModelView:SetFrameLevel(10021)
  self.btnModelRotate:SetFrameLevel(10022)
  self.frameHelp:SetFrameLevel(10023)
  self:GetChild("Title", self.frameHelp):SetText(GetS(20345))
  self:GetChild("Content", self.frameHelp):SetText(GetS(20485))
  self.frameGuidance:Show()
  self.btnModelRotate:Show()
  self.frameHelp:Show()
end

function PreviewStateView:onSecondPageGuide()
  local uiModelView = self:getModelView()
  self.frameGuidanceTips:SetFrameLevel(10023)
  self.frameGuidanceTips:SetPoint("center", uiModelView:GetName(), "top", 0, 50)
  self.fsGuidanceTipsTitle:SetText(GetS(20479))
  self.fsGuidanceTipsContent:SetText(GetS(20473))
  self.frameGuidanceTips:Show()
  self.frameHelp:Hide()
end

function PreviewStateView:onThirdPageGuide()
  local uiModelView = self:getModelView()
  uiModelView:SetFrameLevel(10010)
  self.btnModelRotate:SetFrameLevel(10011)
  self.frameGuidanceTips:SetFrameLevel(10020)
  self.SaveBtn:SetFrameLevel(10021)
  self.frameGuidanceTips:SetPoint("bottom", self.SaveBtn:GetName(), "top", 0, -22)
  self.SaveBtnGuideGesture:SetPoint("top", self.SaveBtn:GetName(), "right", 30, -60)
  self.fsGuidanceTipsTitle:SetText(GetS(20479))
  self.fsGuidanceTipsContent:SetText(GetS(20474))
  self.SaveBtnGuideGesture:Show()
end

function PreviewStateView:onFourthPageGuide()
  local uiModelView = self:getModelView()
  uiModelView:SetFrameLevel(10010)
  self.btnModelRotate:SetFrameLevel(10011)
  self.SaveBtn:SetFrameLevel(10010)
  self.frameHelp:SetFrameLevel(10021)
  self:GetChild("Title", self.frameHelp):SetText(GetS(20345))
  self:GetChild("Content", self.frameHelp):SetText(GetS(20486))
  self.frameGuidanceTips:Hide()
  self.SaveBtnGuideGesture:Hide()
  self.frameHelp:Show()
end

function PreviewStateView:onGuidanceSkip()
  local uiModelView = self:getModelView()
  uiModelView:SetFrameLevel(10010)
  self.btnModelRotate:SetFrameLevel(10011)
  self.SaveBtn:SetFrameLevel(10010)
  self.frameGuidance:Hide()
  self.frameGuidanceTips:Hide()
  self.SaveBtnGuideGesture:Hide()
  self.frameHelp:Hide()
  self.btnModelRotate:Show()
end

function PreviewStateView:OnValueChanged(this, totalTime)
  local value = this:GetValue()
  self.ProgressTime:SetText(string.format("00:%02d", math.floor(totalTime * (value + 5) / 100)))
  local width = math.floor(820 * value / 100)
  self.ProgressBarShade:SetWidth(width)
  self.ProgressBarProgress:SetWidth(width)
  if 0 < value and value <= 100 then
    self.ProgressBarAnim:Show()
  else
    self.ProgressBarAnim:Hide()
  end
  self.ProgressBarAnim:SetAnchorOffset(width - 100, 0)
end

function PreviewStateView:UpdatePlayProgress(value)
  self.ProgressBar:SetValue(value)
end

function PreviewStateView:restart()
  self:detachUIModelView(self.mvPreview)
end

function PreviewStateView:getBottomTipsId()
  return 20358
end

function PreviewStateView:getModelView()
  return self.mvPreview
end

local RecordStateView = {GuideMotionIndex = 1}
_G.RecordStateView = RecordStateView

function RecordStateView:Refresh()
  self:worldBodyAR()
  self.mvRecord:Show()
  self.RecordBtn:Show()
  self.RecordBtnIcon:Show()
  self.RecordBtnBkg:SetAngle(0)
  self.texBg:Hide()
  self.mvPreview:Hide()
  self.CusActionsBtn:Hide()
  self.SaveBtn:Hide()
  self.PreviewFun:Hide()
  self.frameMotionName:Hide()
  self.Timer:Hide()
  for i = 1, #self.RecordLoading do
    self.RecordLoading[i]:Hide()
  end
  self.RecordBtnGuideGesture:Hide()
  self.btnModelRotate:SetSize(self.mvRecord:GetRealWidth2(), self.mvRecord:GetRealHeight2())
  self.btnModelRotate:SetPoint("center", self.mvRecord:GetName(), "center", 0, 0)
  self.m_clsModelDragger:enable()
  self.m_clsModelRotator:setModelView(self.mvRecord)
  self:UpdateChangePanel()
  self:UpdateRecordBtn(0)
  AbsAREngine:bindModelViewLeft(self.mvRecord:GetName())
  self.IsRecording = false
end

function RecordStateView:onBodyCapture()
  self:SetCommonTipsVisible(false)
end

function RecordStateView:onBodyLost()
  if self.frameGuidance:IsShown() then
    return
  end
  self:SetCommonTipsVisible(true)
  self:UpdateCommonTips(GetS(20356))
end

function RecordStateView:onRecordFinish()
  self:UpdateRecordBtn(0)
  self:SetCommonTipsVisible(false)
  self.mvRecord:Hide()
  self.RecordBtn:Hide()
  self.btnModelDrag:Hide()
  self.btnModelReplace:Hide()
  self.CusActionsBtn:Hide()
  self.m_clsModelDragger:disable()
  ARInterface:removeRenderer()
  ARInterface:setShowSpecialBg(false)
  self:detachUIModelView(self.mvRecord)
  self.IsRecording = false
end

function RecordStateView:startRecording()
  GetMusicManager():PlaySound2D(self.define.RECORDING_SOUND_EFFECT_FILE_PATH, 1)
  local visible = self:isUIVisible()
  ARInterface:setShowSpecialBg(visible)
  if visible then
    self:adjustGradientBottom()
  end
  self.IsRecording = true
end

function RecordStateView:switchUIVisibility(visible)
  self.super.switchUIVisibility(self, visible)
  if visible == nil then
    visible = self:isUIVisible()
  end
  if self.IsRecording then
    ARInterface:setShowSpecialBg(visible)
  end
  if visible then
    self:adjustGradientBottom()
  end
end

function RecordStateView:setDelayTimerVisibility(visible)
  if visible then
    self.TimerPanel:Show()
  else
    self.TimerPanel:Hide()
  end
end

function RecordStateView:UpdateDelayTimer(index)
  if index < 0 then
    self.TimerPanel:Hide()
    return
  end
  local img = 0 < index and "wfms_shuzi0" .. index or "wfms_go"
  local icon = string.format("ui/mobile/texture0/bigtex/%s.png", img)
  self.Timer:SetTexture(icon, true)
  self.Timer:Show()
  GetMusicManager():PlaySound2D(self.define.COUNTDOWN_SOUND_EFFECT_FILE_PATH, 1)
end

function RecordStateView:UpdateRecordBtnBkg(percentage)
  self.RecordBtnBkg:SetAngle(percentage * 3 * 360)
end

function RecordStateView:UpdateRecordBtn(state)
  if state <= 0 then
    self.RecordCircle:Show()
    self.RecordBtnIcon:Show()
    self.RecordTimer:Hide()
    self.RecordTimer:SetText(10)
    for i = 1, 10 do
      table.insert(self.RecordLoading, i, self:GetChild("Anim" .. i, self.RecordBtn))
      self.RecordLoading[i]:Hide()
      self.RecordLoading[i]:SetAngle((i - 1) * 36)
    end
  elseif 0 < state and state <= 10 then
    if 10 <= state then
      self.RecordBtnIcon:Hide()
      self.RecordTimer:Show()
      for i = 1, 10 do
        self.RecordLoading[i]:Hide()
      end
    end
    self.RecordTimer:SetText(string.format("%02d", state))
    self.RecordLoading[10 - state + 1]:Show()
    if 0 < state and state <= 3 then
      GetMusicManager():PlaySound2D(self.define.COUNTDOWN_SOUND_EFFECT_FILE_PATH, 1)
    end
  end
end

function RecordStateView:setBottomTipsVisibility(visible)
  self.super.setBottomTipsVisibility(self, visible)
  if visible then
    self.texBottomTipsBg:SetPoint("bottom", self.frameBottom:GetName(), "top", 0, -50)
  end
end

function RecordStateView:onGuidePage(index)
  if index == 1 then
    self:onFirstPageGuide()
  elseif index == 2 then
    self:onSecondPageGuide()
  elseif index == 3 then
    self:onThirdPageGuide()
  elseif index == 4 then
    self:onFourthPageGuide()
  elseif index == 5 then
    self:onFifthPageGuide()
  elseif index == 6 then
    self:onSixthPageGuide()
  else
    self:onGuidanceSkip()
    return
  end
  AbsAREngine:setDataInput(false)
end

function RecordStateView:onUpdateGuideMotion(index)
  self.GuideMotionIndex = index
  if index <= 0 or index > self.define.MAX_GUIDE_MOTION_PIC_COUNT then
    return
  end
  local lastIndex = index - 1
  if lastIndex <= 0 then
    lastIndex = self.define.MAX_GUIDE_MOTION_PIC_COUNT
  end
  self.aTexGuideMotions[lastIndex]:Hide()
  self.aTexGuideMotions[index]:Show()
end

function RecordStateView:onFirstPageGuide()
  local uiModelView = self:getModelView()
  self.frameGuidance:SetFrameLevel(10020)
  self.frameGuidanceMotion:SetFrameLevel(10020)
  uiModelView:SetFrameLevel(10021)
  self.btnModelRotate:SetFrameLevel(10022)
  self.frameHelp:SetFrameLevel(10023)
  self:GetChild("Title", self.frameHelp):SetText(GetS(20345))
  self:GetChild("Content", self.frameHelp):SetText(GetS(20485))
  self:getActorBody():playAnimBySeqId(self.define.CUSTOM_MOTION_LOAD_SEQUENCE_ID)
  self.frameGuidance:Show()
  self.btnModelRotate:Show()
  self.frameGuidanceMotion:Show()
  self.frameHelp:Show()
end

function RecordStateView:onSecondPageGuide()
  local uiModelView = self:getModelView()
  self.fsGuidanceTipsTitle:SetText(GetS(20477))
  self.fsGuidanceTipsContent:SetText(GetS(20470))
  self.frameGuidanceTips:SetPoint("bottom", uiModelView:GetName(), "topright", 0, 36)
  self.frameHelp:Hide()
  self.frameGuidanceTips:Show()
end

function RecordStateView:onThirdPageGuide()
  local uiModelView = self:getModelView()
  self.frameGuidanceMotion:SetFrameLevel(10020)
  uiModelView:SetFrameLevel(10021)
  self.btnModelRotate:SetFrameLevel(10021)
  self.frameGuidance:SetFrameLevel(10022)
  self.frameGuidanceTips:SetFrameLevel(10023)
  self.RecordBtn:SetFrameLevel(10024)
  self.frameGuidanceTips:SetPoint("bottom", self.RecordBtn:GetName(), "top", 0, -22)
  self.RecordBtnGuideGesture:SetPoint("topleft", self.RecordBtn:GetName(), "center", 0, -50)
  self.fsGuidanceTipsTitle:SetText(GetS(20478))
  self.fsGuidanceTipsContent:SetText(GetS(20471))
  self.aTexGuideMotions[self.GuideMotionIndex]:Hide()
  self.RecordBtnGuideGesture:Show()
  self.frameGuidanceMotion:Show()
end

function RecordStateView:onFourthPageGuide()
  local uiModelView = self:getModelView()
  uiModelView:SetFrameLevel(10021)
  self.btnModelRotate:SetFrameLevel(10022)
  self.RecordBtn:SetFrameLevel(10010)
  self.TimerPanel:SetFrameLevel(10023)
  self.frameGuidance:SetFrameLevel(10020)
  self.frameGuidanceMotion:SetFrameLevel(10020)
  self.frameGuidanceTips:Hide()
  self.RecordBtnGuideGesture:Hide()
end

function RecordStateView:onFifthPageGuide()
  self.TimerPanel:SetFrameLevel(10012)
  local uiModelView = self:getModelView()
  self.frameGuidanceTips:SetPoint("bottom", uiModelView:GetName(), "topright", 0, 36)
  self.fsGuidanceTipsTitle:SetText(GetS(20479))
  self.fsGuidanceTipsContent:SetText(GetS(20472))
  self.frameGuidanceTips:Show()
end

function RecordStateView:onSixthPageGuide()
  self.frameHelp:SetFrameLevel(10021)
  self:GetChild("Title", self.frameHelp):SetText(GetS(20345))
  self:GetChild("Content", self.frameHelp):SetText(GetS(20486))
  local udActorBody = self:getActorBody()
  if udActorBody then
    udActorBody:stopAnimBySeqId(self.define.CUSTOM_MOTION_LOAD_SEQUENCE_ID)
  end
  self.frameGuidanceTips:Hide()
  self.frameHelp:Show()
end

function RecordStateView:onGuidanceSkip()
  local uiModelView = self:getModelView()
  uiModelView:SetFrameLevel(10010)
  self.btnModelRotate:SetFrameLevel(10011)
  self.RecordBtn:SetFrameLevel(10010)
  self.TimerPanel:SetFrameLevel(10012)
  local udActorBody = self:getActorBody()
  if udActorBody then
    udActorBody:stopAnimBySeqId(self.define.CUSTOM_MOTION_LOAD_SEQUENCE_ID)
  end
  self.frameGuidance:Hide()
  self.frameGuidanceMotion:Hide()
  self.frameGuidanceTips:Hide()
  self.RecordBtnGuideGesture:Hide()
  self.frameHelp:Hide()
  self.btnModelRotate:Show()
  AbsAREngine:setGuideMotionVisibility(false)
  AbsAREngine:setDataInput(true)
  local index = self.GuideMotionIndex
  if 1 <= index or index <= self.define.MAX_GUIDE_MOTION_PIC_COUNT then
    self.aTexGuideMotions[index]:Hide()
  end
end

function RecordStateView:getBottomTipsId()
  return self.IsRecording and 20358 or 20357
end

function RecordStateView:getModelView()
  return self.mvRecord
end

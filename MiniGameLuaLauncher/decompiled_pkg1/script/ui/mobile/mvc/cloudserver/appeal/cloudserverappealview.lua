local CloudServerAppealView = Class("CloudServerAppealView", ClassList.UIBaseView)

function CloudServerAppealView:Create(param)
  return ClassList.CloudServerAppealView.new(param)
end

function CloudServerAppealView:Init()
  self.closeBtn = getglobal("CloudServerAppealCloseBtn")
  self.content = getglobal("CloudServerAppealContent")
  self.contextBg = getglobal("CloudServerAppealContentContentBkg")
  self.contextEdit = getglobal("CloudServerAppealContentContextEdit")
  self.contextEditHint = getglobal("CloudServerAppealContentContextEditHint")
  self.cancelBtn = getglobal("CloudServerAppealCancelBtn")
  self.submitBtn = getglobal("CloudServerAppealSubmitBtn")
  for i = 1, 2 do
    self["tipsText" .. i] = getglobal("CloudServerAppealTips" .. i)
  end
  self:initTipsTextShow()
end

function CloudServerAppealView:Refresh()
end

function CloudServerAppealView:GetContentText()
  return self.contextEdit:GetText()
end

function CloudServerAppealView:Context_OnFocusGained()
  self.contextEditHint:Hide()
end

function CloudServerAppealView:Context_OnTabPressed()
  self.contextEditHint:Hide()
end

function CloudServerAppealView:RefreshContextEditRef()
  self.contextEdit:SetText("")
  self.contextEditHint:Show()
end

function CloudServerAppealView:initTipsTextShow()
  self.tipsText1:SetText(GetS(9782), 83, 95, 97)
  self.tipsText2:SetText(GetS(9783), 255, 0, 0)
end

function CloudServerAppealView:EnableSubmitBtn(enable)
  if enable then
    self.submitBtn:Enable()
  else
    self.submitBtn:Disable()
  end
end

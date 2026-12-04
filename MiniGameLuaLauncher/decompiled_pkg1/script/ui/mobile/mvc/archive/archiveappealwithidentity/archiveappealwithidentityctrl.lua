local ArchiveAppealWithIdentityCtrl = Class("ArchiveAppealWithIdentityCtrl", ClassList.UIBaseCtrl)

function ArchiveAppealWithIdentityCtrl:Create(param)
  return ClassList.ArchiveAppealWithIdentityCtrl.new(param)
end

function ArchiveAppealWithIdentityCtrl:Init(param)
end

function ArchiveAppealWithIdentityCtrl:Start()
end

function ArchiveAppealWithIdentityCtrl:Refresh()
  self.view:Reset()
end

function ArchiveAppealWithIdentityCtrl:Reset()
  self.view:Reset()
end

function ArchiveAppealWithIdentityCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function ArchiveAppealWithIdentityCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ArchiveAppealWithIdentityCtrl:CommitBtnClicked()
  if not self.view.root:IsShown() then
    return
  end
  local strName = self.view:GetNameText()
  local strIdentity = self.view:GetIdentityNumText()
  local strPhone = self.view:GetPhoneNumText()
  local strReason = self.view:GetReasonText()
  if strName == "" or strIdentity == "" or strPhone == "" then
    ShowGameTips(GetS(10624), 3)
    return
  end
  if string.len(strName) < 6 then
    ShowGameTips(GetS(10625), 3)
    return
  end
  if string.len(strIdentity) < 18 then
    ShowGameTipsWithoutFilter(GetS(10626), 3)
    return
  end
  if string.len(strPhone) < 11 then
    ShowGameTips(GetS(10627), 3)
    return
  end
  local len = string.len(strReason)
  local strTips = GetS(10628)
  if len < 90 then
    ShowGameTips(strTips, 3)
    return
  end
  local data = self.model:GetIncomingParam()
  if data and data.callback then
    data.callback({
      name = strName,
      identity = strIdentity,
      phone = strPhone,
      reason = strReason
    })
  end
  self:CloseBtnClicked()
end

function ArchiveAppealWithIdentityCtrl:OnNameEditEnterPressed()
  SetCurEditBox("ArchiveAppealWithIdentityIdentityNumEdit")
end

function ArchiveAppealWithIdentityCtrl:OnIdentityNumEditEnterPressed()
  SetCurEditBox("ArchiveAppealWithIdentityPhoneNumEdit")
end

function ArchiveAppealWithIdentityCtrl:OnPhoneNumEditEnterPressed()
  SetCurEditBox("ArchiveAppealWithIdentityReasonEdit")
end

function ArchiveAppealWithIdentityCtrl:OnReaonEditEnterPressed()
  self:CommitBtnClicked()
end

function ArchiveAppealWithIdentityCtrl:OnReasonEditFocusGained()
  self.view:ShowReasonDefault(false)
end

function ArchiveAppealWithIdentityCtrl:OnReasonEditFocusLost()
  local txt = self.view:GetReasonText()
  self.view:ShowReasonDefault(txt == "")
end

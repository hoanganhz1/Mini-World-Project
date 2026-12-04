local IdentityNameAuthCtrl = Class("IdentityNameAuthCtrl", ClassList.UIBaseCtrl)

function IdentityNameAuthCtrl:Create(param)
  return ClassList.IdentityNameAuthCtrl.new(param)
end

function IdentityNameAuthCtrl:Init(param)
  print("IdentityNameAuthCtrl:Init")
  self.define.ActivityCfg = nil
  self.define.TypeOption = RealNameAuth.TypeOption
end

function IdentityNameAuthCtrl:Start()
end

function IdentityNameAuthCtrl:Refresh()
  self.model:Init()
  self.view:Refresh(self.model.data.TypeOptionIndex)
end

function IdentityNameAuthCtrl:CheckBtnClicked()
  standReportEvent("19", "ID_CERTIFICATION_POPUP2", "SubmitInformation", "click")
  local name = self.view.FunNameEdit:GetText()
  if name == nil or name == "" or CheckIsInclueSymbol(name) then
    ShowGameTipsWithoutFilter(GetS(4992), 3)
    return
  end
  local certificateCode = self.view.FunCertificateEdit:GetText()
  if certificateCode == nil or certificateCode == "" or CheckIsInclueSymbol(certificateCode) then
    ShowGameTipsWithoutFilter(GetS(4993), 3)
    return
  end
  local ret = AccountManager:idcard_auth(tostring(certificateCode), tostring(name), self.model:GetIdentityType(), IdentityNameAuthClass:GetStatisticsPopupScene())
  if ret == ErrorCode.OK then
    UpdateAdultState()
    CountFcmRate()
    if IsLobbyShown() then
      UpdateArchive()
    end
    local idCardInfo = AccountManager:idcard_info()
    if idCardInfo then
      if idCardInfo.age >= 18 then
        MessageBox(4, GetS(5994))
      else
        MessageBox(4, GetS(5995))
      end
      BpReportEventOnHold("authid")
    end
    IdentityNameAuthClass:IdentityNameAuthStatistics(2, {showType = 1})
    HideIdentityNameAuthFrame()
  elseif t_ErrorCodeToString then
    local count = AccountManager:get_idcard_auth_count_for_today()
    MessageBox(4, GetS(t_ErrorCodeToString[ret], count))
  end
  self.view:Refresh(self.model.data.TypeOptionIndex)
  if AccountManager.data_update then
    AccountManager:data_update()
  end
  ShowPhtoneBindingAwardFrame()
end

function IdentityNameAuthCtrl:SwitchUserBtnClicked()
  standReportEvent("19", "ID_CERTIFICATION_POPUP2", "SwitchUin", "click")
  JumpToSettingFrame()
  AccountSet_OnClick()
  AccountFrameSwitchAcountBtn_OnClick()
end

function IdentityNameAuthCtrl:IdentityNameAuthFrameNameEdit_OnTabPressed()
  SetCurEditBox("IdentityNameAuthFunCertificateEdit")
end

function IdentityNameAuthCtrl:IdentityNameAuthCertificateEdit_OnTabPressed()
  SetCurEditBox("IdentityNameAuthFunNameEdit")
end

function IdentityNameAuthCtrl:TypeOptionBtnClicked()
  print("IdentityNameAuthCtrl:TypeOptionBtnClicked", IdentityNameAuthClass:GetCanOptionType())
  if not IdentityNameAuthClass:GetCanOptionType() then
    return
  end
  self.view:UpdateTypeOption(self.model:GetIdentityType(), self.model:GetIdentityType())
  self.view.TypeOption:Show()
end

function IdentityNameAuthCtrl:IdentityTypeBtnClicked()
  local index = this:GetClientID()
  local switch = {
    [0] = self.model:GetIdentityType(),
    [1] = g_enum_comm.identityauth.idtype.idcard,
    [2] = g_enum_comm.identityauth.idtype.armyman,
    [3] = g_enum_comm.identityauth.idtype.hkmopermit,
    [4] = g_enum_comm.identityauth.idtype.passport,
    [5] = g_enum_comm.identityauth.idtype.other
  }
  if index ~= 0 then
    self.model:SetIdentityType(switch[index])
    self.view.TypeName:SetText(GetS(self.define.TypeOption[index].NameID))
  end
  self:CloseTypeOption()
end

function IdentityNameAuthCtrl:CloseTypeOption()
  self.view.TypeOption:Hide()
end

function IdentityNameAuthCtrl:SetFrameLevel(level)
  self.view:SetFrameLevel(level)
end

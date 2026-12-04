local PhoneValidateView = Class("PhoneValidateView", ClassList.UIBaseView)

function PhoneValidateView:Create(param)
  return ClassList.PhoneValidateView.new(param)
end

function PhoneValidateView:Init(param)
  self.PhoneValidate = getglobal("PhoneValidate")
  self.PhoneEdit = self:GetChild("PhoneEdit", self.PhoneValidate)
  self.EmailEdit = self:GetChild("EmailEdit", self.PhoneValidate)
  self.VCEdit = self:GetChild("VCEdit", self.PhoneValidate)
  self.RequestVCBtn = self:GetChild("RequestVCBtn", self.PhoneValidate)
  self.RequestVCBtnNormal = self:GetChild("Normal", self.RequestVCBtn)
  self.RequestVCBtnText = self:GetChild("Text", self.RequestVCBtn)
  self.Title = getglobal("PhoneValidateTitleFrameName")
  self.Desc = getglobal("PhoneValidateDesc")
  self.Switch = getglobal("PhoneValidateSwitch")
  self.SwitchUser = getglobal("PhoneValidateSwitchUser")
end

function PhoneValidateView:Reset()
  self.EmailEdit:Clear()
  self.PhoneEdit:Clear()
  self.VCEdit:Clear()
  self.EmailEdit:enableEdit(true)
  self.PhoneEdit:enableEdit(true)
  self.VCEdit:enableEdit(true)
  self.Switch:Show()
  self.SwitchUser:Show()
end

function PhoneValidateView:SetPhoneNumber(number)
  self.Phone:SetText(number)
end

function PhoneValidateView:GetPhoneEdit()
  return self.PhoneEdit
end

function PhoneValidateView:GetEmailEdit()
  return self.EmailEdit
end

function PhoneValidateView:GetVCEdit()
  return self.VCEdit
end

function PhoneValidateView:GetRequestVCBtn()
  return self.RequestVCBtn
end

function PhoneValidateView:GetVCBtnNormal()
  return self.RequestVCBtnNormal
end

function PhoneValidateView:GetVCBtnText()
  return self.RequestVCBtnText
end

function PhoneValidateView:UpdateUI(showType, validateType)
  self:Reset()
  local Type = self.define.ValidateType
  if validateType == Type.Forget and not GetInst("AccountSysConfig"):GetCfgByKey("emailFindBackCfg") then
    self.Switch:Hide()
  end
  if isAbroadEvn() then
    self.Switch:Hide()
  end
  self.SwitchUser:Hide()
  if showType == self.define.ShowType.Email then
    self.Title:SetText(GetS(6084))
    self.Desc:SetText(GetS(6085))
    self.Switch:SetText(GetS(32122), 239, 45, 45)
    self.PhoneEdit:Hide()
    self.EmailEdit:Show()
    if validateType == Type.Modify and AccountManager:hasBindedEmail() == 1 then
      self.EmailEdit:SetText(AccountSafetyManage:GetBindingEmail() or "")
      self.EmailEdit:enableEdit(false)
    elseif validateType == Type.Verify then
      self.Desc:SetText(GetS(71011, "\233\130\174\228\187\182"))
      self.SwitchUser:Show()
      self.SwitchUser:SetText("#L" .. GetS(3072))
      standReportEvent("9903", "POPUP_WINDOW_EXCEPTION_VERIFICATION", "-", "view")
    end
  elseif showType == self.define.ShowType.Phone then
    self.Title:SetText(GetS(3562))
    self.Desc:SetText(GetS(3568))
    self.Switch:SetText(GetS(32123), 239, 45, 45)
    self.EmailEdit:Hide()
    self.PhoneEdit:Show()
    if validateType == Type.Modify and AccountManager:hasBindedPhone() == 1 then
      self.PhoneEdit:SetText(AccountSafetyManage:GetBindingPhone() or "")
      self.PhoneEdit:enableEdit(false)
    elseif validateType == Type.Verify then
      self.Desc:SetText(GetS(71011, "\230\137\139\230\156\186"))
      self.SwitchUser:Show()
      self.SwitchUser:SetText("#L" .. GetS(3072))
      standReportEvent("9903", "POPUP_WINDOW_EXCEPTION_VERIFICATION", "-", "view")
    end
  end
end

function PhoneValidateView:SetFrameLevel(level)
  if not self.orignLevel then
    self.orignLevel = self.PhoneValidate:GetFrameLevel()
  end
  if level then
    self.PhoneValidate:SetFrameLevel(level)
  else
    self.PhoneValidate:SetFrameLevel(self.orignLevel)
  end
end

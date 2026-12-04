local PhoneBindView = Class("PhoneBindView", ClassList.UIBaseView)

function PhoneBindView:Create(param)
  return ClassList.PhoneBindView.new(param)
end

function PhoneBindView:Init(param)
  self.PhoneBind = getglobal("PhoneBind")
  self.PhoneEdit = self:GetChild("PhoneEdit", self.PhoneBind)
  self.EmailEdit = self:GetChild("EmailEdit", self.PhoneBind)
  self.VCEdit = self:GetChild("VCEdit", self.PhoneBind)
  self.RequestVCBtn = self:GetChild("RequestVCBtn", self.PhoneBind)
  self.RequestVCBtnNormal = self:GetChild("Normal", self.RequestVCBtn)
  self.RequestVCBtnText = self:GetChild("Text", self.RequestVCBtn)
  self.OKBtn = self:GetChild("OkBtn", self.PhoneBind)
  self.OKBtnText = self:GetChild("Text", self.OKBtn)
  self.Title = getglobal("PhoneBindTitleFrameName")
  self.Desc = getglobal("PhoneBindDesc")
  self.UnBindPhone = ""
  self.UnBindMail = ""
end

function PhoneBindView:Reset()
  self.EmailEdit:Clear()
  self.PhoneEdit:Clear()
  self.VCEdit:Clear()
  self.EmailEdit:enableEdit(true)
  self.PhoneEdit:enableEdit(true)
  self.VCEdit:enableEdit(true)
end

function PhoneBindView:GetPhoneEdit()
  return self.PhoneEdit
end

function PhoneBindView:GetEmailEdit()
  return self.EmailEdit
end

function PhoneBindView:GetVCEdit()
  return self.VCEdit
end

function PhoneBindView:GetRequestVCBtn()
  return self.RequestVCBtn
end

function PhoneBindView:GetVCBtnNormal()
  return self.RequestVCBtnNormal
end

function PhoneBindView:GetVCBtnText()
  return self.RequestVCBtnText
end

function PhoneBindView:UpdateUI(showType, bindType, changeBindPhoneEmail, isChangeUnbind)
  self:Reset()
  print("UpdateUI changeBindPhoneEmail", changeBindPhoneEmail)
  local unbind = bindType == self.define.BindType.UnBind
  self.OKBtnText:SetText(GetS(661))
  self.UnBindPhone = ""
  self.UnBindMail = ""
  if showType == self.define.ShowType.Email then
    if not isChangeUnbind then
      self.Title:SetText(GetS(unbind and 100210 or 3425))
      self.Desc:SetText(GetS(unbind and 100212 or 35573))
    else
      self.Title:SetText(GetS(120144))
      self.Desc:SetText(GetS(120153))
    end
    self.PhoneEdit:Hide()
    self.EmailEdit:Show()
    if unbind and AccountManager:hasBindedEmail() == 1 then
      self.EmailEdit:SetText(AccountManager:getBindedEmailWithEncryption() or "")
      self.EmailEdit:enableEdit(false)
      self.UnBindMail = AccountSafetyManage:GetBindingEmail() or ""
    elseif changeBindPhoneEmail and "" ~= changeBindPhoneEmail then
      self.EmailEdit:SetText(changeBindPhoneEmail)
      self.EmailEdit:enableEdit(false)
      self.UnBindMail = changeBindPhoneEmail
    end
  elseif showType == self.define.ShowType.Phone then
    if not isChangeUnbind then
      self.Title:SetText(GetS(unbind and 100211 or 3424))
      self.Desc:SetText(GetS(unbind and 100213 or 35573))
    else
      self.Title:SetText(GetS(120143))
      self.Desc:SetText(GetS(120153))
    end
    self.EmailEdit:Hide()
    self.PhoneEdit:Show()
    if unbind and AccountManager:hasBindedPhone() == 1 then
      self.PhoneEdit:SetEditMethod(527)
      self.PhoneEdit:SetText(AccountManager:getBindedPhoneWithEncryption() or "")
      self.PhoneEdit:enableEdit(false)
      self.UnBindPhone = AccountSafetyManage:GetBindingPhone() or ""
    elseif changeBindPhoneEmail and "" ~= changeBindPhoneEmail then
      self.PhoneEdit:SetEditMethod(527)
      self.PhoneEdit:SetText(changeBindPhoneEmail)
      self.PhoneEdit:enableEdit(false)
      self.UnBindPhone = changeBindPhoneEmail
    else
      self.PhoneEdit:SetEditMethod(2)
    end
  end
end

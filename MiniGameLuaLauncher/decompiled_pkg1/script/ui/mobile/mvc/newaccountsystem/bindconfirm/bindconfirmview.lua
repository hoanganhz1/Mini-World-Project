local BindConfirmView = Class("BindConfirmView", ClassList.UIBaseView)

function BindConfirmView:Create(param)
  return ClassList.BindConfirmView.new(param)
end

function BindConfirmView:Init(param)
  self.widget = {}
  self.widget.BindConfirm = getglobal("BindConfirm")
  self.widget.PhoneEdit = self:GetChild("PhoneEdit", self.widget.BindConfirm)
  self.widget.EmailEdit = self:GetChild("EmailEdit", self.widget.BindConfirm)
  self.widget.NextBtn = self:GetChild("NextBtn", self.widget.BindConfirm)
  self.widget.Title = self:GetChild("TitleFrameName", self.widget.BindConfirm)
  self.widget.Desc = self:GetChild("Desc", self.widget.BindConfirm)
  self.widget.BindContinueAlertDlg = getglobal("BindConfirmUnbind")
  self.widget.alertDlgTip1 = self:GetChild("ContentTip1", self.widget.BindContinueAlertDlg)
  self.widget.alertDlgTip2 = self:GetChild("ContentTip2", self.widget.BindContinueAlertDlg)
end

function BindConfirmView:Reset()
  self.widget.EmailEdit:Clear()
  self.widget.PhoneEdit:Clear()
  self.widget.EmailEdit:enableEdit(true)
  self.widget.PhoneEdit:enableEdit(true)
  self:HideAlertDlg()
end

function BindConfirmView:GetPhoneEdit()
  return self.widget.PhoneEdit
end

function BindConfirmView:GetEmailEdit()
  return self.widget.EmailEdit
end

function BindConfirmView:UpdateUI(showType, srcType)
  self:Reset()
  local changeBind = srcType == 1
  print("BindConfirmView:UpdateUI changeBind", changeBind)
  if showType == self.define.ShowType.Email then
    self.widget.Title:SetText(GetS(changeBind and 120144 or 3425))
    self.widget.Desc:SetText(GetS(120146))
    self.widget.PhoneEdit:Hide()
    self.widget.EmailEdit:Show()
  elseif showType == self.define.ShowType.Phone then
    self.widget.Title:SetText(GetS(changeBind and 120143 or 3424))
    self.widget.Desc:SetText(GetS(120145))
    self.widget.EmailEdit:Hide()
    self.widget.PhoneEdit:Show()
  end
end

function BindConfirmView:ShowAlertDlg(tip1, tip2)
  if self.widget.BindContinueAlertDlg and not self.widget.BindContinueAlertDlg:IsShown() then
    self.widget.BindContinueAlertDlg:Show()
  end
  if self.widget.alertDlgTip1 then
    self.widget.alertDlgTip1:SetText(tip1)
  end
  if self.widget.alertDlgTip2 then
    self.widget.alertDlgTip2:SetText(tip2)
  end
end

function BindConfirmView:HideAlertDlg()
  if self.widget.BindContinueAlertDlg and self.widget.BindContinueAlertDlg:IsShown() then
    self.widget.BindContinueAlertDlg:Hide()
  end
end

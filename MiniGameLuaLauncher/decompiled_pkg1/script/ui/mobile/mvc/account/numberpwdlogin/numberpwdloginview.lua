local NumberPwdLoginView = Class("NumberPwdLoginView", ClassList.UIBaseView)

function NumberPwdLoginView:Create(param)
  return ClassList.NumberPwdLoginView.new(param)
end

function NumberPwdLoginView:Init()
  self.LoginContainer = self:GetChild("Content")
  self.NumberPwdLoginBtn = self:GetChild("NumberPwdLogin", self.LoginContainer)
  self.LoginBtn = self:GetChild("LoginBtn", self.LoginContainer)
  self.MiniEdit = self:GetChild("MiniEdit", self.LoginContainer)
  self.PassWordEdit = self:GetChild("PasswordEdit", self.LoginContainer)
  self.MiniDropDownBtn = self:GetChild("DropDown", self.LoginContainer)
  self.MiniDropDownBkg = self:GetChild("Bkg", self.MiniDropDownBtn)
  self.MiniDropDownBox = self:GetChild("DropDownBox", self.LoginContainer)
  self.MiniDropDownPanel = self:GetChild("Plane", self.MiniDropDownBox)
  self.MiniDropDownBox:Hide()
  self.NumberPwdLoginBtn:Disable()
end

function NumberPwdLoginView:GetPassWordText()
  return self.PassWordEdit:GetText()
end

function NumberPwdLoginView:GetPassWord()
  return self.PassWordEdit:GetPassWord()
end

function NumberPwdLoginView:IsCoderEditMethod()
  return self.PassWordEdit.IsCoderEditMethod and self.PassWordEdit:IsCoderEditMethod()
end

function NumberPwdLoginView:GetMiniEditText()
  return self.MiniEdit:GetText()
end

function NumberPwdLoginView:SetMiniEditText(mini_text)
  self.MiniEdit:SetText(mini_text)
end

function NumberPwdLoginView:SetPassWordEditText(password)
  self.PassWordEdit:SetText(password)
end

function NumberPwdLoginView:ShowMiniAccountDropDownListPanel(AccoutHistoryData)
  local MiniAcoountHistoryNum = #AccoutHistoryData
  if 10 < MiniAcoountHistoryNum then
    MiniAcoountHistoryNum = 10
  end
  if MiniAcoountHistoryNum < 3 then
    self.MiniDropDownPanel:SetSize(200, 204)
  else
    self.MiniDropDownPanel:SetSize(200, MiniAcoountHistoryNum * 68)
  end
  for i = 1, MiniAcoountHistoryNum do
    local ItemUI = self:GetChild("DropDownBox" .. i, self.MiniDropDownBox)
    ItemUI:SetPoint("topleft", self.MiniDropDownPanel:GetName(), "topleft", 0, (i - 1) * 68)
    if AccoutHistoryData[i].NickName ~= nil and AccoutHistoryData[i].Uin ~= nil then
      self:GetChild("Title1", ItemUI):SetText(ReplaceFilterString(AccoutHistoryData[i].NickName))
      self:GetChild("Title2", ItemUI):SetText(ReplaceFilterString(AccoutHistoryData[i].Uin))
      ItemUI:Show()
    end
  end
  if self.MiniDropDownBkg:IsShown() then
    self.MiniDropDownBkg:Hide()
    self.MiniDropDownBox:Hide()
    self.LoginBtn:Show()
    for i = 1, 10 do
      self:GetChild("DropDownBox" .. i, self.MiniDropDownBox):Hide()
    end
  else
    self.MiniDropDownBkg:Show()
    self.MiniDropDownBox:Show()
    self.LoginBtn:Hide()
  end
end

function NumberPwdLoginView:GetMiniNumber()
  return self.MiniEdit:GetText()
end

function NumberPwdLoginView:GetPassWord()
  local password = self.PassWordEdit:GetText()
  if self.PassWordEdit.IsCoderEditMethod and self.PassWordEdit:IsCoderEditMethod() then
    password = self.PassWordEdit:GetPassWord()
  end
  return password
end

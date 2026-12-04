local VietnamRealNameRegistrationView = Class("VietnamRealNameRegistrationView", ClassList.UIBaseView)

function VietnamRealNameRegistrationView:Create(param)
  return ClassList.VietnamRealNameRegistrationView.new(param)
end

function VietnamRealNameRegistrationView:Init()
end

function VietnamRealNameRegistrationView:HasFilledContent()
  local NickName = self:GetChild("CharacterNameEdit"):GetText()
  local PassWord = self:GetChild("PassWordEdit"):GetText()
  local RealName = self:GetChild("RealNameEdit"):GetText()
  local BirthDay = self:GetChild("BirthDayEdit"):GetText()
  local ApplicationDate = self:GetChild("ApplicationDateEdit"):GetText()
  local ApplicationPlace = self:GetChild("ApplicationPlaceEdit"):GetText()
  local Telephone = self:GetChild("TelephoneEdit"):GetText()
  local IdCardNumString = self:GetChild("AppEdit"):GetText()
  local mailString = self:GetChild("MailEdit"):GetText()
  local hasSymbol = string.find(mailString, "@")
  if NickName == "" or PassWord == "" or RealName == "" or BirthDay == "" or ApplicationDate == "" or ApplicationPlace == "" or Telephone == "" then
    ShowGameTips("N\225\187\153i dung kh\195\180ng th\225\187\131 \196\145\225\187\131 tr\225\187\145ng")
    return false
  end
  if not (string.len(IdCardNumString) >= 9) or not (string.len(IdCardNumString) <= 12) then
    ShowGameTips("Quy c\195\161ch kh\195\180ng \196\145\195\186ng")
    return false
  end
  if not hasSymbol then
    ShowGameTips("Quy c\195\161ch kh\195\180ng \196\145\195\186ng")
    return false
  end
  return true
end

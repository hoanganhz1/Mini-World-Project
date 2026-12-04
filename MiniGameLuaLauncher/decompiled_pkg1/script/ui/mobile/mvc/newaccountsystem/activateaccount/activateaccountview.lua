local ActivateAccountView = Class("ActivateAccountView", ClassList.UIBaseView)

function ActivateAccountView:Create(param)
  return ClassList.ActivateAccountView.new(param)
end

function ActivateAccountView:Init(param)
  self.ActivateAccount = getglobal("ActivateAccount")
  self.OkBtn = self:GetChild("OkBtn", self.ActivateAccount)
  self.PassWord = self:GetChild("PassWord", self.ActivateAccount)
  self.PassWordTitle = self:GetChild("Title", self.PassWord)
  self.PassWordTitle:SetText("#L#c373631" .. GetS(3073))
  self.PassWordTip1 = self:GetChild("Tip1", self.PassWord)
  self.PassWordBkg2 = self:GetChild("Bkg2", self.PassWord)
  self.PassWordTip2 = self:GetChild("Tip2", self.PassWord)
  self.PassWordEdit = self:GetChild("PasswordEdit", self.PassWord)
  self.PassWordReEdit = self:GetChild("RepeatPWEdit", self.PassWord)
  self.UI = {}
  local str1, str2
  for i = 1, 2 do
    str1 = "Question" .. i
    str2 = "ActivateAccountQuestion" .. i
    self.UI[str1] = {}
    self.UI[str1].Title = getglobal(str2 .. "Title")
    self.UI[str1].Bkg2 = getglobal(str2 .. "Bkg2")
    self.UI[str1].Tip2 = getglobal(str2 .. "Tip2")
    self.UI[str1].StrA1 = getglobal(str2 .. "StrA1Default")
    self.UI[str1].StrA2 = getglobal(str2 .. "StrA2")
    self.UI[str1].List = getglobal(str2 .. "List")
    self.UI[str1].ListBkg = getglobal(str2 .. "ListBkg")
    self.UI[str1].DropDown = getglobal(str2 .. "DropDown")
    self.UI[str1].Title:SetText("#L#c373631" .. GetS(9015) .. i)
    self.UI["List" .. i] = {}
    for j = 1, 6 do
      self.UI["List" .. i]["Child" .. j] = {}
      self.UI["List" .. i]["Child" .. j].Main = getglobal(str2 .. "ListQuestion" .. j)
      self.UI["List" .. i]["Child" .. j].Content = getglobal(str2 .. "ListQuestion" .. j .. "Content")
      self.UI["List" .. i]["Child" .. j].Line = getglobal(str2 .. "ListQuestion" .. j .. "Line")
    end
  end
  self.Title = self:GetChild("TitleFrameName", self.ActivateAccount)
  self.Title:SetText(GetS(3071))
  self.Account = self:GetChild("Account", self.ActivateAccount)
  self.Desc = self:GetChild("Desc", self.ActivateAccount)
  self.Desc:SetText(GetS(9011))
  self.Tips = self:GetChild("Tips", self.ActivateAccount)
  local text = GetS(3078)
  local apiId = GetClientInfo():GetAppId()
  if apiId == 3 or apiId == 34 or apiId == 7 then
    text = GetS(1084)
  end
  self.Tips:SetText(text, 61, 69, 70)
  self.Tips:SetFontType(0)
  local apiId = GetClientInfo():GetAppId()
  if (apiId == 110 or apiId == 112 or apiId == 113 or apiId == 114 or apiId == 115) and not AccountManager:isBindAccount() then
    getglobal("ActivateAccountFrameCloseBtn"):Hide()
    return
  end
  self.PasswordTips = getglobal("TitleTipsTemplate")
  self.TipsTemplateText = getglobal("TitleTipsTemplateText")
  self:Reset()
end

function ActivateAccountView:Reset()
  self.PassWordTip1:SetText("")
  self.PassWordBkg2:Hide()
  self.PassWordTip2:SetText("")
  self.PassWordReEdit:Hide()
  self.PassWordReEdit:SetText("")
  self.PassWordEdit:SetText("")
  self.OkBtn:Disable()
  local IDList = GetQuestionIDList()
  local str1, str2
  for i = 1, 2 do
    str1 = "Question" .. i
    str2 = "ActivateAccountQuestion" .. i
    self.UI[str1].Bkg2:Hide()
    self.UI[str1].Tip2:SetText("")
    self.UI[str1].StrA1:SetText(GetS(9016))
    self.UI[str1].StrA2:SetText("")
    self.UI[str1].StrA2:Hide()
    self.UI[str1].List:Hide()
    for j = 1, 6 do
      self.UI["List" .. i]["Child" .. j].Main:SetPoint("top", str2 .. "List", "top", 0, j * 50)
      self.UI["List" .. i]["Child" .. j].Content:SetText(GetS(IDList[j]))
    end
  end
end

function ActivateAccountView:SetCurUinUI(uin)
  if uin == nil or uin == 0 then
    uin = AccountManager:getUin()
  end
  if uin == AccountManager:getUin() then
    self.Account:SetText(GetS(32127) .. "\239\188\154" .. uin)
  else
    self.Account:SetText(GetS(359) .. uin)
  end
end

function ActivateAccountView:SetOkBtnStatus(clickStatus)
  local text = self:GetChild("Text", self.OkBtn)
  if clickStatus then
    self.OkBtn:Enable()
    if text then
      text:SetTextColor(55, 54, 51)
    end
  else
    self.OkBtn:Disable()
    if text then
      text:SetTextColor(55, 54, 50)
    end
  end
end

function ActivateAccountView:ShowOrHideQuestionPanel(id, fid, selectQue)
  local ListBkg = self.UI["Question" .. id].ListBkg
  local CurList = self.UI["Question" .. id].List
  local OtherList = self.UI["Question" .. fid].List
  if CurList:IsShown() then
    CurList:Hide()
  else
    if self.UI["Question" .. fid].List:IsShown() then
      self.UI["Question" .. fid].List:Hide()
    end
    CurList:Show()
    local curListChildren = self.UI["List" .. id]
    local listName = "ActivateAccountQuestion" .. id .. "List"
    for j = 1, 6 do
      if 0 < selectQue and selectQue < j then
        curListChildren["Child" .. j].Main:SetPoint("top", listName, "top", 0, (j - 1) * 50)
      else
        curListChildren["Child" .. j].Main:SetPoint("top", listName, "top", 0, j * 50)
      end
      curListChildren["Child" .. j].Main:Show()
    end
    if selectQue == 0 then
      ListBkg:SetHeight(353)
    else
      curListChildren["Child" .. selectQue].Main:Hide()
      ListBkg:SetHeight(300)
    end
  end
end

function ActivateAccountView:UpdateQuestionText(curQuestion, questionIndex)
  local IDList = GetQuestionIDList()
  local str = "Question" .. curQuestion
  self.UI[str].Bkg2:Show()
  self.UI[str].Tip2:SetText(GetS(32120))
  self.UI[str].StrA1:SetText(GetS(IDList[questionIndex]))
  self.UI[str].StrA2:SetText("")
  self.UI[str].StrA2:Show()
  self.UI[str].List:Hide()
end

function ActivateAccountView:ShowPasswordTips(parentName)
  if not self.PasswordTips:IsShown() then
    local str = GetS(32115)
    parentName = parentName or "ActivateAccountPassWord"
    if parentName == "ActivateAccountPassWord" then
      str = GetS(32114)
    end
    self.TipsTemplateText:SetText(str)
    self.PasswordTips:SetPoint("topright", parentName .. "Title", "bottomright", 0, 0)
    self.PasswordTips:Show()
  end
end

function ActivateAccountView:HidePasswordTips()
  self.PasswordTips:Hide()
end

function ActivateAccountView:GetPasswordText()
  return self.PassWordEdit:GetText()
end

function ActivateAccountView:GetRePasswordText()
  return self.PassWordReEdit:GetText()
end

function ActivateAccountView:SetPasswordRuleText(id, text)
  if id == 1 then
    self.PassWordTip1:SetText(text == nil and "" or GetS(text))
  else
    self.PassWordTip2:SetText(text == nil and "" or GetS(text))
  end
end

function ActivateAccountView:ShowOrHideRePassworldEdit(isShow)
  if isShow then
    self.PassWordBkg2:Show()
    self.PassWordReEdit:Show()
    self.PassWordReEdit:SetText("")
    self.PassWordTip2:SetText(GetS(32120))
  else
    self.PassWordBkg2:Hide()
    self.PassWordTip2:SetText("")
    self.PassWordReEdit:Hide()
  end
end

function ActivateAccountView:SetQuestionRuleText(id, text)
  self.UI["Question" .. id].Tip2:SetText(text == nil and "" or GetS(text))
end

function ActivateAccountView:GetQuestionPassword(id)
  return self.UI["Question" .. id].StrA2:GetText()
end

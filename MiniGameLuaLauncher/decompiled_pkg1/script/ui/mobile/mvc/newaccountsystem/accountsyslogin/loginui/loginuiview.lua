local LoginUIView = Class("LoginUIView", ClassList.UIBaseView)

function LoginUIView:Create(param)
  return ClassList.LoginUIView.new(param)
end

function LoginUIView:Init()
  self.LoginContainer = self:GetChild("Content")
  self.TextPwdLoginContainer = self:GetChild("TextPwdContent")
  self.MiniEdit = self:GetChild("MiniEdit", self.LoginContainer)
  self.MiniOrEmailEdit = self:GetChild("MiniOrEmailEdit", self.LoginContainer)
  self.PassWordEdit = self:GetChild("PasswordEdit", self.LoginContainer)
  self.ForgetPswLink = self:GetChild("ForgetPwd", self.LoginContainer)
  self.LoginBtn = self:GetChild("LoginBtn", self.LoginContainer)
  self.TextPwdMiniEdit = self:GetChild("MiniEdit", self.TextPwdLoginContainer)
  self.TextPwdMiniOrEmailEdit = self:GetChild("MiniOrEmailEdit", self.TextPwdLoginContainer)
  self.TextPwdPassWordEdit = self:GetChild("PasswordEdit", self.TextPwdLoginContainer)
  self.TextPwdForgetPswLink = self:GetChild("ForgetPwd", self.TextPwdLoginContainer)
  self.TextPwdLoginBtn = self:GetChild("LoginBtn", self.TextPwdLoginContainer)
  self.QuestionListView = self:GetChild("Question", self.TextPwdLoginContainer)
  self.QuestionList = self:GetChild("List", self.QuestionListView)
  self.SelectQuestion = self:GetChild("Content", self.QuestionListView)
  self.MiniDropDownBtn = self:GetChild("DropDown", self.TextPwdLoginContainer)
  self.MiniDropDownBkg = self:GetChild("Bkg", self.MiniDropDownBtn)
  self.NumberPwdLoginBtn = self:GetChild("NumberPwdLogin")
  self.TextPwdLoginBtn = self:GetChild("TextPwdLogin")
  self.WeChatLoginBtn = self:GetChild("WeChatLogin")
  self.QQLoginBtn = self:GetChild("QQLogin")
  self.FaceBooktLoginBtn = self:GetChild("FaceBookLogin")
  self.ReturnBtn = self:GetChild("ReturnBtn")
  self.TitleFrame = self:GetChild("TitleFrame")
  self.TitleFrameText = self:GetChild("Title", self.TitleFrame)
  self.NumberPwdLoginBtnSelectIcon = self:GetChild("SelectIcon", self.NumberPwdLoginBtn)
  self.TextPwdLoginBtnSelectIcon = self:GetChild("SelectIcon", self.TextPwdLoginBtn)
  self.WeChatLoginBtnSelectIcon = self:GetChild("SelectIcon", self.WeChatLoginBtn)
  self.QQLoginBtnSelectIcon = self:GetChild("SelectIcon", self.QQLoginBtn)
  self.FaceBookLoginBtnSelectIcon = self:GetChild("SelectIcon", self.FaceBooktLoginBtn)
  self.ForgetPswLink:Show()
  self.ForgetPswLink:SetText(GetS(35554), 239, 45, 45)
  self.TextPwdForgetPswLink:Show()
  self.TextPwdForgetPswLink:SetText(GetS(35554), 239, 45, 45)
  self:SwitchLoginContentPanel(1)
  self:DefaultSelectLoginTypeBtn(self.NumberPwdLoginBtnSelectIcon)
  self:InitQuestionBox()
  self.define.curSelectLoginType = 1
  self.MiniOrEmailEdit:Hide()
  self.TextPwdMiniOrEmailEdit:Hide()
  self:TitleFrameLayoutReset(false)
end

function LoginUIView:SwitchLoginContentPanel(isNumberLoginPanel)
  if isNumberLoginPanel == 1 then
    self.LoginContainer:Show()
    self.TextPwdLoginContainer:Hide()
  else
    self.LoginContainer:Hide()
    self.TextPwdLoginContainer:Show()
  end
  self.define.curSelectLoginType = isNumberLoginPanel
end

function LoginUIView:DefaultSelectLoginTypeBtn(loginBtnSelectIcon)
  if loginBtnSelectIcon == self.NumberPwdLoginBtnSelectIcon then
    self.NumberPwdLoginBtnSelectIcon:Show()
    self.TextPwdLoginBtnSelectIcon:Hide()
    self.WeChatLoginBtnSelectIcon:Hide()
    self.QQLoginBtnSelectIcon:Hide()
    self.FaceBookLoginBtnSelectIcon:Hide()
  end
  if loginBtnSelectIcon == self.TextPwdLoginBtnSelectIcon then
    self.TextPwdLoginBtnSelectIcon:Show()
    self.NumberPwdLoginBtnSelectIcon:Hide()
    self.WeChatLoginBtnSelectIcon:Hide()
    self.QQLoginBtnSelectIcon:Hide()
    self.FaceBookLoginBtnSelectIcon:Hide()
  end
end

function LoginUIView:InitQuestionBox()
  local base = 38
  local QuestionDataList = {
    GetS(9018),
    GetS(9019),
    GetS(9020),
    GetS(9021),
    GetS(9022),
    GetS(9023)
  }
  local ListBkg = self:GetChild("ListBkg", self.QuestionListView)
  for i = 1, 6 do
    local QItem = self:GetChild("Question" .. i, self.QuestionList)
    QItem:SetPoint("top", self.QuestionList:GetName(), "top", 0, base + (i - 1) * 51)
    local QItemContent = self:GetChild("Content", QItem)
    QItemContent:SetText(QuestionDataList[i])
  end
  ListBkg:SetHeight(348)
  self:GetChild("Question1Line", self.QuestionList):Hide()
end

function LoginUIView:FreshQuestionItem()
  local QuestContentFrame = getglobal(this:GetName() .. "Content")
  local QuestTitle = QuestContentFrame:GetText()
  self.SelectQuestion:SetText(QuestTitle)
  self.SelectQuestion:SetTextColor(185, 185, 185)
  self:GetChild("List", self.QuestionListView):Hide()
  self:GetChild("ListBkg", self.QuestionListView):Hide()
end

function LoginUIView:FreshQuestionDropListView()
  local QList = self:GetChild("List", self.QuestionListView)
  local QListBkg = self:GetChild("ListBkg", self.QuestionListView)
  local tempState = {}
  if QList:IsShown() then
    QList:Hide()
    QListBkg:Hide()
  else
    QList:Show()
    QListBkg:Show()
  end
end

function LoginUIView:RefreshLoginContent()
  if IsShowVerifyBox then
    self.ForgetPswLink:Hide()
    self.TextPwdForgetPswLink:Hide()
    self.WeChatLoginBtn:Hide()
    self.QQLoginBtn:Hide()
  end
  if GetClientInfo():GetAppId() < 300 then
    if self.define.curSelectLoginType == 1 then
      self.MiniEdit:Show()
      self.MiniOrEmailEdit:Hide()
      self.MiniEdit:SetText("")
      self.PassWordEdit:SetText("")
    else
      self.TextPwdMiniEdit:Show()
      self.TextPwdMiniOrEmailEdit:Hide()
      self.TextPwdMiniEdit:SetText("")
      self.TextPwdPassWordEdit:SetText("")
    end
  elseif self.define.curSelectLoginType == 1 then
    self.MiniEdit:Hide()
    self.MiniOrEmailEdit:Show()
    self.MiniOrEmailEdit:SetText("")
    self.PassWordEdit:SetText("")
  else
    self.TextPwdMiniEdit:Hide()
    self.TextPwdMiniOrEmailEdit:Show()
    self.TextPwdMiniOrEmailEdit:SetText("")
    self.TextPwdPassWordEdit:SetText("")
  end
end

function LoginUIView:ReFreshLoginTypeBtn()
  local qqBtnOption = GetInst("AccountSysConfig"):GetCfgByKey("qqLoginBtnCfg")
  local wechatBtnOption = GetInst("AccountSysConfig"):GetCfgByKey("wechatLoginBtnCfg")
  local facebookBtnOption = GetInst("AccountSysConfig"):GetCfgByKey("faceBookBtnCfg")
  if wechatBtnOption then
    self.WeChatLoginBtn:Show()
    self.WeChatLoginBtn:SetPoint("left", self.TextPwdLoginBtn:GetName(), "right", 20, self.TextPwdLoginBtn:GetAnchorOffsetY())
    if not qqBtnOption then
      self.QQLoginBtn:Hide()
      if facebookBtnOption then
        self.FaceBooktLoginBtn:Show()
        self.FaceBooktLoginBtn:SetPoint("left", self.WeChatLoginBtn:GetName(), "right", 20, self.WeChatLoginBtn:GetAnchorOffsetY())
      else
        self.FaceBooktLoginBtn:Hide()
      end
    else
      self.QQLoginBtn:Show()
      self.QQLoginBtn:SetPoint("left", self.WeChatLoginBtn:GetName(), "right", 20, self.WeChatLoginBtn:GetAnchorOffsetY())
      if facebookBtnOption then
        self.FaceBooktLoginBtn:Show()
        self.FaceBooktLoginBtn:SetPoint("left", self.QQLoginBtn:GetName(), "right", 20, self.QQLoginBtn:GetAnchorOffsetY())
      else
        self.FaceBooktLoginBtn:Hide()
      end
    end
  else
    self.WeChatLoginBtn:Hide()
    if qqBtnOption then
      self.QQLoginBtn:Show()
      self.QQLoginBtn:SetPoint("left", self.TextPwdLoginBtn:GetName(), "right", 20, self.TextPwdLoginBtn:GetAnchorOffsetY())
      if facebookBtnOption then
        self.FaceBooktLoginBtn:Show()
        self.FaceBooktLoginBtn:SetPoint("left", self.QQLoginBtn:GetName(), "right", 20, self.QQLoginBtn:GetAnchorOffsetY())
      else
        self.FaceBooktLoginBtn:Hide()
      end
    else
      self.QQLoginBtn:Hide()
      if facebookBtnOption then
        self.FaceBooktLoginBtn:Show()
        self.FaceBooktLoginBtn:SetPoint("left", self.TextPwdLoginBtn:GetName(), "right", 20, self.TextPwdLoginBtn:GetAnchorOffsetY())
      else
        self.FaceBooktLoginBtn:Hide()
      end
    end
  end
end

function LoginUIView:SetMiniEditText(mini_text)
  if GetClientInfo():GetAppId() < 300 then
    if self.define.curSelectLoginType == 1 then
      self.MiniEdit:SetText(mini_text)
    else
      self.TextPwdMiniEdit:SetText(mini_text)
    end
  elseif self.define.curSelectLoginType == 1 then
    self.MiniOrEmailEdit:SetText(mini_text)
  else
    self.TextPwdMiniOrEmailEdit:SetText(mini_text)
  end
end

function LoginUIView:GetMiniEditText()
  if GetClientInfo():GetAppId() < 300 then
    if self.define.curSelectLoginType == 1 then
      return self.MiniEdit:GetText()
    else
      return self.TextPwdMiniEdit:GetText()
    end
  elseif self.define.curSelectLoginType == 1 then
    return self.MiniOrEmailEdit:GetText()
  else
    return self.TextPwdMiniOrEmailEdit:GetText()
  end
end

function LoginUIView:GetPassWordText()
  if self.define.curSelectLoginType == 1 then
    return self.PassWordEdit:GetText()
  else
    return self.TextPwdPassWordEdit:GetText()
  end
end

function LoginUIView:IsCoderEditMethod()
  if self.define.curSelectLoginType == 1 then
    return self.PassWordEdit.IsCoderEditMethod and self.PassWordEdit:IsCoderEditMethod()
  else
    return self.TextPwdPassWordEdit.IsCoderEditMethod and self.TextPwdPassWordEdit:IsCoderEditMethod()
  end
end

function LoginUIView:GetMiniOrEmailText()
  if self.define.curSelectLoginType == 1 then
    return self.MiniOrEmailEdit:GetText()
  else
    return self.TextPwdMiniOrEmailEdit:GetText()
  end
end

function LoginUIView:GetPassWord()
  if self.define.curSelectLoginType == 1 then
    local password = self.PassWordEdit:GetText()
    if self.PassWordEdit.IsCoderEditMethod and self.PassWordEdit:IsCoderEditMethod() then
      password = self.PassWordEdit:GetPassWord()
    end
    return password
  else
    local password = self.TextPwdPassWordEdit:GetText()
    if self.TextPwdPassWordEdit.IsCoderEditMethod and self.TextPwdPassWordEdit:IsCoderEditMethod() then
      password = self.TextPwdPassWordEdit:GetPassWord()
    end
    return password
  end
end

function LoginUIView:GetQuestion()
  return self.SelectQuestion:GetText()
end

function LoginUIView:TitleFrameLayoutReset(hasRetBtn)
  if hasRetBtn then
    self.ReturnBtn:Show()
    self.TitleFrameText:SetPoint("topleft", self.TitleFrame:GetName(), "topleft", 70, 11)
  else
    self.ReturnBtn:Hide()
    self.TitleFrameText:SetPoint("topleft", self.TitleFrame:GetName(), "topleft", 18, 11)
  end
end

function LoginUIView:HideFBLoginBtn()
  if getglobal("LoginScreenFrame"):IsShown() or not isAbroadEvn() then
    self.FaceBooktLoginBtn:Hide()
  end
end

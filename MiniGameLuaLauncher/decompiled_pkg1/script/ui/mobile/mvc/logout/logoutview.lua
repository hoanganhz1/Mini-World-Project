local LogoutView = Class("LogoutView", ClassList.UIBaseView)

function LogoutView:Create(param)
  return ClassList.LogoutView.new(param)
end

function LogoutView:Init()
  self.templates = {}
  self.frameType = 1
  self.bSelect = false
  for v = 1, 3 do
    self.templates[v] = getglobal("LogoutNode" .. v)
    self:HideTemplateNode(v)
  end
  getglobal("LogoutTitleFrameName"):SetText(GetS(35501))
end

function LogoutView:HideTemplateNode(suffixIndex)
  local template = self.templates[suffixIndex]
  if template then
    template:Hide()
  end
end

function LogoutView:GetTemplatesNode()
  return self.templates[self.frameType]
end

function LogoutView:UpdateTemplates(frameType, checkRet)
  self:HideTemplateNode(self.frameType)
  self.frameType = frameType
  if self.frameType == 3 then
    self:UpdateTemplatesAccountFrame()
  else
    self:UpdateTemplatesDesc(checkRet)
    self:UpdateTemplatesTitle()
  end
  self:UpdateTemplatesAgreement(frameType)
  self:UpdateTemplatesWarning()
  local temps = self:GetTemplatesNode()
  temps:Show()
end

function LogoutView:UpdateTemplatesDesc(checkRet)
  local panel = self:GetTemplatesNode()
  for i = 1, 3 do
    local nodePlnel = self:GetChild("Text" .. i, panel)
    if nodePlnel then
      nodePlnel:Hide()
    end
  end
  if self.frameType == 1 then
    self.define.showDesc_1[1].isShow = true
    self.define.showDesc_1[2].isShow = true
    self.define.showDesc_1[3].isShow = true
    local index = 1
    for key, v in pairs(self.define.showDesc_1) do
      if self.define.showDesc_1[key].isShow then
        local nodePlnel = self:GetChild("Text" .. index, panel)
        nodePlnel:Show()
        self:GetChild("Tips", nodePlnel):SetText(index .. "." .. self.define.showDesc_1[key].str)
        self:GetChild("Content", nodePlnel):SetText(self.define.showDesc_1[key].str1)
        index = index + 1
      end
    end
  elseif self.frameType == 2 then
    self.define.showDesc_2[1].isShow = checkRet.ret1 == 1
    self.define.showDesc_2[2].isShow = #checkRet.ret2 ~= 0
    self.define.showDesc_2[3].isShow = checkRet.ret3 == 1
    local str = ""
    for k, v in pairs(checkRet.ret2) do
      if v == 1 then
        str = str + GetS(35535)
      end
      if v == 2 then
        str = str + GetS(35536)
      end
      if v == 3 then
        str = str + GetS(35509)
      end
      if v == 4 then
        str = str + GetS(35510)
      end
      if v == 5 then
        str = str + GetS(50597)
      end
      if k ~= #checkRet.ret2 then
        str = str + "\239\188\140"
      end
    end
    if str ~= "" then
      str = str + GetS(35537)
      self.define.showDesc_2[2].str1 = str
    end
    local index = 1
    for key, v in pairs(self.define.showDesc_2) do
      if self.define.showDesc_2[key].isShow then
        local nodePlnel = self:GetChild("Text" .. index, panel)
        nodePlnel:Show()
        self:GetChild("Tips", nodePlnel):SetText(index .. "." .. self.define.showDesc_2[key].str)
        self:GetChild("Content", nodePlnel):SetText(self.define.showDesc_2[key].str1)
        index = index + 1
      end
    end
  end
end

function LogoutView:UpdateTemplatesWarning()
  local panel = self:GetTemplatesNode()
  local nodePlnel = self:GetChild("Warning", panel)
  self:GetChild("Text", nodePlnel):SetText(self.define.showWarning[self.frameType].str)
  nodePlnel:Show()
end

function LogoutView:UpdateTemplatesTitle()
  local panel = self:GetTemplatesNode()
  local nodePlnel = self:GetChild("Title", panel)
  self:GetChild("Text", nodePlnel):SetText(self.define.showTitle[self.frameType].str)
  nodePlnel:Show()
end

function LogoutView:UpdateTemplatesAgreement(frameType)
  local panel = self:GetTemplatesNode()
  local agreement = self:GetChild("Agreement", panel)
  if agreement then
    local fg = self:GetChild("Fg", agreement)
    fg:Hide()
    local content = self:GetChild("Content", agreement)
    if frameType == 1 or frameType == 2 then
      content:SetText(GetS(35579))
    else
      content:SetText("")
    end
  end
  local panel = self:GetTemplatesNode()
  local agreement = self:GetChild("Agreement", panel)
  local bg = self:GetChild("Bg", agreement)
  if frameType == 3 then
    this.bSelect = true
    if bg then
      bg:Hide()
    end
    getglobal("LogoutNode3AgreementCheckBtn"):Hide()
  else
    self.bSelect = false
    if bg then
      bg:Show()
    end
    getglobal("LogoutNode3AgreementCheckBtn"):Show()
  end
end

function LogoutView:UpdateTemplatesAccountFrame()
  local panel = self:GetTemplatesNode()
  local nodePlnel = self:GetChild("Account", panel)
  self:GetChild("Mini", nodePlnel):SetText("" .. getShortUin(AccountManager:getUin()))
  self:GetChild("PasswordEdit", nodePlnel):SetText("")
  self:GetChild("StrAnswer", nodePlnel):SetText("")
  self:GetChild("OKTestEdit", nodePlnel):SetText("")
  self:GetChild("Q1Content", nodePlnel):SetText("")
end

function LogoutView:ShowAgree()
  local panel = self:GetTemplatesNode()
  local agreement = self:GetChild("Agreement", panel)
  local fg = self:GetChild("Fg", agreement)
  if fg:IsShown() then
    self.bSelect = false
    fg:Hide()
  else
    self.bSelect = true
    fg:Show()
  end
end

function LogoutView:setAgreeSelect(is)
  self.bSelect = is
end

function LogoutView:IsAgreeSelect()
  return self.bSelect
end

function LogoutView:CheckIfConfirmText()
  local txt = getglobal("LogoutNode3AccountOKTestEdit"):GetText()
  if txt ~= GetS(35540) then
    return false
  end
  return true
end

function LogoutView:AccountLoginFrameStrQDropDown_View()
  local list = getglobal("LogoutNode3AccountQ1List")
  local listBkg = getglobal("LogoutNode3AccountQ1ListBkg")
  if list:IsShown() then
    list:Hide()
    listBkg:Hide()
  else
    list:Show()
    listBkg:Show()
  end
end

function LogoutView:StrQuestionTemplate1_View(name)
  local qName = getglobal(name .. "Content"):GetText()
  getglobal("LogoutNode3AccountQ1Content"):SetText(qName)
  getglobal("LogoutNode3AccountQ1Content"):SetTextColor(185, 185, 185)
  getglobal("LogoutNode3AccountStrAnswer"):Show()
  getglobal("LogoutNode3AccountStrAnswerCoderBtn"):Show()
  getglobal("LogoutNode3AccountQ1ListBkg"):Hide()
  getglobal("LogoutNode3AccountQ1List"):Hide()
end

function LogoutView:ShowAccountEdit()
  if AccountManager:isBindAccount() then
    getglobal("LogoutNode3AccountPasswordTitle"):Show()
    getglobal("LogoutNode3AccountPasswordEdit"):Show()
    getglobal("LogoutNode3AccountPassWordCoderBtn"):Show()
    getglobal("LogoutNode3AccountPasswordEditBkg"):Show()
    getglobal("LogoutNode3AccountLoginMethodTitle"):Show()
    getglobal("LogoutNode3AccountTextPwdLogin"):Show()
    getglobal("LogoutNode3AccountNumberPwdLogin"):Show()
  else
    getglobal("LogoutNode3AccountPasswordTitle"):Hide()
    getglobal("LogoutNode3AccountPasswordEdit"):Hide()
    getglobal("LogoutNode3AccountPassWordCoderBtn"):Hide()
    getglobal("LogoutNode3AccountPasswordEditBkg"):Hide()
    getglobal("LogoutNode3AccountLoginMethodTitle"):Hide()
    getglobal("LogoutNode3AccountTextPwdLogin"):Hide()
    getglobal("LogoutNode3AccountNumberPwdLogin"):Hide()
  end
end

function LogoutView:AccountLoginFrameLayout(type)
  local list = "LogoutNode3AccountQ1List"
  local listBkg = "LogoutNode3AccountQ1ListBkg"
  local base = 38
  local QuestionList = {}
  local env_ = get_game_env()
  if env_ == 10 then
    QuestionList = {
      GetS(9028),
      GetS(9029),
      GetS(9030),
      GetS(9031),
      GetS(9032),
      GetS(9033)
    }
  else
    QuestionList = {
      GetS(9018),
      GetS(9019),
      GetS(9020),
      GetS(9021),
      GetS(9022),
      GetS(9023)
    }
  end
  for i = 1, 6 do
    getglobal(list .. "Question" .. i):SetPoint("top", "LogoutNode3AccountQ1List", "top", 0, base + (i - 1) * 51)
    getglobal(list .. "Question" .. i .. "Content"):SetText(QuestionList[i])
  end
  getglobal(listBkg):SetHeight(348)
  getglobal(list .. "Question1Line"):Hide()
  if type == 0 then
    getglobal("LogoutNode3AccountPasswordTitle"):Show()
    getglobal("LogoutNode3AccountPassWordCoderBtn"):Show()
    getglobal("LogoutNode3AccountPasswordEditBkg"):Show()
    getglobal("LogoutNode3AccountPasswordEdit"):Show()
    getglobal("LogoutNode3AccountStrQuestionTitle"):Hide()
    getglobal("LogoutNode3AccountStrAnswerTitle"):Hide()
    getglobal("LogoutNode3AccountStrAnswerBkg"):Hide()
    getglobal("LogoutNode3AccountQ1"):Hide()
    getglobal("LogoutNode3AccountStrAnswer"):Hide()
    getglobal("LogoutNode3AccountStrAnswerCoderBtn"):Hide()
    getglobal("LogoutNode3AccountNumberPwdLoginSelectIcon"):Show()
    getglobal("LogoutNode3AccountTextPwdLoginSelectIcon"):Hide()
    self:ShowAccountEdit()
  else
    getglobal("LogoutNode3AccountPasswordTitle"):Hide()
    getglobal("LogoutNode3AccountPassWordCoderBtn"):Hide()
    getglobal("LogoutNode3AccountPasswordEditBkg"):Hide()
    getglobal("LogoutNode3AccountPasswordEdit"):Hide()
    getglobal("LogoutNode3AccountStrQuestionTitle"):Show()
    getglobal("LogoutNode3AccountStrAnswerTitle"):Show()
    getglobal("LogoutNode3AccountStrAnswerBkg"):Show()
    getglobal("LogoutNode3AccountQ1"):Show()
    getglobal("LogoutNode3AccountStrAnswer"):Show()
    getglobal("LogoutNode3AccountStrAnswerCoderBtn"):Show()
    getglobal("LogoutNode3AccountNumberPwdLoginSelectIcon"):Hide()
    getglobal("LogoutNode3AccountTextPwdLoginSelectIcon"):Show()
  end
end

function LogoutView:GetPasswordEdit()
  return getglobal("LogoutNode3AccountPasswordEdit")
end

function LogoutView:GetStrAnswerEdit()
  return getglobal("LogoutNode3AccountStrAnswer")
end

function LogoutView:GetQ1Content()
  return getglobal("LogoutNode3AccountQ1Content")
end

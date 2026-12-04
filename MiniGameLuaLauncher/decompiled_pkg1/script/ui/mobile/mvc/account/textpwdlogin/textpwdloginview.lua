local TextPwdLoginView = Class("TextPwdLoginView", ClassList.UIBaseView)

function TextPwdLoginView:Create(param)
  return ClassList.TextPwdLoginView.new(param)
end

function TextPwdLoginView:Init()
  self.LoginContainer = self:GetChild("Content")
  self.TxtPwdLoginBtn = self:GetChild("TextPwdLogin", self.LoginContainer)
  self.LoginBtn = self:GetChild("LoginBtn", self.LoginContainer)
  self.MiniEdit = self:GetChild("MiniEdit", self.LoginContainer)
  self.PassWordEdit = self:GetChild("PasswordEdit", self.LoginContainer)
  self.PassWordCoderBtn = self:GetChild("PassWordCoderBtn", self.LoginContainer)
  self.MiniDropDownBtn = self:GetChild("DropDown", self.LoginContainer)
  self.MiniDropDownBkg = self:GetChild("Bkg", self.MiniDropDownBtn)
  self.MiniDropDownBox = self:GetChild("DropDownBox", self.LoginContainer)
  self.MiniDropDownPanel = self:GetChild("Plane", self.MiniDropDownBox)
  self.QuestionView = self:GetChild("Question", self.LoginContainer)
  self.QuestionList = self:GetChild("List", self.QuestionView)
  self.SelectQuestion = self:GetChild("Content", self.QuestionView)
  self.MiniDropDownBox:Hide()
  self.TxtPwdLoginBtn:Disable()
  self:InitQuestionBox()
end

function TextPwdLoginView:InitQuestionBox()
  local base = 38
  local QuestionDataList = {
    GetS(9018),
    GetS(9019),
    GetS(9020),
    GetS(9021),
    GetS(9022),
    GetS(9023)
  }
  local ListBkg = self:GetChild("ListBkg", self.QuestionView)
  for i = 1, 6 do
    local QItem = self:GetChild("Question" .. i, self.QuestionList)
    QItem:SetPoint("top", self.QuestionList:GetName(), "top", 0, base + (i - 1) * 51)
    local QItemContent = self:GetChild("Content", QItem)
    QItemContent:SetText(QuestionDataList[i])
  end
  ListBkg:SetHeight(348)
  self:GetChild("Question1Line", self.QuestionList):Hide()
end

function TextPwdLoginView:FreshQuestionItem()
  local QuestContentFrame = getglobal(this:GetName() .. "Content")
  local QuestTitle = QuestContentFrame:GetText()
  self.SelectQuestion:SetText(QuestTitle)
  self.SelectQuestion:SetTextColor(185, 185, 185)
  self:GetChild("List", self.QuestionView):Hide()
  self:GetChild("ListBkg", self.QuestionView):Hide()
end

function TextPwdLoginView:FreshQuestionDropListView()
  local QList = self:GetChild("List", self.QuestionView)
  local QListBkg = self:GetChild("ListBkg", self.QuestionView)
  if QList:IsShown() then
    QList:Hide()
    QListBkg:Hide()
  else
    QList:Show()
    QListBkg:Show()
    if self.MiniDropDownBox:IsShown() then
      self.MiniDropDownBox:Hide()
    end
  end
end

function TextPwdLoginView:ShowMiniAccountDropDownListPanel(AccoutHistoryData)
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
    self.QuestionView:Show()
    self.PassWordEdit:Show()
    self.PassWordCoderBtn:Show()
    self:GetChild("PasswordEditBkg", self.LoginContainer):Show()
    for i = 1, 10 do
      self:GetChild("DropDownBox" .. i, self.MiniDropDownBox):Hide()
    end
  else
    self.MiniDropDownBkg:Show()
    self.MiniDropDownBox:Show()
    self.LoginBtn:Hide()
    self.QuestionView:Hide()
    self.QuestionList:Hide()
    self:GetChild("ListBkg", self.QuestionView):Hide()
    self.PassWordEdit:Hide()
    self.PassWordCoderBtn:Hide()
    self:GetChild("PasswordEditBkg", self.LoginContainer):Hide()
  end
end

function TextPwdLoginView:SetMiniEditText(mini_text)
  self.MiniEdit:SetText(mini_text)
end

function TextPwdLoginView:GetMiniNumber()
  return self.MiniEdit:GetText()
end

function TextPwdLoginView:GetPassWord()
  local password = self.PassWordEdit:GetText()
  if self.PassWordEdit.IsCoderEditMethod and self.PassWordEdit:IsCoderEditMethod() then
    password = self.PassWordEdit:GetPassWord()
  end
  return password
end

function TextPwdLoginView:GetQuestion()
  return self.SelectQuestion:GetText()
end

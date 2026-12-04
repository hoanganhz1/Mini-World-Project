local TextPwdLoginCtrl = Class("TextPwdLoginCtrl", ClassList.UIBaseCtrl)

function TextPwdLoginCtrl:Create(param)
  return ClassList.TextPwdLoginCtrl.new(param)
end

function TextPwdLoginCtrl:Init(param)
  self.data = {}
  self.data.LoginMgr = GetInst("QQWeChatLoginManager")
end

function TextPwdLoginCtrl:Start()
end

function TextPwdLoginCtrl:Refresh()
end

function TextPwdLoginCtrl:Reset()
end

function TextPwdLoginCtrl:HandleEvent()
end

function TextPwdLoginCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function TextPwdLoginCtrl:QuestionDropDown_OnClick()
  self.view:FreshQuestionDropListView()
end

function TextPwdLoginCtrl:DropDown_OnClick()
  self.data.AccoutHistoryData = self.data.LoginMgr:GetAccountHistoryList()
  if not self.data.AccoutHistoryData or not next(self.data.AccoutHistoryData) then
    return
  end
  self.view:ShowMiniAccountDropDownListPanel(self.data.AccoutHistoryData)
end

function TextPwdLoginCtrl:DropDownItem_OnClick()
  self:DropDown_OnClick()
  local btnName = this:GetName()
  local num = tonumber(string.sub(btnName, -1))
  local dataNum = #self.data.AccoutHistoryData
  if num == 0 then
    num = 10
  end
  if self.data.AccoutHistoryData ~= nil and dataNum >= num then
    local uin = self.data.AccoutHistoryData[num].Uin
    self.view:SetMiniEditText(uin)
  end
end

function TextPwdLoginCtrl:PassWordCoderBtn_OnClick()
  TemplateEditBoxCoderBtn_OnClick(self.view.PassWordEdit, this)
end

function TextPwdLoginCtrl:PassWordCoderBtn_OnShow()
  TemplateEditBoxCoderBtn_OnShow(self.view.PassWordEdit, this)
end

function TextPwdLoginCtrl:LoginBtn_OnClick()
  local mini = self.view:GetMiniNumber()
  local question = self.view:GetQuestion()
  local password = self.view:GetPassWord()
  if mini == "" then
    ShowGameTips(GetS(3104), 3)
    return
  end
  if question == "" then
    ShowGameTips(GetS(9016), 3)
    return
  end
  if password == "" then
    ShowGameTips(GetS(9017), 3)
    return
  end
  print("====mini====", mini)
  print("====question====", question)
  print("====password====", password)
  local questionID = 0
  questionID = questionID_switch(question)
  local loginFailedCode = GetInst("BrowserReferenceHandle"):GetQQWeChatLoginCode()
  if not loginFailedCode or type(loginFailedCode.appid) ~= "string" then
    print("TextPwdLoginCtrl get login code faild")
  end
  GetInst("QQWeChatLoginManager"):SetBindUinAndLoginData("text", mini, password, questionID)
  local bind_source = 0
  if g_open_accountmanagerui_source == 3 then
    bind_source = 3
  elseif g_from_activity_ui_open_account_manager_ui == 1 then
    bind_source = 2
  else
    bind_source = 1
  end
  if GetClientInfo():isPC() then
    local param = {
      method = "bind",
      type = "",
      op = 1,
      bindfrom = "login",
      source_open = bind_source
    }
    if loginFailedCode.appid == "wechat" then
      param.type = "wechat"
      GetInst("UIManager"):Open("QQWeChatLoginPC", param)
    elseif loginFailedCode.appid == "qq" then
      param.type = "qq"
      GetInst("UIManager"):Open("QQWeChatLoginPC", param)
    end
  elseif loginFailedCode.appid == "wechat" then
    SdkManager:sdkLogin(2)
  elseif loginFailedCode.appid == "qq" then
    SdkManager:sdkLogin(1)
  end
end

function TextPwdLoginCtrl:MiniEdit_OnEnterPressed()
  local PwdEditName = self.view.PassWordEdit:GetName()
  SetCurEditBox(PwdEditName)
end

function TextPwdLoginCtrl:MiniEdit_OnTabPressed()
  local PwdEditName = self.view.PassWordEdit:GetName()
  SetCurEditBox(PwdEditName)
end

function TextPwdLoginCtrl:PasswordEdit_OnEnterPressed()
  self:LoginBtn_OnClick()
end

function TextPwdLoginCtrl:PasswordEdit_OnTabPressed()
  local MiniEditName = self.view.MiniEdit:GetName()
  SetCurEditBox(MiniEditName)
end

function TextPwdLoginCtrl:NumberPwdLogin_OnClick()
  GetInst("UIManager"):Open("NumberPwdLogin")
  GetInst("UIManager"):Close("TextPwdLogin")
end

function TextPwdLoginCtrl:TextPwdLogin_OnClick()
  print("can not click it!")
end

function TextPwdLoginCtrl:QuestionItemSelect_OnClick()
  self.view:FreshQuestionItem()
end

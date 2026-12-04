local NumberPwdLoginCtrl = Class("NumberPwdLoginCtrl", ClassList.UIBaseCtrl)

function NumberPwdLoginCtrl:Create(param)
  return ClassList.NumberPwdLoginCtrl.new(param)
end

function NumberPwdLoginCtrl:Init(param)
  self.data = {}
  self.data.LoginMgr = GetInst("QQWeChatLoginManager")
end

function NumberPwdLoginCtrl:Start()
end

function NumberPwdLoginCtrl:Refresh()
end

function NumberPwdLoginCtrl:Reset()
end

function NumberPwdLoginCtrl:HandleEvent()
end

function NumberPwdLoginCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function NumberPwdLoginCtrl:DropDown_OnClick()
  self.data.AccoutHistoryData = self.data.LoginMgr:GetAccountHistoryList()
  if not self.data.AccoutHistoryData or not next(self.data.AccoutHistoryData) then
    return
  end
  self.view:ShowMiniAccountDropDownListPanel(self.data.AccoutHistoryData)
end

function NumberPwdLoginCtrl:DropDownItem_OnClick()
  print("===NumberPwdLoginCtrl:DropDownItem_OnClick===")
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

function NumberPwdLoginCtrl:PassWordCoderBtn_OnClick()
  TemplateEditBoxCoderBtn_OnClick(self.view.PassWordEdit, this)
end

function NumberPwdLoginCtrl:PassWordCoderBtn_OnShow()
  TemplateEditBoxCoderBtn_OnShow(self.view.PassWordEdit, this)
end

function NumberPwdLoginCtrl:LoginBtn_OnClick()
  local MiniAccount = self.view:GetMiniEditText()
  local MiniPwd = self.view:GetPassWordText()
  local PWdIsCoderMethod = self.view:IsCoderEditMethod()
  if PWdIsCoderMethod then
    MiniPwd = self.view:GetPassWord()
  end
  if MiniAccount == "" then
    ShowGameTips(GetS(3104), 3)
    return
  end
  if MiniPwd == "" then
    ShowGameTips(GetS(3105), 3)
    return
  elseif MiniPwd == "0" and self.data.LoginMgr:CheckHistoryInSide(MiniAccount) == false then
    ShowGameTips(GetS(9035))
    return
  end
  local loginFailedCode = GetInst("BrowserReferenceHandle"):GetQQWeChatLoginCode()
  if not loginFailedCode or type(loginFailedCode.appid) ~= "string" then
    print("NumberPwdLoginCtrl get login code faild")
  end
  GetInst("QQWeChatLoginManager"):SetBindUinAndLoginData("number", MiniAccount, MiniPwd)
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
  elseif loginFailedCode.appid == "kuaishou" then
    SdkManager:sdkLogin(3)
  end
end

function NumberPwdLoginCtrl:MiniEdit_OnEnterPressed()
  local PwdEditName = self.view.PassWordEdit:GetName()
  SetCurEditBox(PwdEditName)
end

function NumberPwdLoginCtrl:MiniEdit_OnTabPressed()
  local PwdEditName = self.view.PassWordEdit:GetName()
  SetCurEditBox(PwdEditName)
end

function NumberPwdLoginCtrl:PasswordEdit_OnEnterPressed()
  self:LoginBtn_OnClick()
end

function NumberPwdLoginCtrl:PasswordEdit_OnTabPressed()
  local MiniEditName = self.view.MiniEdit:GetName()
  SetCurEditBox(MiniEditName)
end

function NumberPwdLoginCtrl:NumberPwdLogin_OnClick()
  print("can not click it!!")
end

function NumberPwdLoginCtrl:TextPwdLogin_OnClick()
  GetInst("UIManager"):Close("NumberPwdLogin")
  GetInst("UIManager"):Open("TextPwdLogin")
end

local MiniUIAccountLoginCtrl = Class("MiniUIAccountLoginCtrl", ClassList.UIBaseCtrl)

function MiniUIAccountLoginCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIAccountLoginCtrl:Init(param)
  self.super.Init(self, param)
  self.question_select_id = -1
  self.define = {}
  self.define.LoginType = {password = 0, question = 1}
end

function MiniUIAccountLoginCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_close, UIEventType_Click, self.OnBtnCloseClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_back, UIEventType_Click, self.OnBtnBackClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_question, UIEventType_Click, self.OnBtnQuestionClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_watch_paswd_1, UIEventType_Click, self.OnBtnWatchPaswd1Click, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_watch_paswd_2, UIEventType_Click, self.OnBtnWatchPaswd2Click, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_forget_paswd_1, UIEventType_Click, self.OnBtnForgetPasswdClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_forget_paswd_2, UIEventType_Click, self.OnBtnForgetPasswdClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_register_1, UIEventType_Click, self.OnBtnRegisterClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_register_2, UIEventType_Click, self.OnBtnRegisterClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_login_1, UIEventType_Click, self.OnBtnPaswdLoginClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_login_2, UIEventType_Click, self.OnBtnPaswdLoginClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_select_question, UIEventType_Click, self.OnBtnSelectQuestionClick, self)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input_uin, UIEventType_LostFocus, function(obj, context)
    obj:setText(string.lower(obj:getText()))
  end)
  MiniUIEventDispatcher:addEventListener(self.view.widgets.listview_question, UIEventType_ClickItem, function(obj, context)
    local itemNode = tolua.cast(context:getData(), "miniui.GComponent")
    local gird_index = self.view.widgets.listview_question:getChildIndex(itemNode) + 1
    local itemIndex = self.view.widgets.listview_question:childIndexToItemIndex(gird_index) or 1
    self:OnQuestionListItemClick(itemIndex)
  end)
  GetInst("MiniUIComponents"):setCallbackWithCaller(self.view.widgets.listview_question, "GList.itemRenderer", self.RenderQuestionListItem, self)
end

function MiniUIAccountLoginCtrl:OnBtnPaswdLoginClick()
  if self.view:GetSelectIndex() == self.define.LoginType.password then
    standReportEvent("10000", "UID_LOGIN_PAGE", "Signin", "click", {standby3 = 1})
  else
    standReportEvent("10000", "UID_LOGIN_PAGE", "Signin", "click", {standby3 = 2})
  end
  local bRight, param = self:CheckAccountAndPassword()
  if not bRight then
    return
  end
  self.model:SetLoginData(param)
  if not GetClientInfo():isPC() then
    LoginManager:CallCheckCode()
  else
    self:OnLogin()
  end
end

function MiniUIAccountLoginCtrl:CheckAccountAndPassword()
  local bRight = false
  local param = {}
  if self.view:GetSelectIndex() == self.define.LoginType.password then
    param.miniAccount = self.view:GetMiniAccountText()
    param.miniPwd = self.view:GetPassWordText()
    param.loginMode = "account"
    local tips
    bRight, tips = self:CheckEmailValid(param.miniAccount)
    if not bRight then
      bRight, param.miniAccount, tips = self:CheckAccount(param.miniAccount)
    end
    if not bRight then
      bRight, tips = ChangeLegalUserName(param.miniAccount)
      if bRight then
        param.loginMode = "username"
      end
    end
    if bRight then
      if param.miniPwd == "" then
        ShowLoginTips(GetS(3105))
        bRight = false
      elseif param.miniPwd == "0" then
        ShowLoginTips(GetS(1109))
        bRight = false
      elseif CheckLoginPasswordInvalid(param.miniPwd) == false then
        ShowLoginTips(GetS(1109))
        bRight = false
      else
        bRight = true
      end
    elseif tips and type(tips) == "string" then
      ShowLoginTips(tips)
    end
  else
    param.miniAccount = self.view:GetMiniAccountText()
    param.question = self.model:GetQuePassWordQue()
    param.answer = self.view:GetAnswerText()
    local tips
    bRight, param.miniAccount, tips = self:CheckAccount(param.miniAccount)
    if bRight then
      if param.question == 0 then
        ShowLoginTips(GetS(9016))
      elseif param.answer == "" then
        ShowLoginTips(GetS(3015))
      else
        bRight = true
      end
    elseif tips then
      ShowLoginTips(tips)
    end
  end
  return bRight, param
end

function MiniUIAccountLoginCtrl:CheckEmailValid(email)
  return string.match(email, "[A-Za-z0-9%_%.%%%+%-]+@[A-Za-z0-9%.%%%+%-]+%.%w%w%w?%w?") == email
end

function MiniUIAccountLoginCtrl:CheckUserNameValid(name)
  return CheckUserNameInput(name)
end

function MiniUIAccountLoginCtrl:CheckMinihaoValid(minihao)
  return string.match(minihao, "[0-9]+") == minihao
end

function MiniUIAccountLoginCtrl:CheckAccount(account)
  local bRight = true
  local tips
  local accountType = ""
  if account == "" then
    bRight = false
    tips = GetS(3104)
  elseif self:CheckMinihaoValid(account) then
    account = getLongUin(account)
  else
    bRight = false
    tips = GetS(50589)
  end
  return bRight, account, tips
end

function MiniUIAccountLoginCtrl:OnLogin()
  local param = self.model:GetLoginData()
  self:showLoginReconfirm(param)
end

function MiniUIAccountLoginCtrl:showLoginReconfirm(param)
  local function callback()
    LoginManager.reportData.clickTime = os.time()
    
    LoginManager.reportData.loginType = 2
    LoginManager.reportData.accountType = 1
    if self.view:GetSelectIndex() == self.define.LoginType.password then
      if param.loginMode == "account" then
        LoginManager:NotifyCustomEvent(LoginManager.EVENT_ACCOUNT_PASSWORD_LOGIN, {
          Uin = param.miniAccount,
          Passwd = param.miniPwd,
          fromType = "AccountBtn",
          loginType = LoginService.LoginType.Uin
        })
      elseif param.loginMode == "username" then
        LoginManager:NotifyCustomEvent(LoginManager.EVENT_ACCOUNT_USERNAME_LOGIN, {
          uname = param.miniAccount,
          passwd = param.miniPwd,
          loginType = LoginService.LoginType.Uname
        })
      end
    else
      local questionId = param.question
      LoginManager:NotifyCustomEvent(LoginManager.EVENT_ACCOUNT_QUESTION_LOGIN, {
        Uin = param.miniAccount,
        question = {
          questionId,
          param.answer
        },
        shouldNotMd5 = 0,
        fromType = "AccountBtn"
      })
    end
  end
  
  ShowCustomLoginTips(GetS(1000133), nil, GetS(430), GetS(970), callback, nil, false, true)
end

function MiniUIAccountLoginCtrl:OnQuestionListItemClick(idx)
  local IDList = GetQuestionIDList()
  local str = GetS(IDList[idx])
  self.view.widgets.input_question_2:setText(str)
  self.view:SetQuestionType(0)
  self.model:SetQuePassWordQue(IDList[idx])
  self.question_select_id = idx
  self.view:InitQuestionList()
end

function MiniUIAccountLoginCtrl:RenderQuestionListItem(comp, idx, cell)
  local IDList = GetQuestionIDList()
  local item = tolua.cast(cell, "miniui.GButton")
  local txt = item:getChild("n77")
  txt:setText(GetS(IDList[idx + 1]))
  if idx ~= self.question_select_id - 1 then
    item:setVisible(true)
  else
    item:setVisible(false)
  end
end

function MiniUIAccountLoginCtrl:OnBtnSelectQuestionClick()
  self.view:ShowQuestionSelectView()
end

function MiniUIAccountLoginCtrl:OnBtnRegisterClick()
  local pageIdx = self.view:GetSelectIndex()
  local param = {showType = "login"}
  GetInst("MiniUIManager"):OpenUI("main_create_user_name", "miniui/miniworld/AccountMgr_new", "MiniUICreateUnameAutoGen", param)
  GetInst("MiniUIManager"):CloseUI("MiniUIAccountLoginAutoGen")
  LoginPopUIMgr:PushReturnEvent(LoginPopUIMgr.ReturnEventName.AccountLogin, {pageIdx = pageIdx})
end

local isPasswd1 = true

function MiniUIAccountLoginCtrl:OnBtnWatchPaswd1Click()
  isPasswd1 = not isPasswd1
  if self.view.widgets.input_paswd_1.setPassword then
    self.view.widgets.input_paswd_1:setPassword(isPasswd1)
  end
end

local isPasswd2 = true

function MiniUIAccountLoginCtrl:OnBtnWatchPaswd2Click()
  isPasswd2 = not isPasswd2
  if self.view.widgets.input_paswd_2.setPassword then
    self.view.widgets.input_paswd_2:setPassword(isPasswd2)
  end
end

function MiniUIAccountLoginCtrl:OnBtnForgetPasswdClick()
  local pageIdx = self.view:GetSelectIndex()
  LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_FORGET_PASSWORD, {})
  LoginPopUIMgr:PushReturnEvent(LoginPopUIMgr.ReturnEventName.AccountLogin, {pageIdx = pageIdx})
  GetInst("MiniUIManager"):CloseUI("MiniUIAccountLoginAutoGen")
end

function MiniUIAccountLoginCtrl:OnBtnQuestionClick()
  self.view:ShowSelectorByIndx(1)
  self.view.widgets.input_uin:setPrompt("[color=#CBC8B4]" .. GetS(50589) .. "[/color]")
end

function MiniUIAccountLoginCtrl:OnBtnBackClick()
  local idx = self.view:GetSelectIndex()
  if idx == 1 then
    self.view:ShowSelectorByIndx(0)
    self.view.widgets.input_uin:setPrompt("[color=#CBC8B4]" .. GetS(55527) .. "[/color]")
  else
    GetInst("MiniUIManager"):CloseUI("MiniUIAccountLoginAutoGen")
    LoginPopUIMgr:PopEventHandle()
  end
end

function MiniUIAccountLoginCtrl:OnShow()
  self.view:InitQuestionList()
  local incommingData = self.model:GetOriginalIncomingParam()
  if incommingData and incommingData.pageIdx then
    self.view:ShowSelectorByIndx(incommingData.pageIdx)
  end
  if incommingData and incommingData.Uin then
    self.view:SetUin(incommingData.Uin)
  end
end

function MiniUIAccountLoginCtrl:Refresh()
end

function MiniUIAccountLoginCtrl:OnRemove()
  isPasswd2 = true
  isPasswd1 = true
end

function MiniUIAccountLoginCtrl:onHide()
end

function MiniUIAccountLoginCtrl:OnBtnCloseClick()
  GetInst("MiniUIManager"):CloseUI("MiniUIAccountLoginAutoGen")
  LoginPopUIMgr:ClearReturnEvent()
end

function MiniUIAccountLoginCtrl:OnQuestionListItemClick(idx)
  local IDList = GetQuestionIDList()
  local str = GetS(IDList[idx])
  self.view.widgets.text_select_question:setText(str)
  self.view:ShowQuestionSelectView()
  self.model:SetQuePassWordQue(IDList[idx])
  self.question_select_id = idx
  self.view:InitQuestionList()
end

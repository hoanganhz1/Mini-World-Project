local MiniUIAccountCancellationCtrl = Class("MiniUIAccountCancellationCtrl", ClassList.UIBaseCtrl)

function MiniUIAccountCancellationCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIAccountCancellationCtrl:Init(param)
  self.super.Init(self, param)
  self.isAgree = false
  self.define.templateType = {
    logout = 1,
    cause = 2,
    verify = 3
  }
  self.define.verifyType = {
    None = 1,
    Passwd = 2,
    Question = 3
  }
  self.define.showDesc_1 = {
    {
      str = GetS(35532),
      str1 = GetS(35527),
      isShow = false
    },
    {
      str = GetS(35528),
      str1 = GetS(35529),
      isShow = false
    },
    {
      str = GetS(35530),
      str1 = GetS(35531),
      isShow = false
    }
  }
  self.define.showDesc_2 = {
    {
      str = GetS(35532),
      str1 = GetS(35533),
      isShow = false
    },
    {
      str = GetS(35534),
      str1 = GetS(35537),
      isShow = false
    },
    {
      str = GetS(35538),
      str1 = GetS(35539),
      isShow = false
    }
  }
end

function MiniUIAccountCancellationCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_close, UIEventType_Click, self.OnBtnCloseClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_back, UIEventType_Click, self.OnBtnBackClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_agreement, UIEventType_Click, self.OnBtnAgreementClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_agree, UIEventType_Click, self.OnBtnAgreeClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_watcha_passwd, UIEventType_Click, self.OnBtnWatchPasswdClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_commit, UIEventType_Click, self.OnBtnCommitClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_confirm, UIEventType_Click, self.OnBtnConfrimClick, self)
  MiniUIEventDispatcher:addEventListener(self.view.widgets.text_agreement, UIEventType_ClickLink, self.OnAgreementClickLink)
end

function MiniUIAccountCancellationCtrl:OnAgreementClickLink(obj, context)
  local title = GetS(35542)
  local content = GetS(35543)
  ShowCustomLoginTips(content, title, nil, nil, nil, nil, true, true)
end

function MiniUIAccountCancellationCtrl:OnBtnConfrimClick()
  self:OnBtnCloseClick()
end

function MiniUIAccountCancellationCtrl:OnShow()
  self.view:OnShow()
end

function MiniUIAccountCancellationCtrl:Refresh()
end

function MiniUIAccountCancellationCtrl:OnRemove()
end

function MiniUIAccountCancellationCtrl:OnBtnBackClick()
  if self.view:GetCurControllerIndex() ~= 1 then
    self:OnBtnCloseClick()
  else
    self.view:ShowVerifyPanel(self.define.templateType.logout)
  end
end

function MiniUIAccountCancellationCtrl:OnBtnCloseClick()
  GetInst("MiniUIManager"):CloseUI("MiniUIAccountCancellationAutoGen")
  LoginPopUIMgr:PopEventHandle()
end

function MiniUIAccountCancellationCtrl:OnBtnAgreementClick()
  self.isAgree = not self.isAgree
end

function MiniUIAccountCancellationCtrl:OnBtnAgreeClick()
  standReportEvent("9999", "MINI_HOMEPAGE_ACCMGMT_1", "Agreedelete1", "click")
  if not self.isAgree then
    ShowLoginTips(GetS(35525))
    return
  end
  
  local function resp(ret)
    if not ret then
      return
    end
    local toType = self.define.templateType.cause
    local ret1, ret2 = self:CheckIfCanDelete()
    if ret.ret == 0 and ret1 == 0 and #ret2 == 0 then
      toType = self.define.templateType.verify
    end
    self.model:SetByKey("frameType", toType)
    self.model:SetByKey("isdeveloper", ret.isdeveloper)
    self.view:ShowVerifyPanel(toType)
    if toType == self.define.templateType.cause then
      self.model:SetByKey("checkRet", {
        ret1 = ret1,
        ret2 = ret2,
        ret3 = ret.ret
      })
      self.view:ShowCauseView({
        ret1 = ret1,
        ret2 = ret2,
        ret3 = ret.ret
      })
    end
  end
  
  ReqDeveloperBalance(resp)
end

local isPasswd = true

function MiniUIAccountCancellationCtrl:OnBtnWatchPasswdClick()
  isPasswd = not isPasswd
  if self.view.widgets.input_passwd.setPassword then
    self.view.widgets.input_passwd:setPassword(isPasswd)
  end
end

function MiniUIAccountCancellationCtrl:OnBtnCommitClick()
  standReportEvent("9999", "MINI_HOMEPAGE_ACCMGMT_1", "Agreedelete3", "click", {
    standby1 = AccountManager:getUin()
  })
  if AccountManager:isBindAccount() then
    if self.model:GetAccountType() == 0 then
      local pwd = self.view:GetPasswdInput()
      if pwd == "" then
        ShowLoginTips(GetS(3105))
        return
      end
    else
      local question, answer = self:GetVerifyInfo(1)
      if question == "" then
        ShowLoginTips(GetS(9016))
        return
      end
      if answer == "" then
        ShowLoginTips(GetS(3271))
        return
      end
    end
  end
  if not self.view:CheckIfConfirmText() then
    ShowLoginTips(GetS(35541))
    return
  end
  if not self.isAgree then
    ShowLoginTips(GetS(35525))
    return
  end
  local stringId = 35544
  if self.model:GetByKey("isdeveloper") then
    stringId = 35515
  end
  
  local function callback_up()
    self:RunInThread(function()
      self:ReqDeleteAccount()
    end)
  end
  
  ShowCustomLoginTips(GetS(stringId), nil, GetS(3010), GetS(3018), callback_up, nil, false, false)
end

function MiniUIAccountCancellationCtrl:RunInThread(func)
  if threadpool.running then
    func()
  else
    local isCallFnc = false
    threadpool:work(function()
      if not isCallFnc then
        isCallFnc = true
        func()
      end
    end)
  end
end

function MiniUIAccountCancellationCtrl:ReqDeleteAccount()
  if AccountManager.write_off then
    local info, uin = nil, AccountManager:getUin()
    if AccountManager:isBindAccount() then
      info = {}
      if self.model:GetAccountType() == 0 then
        info.type = 1
        info.pwd = self.view:GetPasswdInput()
      else
        info.type = 2
        info.question, info.answer = self:GetVerifyInfo(1)
      end
    end
    local code = AccountManager:write_off(info)
    if code == ErrorCode.OK then
      self:OnBtnCloseClick()
      
      local function func()
        if AccountManager and AccountManager.del_uin_history then
          AccountManager:del_uin_history(uin)
          AccountManager:del_uin_history(getShortUin(uin))
          AccountManager:del_uin_history(getLongUin(uin))
        end
        if Save_NewWgame_deleteAccountRecord then
          Save_NewWgame_deleteAccountRecord(uin)
        end
        g_DelayedTaskMgr:ClearTask()
        AccountManager:logout(true)
        if GetClientInfo() and GetClientInfo().logout then
          GetClientInfo():logout()
        end
        g_returnToLoginFrame()
        AccountManager:trigger("postSetAccount", 0, "")
        AccountManager:trigger("postSetAccount", 100, "")
        ClearReturnEvent()
        GetInst("MiniUIManager"):CloseUI(self.define.uiName .. "AutoGen")
      end
      
      func()
    elseif code then
      ShowLoginTips(GetS(t_ErrorCodeToString[code]))
    end
  end
  statisticsGameEvent(10021, "%d", 3)
end

function MiniUIAccountCancellationCtrl:CheckIfCanDelete()
  local account_svr = AccountManager.account and AccountManager.account.Account
  local level_db = AccountManager.account and AccountManager.account.leveldb
  if not account_svr or not level_db then
    return 1, 1
  end
  local ret1 = 0
  local ret2 = {}
  local nowTime = AccountManager:getSvrTime() or os.time()
  local pwdChangeTime = account_svr.AccountBindTime or 0
  local createTime = account_svr.AccountCreateTime or 0
  local duration = 1296000
  if duration < nowTime - createTime and duration > nowTime - pwdChangeTime then
    ret1 = 1
  end
  if AccountManager:hasBindedPhone() == 1 then
    table.insert(ret2, 1)
  end
  if AccountManager:hasBindedEmail() == 1 then
    table.insert(ret2, 2)
  end
  if AccountManager.isbindopenid then
    local hasBindedQQ = AccountManager:isbindopenid("qq")
    local hasBindedWeChat = AccountManager:isbindopenid("wechat")
    if GetClientInfo():isPC() then
      if PCBindedResult.platform == "qq" then
        hasBindedQQ = PCBindedResult.bindingOrUnBind
      elseif PCBindedResult.platform == "wechat" then
        hasBindedWeChat = PCBindedResult.bindingOrUnBind
      end
    end
    if hasBindedQQ then
      table.insert(ret2, 3)
    end
    if hasBindedWeChat then
      table.insert(ret2, 4)
    end
  end
  if AccountManager:hasBindedFacebook() == 1 then
    table.insert(ret2, 5)
  end
  return ret1, ret2
end

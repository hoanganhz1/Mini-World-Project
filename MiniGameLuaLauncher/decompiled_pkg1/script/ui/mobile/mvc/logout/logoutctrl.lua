local LogoutCtrl = Class("LogoutCtrl", ClassList.UIBaseCtrl)

function LogoutCtrl:Create(param)
  return ClassList.LogoutCtrl.new(param)
end

function LogoutCtrl:Init(param)
  self.data = {}
  self.define.templateType = {
    logout = 1,
    cause = 2,
    verify = 3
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
  self.define.showTitle = {
    {
      str = GetS(35503)
    },
    {
      str = GetS(35508)
    }
  }
  self.define.showWarning = {
    {
      str = GetS(35502)
    },
    {
      str = GetS(35507)
    },
    {
      str = GetS(35502)
    }
  }
end

function LogoutCtrl:Start()
end

function LogoutCtrl:Reset()
end

function LogoutCtrl:Refresh()
  local paramIn = self.model:GetIncomingParam()
  if paramIn and paramIn.frameType then
    self.model:SetByKey("frameType", paramIn.frameType)
  end
  self:ShowPanel(self.model:GetByKey("frameType"))
end

function LogoutCtrl:GameBtn_OnClick()
  local frameType = self.model:GetByKey("frameType")
  if frameType == self.define.templateType.logout then
    standReportEvent("9999", "MINI_HOMEPAGE_ACCMGMT_1", "Agreedelete1", "click")
    if not self.view:IsAgreeSelect() then
      ShowGameTips(GetS(35525), 3)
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
      if toType == self.define.templateType.cause then
        self.model:SetByKey("checkRet", {
          ret1 = ret1,
          ret2 = ret2,
          ret3 = ret.ret
        })
      end
      self.model:SetByKey("frameType", toType)
      self.model:SetByKey("isdeveloper", ret.isdeveloper)
      self:ShowPanel(toType)
    end
    
    ReqDeveloperBalance(resp)
  elseif frameType == self.define.templateType.cause then
    standReportEvent("9999", "MINI_HOMEPAGE_ACCMGMT_1", "Agreedelete2", "click")
    self:CloseBtn_OnClick()
  elseif frameType == self.define.templateType.verify then
    standReportEvent("9999", "MINI_HOMEPAGE_ACCMGMT_1", "Agreedelete3", "click", {
      standby1 = AccountManager:getUin()
    })
    if AccountManager:isBindAccount() then
      if self.model:GetAccountType() == 0 then
        local pwd = self:GetVerifyInfo(0)
        if pwd == "" then
          ShowGameTips(GetS(3105), 3)
          return
        end
      else
        local question, answer = self:GetVerifyInfo(1)
        if question == "" then
          ShowGameTips(GetS(9016), 3)
          return
        end
        if answer == "" then
          ShowGameTips(GetS(3271), 3)
          return
        end
      end
    end
    if not self.view:CheckIfConfirmText() then
      ShowGameTips(GetS(35541), 3)
      return
    end
    if not self.view:IsAgreeSelect() then
      ShowGameTips(GetS(35525), 3)
      return
    end
    local stringId = 35544
    if self.model:GetByKey("isdeveloper") then
      stringId = 35515
    end
    MessageBox(5, GetS(stringId), function(btn)
      if btn == "left" then
        self:ReqDeleteAccount()
      end
    end)
  end
end

function LogoutCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  ClearReturnEvent()
end

function LogoutCtrl:ReturnBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  PopEventHandle()
end

function LogoutCtrl:ProtocolBtnBtn_OnClick()
  getglobal("LogoutHelpFrame"):Show()
  getglobal("LogoutHelpFrameTitleName"):SetText(GetS(35542))
  getglobal("LogoutHelpFrameBoxContent"):SetText(GetS(35543), 61, 69, 70)
end

function LogoutCtrl:AgreementCheckBtn_OnClick()
  self.view:ShowAgree()
end

function LogoutCtrl:CheckIfCanDelete()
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

function LogoutCtrl:ReqDeleteAccount()
  if AccountManager.write_off then
    local info, uin = nil, AccountManager:getUin()
    if AccountManager:isBindAccount() then
      info = {}
      if self.model:GetAccountType() == 0 then
        info.type = 1
        info.pwd = self:GetVerifyInfo(0)
      else
        info.type = 2
        info.question, info.answer = self:GetVerifyInfo(1)
      end
    end
    local code = AccountManager:write_off(info)
    if code == ErrorCode.OK then
      self:CloseBtn_OnClick()
      
      local function func()
        if AccountManager and AccountManager.del_uin_history then
          AccountManager:del_uin_history(uin)
          AccountManager:del_uin_history(getShortUin(uin))
          AccountManager:del_uin_history(getLongUin(uin))
        end
        if Save_NewWgame_deleteAccountRecord then
          Save_NewWgame_deleteAccountRecord(uin)
        end
        GetInst("UIManager"):Close(self.define.uiName)
        ClearReturnEvent()
        g_returnToLoginFrame()
      end
      
      func()
    end
  end
  statisticsGameEvent(10021, "%d", 3)
end

function LogoutCtrl:ShowPanel(frameType)
  if frameType == self.define.templateType.cause then
    self.view:UpdateTemplates(frameType, self.model:GetByKey("checkRet"))
  else
    self.view:UpdateTemplates(frameType)
  end
  self:UpdatePanelInfo()
end

function LogoutCtrl:ClosePanel(frameType)
  self.view:HideTemplateNode(frameType)
end

function LogoutCtrl:LogoutPWSwitchBtn_OnClick()
  local clientID = this:GetClientID()
  local type = 0
  if clientID == 112 then
    type = 0
  elseif clientID == 113 then
    type = 1
  end
  self.model:SetAccountType(type)
  self.view:AccountLoginFrameLayout(type)
end

function LogoutCtrl:StrQuestionTemplate1_OnClick(...)
  local name = this:GetName()
  self.view:StrQuestionTemplate1_View(name)
end

function LogoutCtrl:AccountLoginFrameStrQDropDown_OnClick(...)
  self.view:AccountLoginFrameStrQDropDown_View()
end

function LogoutCtrl:UpdatePanelInfo()
  local frameType = self.model:GetByKey("frameType")
  if frameType == 3 then
    self.model:SetAccountType(0)
    self.view:AccountLoginFrameLayout(0)
  end
end

function LogoutCtrl:GetVerifyInfo(verifyType)
  if verifyType == 0 then
    local passwordEdit = self.view:GetPasswordEdit()
    local password = passwordEdit:GetText()
    if passwordEdit.IsCoderEditMethod and passwordEdit:IsCoderEditMethod() then
      password = passwordEdit:GetPassWord()
    end
    return password
  else
    local question = self.view:GetQ1Content():GetText()
    local answerEdit = self.view:GetStrAnswerEdit()
    local answer = answerEdit:GetText()
    if answerEdit.IsCoderEditMethod and answerEdit:IsCoderEditMethod() then
      answer = answerEdit:GetPassWord()
    end
    local questionID = questionID_switch(question)
    return tostring(questionID), answer
  end
end

function LogoutCtrl:AccountLoginFrameLoginContentPassWordCoderBtn_OnShow()
  TemplateEditBoxCoderBtn_OnShow(getglobal("LogoutNode3AccountPasswordEdit"), this)
end

function LogoutCtrl:AccountLoginFrameLoginContentPassWordCoderBtn_OnClick()
  TemplateEditBoxCoderBtn_OnClick(getglobal("LogoutNode3AccountPasswordEdit"), this)
end

function LogoutCtrl:AccountLoginFrameLoginContentStrAnswerCoderBtn_OnShow()
  TemplateEditBoxCoderBtn_OnShow(getglobal("LogoutNode3AccountStrAnswer"), this)
end

function LogoutCtrl:AccountLoginFrameLoginContentStrAnswerCoderBtn_OnClick()
  TemplateEditBoxCoderBtn_OnClick(getglobal("LogoutNode3AccountStrAnswer"), this)
end

local SwitchAccountUICtrl = Class("SwitchAccountUICtrl", ClassList.UIBaseCtrl)

function SwitchAccountUICtrl:Create(param)
  return ClassList.SwitchAccountUICtrl.new(param)
end

function SwitchAccountUICtrl:Init(param)
  self.define.curDeleteItemIndex = 1
  self.enableEscapeClose = true
end

function SwitchAccountUICtrl:Start()
  self.view:StartInitList()
end

function SwitchAccountUICtrl:Refresh()
  local historyUins, _lastLoginData = self.model:GetAccountHistory()
  if historyUins and next(historyUins) then
    self.view.define.from_delete = 0
    self.view:startRefresh()
    local curIdx = self:GetCurAccountIndex()
    self.view:RefreshCurSelectedItem(historyUins[curIdx])
    self.model:SetCurSelectedAccountRecord(historyUins[curIdx])
    if IsUIFrameShown("LoginScreenFrame") then
      PushReturnEvent(ReturnEventName.AccountManage, {
        showType = "LoginAccountManage"
      })
    else
      PushReturnEvent(ReturnEventName.AccountManage, {
        showType = "MinilobbyAccountManage"
      })
    end
  else
    self.model:SetCurSelectedAccountRecord(nil)
    self.view.curSelectedHistoryUinEditView:Hide()
    self.view.historyUinListView:Hide()
    self.view.DeleteHistoryBtn:Hide()
  end
  self.view:RefreshLoginEnterRouteShow(true)
end

function SwitchAccountUICtrl:Reset()
  if GetClientInfo():GetAppId() == 303 or GetClientInfo():GetAppId() == 345 or GetClientInfo():GetAppId() == 346 then
    NewLoginSystem_DestructFacebookAccountInfo()
  end
end

function SwitchAccountUICtrl:HandleEvent()
end

function SwitchAccountUICtrl:LoginBtn_OnClick()
  standReportEvent("10000", "SWITCH_ACCOUNT_POPUP", "LogIn", "click")
  local historyUins, currentRecord = self.model:GetAccountHistory()
  currentRecord.Uin = getLongUin(currentRecord.Uin)
  local curNeedLoginData = self.model:GetCurSelectedAccountRecord()
  if not curNeedLoginData then
    return
  end
  curNeedLoginData.data.Uin = getLongUin(curNeedLoginData.data.Uin)
  if IsEnableNewLogin and IsEnableNewLogin() and curNeedLoginData.data then
    if GetInst("UploadMapMgr") then
      GetInst("UploadMapMgr"):CancelAllUploadMap()
    end
    GetInst("MiniUIGuideMgr"):SetSwitchAccountStatus(true)
    if IS_NewWeGame_Client and IS_NewWeGame_Client() and curNeedLoginData.data.authinfo then
      NewLoginSystem_RequestLoginAuthInfo(curNeedLoginData.data.authinfo)
    else
      curNeedLoginData.data.fromType = "switchAccountBtn"
      LoginManager:NotifyCustomEvent(LoginManager.EVENT_ACCOUNT_PASSWORD_LOGIN, curNeedLoginData.data)
    end
  else
    if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
      return
    end
    if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
      return
    end
    if currentRecord and next(currentRecord) and currentRecord.Uin == curNeedLoginData.data.Uin then
      if curNeedLoginData.data.loginType == "Passwd" then
        NewLoginSystem_RequestLoginAccount(curNeedLoginData.data.Uin, curNeedLoginData.data.Passwd, "")
      elseif curNeedLoginData.data.loginType == "question" then
        NewLoginSystem_RequestLoginAccount1(curNeedLoginData.data.Uin, curNeedLoginData.data.question[1], curNeedLoginData.data.question[2], "", true)
      elseif curNeedLoginData.data.loginType == "wechat" then
        GetInst("QQWeChatLoginManager"):QQWeChatLogin()
      elseif curNeedLoginData.data.loginType == "qq" then
        GetInst("QQWeChatLoginManager"):QQWeChatLogin()
      elseif curNeedLoginData.data.loginType == "kuaishou" then
        GetInst("QQWeChatLoginManager"):KuaiShouLogin(nil, nil, nil, AccountManager:getUin())
      elseif curNeedLoginData.data.loginType == "facebook" then
        NewLoginSystem_OverseaFaceBookLogin()
      elseif curNeedLoginData.data.loginType == "phone" or curNeedLoginData.data.loginType == "channel" then
        NewLoginSystem_RequestLoginAuthInfo(curNeedLoginData.data.authinfo)
      end
    elseif curNeedLoginData.data.loginType == "Passwd" then
      NewLoginSystem_RequestLoginAccount(curNeedLoginData.data.Uin, curNeedLoginData.data.Passwd, "")
    elseif curNeedLoginData.data.loginType == "question" then
      NewLoginSystem_RequestLoginAccount1(curNeedLoginData.data.Uin, curNeedLoginData.data.question[1], curNeedLoginData.data.question[2], "", true)
    elseif curNeedLoginData.data.loginType == "wechat" then
      AccountLoginFrameWeChatLogin_OnClick()
    elseif curNeedLoginData.data.loginType == "qq" then
      AccountLoginFrameQQLogin_OnClick()
    elseif curNeedLoginData.data.loginType == "kuaishou" then
      AccountLoginFrameKuaishouLogin_OnClick()
    elseif curNeedLoginData.data.loginType == "facebook" then
      NewLoginSystem_OverseaFaceBookLogin()
    elseif curNeedLoginData.data.loginType == "phone" or curNeedLoginData.data.loginType == "channel" then
      NewLoginSystem_RequestLoginAuthInfo(curNeedLoginData.data.authinfo)
    end
    LoginScreenFrameShowLoginBtn()
  end
  self:SwitchCloseEvent()
end

function SwitchAccountUICtrl:HistoryItemSelect_OnClick()
  print("===HistoryItemSelect_OnClick===")
  local cell = this
  local Index = cell:GetClientID() + 1
  local historyUins = self.model:GetAccountHistory()
  if historyUins and next(historyUins) then
    local selectUinTb = historyUins[Index]
    if selectUinTb then
      if IsEnableNewLogin and IsEnableNewLogin() and LoginManager:CheckSwitchClickMini(selectUinTb.data or {}) then
        return
      end
      self.model:SetCurSelectedAccountRecord(selectUinTb)
      self.view:RefreshCurSelectedItem(selectUinTb)
      self.view:RefreshHistoryListShowOrHide()
      self.view:ResetDropDownIconDir()
    end
  end
end

function SwitchAccountUICtrl:HistoryAccoutDropDown_OnClick()
  print("===HistoryAccoutDropDown_OnClick===")
  local historyUins = self.model:GetAccountHistory()
  self.view:RefreshHistoryUinsList(historyUins)
  self.view:changeDropDownIconDir()
end

function SwitchAccountUICtrl:DeleteBtn_OnClick()
  print("======SwitchAccountUICtrl:DeleteBtn_OnClick=======")
  if self.view.define.from_delete == 0 then
    self.view:InitHistoryUinsList(1)
  else
    self.view:InitHistoryUinsList(0)
  end
  self.view:ChangeDeleteBtnName()
end

function SwitchAccountUICtrl:DeleteItemSelect_OnClick()
  local cell = this:GetParentFrame()
  local Index = cell:GetClientID() + 1
  self.define.curDeleteItemIndex = Index
  local historyUins, currentRecord = self.model:GetAccountHistory(true)
  local history_num = #historyUins
  if history_num < self.define.curDeleteItemIndex then
    print("======occurs error in EnsuredDeletedItemCallBack======")
    return
  end
  local selectUin = historyUins[self.define.curDeleteItemIndex].data.Uin
  if AccountManager and AccountManager.get_local_account then
    local account = AccountManager:get_local_account(selectUin)
    if account and account.mysql and account.mysql.Account and account.mysql.Account.AccountBindTime == 0 then
      ShowGameTipsWithoutFilter(GetS(35574))
      return
    end
  end
  if currentRecord and selectUin == currentRecord.Uin then
    if AccountManager:isLogin() then
      MessageBox(1, GetS(35567))
      getglobal("MessageBoxFrame"):SetClientString("\229\136\160\233\153\164\229\189\147\229\137\141\231\153\187\229\189\149\231\154\132\232\180\166\229\143\183\228\188\154\233\128\128\229\135\186\230\184\184\230\136\143\239\188\140\231\161\174\229\174\154\232\166\129\229\136\160\233\153\164\229\144\151\239\188\159")
    else
      MessageBox(1, GetS(35563))
      getglobal("MessageBoxFrame"):SetClientString("\231\161\174\229\174\154\232\166\129\229\136\160\233\153\164\230\173\164\232\180\166\229\143\183\231\154\132\231\153\187\229\189\149\232\174\176\229\189\149")
    end
  else
    MessageBox(1, GetS(35563))
    getglobal("MessageBoxFrame"):SetClientString("\231\161\174\229\174\154\232\166\129\229\136\160\233\153\164\230\173\164\232\180\166\229\143\183\231\154\132\231\153\187\229\189\149\232\174\176\229\189\149")
  end
end

function SwitchAccountUICtrl:EnsuredDeletedItemCallBack()
  local historyUins, currentRecord = self.model:GetAccountHistory()
  local history_num = #historyUins
  if history_num < self.define.curDeleteItemIndex then
    print("======occurs error in EnsuredDeletedItemCallBack======")
    return
  end
  local selectUin = historyUins[self.define.curDeleteItemIndex].data.Uin
  local lastSelectedUin = self.model:GetCurSelectedAccountRecord().data.Uin
  if lastSelectedUin == selectUin then
    self.model:SetCurSelectedAccountRecord(nil)
    self.view:RefreshCurSelectedItem(self.model:GetCurSelectedAccountRecord())
  end
  local ret = self.model:RemoveAccountHistoryByUin(selectUin)
  if not ret then
    historyUins = self.model:GetAccountHistory(true)
    if historyUins and next(historyUins) then
      local curIdx = self:GetCurAccountIndex()
      self.view:RefreshCurSelectedItem(historyUins[curIdx])
      self.model:SetCurSelectedAccountRecord(historyUins[curIdx])
      self.view:RefreshHistoryUinsList(historyUins, 1)
    else
      self:SwitchCloseEvent()
      LoginScreenFrameShowLoginBtn()
    end
    return
  end
  ShowGameTipsWithoutFilter(GetS(3992))
  if currentRecord and selectUin == currentRecord.Uin then
    if AccountManager:isLogin() then
      self:SwitchCloseEvent()
      HideMiniLobby()
      if not getglobal("LoginScreenFrame"):IsShown() then
        getglobal("LoginScreenFrame"):Show()
      end
      GetClientApp():GameExit(false)
    else
      self:SwitchCloseEvent()
      LoginScreenFrameShowLoginBtn()
    end
  else
    historyUins = self.model:GetAccountHistory(true)
    if historyUins and next(historyUins) then
      local curIdx = self:GetCurAccountIndex()
      self.view:RefreshCurSelectedItem(historyUins[curIdx])
      self.model:SetCurSelectedAccountRecord(historyUins[curIdx])
      self.view:RefreshHistoryUinsList(historyUins, 1)
    else
      self:SwitchCloseEvent()
      LoginScreenFrameShowLoginBtn()
    end
  end
end

function SwitchAccountUICtrl:UpdateHistoryUinCell(tableView, index)
  local historyUins = self.model:GetAccountHistory()
  return self.view:UpdateHistoryUinCell(historyUins, index)
end

function SwitchAccountUICtrl:GetHistoryUinCellCount()
  local historyUins = self.model:GetAccountHistory()
  if historyUins and next(historyUins) then
    return #historyUins
  else
    return 0
  end
end

function SwitchAccountUICtrl:GatHistoryUinCellSize(index)
  return 0, -3, 266, 69
end

function SwitchAccountUICtrl:CloseBtnClicked()
  standReportEvent("10000", "SWITCH_ACCOUNT_POPUP", "Close", "click")
  if not IsShowVerifyBox then
    ClearReturnEvent()
  end
  GetInst("UIManager"):Close(self.define.uiName)
end

function SwitchAccountUICtrl:ReturnBtn_OnClick()
  standReportEvent("10000", "SWITCH_ACCOUNT_POPUP", "Return", "click")
  GetInst("UIManager"):Close(self.define.uiName)
  if not IsShowVerifyBox then
    PopEventHandle()
  end
end

function SwitchAccountUICtrl:EnterRouteSelect_OnClick()
  standReportEvent("10000", "SWITCH_ACCOUNT_POPUP", "MoreLogInType", "click")
  if IsEnableNewLogin and IsEnableNewLogin() and LoginManager:CheckSwitchClickMini({forceGo = true}) then
    return
  end
  GetInst("UIManager"):Open("LoginUI", {
    from = "switch_account"
  })
  GetInst("UIManager"):Close(self.define.uiName)
end

function SwitchAccountUICtrl:AddAccountBtn_OnClick()
  if IsEnableNewLogin and IsEnableNewLogin() then
    if LoginManager:CheckSwitchClickMini({forceGo = true}) then
      return
    end
    ClearReturnEvent()
    GetInst("UIManager"):Close(self.define.uiName)
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_SHOW, {closeCan = true, gaming = true})
  end
end

function SwitchAccountUICtrl:SwitchCloseEvent()
  ClearReturnEvent()
  GetInst("UIManager"):Close(self.define.uiName)
  GetInst("UIManager"):Close(ReturnEventName.AccountManage)
end

function SwitchAccountUICtrl:GetCurAccountIndex()
  local myUin = AccountManager:getUin()
  local historyUins = self.model:GetAccountHistory()
  local index = 1
  for k, v in pairs(historyUins) do
    if v.data.Uin == myUin then
      index = k
      break
    end
  end
  return index
end

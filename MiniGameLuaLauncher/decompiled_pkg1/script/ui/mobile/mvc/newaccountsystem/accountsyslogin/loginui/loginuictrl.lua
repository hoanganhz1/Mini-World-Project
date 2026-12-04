local LoginUICtrl = Class("LoginUICtrl", ClassList.UIBaseCtrl)

function LoginUICtrl:Create(param)
  return ClassList.LoginUICtrl.new(param)
end

function LoginUICtrl:Init(param)
end

function LoginUICtrl:Start()
  self:AddGameEvent()
end

function LoginUICtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.SetAccountResult, function(context)
    NewEventBridgeOldEvent(GameEventType.SetAccountResult, context)
    arg1 = GameEventType.SetAccountResult
    threadpool:work(function()
      self:HandleEvent()
    end)
  end)
end

function LoginUICtrl:Refresh()
  self.param = self.model:GetIncomingParam()
  print("LoginUICtrl:Refresh param", param)
  local needShowRetBtn = false
  if self.param and self.param.from == "switch_account" then
    PushReturnEvent(ReturnEventName.SwitchAccount)
    needShowRetBtn = true
  else
    needShowRetBtn = false
  end
  self.view:TitleFrameLayoutReset(needShowRetBtn)
  self.view:ReFreshLoginTypeBtn()
  self.view:RefreshLoginContent()
  self.view:DefaultSelectLoginTypeBtn(self.view.NumberPwdLoginBtnSelectIcon)
  self.view:HideFBLoginBtn()
  self:NumberPwdLogin_OnClick()
  self:ShowQuestionLoginByConfig()
end

function LoginUICtrl:ShowQuestionLoginByConfig()
  local bShow = LoginService:GetQuestionLoginSwitch()
  if bShow then
    getglobal("LoginUITextPwdLogin"):Show()
  else
    getglobal("LoginUITextPwdLogin"):Hide()
  end
end

function LoginUICtrl:Reset()
  g_open_accountmanagerui_source = 0
  g_from_activity_ui_open_account_manager_ui = 0
  if GetClientInfo():GetAppId() == 303 or GetClientInfo():GetAppId() == 345 or GetClientInfo():GetAppId() == 346 then
    NewLoginSystem_DestructFacebookAccountInfo()
  end
end

function LoginUICtrl:HandleEvent()
  print("===LoginUICtrl:HandleEvent===")
  if arg1 == "GIE_SETACCOUNT_RESULT" then
    print("LoginUICtrl:HandleEvent GIE_SETACCOUNT_RESULT")
    if getglobal("LoadLoopFrame"):IsShown() then
      ShowLoadLoopFrame(false)
    end
    local ge = GameEventQue:getCurEvent()
    local result = ge.body.setAccount.result
    local text = ""
    print("  result = " .. result)
    if result == 0 then
      do return end
      if LoginForceRealNameIns then
        LoginForceRealNameIns:CheckRealNameSuccess(false)
      end
      BindingOrUnbound = 0
      PCBindedResult = {platform = "", bindingOrUnBind = false}
      loadDeveloperInfo()
      LoadBattlePassBasicConf(true)
      GetInst("BPMissionCfg"):SetNewLoginAccount(true)
      ShopReset()
      ResourceReset()
      if GetInst("UIManager"):GetCtrl("OfficialRewardCenter") then
        ResetGuanBanFuliData()
      end
      if GetInst("UIManager"):GetCtrl("ArchiveUseAction") then
        GetInst("UIManager"):DelCtrl("ArchiveUseAction")
      end
      if ARMotionCapture.ClearData then
        ARMotionCapture:ClearData()
        ARMotionCapture:ReLoadData()
      end
      local worldListRecentlyOpened = AccountManager:getMyRecentlyOpenedWorldList()
      if worldListRecentlyOpened then
        worldListRecentlyOpened:ResetDirtyFlag()
      end
      text = GetS(3114)
      local curPlayer = GetPlayer2Model()
      local body = getglobal("LobbyFrameRoleView"):getActorBody()
      body = tolua.cast(body, "ActorBody")
      if body then
        getglobal("LobbyFrameRoleView"):stopEffect(1038, 0)
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          getglobal("LobbyFrameRoleView"):detachActorBody(body)
          getglobal("PlayerCenterFrameModelView"):detachActorBody(body)
        else
          body:detachUIModelView(getglobal("LobbyFrameRoleView"))
          body:detachUIModelView(getglobal("PlayerCenterFrameModelView"))
        end
      end
      if AccountManager and AccountManager.resetCurWorldPassPortEndTime then
        AccountManager.resetCurWorldPassPortEndTime()
      end
      ResetOtherUserFlag()
      if NewbieGuideManagerExt then
        NewbieGuideManagerExt:InitAbTestFlag(true)
        NewbieGuideManagerExt:InitPlayerNoviceFlagData()
      end
      if BirthdayPartyMgr and BirthdayPartyMgr:ParseCfgForSwitch() then
        BirthdayPartyMgr:SyncPlayerBirthData()
      end
      if IsLobbyShown() then
        UpdateArchive()
        SetDefaultArchiveBtn()
        SetLobbyFrameHeadInfo()
        SetLobbyFrameModelView()
      else
        print("reset head_frame_read_cache 0:")
        ns_playercenter.head_frame_read_cache = 0
        HideAccountRelevantFrame()
        ShowMiniLobby()
      end
      if _G.IsEnableNewAccountSystem and IsEnableNewAccountSystem() then
        if _G.IsUIFrameShown and IsUIFrameShown("AccountManage") then
          GetInst("UIManager"):Close("AccountManage")
        end
      elseif getglobal("AccountLoginFrame"):IsShown() then
        getglobal("AccountLoginFrame"):Hide()
      end
      if getglobal("PhoneValidateFrame"):IsShown() then
        getglobal("PhoneValidateFrame"):Hide()
      end
      local uin = AccountManager:getUin()
      local nickName = AccountManager:getNickName()
      if 1 < uin then
        GetClientInfo():setAccount(uin, nickName)
        if GetClientInfo():GetAppId() == 15 then
          local coinNum = AccountManager:getAccountData():getMiniCoin()
          SdkManager:setSdkRoleInfo(nickName, "enterServer", uin, coinNum)
        end
      end
      AccountBtnUpdate()
      if GetClientInfo():GetAppId() == 2 then
        SdkManager:sdkLogout()
        ClearTPInfo()
        Update4399LoginBtn()
      end
      MapServiceOnSwitchAccount()
      FriendServiceRefreshOnSwitchAccount()
      if ResourceCenter.onSwitchAccountSucceed then
        ResourceCenter:onSwitchAccountSucceed(uin)
      end
      AccountFBData:getInstance():onSwitchAccountSucceed(uin)
      CustomModelMgr:onSwitchAccountSucceed(uin)
      FullyCustomModelMgr:onSwitchAccountSucceed(uin)
      CustomMotionMgr:onSwitchAccountSucceed(uin)
      ImportCustomModelMgr:onSwitchAccountSucceed(uin)
      AttentionConnoisseruOnSwitchAccount()
      if IsShouQChannel(GetClientInfo():GetAppId()) then
        BindOpenId(OpenId)
      end
      HomeLandOnSwitchAccountSuccess()
      CurPlaneLv = 0
      reset_login_sign()
      ns_ma.clear_data()
      ns_sift.func.cleanData()
      ActivityMainCtrl:RequestWelfareData()
      if ns_data then
        ns_data.self_profile = nil
        ns_data.player_map_prefs = nil
        ns_data.prize_comment_history = nil
        ns_data.mod_unlock_list = nil
      end
      ArchievementGetInstance().func:clearkvCache()
      WWW_get_self_profile()
      WWW_GetMuteData(true)
      HeadCtrl:HeadInit()
      MapRewardClass:ResetRewardData()
      local roomlist = {}
      CSCollectRoom:ResetList(roomlist, true)
      CSCollectRoom:GetCollectRoomIdList(true)
      SwitchAccountHandle()
      MiniWorksSwitchAccountHandel()
      GetInst("MusicAdventurePlayer"):changeAccount()
      SetPEGuidanceHappened(false)
      WWWGetArchiveList()
      if GetInst("UIManager"):GetCtrl("KuaiShouBindMessageBox") then
        GetInst("UIManager"):DelCtrl("KuaiShouBindMessageBox")
      end
      GetInst("AdService"):InitAllAdConfig()
    elseif result < 0 then
      text = GetS(282)
    elseif result == 1 then
      text = GetS(3115)
    elseif result == 2 then
      text = GetS(3108)
    elseif result == 3 then
      text = GetS(3109)
    elseif result == 4 then
      text = GetS(3113)
    elseif result == 5 then
      text = GetS(3116)
    elseif result == 6 then
      local phoneNum = ge.body.setAccount.phonenum
      if phoneNum == nil or phoneNum == "" then
        text = GetS(356)
      else
        local uin = getglobal("AccountLoginFrameLoginContentMiniEdit"):GetText()
        uin = getLongUin(uin)
        local password = getglobal("AccountLoginFrameLoginContentPasswordEdit"):GetText()
        ShowPhoneValidateFrame(1, phoneNum, uin, password)
        if _G.IsEnableNewAccountSystem and IsEnableNewAccountSystem() then
          if _G.IsUIFrameShown and IsUIFrameShown("AccountManage") then
            GetInst("UIManager"):Close("AccountManage")
          end
        else
          getglobal("AccountLoginFrame"):Hide()
        end
        return
      end
    elseif result == 7 then
      text = GetS(357)
    elseif result == 8 then
      text = GetS(3570)
    elseif result == 99 then
      AccountBtnUpdate()
    elseif result == 999 then
      local uin = AccountManager:getUin()
      local nickName = AccountManager:getNickName()
      if 1 < uin then
        GetClientInfo():setAccount(uin, nickName)
        if GetClientInfo():GetAppId() == 15 then
          local coinNum = AccountManager:getAccountData():getMiniCoin()
          SdkManager:setSdkRoleInfo(nickName, "createRole", uin, coinNum)
        end
      end
      if FriendServiceRefreshOnLogin then
        FriendServiceRefreshOnLogin()
      end
    else
      text = GetS(282)
    end
    if result ~= 99 and result ~= 999 then
      ShowGameTipsWithoutFilter(text, 3)
    end
    AccountGameModeClass:ResetGameMode()
    if IsEnableNewAccountSystem() then
      ClearAllDlgAndReturnEvent()
      if getglobal("LoginScreenFrame"):IsShown() then
        getglobal("LoginScreenFrame"):Hide()
      end
    end
  elseif arg1 == "GE_SYNC_WORLD_LIST" then
  end
end

function LoginUICtrl:LoginBtn_OnClick()
  standReportEvent("45", "ACCOUNT_LOGIN_POPUP", "LogInButton", "click")
  if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
    return
  end
  if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
    return
  end
  if self.model:GetCurLoginType() == self.model.define.LoginType.number then
    print("===number pwd login ===")
    local MiniAccount = self.view:GetMiniEditText()
    local MiniPwd = self.view:GetPassWordText()
    local PWdIsCoderMethod = self.view:IsCoderEditMethod()
    if PWdIsCoderMethod then
      MiniPwd = self.view:GetPassWord()
    end
    if MiniAccount == "" then
      ShowGameTipsWithoutFilter(GetS(3104), 3)
      return
    end
    if GetClientInfo():GetAppId() >= 300 then
      MiniAccount = self.view:GetMiniOrEmailText()
      if not NewLoginSystem_CheckMinihaoValid(MiniAccount) and not NewLoginSystem_CheckEmailValid(MiniAccount) and not NewLoginSystem_CheckUserNameValid(MiniAccount) then
        ShowGameTipsWithoutFilter(GetS(55527), 3)
        return
      end
    end
    if MiniPwd == "" then
      ShowGameTipsWithoutFilter(GetS(3105), 3)
      return
    elseif MiniPwd == "0" and self.data.LoginMgr:CheckHistoryInSide(MiniAccount) == false then
      ShowGameTipsWithoutFilter(GetS(9035))
      return
    end
  elseif self.model:GetCurLoginType() == self.model.define.LoginType.text then
    print("===text pwd login ===")
    local MiniAccount = self.view:GetMiniEditText()
    local question = self.view:GetQuestion()
    local password = self.view:GetPassWord()
    if MiniAccount == "" then
      ShowGameTipsWithoutFilter(GetS(3104), 3)
      return
    end
    if GetClientInfo():GetAppId() >= 300 then
      MiniAccount = self.view:GetMiniOrEmailText()
      if not NewLoginSystem_CheckMinihaoValid(MiniAccount) and not NewLoginSystem_CheckEmailValid(MiniAccount) then
        ShowGameTipsWithoutFilter(GetS(6561), 3)
        return
      end
    end
    if question == "" then
      ShowGameTipsWithoutFilter(GetS(9016), 3)
      return
    end
    if password == "" then
      ShowGameTipsWithoutFilter(GetS(9017), 3)
      return
    end
    print("====mini====", MiniAccount)
    print("====question====", question)
    print("====password====", password)
  end
  MessageBox(7, GetS(218))
  getglobal("MessageBoxFrame"):SetClientString("\229\136\135\230\141\162\229\184\144\229\143\183\228\186\140\231\186\167\231\161\174\229\174\154")
end

function LoginUICtrl:LoginEnsuredImpl()
  if self.model:GetCurLoginType() == self.model.define.LoginType.number then
    print("===number pwd login ensured ===")
    local MiniAccount = self.view:GetMiniEditText()
    local MiniPwd = self.view:GetPassWordText()
    local PWdIsCoderMethod = self.view:IsCoderEditMethod()
    if PWdIsCoderMethod then
      MiniPwd = self.view:GetPassWord()
    end
    if GetClientInfo():GetAppId() >= 300 then
      MiniAccount = self.view:GetMiniOrEmailText()
    end
    if IsEnableNewLogin and IsEnableNewLogin() then
      if NewLoginSystem_CheckUserNameValid(MiniAccount) then
        LoginManager:NotifyCustomEvent(LoginManager.EVENT_ACCOUNT_USERNAME_LOGIN, {
          uname = MiniAccount,
          passwd = MiniPwd,
          fromType = "switchAccountBtn",
          loginType = LoginService.LoginType.Uname
        })
      else
        LoginManager:NotifyCustomEvent(LoginManager.EVENT_ACCOUNT_PASSWORD_LOGIN, {
          Uin = MiniAccount,
          Passwd = MiniPwd,
          fromType = "switchAccountBtn",
          loginType = GameEnum.eLoginType.ePassword
        })
      end
    else
      NewLoginSystem_RequestLoginAccount(MiniAccount, MiniPwd, "")
    end
  elseif self.model:GetCurLoginType() == self.model.define.LoginType.text then
    local MiniAccount = self.view:GetMiniEditText()
    local uin = tonumber(MiniAccount)
    if not uin then
      ShowGameTips(GetS(6351), 3)
      return
    end
    local question = self.view:GetQuestion()
    local password = self.view:GetPassWord()
    if GetClientInfo():GetAppId() >= 300 then
      MiniAccount = self.view:GetMiniOrEmailText()
    end
    local questionID = 0
    questionID = NewLoginSystem_QuestionID_switch(question)
    if IsEnableNewLogin and IsEnableNewLogin() then
      LoginManager:NotifyCustomEvent(LoginManager.EVENT_ACCOUNT_QUESTION_LOGIN, {
        Uin = MiniAccount,
        question = {questionID, password},
        shouldNotMd5 = 0,
        fromType = "switchAccountBtn",
        loginType = GameEnum.eLoginType.eQuestion
      })
    else
      NewLoginSystem_RequestLoginAccount1(MiniAccount, questionID, password, "")
    end
  end
end

function LoginUICtrl:MiniEdit_OnEnterPressed()
  local MiniEditName = self.view.MiniEdit:GetName()
  SetCurEditBox(MiniEditName)
end

function LoginUICtrl:MiniEdit_OnTabPressed()
  local MiniEditName = self.view.MiniEdit:GetName()
  SetCurEditBox(MiniEditName)
end

function LoginUICtrl:PasswordEdit_OnEnterPressed()
  local PwdEditName = self.view.PassWordEdit:GetName()
  SetCurEditBox(PwdEditName)
end

function LoginUICtrl:PasswordEdit_OnTabPressed()
  local PwdEditName = self.view.PassWordEdit:GetName()
  SetCurEditBox(PwdEditName)
end

function LoginUICtrl:PassWordCoderBtn_OnClick()
  if self.model:GetCurLoginType() == self.model.define.LoginType.number then
    TemplateEditBoxCoderBtn_OnClick(self.view.PassWordEdit, this)
  elseif self.model:GetCurLoginType() == self.model.define.LoginType.text then
    TemplateEditBoxCoderBtn_OnClick(self.view.TextPwdPassWordEdit, this)
  end
end

function LoginUICtrl:PassWordCoderBtn_OnShow()
  if self.model:GetCurLoginType() == self.model.define.LoginType.number then
    TemplateEditBoxCoderBtn_OnShow(self.view.PassWordEdit, this)
  elseif self.model:GetCurLoginType() == self.model.define.LoginType.text then
    TemplateEditBoxCoderBtn_OnShow(self.view.TextPwdPassWordEdit, this)
  end
end

function LoginUICtrl:ForgetPwd_OnClick()
  print("===ForgetPwd_OnClick===")
  OpenCommonAccountPanel("RrtrieveAccount")
  PushReturnEvent(ReturnEventName.LoginUI)
  GetInst("UIManager"):Close(self.define.uiName)
end

function LoginUICtrl:QuestionDropDown_OnClick()
  print("===QuestionDropDown_OnClick===")
  self.view:FreshQuestionDropListView()
end

function LoginUICtrl:QuestionItemSelect_OnClick()
  print("===QuestionItemSelect_OnClick===")
  self.view:FreshQuestionItem()
end

function LoginUICtrl:NumberPwdLogin_OnClick()
  print("===NumberPwdLogin_OnClick===")
  self.model:SetCurLoginType(self.model.define.LoginType.number)
  self.view:SwitchLoginContentPanel(1)
  self.view:RefreshLoginContent()
  self.view:DefaultSelectLoginTypeBtn(self.view.NumberPwdLoginBtnSelectIcon)
end

function LoginUICtrl:TextPwdLogin_OnClick()
  print("===TextPwdLogin_OnClick===")
  self.model:SetCurLoginType(self.model.define.LoginType.text)
  self.view:SwitchLoginContentPanel(0)
  self.view:RefreshLoginContent()
  self.view:DefaultSelectLoginTypeBtn(self.view.TextPwdLoginBtnSelectIcon)
end

function LoginUICtrl:WeChatLogin_OnClick()
  print("===WeChatLogin_OnClick===")
  if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
    return
  end
  if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
    return
  end
  OpenAccountManagePanel("MinilobbyAccountManage")
  self.view:DefaultSelectLoginTypeBtn(self.view.WeChatLoginBtnSelectIcon)
  local isInGame = 0
  if not getglobal("LoginScreenFrame"):IsShown() then
    isInGame = 1
  end
  GetInst("QQWeChatLoginManager"):SetLoginQQWeChatSdkUserData("wechat", "Login", isInGame)
  if GetClientInfo():isPC() then
    print("==========LoginUICtrl:WeChatLogin_OnClick g_open_accountmanagerui_source=====", g_open_accountmanagerui_source)
    local param = {
      method = "login",
      type = "wechat",
      op = 0,
      source_open = g_open_accountmanagerui_source
    }
    print("=====LoginUICtrl:WeChatLogin_OnClick====", param)
    GetInst("UIManager"):Open("QQWeChatLoginPC", param)
  else
    SdkManager:sdkLogin(2)
  end
end

function LoginUICtrl:QQLogin_OnClick()
  print("===QQLogin_OnClick===")
  if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
    return
  end
  if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
    return
  end
  self.view:DefaultSelectLoginTypeBtn(self.view.QQLoginBtnSelectIcon)
  local isInGame = 0
  if not getglobal("LoginScreenFrame"):IsShown() then
    isInGame = 1
  end
  GetInst("QQWeChatLoginManager"):SetLoginQQWeChatSdkUserData("qq", "Login", isInGame)
  if GetClientInfo():isPC() then
    local param = {
      method = "login",
      type = "qq",
      op = 0,
      source_open = g_open_accountmanagerui_source
    }
    print("=====LoginUICtrl:QQLogin_OnClick====", param)
    GetInst("UIManager"):Open("QQWeChatLoginPC", param)
  else
    SdkManager:sdkLogin(1)
  end
end

function LoginUICtrl:FaceBookLogin_OnClick()
  print("===FaceBookLogin_OnClick===")
  self.view:DefaultSelectLoginTypeBtn(self.view.FaceBookLoginBtnSelectIcon)
  NewLoginSystem_OverseaFaceBookLogin()
end

function LoginUICtrl:CloseBtnClicked()
  standReportEvent("45", "ACCOUNT_LOGIN_POPUP", "Close", "click")
  GetInst("UIManager"):Close(self.define.uiName)
  ClearReturnEvent()
end

function LoginUICtrl:ReturnBtn_OnClick()
  standReportEvent("45", "ACCOUNT_LOGIN_POPUP", "Return", "click")
  GetInst("UIManager"):Close(self.define.uiName)
  PopEventHandle()
end

function LoginUICtrl:SetUinDefaultText()
  local uinStr = ""
  local param = self.model:GetIncomingParam()
  if param and param.selType and param.selType.uin and param.selType.uin > 0 then
    uinStr = tostring(param.selType.uin)
  end
  self.view:SetMiniEditText(uinStr)
end

local BeforePlayer
Not_Active_Value = 0
Active_Value = 300
Very_Active_Value = 600
RequestCoolDown = 0
LoginRequestCoolDown = 0
ResetRequestCoolDown = 0
ResetRequestCoolDown_Email = 0
RequestLodinCoolDown = 0
OpenId = 0
BindingType = -1
DisEnableEdit = false
BindingOrUnbound = 0
PCBindedResult = {platform = "", bindingOrUnBind = false}

function AccountLoginFrameCloseBtn_OnClick()
  local content = getglobal("SecuritySettingContent")
  if content:IsShown() then
    content:Hide()
  end
  local list = {
    "AccountLoginFrameLoginContentQ1List",
    "AccountLoginFrameLoginContentQ1ListBkg",
    "AccountLoginFrameLoginContentDropDownBkg"
  }
  for i = 1, #list do
    if getglobal(list[i]):IsShown() then
      if i == 3 then
        DropDown_OnClick()
      else
        getglobal(list[i]):Hide()
      end
    end
  end
  getglobal("AccountLoginFrame"):Hide()
  GetInst("UIManager"):Close("QQWeChatLoginPC")
end

function AccountLoginFrameActivateBtn_OnClick()
  if AccountManager:isBindAccount() then
    getglobal("ActiveTipsFrame"):Show()
  else
    if GetChannelConfig():getVersionParamInt("AccEncode", 1) ~= 1 then
      ShowGameTips(GetS(779), 3)
      return
    end
    AccountLoginFrameCloseBtn_OnClick()
    NewAccountHelper:IntergateSetAccountLoginFrame({
      setType = NewAccountHelper.PASSWORD_SET
    })
  end
end

function AccountLoginFrameChangePasswordBtn_OnClick()
  if GetChannelConfig():getVersionParamInt("AccEncode", 1) ~= 1 then
    ShowGameTips(GetS(779), 3)
    return
  end
  local hasBindedPhone = AccountManager:hasBindedPhone()
  local hasBindedEmail = AccountManager:hasBindedEmail()
  if (IsOverseasVer() or isAbroadEvn()) and 1 ~= hasBindedEmail then
    ShowGameTipsWithoutFilter(GetS(32113))
    AccountSecuritySettingsBtn_OnClick()
    return
  elseif 1 ~= hasBindedPhone and 1 ~= hasBindedEmail then
    ShowGameTipsWithoutFilter(GetS(32113))
    AccountSecuritySettingsBtn_OnClick()
    return
  end
  if 1 == hasBindedPhone and not IsOverseasVer() and not isAbroadEvn() then
    DisEnableEdit = true
    AccountLoginFrameResetPW_OnClick()
  elseif 1 == hasBindedEmail then
    DisEnableEdit = true
    AccountLoginFrameEmailResetPW_OnClick()
  end
end

function AccountLoginFrame_OnLoad()
  AccountLoginFrame_AddGameEvent()
  if GetChannelConfig():getVersionParamInt("SecurityBinding", 1) ~= 1 then
    getglobal("AccountSecuritySettingsBtn"):Hide()
  end
  if GetClientInfo():GetAppId() == 2 then
  end
  if GetClientInfo():GetAppId() == 999 or get_game_env() == 1 then
    getglobal("AccountLoginFrameLoginContentPasswordEdit"):setMaxChar(12)
    getglobal("ActivateAccountFramePasswordEdit"):setMaxChar(12)
    getglobal("ActivateAccountFrameRepeatPWEdit"):setMaxChar(12)
  else
    getglobal("ActivateAccountFrameRepeatPWEdit"):setMaxChar(12)
    getglobal("ActivateAccountFramePasswordEdit"):setMaxChar(12)
    getglobal("AccountLoginFrameLoginContentPasswordEdit"):setMaxChar(12)
  end
  if GetClientInfo():GetAppId() == 3 or GetClientInfo():GetAppId() == 34 then
    getglobal("AccountLoginFrameLoginContentPasswordTitle"):SetText(GetS(1085))
  else
    getglobal("AccountLoginFrameLoginContentPasswordTitle"):SetText(GetS(3073))
  end
  local list = "AccountLoginFrameLoginContentQ1List"
  local listBkg = "AccountLoginFrameLoginContentQ1ListBkg"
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
    getglobal(list .. "Question" .. i):SetPoint("top", "AccountLoginFrameLoginContentQ1List", "top", 0, base + (i - 1) * 51)
    getglobal(list .. "Question" .. i .. "Content"):SetText(QuestionList[i])
  end
  getglobal(listBkg):SetHeight(348)
  getglobal(list .. "Question1Line"):Hide()
  GetIWorldConfig():setGameData("LoginMethod", 0)
end

function HideAccountRelevantFrame()
  local t = {
    "HomeChestFrame",
    "CreateWorldFrame",
    "AdvancedSetFrame",
    "ChooseModsFrame",
    "CreateWorldRuleFrame",
    "MiniWorksFrame",
    "MultiplayerLobbyFrame",
    "MyModsFrame",
    "MyModsEditorFrame",
    "RoomFrame",
    "CreateRoomFrame",
    "PlayerCenterFrame"
  }
  for i = 1, #t do
    local frame = getglobal(t[i])
    if frame and frame:IsShown() then
      frame:Hide()
    end
  end
  if GetInst("SingleEditorFrameManager"):IsShown() then
    GetInst("SingleEditorFrameManager"):CloseUI()
  end
end

function AccountLoginFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.SetAccountResult, function(context)
    NewEventBridgeOldEvent(GameEventType.SetAccountResult, context)
    arg1 = GameEventType.SetAccountResult
    threadpool:work(function()
      AccountLoginFrame_OnEvent()
    end)
  end)
  SubscribeGameEvent(nil, GameEventType.SyncWorldList, function(context)
  end)
end

function AccountLoginFrame_OnEvent()
  MiniLog("AccountLoginFrame_OnEvent universe")
  if arg1 == "GIE_SETACCOUNT_RESULT" then
    MiniLog("AccountLoginFrame_OnEvent GIE_SETACCOUNT_RESULT")
    if getglobal("LoadLoopFrame"):IsShown() then
      ShowLoadLoopFrame(false)
    end
    local ge = GameEventQue:getCurEvent()
    local result = ge.body.setAccount.result
    local text = ""
    MiniLog("AccountLoginFrame_OnEvent result=", result, gDebugTraceback())
    if result == 0 then
      if LoginForceRealNameIns then
        LoginForceRealNameIns:CheckRealNameSuccess(false)
      end
      isInMainGame = true
      BindingOrUnbound = 0
      PCBindedResult = {platform = "", bindingOrUnBind = false}
      ns_data.my_creator_level = -1
      loadDeveloperInfo()
      if GetInst("UserTaskInterface") then
        GetInst("UserTaskInterface"):UserTaskReFresh()
      end
      LoadBattlePassBasicConf(true)
      GetInst("BPMissionCfg"):SetNewLoginAccount(true)
      ShopReset()
      ResourceReset()
      GetInst("MembersSysMgr"):Init()
      GetInst("ChatBubbleMgr"):Init()
      GetInst("BroadcastMgr"):Init()
      GetInst("MessageCenterDataMgr"):Init()
      if GetInst("songBookDataManager") then
        GetInst("songBookDataManager"):Init()
      end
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
      GetInst("jumpMgr"):Reset()
      GetInst("UIManager"):Close("StrongPopup")
      print("hanwo>>\230\150\176\230\137\139\229\188\149\229\175\188 \230\149\176\230\141\174\230\155\180\230\150\1764")
      if getglobal("MiniLobbyFrame") and getglobal("MiniLobbyFrame"):IsShown() and GetInst("MiniUIGuideMgr"):IsSwitchAccountStatus() then
        GetInst("MiniUIGuideMgr"):SetSwitchAccountStatus(false)
        CheckGuideExecute()
      end
      if activity_home_patService then
        activity_home_patService:OnSwitchAccount()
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
      mapservice.selfMapInfoList = {}
      if IsLobbyShown() then
        if GetInst("UIManager"):GetCtrl("lobbyMapArchiveList") then
          GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):CloseBtnClicked()
        end
        UpdateArchive()
        SetDefaultArchiveBtn()
        SetLobbyFrameHeadInfo()
        SetLobbyFrameModelView()
      else
        MiniLog("reset head_frame_read_cache 0:")
        ns_playercenter.head_frame_read_cache = 0
        HideAccountRelevantFrame()
        if check_apiid_ver_conditions(ns_version.back_conf, false) then
          GetInst("ComeBackSysConfig"):SetSwitchAccountStatus(true)
        end
        if LoginService and LoginService:UseLoginV2() then
        elseif not ClientCurGame:isInGame() then
          local nickName = AccountManager:getNickName()
          if string.len(nickName) ~= 0 then
            ShowMiniLobby(true)
          end
        end
        local miniCenterCtr = GetInst("UIManager"):GetCtrl("MiniCenter")
        if miniCenterCtr then
          miniCenterCtr:UpdatePlayerModel()
        end
        local miniContentCtrl = GetInst("UIManager"):GetCtrl("MiniContent")
        if miniContentCtrl then
          miniContentCtrl:UpdatePlayerModel()
        end
      end
      if _G.IsEnableNewAccountSystem and IsEnableNewAccountSystem() then
        if _G.IsUIFrameShown and IsUIFrameShown("AccountManage") then
          GetInst("UIManager"):Close("AccountManage")
        end
        if LoginService:UseLoginV2() then
          GetInst("MiniUIManager"):CloseUI("MiniUIAccountAutoGen")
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
        if GetClientInfo():getApiId() == 15 then
          local coinNum = AccountManager:getAccountData():getMiniCoin()
          SdkManager:setSdkRoleInfo(nickName, "enterServer", uin, coinNum)
        end
      end
      AccountBtnUpdate()
      if GetClientInfo():getApiId() == 2 then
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
      GetInst("UIEditorModelManager"):initData()
      AttentionConnoisseruOnSwitchAccount()
      if IsShouQChannel(GetClientInfo():getApiId()) then
        BindOpenId(OpenId)
      end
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
      WWW_get_building_bag_unlock_info(true)
      local roomlist = {}
      CSCollectRoom:ResetList(roomlist, true)
      CSCollectRoom:GetCollectRoomIdList(true)
      SwitchAccountHandle()
      MiniWorksSwitchAccountHandel()
      GetInst("MusicAdventurePlayer"):changeAccount()
      pcall(function()
        SignInSwitchAccount()
      end)
      SetPEGuidanceHappened(false)
      if GetIWorldConfig():hasGameData("FirstOpenModsFrame") then
        GetIWorldConfig():setGameData("FirstOpenModsFrame", 0)
      end
      WWWGetArchiveList()
      WWW_firstrecharge_Status()
      if GetInst("UIManager"):GetCtrl("KuaiShouBindMessageBox") then
        GetInst("UIManager"):DelCtrl("KuaiShouBindMessageBox")
      end
      GetInst("ShopPaintDataManager"):RequestOwnedInfo(true)
      GetInst("ShopDataManager"):CleanTreasureSkinData()
      if GetInst("countryTreasureDataMgr") then
        GetInst("countryTreasureDataMgr"):Reset()
      end
      if AreaFlagMgr then
        g_isSelfShowCountry = nil
        AreaFlagMgr:SetMineCountrySwitch()
      end
      local ctrl = GetMainV2LobbyCtrl()
      if ctrl and ctrl.activityBarCtrl then
        ctrl.activityBarCtrl:onUpdateEmailBinding()
        ctrl.activityBarCtrl:onUpdateMatch()
        ctrl.activityBarCtrl:onUpdateBP()
        ctrl.activityBarCtrl:updateActivity()
      end
      ns_sift.pop_advert_data = nil
      CanViewNoticeService:ReqNoticeInfo()
      CanViewMarketActivityMgr:OnSwitchAccount()
      GetInst("eventMgr"):dispatch(EnumGameEvent.MiniLobby_On_Switch_Account)
      RoomFrameLeftBtn_OnClick_Last_id = nil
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
    elseif result == 100 then
      AccountLoginFrame_OnEvent_logoutClearData()
      GetInst("MessageCenterDataMgr"):Init()
      return
    elseif result == 999 then
      local uin = AccountManager:getUin()
      local nickName = AccountManager:getNickName()
      if 1 < uin then
        GetClientInfo():setAccount(uin, nickName)
        if GetClientInfo():getApiId() == 15 then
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
    if LoginManager:IsSupportMergeSDK() then
      local merge_service = LoginManager:GetMergeService()
      if merge_service and merge_service:GetSwitchAccountFlag() then
        DebugMergePrint("AccountLoginFrame_OnEvent  \229\183\178\231\187\143\229\136\135\229\135\186\229\142\187\228\186\134 text=", text)
        return
      end
    end
    if result ~= 99 and result ~= 999 then
      ShowGameTips(text, 3)
    end
    AccountManager:resetConfigPulled()
    AccountGameModeClass:ResetGameMode()
    AccountGameModeClass:VisitorModeShowAuth()
    ClearAllDlgAndReturnEvent()
    if NewAccountHelper then
      NewAccountHelper:ClearDlgOrder()
    end
    if QueryRoomServerIndexFromServer then
      QueryRoomServerIndexFromServer()
    end
  elseif arg1 == "GE_SYNC_WORLD_LIST" then
  end
end

function AccountLoginFrame_OnShow()
  g_open_accountmanagerui_source = 0
  if IsUIFrameShown("LoginScreenFrame") then
    g_open_accountmanagerui_source = 3
  else
    g_open_accountmanagerui_source = 1
  end
  getglobal("AccountLoginFrameMini"):SetText(GetMyUin())
  local activateBtn = getglobal("AccountLoginFrameActivateBtn")
  local changePasswordBtn = getglobal("AccountLoginFrameChangePasswordBtn")
  local normal = getglobal("AccountLoginFrameActivateBtnNormal")
  local activateBtnText = getglobal("AccountLoginFrameActivateBtnText")
  if AccountManager:isBindAccount() then
    activateBtn:Hide()
    changePasswordBtn:Show()
  else
    changePasswordBtn:Hide()
    activateBtn:Show()
    if GetClientInfo():GetAppId() == 3 or GetClientInfo():GetAppId() == 34 then
      activateBtnText:SetText(GetS(1080))
    else
      activateBtnText:SetText(GetS(3071))
    end
  end
  getglobal("AccountLoginFrameLoginContent"):Hide()
  SetArchiveDealMsg(false)
  getglobal("AccountLoginFrameTipsTxt"):SetText(GetS(32112), 73, 70, 63)
  LoginScreenFrameSetSwitchUserFrame()
  if HasUIFrame("IdentityNameAuth") and getglobal("IdentityNameAuth"):IsShown() then
    UIFrameMgr:BringFrameAboveFrame("AccountLoginFrame", "IdentityNameAuth")
  end
end

function AccountLoginFrame_OnHide()
  local content = getglobal("AccountLoginFrameLoginContent")
  local miniEdit = getglobal(content:GetName() .. "MiniEdit")
  local passwordEdit = getglobal(content:GetName() .. "PasswordEdit")
  local MiniOrEmailEdit = getglobal("AccountLoginFrameLoginContentMiniOrEmailEdit")
  local answer = getglobal("AccountLoginFrameLoginContentStrAnswer")
  local question = getglobal("AccountLoginFrameLoginContentQ1Content")
  question:SetTextColor(185, 185, 185)
  question:SetText(GetS(9016))
  answer:Clear()
  miniEdit:Clear()
  passwordEdit:Clear()
  content:Hide()
  MiniOrEmailEdit:Clear()
  SetArchiveDealMsg(true)
  g_open_accountmanagerui_source = 0
  g_from_activity_ui_open_account_manager_ui = 0
end

function AccountLoginFrameMiniEdit_OnEnterPressed()
  SetCurEditBox("AccountLoginFrameLoginContentPasswordEdit")
end

function AccountLoginFrameMiniEdit_OnTabPressed()
  SetCurEditBox("AccountLoginFrameLoginContentPasswordEdit")
end

function AccountLoginFramePasswordEdit_OnEnterPressed()
  AccountLoginFrameLoginBtn_OnClick()
end

function AccountLoginFrameResetPW_OnClick()
  getglobal("AccountLoginFrame"):Hide()
  ShowPhoneValidateFrame(2)
end

function AccountLoginFrameEmailResetPW_OnClick()
  getglobal("AccountLoginFrame"):Hide()
  ShowEmailValidateFrame(3)
end

function AccountLoginFrameChTo4399_OnClick()
  TP4399LoginType = 3
  SdkManager:sdkSwitch()
  getglobal("AccountLoginFrame"):Hide()
end

function AccountLoginFramePasswordEdit_OnTabPressed()
  SetCurEditBox("AccountLoginFrameLoginContentMiniEdit")
end

function AccountLoginFrameLoginBtn_OnClick()
  DestructFacebookAccountInfo()
  local content = getglobal("AccountLoginFrameLoginContent")
  local passwordEdit = getglobal(content:GetName() .. "PasswordEdit")
  
  local function checkHistoryInside(uin)
    if not uin then
      return false
    end
    local accountHistories = AccountManager:get_account_history_list()
    if not accountHistories or #accountHistories <= 0 then
      return false
    end
    local length = #accountHistories
    uin = tonumber(uin)
    for i = 1, length do
      if uin == accountHistories[i].Uin then
        return true
      end
    end
    return false
  end
  
  local password = passwordEdit:GetText()
  if passwordEdit.IsCoderEditMethod and passwordEdit:IsCoderEditMethod() then
    password = passwordEdit:GetPassWord()
  end
  local question = getglobal("AccountLoginFrameLoginContentQ1Content"):GetText()
  local answerEdit = getglobal("AccountLoginFrameLoginContentStrAnswer")
  local answer = answerEdit:GetText()
  if answerEdit.IsCoderEditMethod and answerEdit:IsCoderEditMethod() then
    answer = answerEdit:GetPassWord()
  end
  if GetClientInfo():GetAppId() < 300 then
    local miniEdit = getglobal(content:GetName() .. "MiniEdit")
    local mini = miniEdit:GetText()
    if mini == "" then
      ShowGameTips(GetS(3104), 3)
      return
    end
    if GetIWorldConfig():getGameData("LoginMethod") == 0 then
      if password == "" then
        ShowGameTips(GetS(3105), 3)
        return
      elseif password == "0" and checkHistoryInside(mini) == false then
        ShowGameTips(GetS(9035))
        return
      end
    else
      if question == "" then
        ShowGameTips(GetS(9016), 3)
        return
      end
      if answer == "" then
        ShowGameTips(GetS(9017), 3)
        return
      end
    end
  else
    local miniOrEmailEdit = getglobal(content:GetName() .. "MiniOrEmailEdit")
    local miniOrEmail = miniOrEmailEdit:GetText()
    if not CheckMinihaoValid(miniOrEmail) and not CheckEmailValid(miniOrEmail) then
      ShowGameTips(GetS(6561), 3)
      return
    end
    if GetIWorldConfig():getGameData("LoginMethod") == 0 then
      if password == "" then
        ShowGameTips(GetS(3105), 3)
        return
      elseif password == "0" and checkHistoryInside(miniOrEmail) == false then
        ShowGameTips(GetS(9035))
        return
      end
    else
      if question == "" then
        ShowGameTips(GetS(9016), 3)
        return
      end
      if answer == "" then
        ShowGameTips(GetS(9017), 3)
        return
      end
    end
  end
  MessageBox(7, GetS(218))
  getglobal("MessageBoxFrame"):SetClientString("\229\136\135\230\141\162\229\184\144\229\143\183\228\186\140\231\186\167\231\161\174\229\174\154")
end

function questionID_switch(question)
  local switch = {}
  local questionID = 0
  local env_ = get_game_env()
  if env_ == 10 then
    switch = {
      [GetS(9028)] = function()
        questionID = 9028
      end,
      [GetS(9029)] = function()
        questionID = 9029
      end,
      [GetS(9030)] = function()
        questionID = 9030
      end,
      [GetS(9031)] = function()
        questionID = 9031
      end,
      [GetS(9032)] = function()
        questionID = 9032
      end,
      [GetS(9033)] = function()
        questionID = 9033
      end
    }
  else
    switch = {
      [GetS(9018)] = function()
        questionID = 9018
      end,
      [GetS(9019)] = function()
        questionID = 9019
      end,
      [GetS(9020)] = function()
        questionID = 9020
      end,
      [GetS(9021)] = function()
        questionID = 9021
      end,
      [GetS(9022)] = function()
        questionID = 9022
      end,
      [GetS(9023)] = function()
        questionID = 9023
      end
    }
  end
  local question_switch = switch[question]
  if question_switch then
    question_switch()
  end
  return questionID
end

function LoginAccount()
  local content = getglobal("AccountLoginFrameLoginContent")
  local passwordEdit = getglobal(content:GetName() .. "PasswordEdit")
  local password = passwordEdit:GetText()
  if passwordEdit.IsCoderEditMethod and passwordEdit:IsCoderEditMethod() then
    password = passwordEdit:GetPassWord()
  end
  local question = getglobal("AccountLoginFrameLoginContentQ1Content"):GetText()
  local answerEdit = getglobal("AccountLoginFrameLoginContentStrAnswer")
  local answer = answerEdit:GetText()
  if answerEdit.IsCoderEditMethod and answerEdit:IsCoderEditMethod() then
    answer = answerEdit:GetPassWord()
  end
  local questionID = 0
  questionID = questionID_switch(question)
  if GetClientInfo():GetAppId() < 300 then
    local miniEdit = getglobal(content:GetName() .. "MiniEdit")
    local mini = miniEdit:GetText()
    if GetIWorldConfig():getGameData("LoginMethod") == 0 then
      RequestLoginAccount(mini, password, "")
    else
      RequestLoginAccount1(mini, questionID, answer, "")
    end
  else
    local miniOrEmailEdit = getglobal(content:GetName() .. "MiniOrEmailEdit")
    local miniOrEmail = miniOrEmailEdit:GetText()
    if GetIWorldConfig():getGameData("LoginMethod") == 0 then
      RequestLoginAccount(miniOrEmail, password, "")
    else
      RequestLoginAccount1(miniOrEmail, questionID, answer, "")
    end
  end
end

function RequestLoginAccount1(mini, questionID, answer, code)
  if questionID == 0 then
    MiniLog("questionID:" .. questionID)
    return
  end
  MiniLog("RequestLoginAccount1:")
  BeforePlayer = GetPlayer2Model()
  if CheckMinihaoValid(mini) then
    mini = getLongUin(mini)
  end
  if AccountManager.question_login and AccountManager:requestEnterGame2New() then
    local result, errorcode = AccountManager:question_login(tonumber(mini), tostring(questionID), tostring(answer))
    MiniLog("eddor:", errorcode)
    ShowLoadLoopFrame(false)
    if errorcode and errorcode == ErrorCode.OK then
      if gFunc_reportServerSingleMode then
        gFunc_reportServerSingleMode(false)
      end
      MiniLog("reportFirebaseAnalytic login_success")
      local params = {}
      params.login_from = "setting_page"
      params.location = "switch_account"
      local json = JSON:encode(params)
      StatisticsTools:reportFirebaseAnalytic("login_success", json)
      AccountManager:enterGame2New()
      AccountManager:accountDirty()
      getglobal("LoginScreenFrame"):Hide()
    elseif errorcode then
      if t_ErrorCodeToString and t_ErrorCodeToString[errorcode] then
        ShowGameTips(GetS(t_ErrorCodeToString[errorcode]), 3)
      else
        ShowGameTips(GetS(3271), 3)
      end
    end
    if not result then
      MiniLog("RequestLoginAccount:result = false")
      if errorcode and errorcode == ErrorCode.QUESTION_NOT_MATCH and ShowSwitchEnvAndMailFrame then
        ShowSwitchEnvAndMailFrame(1)
        ShowGameTips(GetS(3115))
      end
      if errorcode and errorcode == ErrorCode.ACCOUNT_UIN_NOT_EXIST and ShowSwitchEnvAndMailFrame then
        ShowSwitchEnvAndMailFrame(2)
      end
      if errorcode and errorcode == ErrorCode.ACCOUNT_DB_NOT_FOUND and ShowSwitchEnvAndMailFrame then
        ShowSwitchEnvAndMailFrame(2)
      end
    end
    ShowLoadLoopFrame(false)
  end
  if errorcode then
    MiniLog("RequestLoginAccount1:errorcode = " .. errorcode)
  end
end

function RequestLoginAccount(mini, password, code)
  MiniLog("RequestLoginAccount:")
  BeforePlayer = GetPlayer2Model()
  ShowLoadLoopFrame(true, "file:account -- func:RequestLoginAccount")
  if CheckMinihaoValid(mini) then
    mini = getLongUin(mini)
  end
  local accountStartLoginTime = os.time()
  standReportEvent("10000", "tech_login_page", "", "login_active", {
    standby1 = {
      login_type = 2,
      ping = AccountManager:getSelfPing()
    }
  })
  if AccountManager:requestEnterGame2New() then
    local result, errorcode = AccountManager:setAccountPasswd(mini, password, code)
    MiniLog("RequestLoginAccount:1111")
    if errorcode and errorcode == ErrorCode.OK then
      if CoroutineLoadRecommend then
        CoroutineLoadRecommend()
      end
      MiniLog("reportFirebaseAnalytic login_success")
      local params = {}
      params.login_from = "setting_page"
      params.location = "switch_account"
      local json = JSON:encode(params)
      StatisticsTools:reportFirebaseAnalytic("login_success", json)
      AccountManager:enterGame2New()
      AccountManager:accountDirty()
      getglobal("LoginScreenFrame"):Hide()
      local loginDuration = os.time() - accountStartLoginTime
      standReportEvent("10000", "tech_login_page", "", "login_success", {
        standby1 = {
          sec_dur = loginDuration,
          login_type = 2,
          login_account_type = 1,
          ping = AccountManager:getSelfPing()
        }
      })
      ReportEventToAppsFlyerEx("10000", "tech_login_page", "", "login_success", nil, true)
      if gFunc_reportServerSingleMode then
        gFunc_reportServerSingleMode(false)
      end
    end
    if not result then
      MiniLog("RequestLoginAccount:result = false")
      ShowLoadLoopFrame(false)
      if errorcode and errorcode == ErrorCode.ACCOUNT_PASSWD_NOT_OK and ShowSwitchEnvAndMailFrame then
        ShowSwitchEnvAndMailFrame(1)
      end
      if errorcode and errorcode == ErrorCode.ACCOUNT_UIN_NOT_EXIST and ShowSwitchEnvAndMailFrame then
        ShowSwitchEnvAndMailFrame(2)
      end
      local loginDuration = os.time() - accountStartLoginTime
      standReportEvent("10000", "tech_login_page", "", "login_failed", {
        standby1 = {
          sec_dur = loginDuration,
          login_type = 2,
          login_account_type = 1,
          fail_msg = errorcode
        }
      })
    end
  end
end

local m_AccountPassword = 0
local m_AccountStrQuestion1 = ""
local m_AccountStrQuestion2 = ""
local m_AccountStrAnswer1 = ""
local m_AccountStrAnswer2 = ""

function SavePassword2File(uin, bindNickName)
  Log("SavePassword2File: m_AccountPassword = " .. m_AccountPassword)
  local uin = uin or GetMyUin()
  local nickName = bindNickName or AccountManager:getNickName()
  local digital_pw = GetS(3073)
  local str_q1 = GetS(9027) .. "1"
  local str_q2 = GetS(9027) .. "2"
  local str_a = GetS(9026)
  if GetClientInfo():isPC() then
    Log("111")
    local prefix = GetClientInfo():GetPCDesktopDir()
    if prefix then
      local fileName = "MiniPassword"
      local title = nickName .. GetS(9167)
      local path = prefix .. "/" .. fileName .. ".txt"
      local content = title .. "\n" .. GetS(4484) .. ": " .. uin .. "\n" .. digital_pw .. ": " .. m_AccountPassword .. "\n" .. str_q1 .. ": " .. m_AccountStrQuestion1 .. "\n" .. str_a .. ": " .. m_AccountStrAnswer1 .. "\n" .. str_q2 .. ": " .. m_AccountStrQuestion2 .. "\n" .. str_a .. ": " .. m_AccountStrAnswer2
      Log("path = " .. path .. ", content = " .. content)
      local ff = io.open(path, "w+")
      if ff then
        Log("OK")
        ff:write(content)
        ff:close()
        MessageBox(4, GetS(9165))
      end
    end
    getglobal("ActivateAccountFrame"):Hide()
  else
    Log("222")
    if not IsIosPlatform() then
      Log("333")
      SetSnapshottypeValue(100)
      local title = nickName .. GetS(9167)
      local content = title .. "\n" .. GetS(4484) .. ": " .. uin .. "\n" .. digital_pw .. ": " .. m_AccountPassword .. "\n" .. str_q1 .. ": " .. m_AccountStrQuestion1 .. "\n" .. str_a .. ": " .. m_AccountStrAnswer1 .. "\n" .. str_q2 .. ": " .. m_AccountStrQuestion2 .. "\n" .. str_a .. ": " .. m_AccountStrAnswer2
      GetClientInfo():clickCopy(content)
      SnapshotForShare:requestSaveSnapshot(1)
    end
  end
end

local ActivateAccountType = 1
local ActivateAccountCode = ""

function ActivateAccountFrameCloseBtn_OnClick()
  local apiId = GetClientInfo():GetAppId()
  if (apiId == 110 or apiId == 112 or apiId == 113 or apiId == 114 or apiId == 115) and not AccountManager:isBindAccount() then
    getglobal("ActivateAccountFrameActivateBtn"):Disable()
    getglobal("ActivateAccountFrameActivateBtnNormal"):SetGray(true)
    getglobal("ActivateAccountFrameCloseBtn"):Hide()
    return
  end
  local list = {
    {
      "ActivateAccountFrameQ1List",
      "ActivateAccountFrameQ1ListBkg"
    },
    {
      "ActivateAccountFrameQ2List",
      "ActivateAccountFrameQ2ListBkg"
    },
    {
      "ActivateAccountFrameStrA1Bkg",
      "ActivateAccountFrameStrA1"
    },
    {
      "ActivateAccountFrameStrA2Bkg",
      "ActivateAccountFrameStrA2"
    }
  }
  for i = 1, #list do
    if getglobal(list[i][1]):IsShown() then
      getglobal(list[i][1]):Hide()
      getglobal(list[i][2]):Hide()
    end
  end
  getglobal("ActivateAccountFrame"):Hide()
end

function ActivateAccountFramePasswordTips_OnMouseDown()
  local tipsTem = getglobal("TipsTemplate")
  local tipsTemText = getglobal("TipsTemplateText")
  tipsTemText:SetText(GetS(32114))
  tipsTem:Show()
  tipsTem:SetPoint("topright", "ActivateAccountFramePasswordTitle", "bottomright", 0, 0)
end

function ActivateAccountFramePasswordTips_OnMouseUp()
  getglobal("TipsTemplate"):Hide()
end

function ActivateAccountFrameStrQ1Title_OnMouseDown()
  local tipsTem = getglobal("TipsTemplate")
  local tipsTemText = getglobal("TipsTemplateText")
  tipsTemText:SetText(GetS(32115))
  tipsTem:Show()
  tipsTem:SetPoint("topright", "ActivateAccountFrameStrQ1Title", "bottomright", 0, 0)
end

function ActivateAccountFrameStrQ1Title_OnMouseUp()
  getglobal("TipsTemplate"):Hide()
end

function ActivateAccountFrameQ2Title_OnMouseDown()
  local tipsTem = getglobal("TipsTemplate")
  local tipsTemText = getglobal("TipsTemplateText")
  tipsTemText:SetText(GetS(32115))
  tipsTem:Show()
  tipsTem:SetPoint("topright", "ActivateAccountFrameStrQ2Title", "bottomright", 0, 0)
end

function ActivateAccountFrameQ2Title_OnMouseUp()
  getglobal("TipsTemplate"):Hide()
end

function ActivateAccountFrameActivateBtn_OnClick()
  local netState = GetClientInfo():getNetworkState()
  if netState == 0 then
    ShowGameTips(GetS(161), 3)
    return
  end
  local edit = getglobal("ActivateAccountFramePasswordEdit")
  local password = edit:GetText()
  local havenum = false
  local haveyinwen = false
  local havefuhao = false
  local havecount = 0
  for i = 1, #password do
    local charcode = tonumber(string.byte(password, i, i))
    if 48 <= charcode and charcode <= 57 then
      havenum = true
    elseif 65 <= charcode and charcode <= 90 or 97 <= charcode and charcode <= 122 then
      haveyinwen = true
    elseif charcode ~= 32 and charcode < 127 then
      havefuhao = true
    else
      havecount = -5
      break
    end
  end
  if havenum then
    havecount = havecount + 1
  end
  if haveyinwen then
    havecount = havecount + 1
  end
  if havefuhao then
    havecount = havecount + 1
  end
  if havecount < 0 then
    ShowGameTips(GetS(32124))
    return
  end
  if password and (#password < 8 or 12 < #password or havecount < 2) then
    ShowGameTips(GetS(32111))
    return
  end
  m_AccountPassword = password
  local question1 = getglobal("ActivateAccountFrameQ1Content"):GetText()
  local question2 = getglobal("ActivateAccountFrameQ2Content"):GetText()
  local answer1 = getglobal("ActivateAccountFrameStrA1"):GetText()
  local answer2 = getglobal("ActivateAccountFrameStrA2"):GetText()
  m_AccountStrQuestion1 = question1
  m_AccountStrQuestion2 = question2
  m_AccountStrAnswer1 = answer1
  m_AccountStrAnswer2 = answer2
  local question1ID = 0
  local question2ID = 0
  question1ID = questionID_switch(question1)
  question2ID = questionID_switch(question2)
  local uin = tonumber(getglobal("ActivateAccountFrameMini"):GetText())
  if ActivateAccountType == 1 then
    ActivateAccountCode = ""
  end
  uin = getLongUin(uin)
  local result, bindNickName
  if ActivateAccountType == 3 then
    if question1ID ~= 0 and question2ID ~= 0 then
      print("reset_passwd_by_email0")
      result, bindNickName = AccountManager:reset_passwd_by_email(uin, password, ActivateAccountCode, {
        {
          1,
          tostring(question1ID),
          tostring(answer1)
        },
        {
          2,
          tostring(question2ID),
          tostring(answer2)
        }
      })
    else
      result, bindNickName = AccountManager:reset_passwd_by_email(uin, password, ActivateAccountCode)
    end
  elseif ActivateAccountType == 2 then
    if question1ID ~= 0 and question2ID ~= 0 then
      result, bindNickName = AccountManager:bindAccount(uin, password, ActivateAccountCode, {
        {
          1,
          tostring(question1ID),
          tostring(answer1)
        },
        {
          2,
          tostring(question2ID),
          tostring(answer2)
        }
      })
    else
      result, bindNickName = AccountManager:bindAccount(uin, password, ActivateAccountCode)
    end
  elseif AccountManager.auth_set and question1ID ~= 0 and question2ID ~= 0 then
    result = AccountManager:auth_set({
      {0, password},
      {
        1,
        tostring(question1ID),
        tostring(answer1)
      },
      {
        2,
        tostring(question2ID),
        tostring(answer2)
      }
    })
    Log("q1" .. question1ID .. "   " .. question2ID)
    getglobal("LobbyFrameAccountBtn"):Hide()
  end
  local text = ""
  if result == -1 then
    return
  elseif result == 0 then
    text = GetS(3103)
  elseif result == 1 then
    text = GetS(3107)
  elseif result == 2 then
    text = GetS(3108)
  elseif result == 3 then
    text = GetS(3109)
  elseif result == 4 then
    text = GetS(3110)
  elseif result == 5 then
    text = GetS(3111)
  elseif result == 6 then
    text = GetS(3112)
  elseif result == 7 then
    text = GetS(3113)
  elseif GetClientInfo():GetAppId() == 110 and AccountManager:isBindAccount() then
    text = GetS(3103)
    getglobal("ActivateAccountFrame"):Hide()
  end
  ShowGameTips(text, 3)
  if 0 == result then
    if GetClientInfo():isPC() then
      getglobal("ActivateAccountFrame"):Hide()
      print(" reset  passwd ok  111")
      
      local function callback(btnName)
        if btnName == "right" then
          SavePassword2File(uin, bindNickName)
          if uin ~= AccountManager:getUin() then
            ShowGameTipsWithoutFilter(GetS(32128))
          end
          local save_profile_dir = GetClientInfo():getDataDir() .. "data/account"
          if save_profile_dir then
            local fileName = "micro_account"
            local content = uin .. "\n"
            local path = save_profile_dir .. "/" .. fileName .. ".txt"
            Log("path = " .. path .. ", content = " .. content)
            local mf = io.open(path, "a")
            if mf then
              Log("----OK----")
              mf:write(content)
              mf:close()
            end
          end
        else
          getglobal("ActivateAccountFrame"):Hide()
          getglobal("MessageBoxFrame"):Hide()
        end
      end
      
      MessageBox(24, GetS(9163), callback)
    else
      print(" reset  passwd ok 222")
      if not IsIosPlatform() then
        if not MINIW__CheckHasPermission(DevicePermission_WriteExternalStorage) then
          MessageBox(24, GetS(9164))
        else
          MessageBox(24, GetS(50213))
        end
        getglobal("MessageBoxFrame"):SetClientString("\228\191\157\229\173\152\229\175\134\231\160\129\229\136\176\230\156\172\229\156\176")
      end
    end
  end
  ShowPhtoneBindingAwardFrame()
end

function ActivateAccountFramePasswordEdit_OnFocusLost()
  local edit1 = getglobal("ActivateAccountFramePasswordEdit")
  local edit2 = getglobal("ActivateAccountFrameRepeatPWEdit")
  local password1 = edit1:GetText()
  local password2 = edit2:GetText()
  local passRult = getglobal("ActivateAccountFramePasswordRult")
  local index, textID = CheckPasswordStandard(password1)
  passRult:SetText(GetS(textID))
  CheckActivatePassWord(password1, password2)
end

function CheckPasswordStandardV2(password)
  local havenum, haveletter, havefuhao, havespecail
  local letterTypeNum = 0
  for i = 1, #password do
    local charcode = tonumber(string.byte(password, i, i))
    if 48 <= charcode and charcode <= 57 then
      havenum = true
    elseif 65 <= charcode and charcode <= 90 then
      haveletter = true
    elseif 97 <= charcode and charcode <= 122 then
      haveletter = true
    elseif charcode ~= 32 and charcode < 127 then
      havefuhao = true
    else
      letterTypeNum = -5
    end
  end
  if havenum then
    letterTypeNum = letterTypeNum + 1
  end
  if haveletter then
    letterTypeNum = letterTypeNum + 1
  end
  if havefuhao then
    letterTypeNum = letterTypeNum + 1
  end
  if 2 <= letterTypeNum then
    if haveletter and havenum then
      return false, ""
    else
      return true, GetS(1000104)
    end
  else
    return true, GetS(1000104)
  end
end

function CheckPasswordStandard(password)
  local havenum = false
  local haveyinwenb = false
  local haveyinwend = false
  local havefuhao = false
  local havecount = 0
  for i = 1, #password do
    local charcode = tonumber(string.byte(password, i, i))
    if 48 <= charcode and charcode <= 57 then
      havenum = true
    elseif 65 <= charcode and charcode <= 90 then
      haveyinwenb = true
    elseif 97 <= charcode and charcode <= 122 then
      haveyinwend = true
    elseif charcode ~= 32 and charcode < 127 then
      havefuhao = true
    else
      havecount = -5
      break
    end
  end
  if havenum then
    havecount = havecount + 1
  end
  if haveyinwenb then
    havecount = havecount + 1
  end
  if haveyinwend then
    havecount = havecount + 1
  end
  if havefuhao then
    havecount = havecount + 1
  end
  if #password <= 0 then
    return 1, 32116
  end
  if havecount < 3 and haveyinwenb and haveyinwend or havecount < 2 then
    return 2, 32117
  end
  if #password < 8 then
    return 3, 32117
  end
  if LoginService:UseLoginV2() then
    if password and 8 <= #password and #password <= 16 and 2 <= havecount then
      if havecount == 2 then
        return 0, 32118
      else
        return 0, 32119
      end
    else
      return 1, 32117
    end
  elseif password and 8 <= #password and #password <= 12 and 2 <= havecount then
    if havecount == 2 then
      return 0, 32118
    else
      return 0, 32119
    end
  end
end

function ActivateAccountFrameRepeatPWEdit_OnFocusLost()
  local edit1 = getglobal("ActivateAccountFramePasswordEdit")
  local edit2 = getglobal("ActivateAccountFrameRepeatPWEdit")
  local password1 = edit1:GetText()
  local password2 = edit2:GetText()
  CheckActivatePassWord(password1, password2)
end

function ActivateAccountFramePasswordEdit_OnEnterPressed()
  SetCurEditBox("ActivateAccountFrameRepeatPWEdit")
end

function ActivateAccountFramePasswordEdit_OnTabPressed()
  SetCurEditBox("ActivateAccountFrameRepeatPWEdit")
end

function ActivateAccountFramePasswordEdit_OnUpdate()
  if getglobal("ActivateAccountFramePasswordEdit"):GetText() ~= "" then
    getglobal("ActivateAccountFrameRepeatPWEdit"):Show()
    getglobal("ActivateAccountFrameRepeatPWEditBkg"):Show()
  else
    getglobal("ActivateAccountFrameRepeatPWEdit"):Hide()
    getglobal("ActivateAccountFrameRepeatPWEditBkg"):Hide()
  end
end

function ActivateAccountFrameRepeatPWEdit_OnEnterPressed()
end

function ActivateAccountFrameRepeatPWEdit_OnTabPressed()
  SetCurEditBox("ActivateAccountFrameStrA1")
end

function ActivateAccountFrameRepeatPWEdit_OnHide(...)
  getglobal("ActivateAccountFrameRepeatPWEdit"):Clear()
  getglobal("ActivateAccountFrameTips2"):Hide()
end

function ActivateAccountFrameRepeatPWEdit_OnFinishChar()
  local edit1 = getglobal("ActivateAccountFramePasswordEdit")
  local edit2 = getglobal("ActivateAccountFrameRepeatPWEdit")
  local password1 = edit1:GetText()
  local password2 = edit2:GetText()
  CheckActivatePassWord(password1, password2)
end

function CheckActivatePassWord(password1, password2)
  local tips = getglobal("ActivateAccountFrameTips2")
  local tips1 = getglobal("ActivateAccountFrameTips3")
  local tips2 = getglobal("ActivateAccountFrameTips4")
  local StrA1 = getglobal("ActivateAccountFrameStrA1"):GetText()
  local StrA2 = getglobal("ActivateAccountFrameStrA2"):GetText()
  local StrQ1 = getglobal("ActivateAccountFrameQ1Content"):GetText()
  local StrQ2 = getglobal("ActivateAccountFrameQ2Content"):GetText()
  tips1:Hide()
  tips2:Hide()
  if password1 ~= "" and password2 ~= "" and password1 == password2 and 8 <= #password1 then
    tips:Hide()
    if StrA1 ~= "" and StrA2 ~= "" and StrQ1 ~= GetS(9016) and StrQ2 ~= GetS(9016) and 8 <= #StrA1 and 8 <= #StrA2 then
      getglobal("ActivateAccountFrameActivateBtn"):Enable()
      getglobal("ActivateAccountFrameActivateBtnNormal"):SetGray(false)
    else
      getglobal("ActivateAccountFrameActivateBtn"):Disable()
      getglobal("ActivateAccountFrameActivateBtnNormal"):SetGray(true)
    end
  else
    getglobal("ActivateAccountFrameActivateBtn"):Disable()
    getglobal("ActivateAccountFrameActivateBtnNormal"):SetGray(true)
    if password2 ~= "" then
      tips:Show()
    else
      tips:Hide()
    end
    if password1 ~= "" and password2 ~= "" and password1 == password2 and #password1 < 8 then
      tips:SetText(GetS(32120))
    else
      tips:SetText(GetS(3102))
    end
  end
  if #StrA1 < 8 and getglobal("ActivateAccountFrameStrA1"):IsShown() then
    tips1:Show()
  end
  if #StrA2 < 8 and getglobal("ActivateAccountFrameStrA2"):IsShown() then
    tips2:Show()
  end
end

function ActivateAccountFrame_OnLoad()
  local apiId = GetClientInfo():GetAppId()
  if apiId == 3 or apiId == 34 then
    getglobal("ActivateAccountFrameTitleFrameTitle"):SetText(GetS(1080))
    getglobal("ActivateAccountFrameStrQ1Title"):SetText(GetS(1121) .. "1")
    getglobal("ActivateAccountFrameStrQ2Title"):SetText(GetS(1121) .. "2")
    getglobal("ActivateAccountFrameTitleFrameTips1"):SetText(GetS(1083))
    getglobal("ActivateAccountFrameTips2"):SetText(GetS(1086))
  else
    getglobal("ActivateAccountFrameTitleFrameTitle"):SetText(GetS(3071))
    getglobal("ActivateAccountFrameStrQ1Title"):SetText(GetS(9015) .. "1")
    getglobal("ActivateAccountFrameStrQ2Title"):SetText(GetS(9015) .. "2")
    getglobal("ActivateAccountFrameTitleFrameTips1"):SetText(GetS(3101))
    getglobal("ActivateAccountFrameTips2"):SetText(GetS(3102))
  end
  StrQuestionList_OnLoad(1)
  StrQuestionList_OnLoad(2)
end

function StrQuestionList_OnLoad(index)
  local list = "ActivateAccountFrameQ" .. index .. "ListQuestion"
  local listBkg = "ActivateAccountFrameQ" .. index .. "ListBkg"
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
    getglobal(list .. i):SetPoint("top", "ActivateAccountFrameQ" .. index .. "List", "top", 0, base + (i - 1) * 51)
    getglobal(list .. i .. "Content"):SetText(QuestionList[i])
    getglobal(list .. i):Show()
  end
  getglobal(listBkg):SetHeight(348)
  getglobal(list .. "1Line"):Hide()
  getglobal(list .. "2Line"):Show()
end

function ActivateAccountFrame_OnEvent()
end

function SetAccountLoginFrame(type, uin, code)
  ActivateAccountType = type
  local rich = getglobal("ActivateAccountFrameTips")
  local text = GetS(3078)
  local apiId = GetClientInfo():GetAppId()
  if apiId == 3 or apiId == 34 or apiId == 7 then
    text = GetS(1084)
  end
  rich:SetText(text, 61, 69, 70)
  rich:SetFontType(0)
  local miniFont = getglobal("ActivateAccountFrameMini")
  if ActivateAccountType == 1 then
    miniFont:SetText(GetMyUin())
  elseif ActivateAccountType == 2 then
    miniFont:SetText(uin)
    ActivateAccountCode = code
  elseif ActivateAccountType == 3 then
    miniFont:SetText(uin)
    ActivateAccountCode = code
  end
  getglobal("ActivateAccountFrameActivateBtn"):Disable()
  getglobal("ActivateAccountFrameActivateBtnNormal"):SetGray(true)
  getglobal("ActivateAccountFrameRepeatPWEdit"):Hide()
  getglobal("ActivateAccountFrameRepeatPWEditBkg"):Hide()
  getglobal("ActivateAccountFrameTips2"):Hide()
  SetArchiveDealMsg(false)
  if GetClientInfo():isPC() then
    SetCurEditBox("ActivateAccountFramePasswordEdit")
  end
  getglobal("ActivateAccountFrame"):Show()
end

function ActivateAccountFrame_OnShow()
  getglobal("ActivateAccountFramePasswordRult"):SetText(GetS(32116))
  getglobal("ActivateAccountFramePasswordTitle"):SetText("#L#c373631" .. GetS(3073))
  getglobal("ActivateAccountFrameStrQ1Title"):SetText("#L#c373631" .. GetS(9015) .. "1")
  getglobal("ActivateAccountFrameStrQ2Title"):SetText("#L#c373631" .. GetS(9015) .. "2")
  local apiId = GetClientInfo():GetAppId()
  if (apiId == 110 or apiId == 112 or apiId == 113 or apiId == 114 or apiId == 115) and not AccountManager:isBindAccount() then
    getglobal("ActivateAccountFrameCloseBtn"):Hide()
    return
  end
end

function ActivateAccountFrame_OnHide()
  print("ActivateAccountFrame_OnHide")
  local edit1 = getglobal("ActivateAccountFramePasswordEdit")
  local edit2 = getglobal("ActivateAccountFrameRepeatPWEdit")
  local edit3 = getglobal("ActivateAccountFrameStrA1")
  local edit4 = getglobal("ActivateAccountFrameStrA2")
  edit1:Clear()
  edit2:Clear()
  edit3:Clear()
  edit4:Clear()
  getglobal("ActivateAccountFrameStrA1"):Hide()
  getglobal("ActivateAccountFrameStrA2"):Hide()
  getglobal("ActivateAccountFrameQ1Content"):SetText(GetS(9016))
  getglobal("ActivateAccountFrameQ2Content"):SetText(GetS(9016))
  getglobal("ActivateAccountFrameQ1Content"):SetTextColor(144, 144, 144)
  getglobal("ActivateAccountFrameQ2Content"):SetTextColor(144, 144, 144)
  SetArchiveDealMsg(true)
end

function StrQuestionDropDown_OnClick(...)
  local list = getglobal("ActivateAccountFrameQ1List")
  local bkg = getglobal("ActivateAccountFrameQ1ListBkg")
  local list2 = getglobal("ActivateAccountFrameQ2List")
  local bkg2 = getglobal("ActivateAccountFrameQ2ListBkg")
  if this:GetName() == "ActivateAccountFrameQ2DropDown" then
    list = getglobal("ActivateAccountFrameQ2List")
    bkg = getglobal("ActivateAccountFrameQ2ListBkg")
    local list2 = getglobal("ActivateAccountFrameQ1List")
    local bkg2 = getglobal("ActivateAccountFrameQ1ListBkg")
  end
  if list:IsShown() then
    list:Hide()
    bkg:Hide()
  else
    if list2:IsShown() then
      list2:Hide()
      bkg2:Hide()
    end
    list:Show()
    bkg:Show()
  end
end

function StrQuestionTemplate_OnClick(...)
  local question = this:GetName() .. "Content"
  local p_Name = this:GetParentFrame():GetName()
  local pp_Name = this:GetParentFrame():GetParentFrame():GetName()
  getglobal(pp_Name .. "Content"):SetText(getglobal(question):GetText())
  getglobal(pp_Name .. "Content"):SetTextColor(255, 255, 255)
  getglobal(pp_Name .. "ListBkg"):Hide()
  getglobal(p_Name):Hide()
  if p_Name == "ActivateAccountFrameQ1List" then
    getglobal("ActivateAccountFrameStrA1"):Show()
    getglobal("ActivateAccountFrameStrA1Bkg"):Show()
  elseif p_Name == "ActivateAccountFrameQ2List" then
    getglobal("ActivateAccountFrameStrA2"):Show()
    getglobal("ActivateAccountFrameStrA2Bkg"):Show()
  end
end

function StrQ1_OnUpdate(...)
end

function StrQ2_OnUpdate(...)
end

function QList_OnShow(...)
  local QuestionList = {}
  local listName = this:GetName()
  local questionID_used = 0
  local question_used = ""
  local env_ = get_game_env()
  if listName == "ActivateAccountFrameQ1List" then
    question_used = getglobal("ActivateAccountFrameQ2Content"):GetText()
  else
    question_used = getglobal("ActivateAccountFrameQ1Content"):GetText()
  end
  questionID_used = questionID_switch(question_used)
  if questionID_used ~= 0 then
    if env_ == 10 then
      questionID_used = questionID_used - 9027
    else
      questionID_used = questionID_used - 9017
    end
  end
  if questionID_used ~= 0 then
    getglobal(listName .. "Question" .. questionID_used):Hide()
    for i = questionID_used, 6 do
      getglobal(listName .. "Question" .. i):SetPoint("top", listName, "top", 0, 38 + (i - 2) * 51)
      getglobal(listName .. "Bkg"):SetHeight(297)
      if i == 1 then
        getglobal(listName .. "Question2Line"):Hide()
      end
    end
  end
end

function QList_OnHide(...)
  local index = 1
  if this:GetName() == "ActivateAccountFrameQ2List" then
    index = 2
  end
  StrQuestionList_OnLoad(index)
end

function StrA1_OnUpdate(...)
end

function StrA2_OnUpdate(...)
end

function StrA1_OnFocusLost(...)
  local edit1 = getglobal("ActivateAccountFramePasswordEdit")
  local edit2 = getglobal("ActivateAccountFrameRepeatPWEdit")
  local password1 = edit1:GetText()
  local password2 = edit2:GetText()
  CheckActivatePassWord(password1, password2)
end

function StrA2_OnFocusLost(...)
  local edit1 = getglobal("ActivateAccountFramePasswordEdit")
  local edit2 = getglobal("ActivateAccountFrameRepeatPWEdit")
  local password1 = edit1:GetText()
  local password2 = edit2:GetText()
  CheckActivatePassWord(password1, password2)
end

function StrA1_OnFinishChar(...)
  local edit1 = getglobal("ActivateAccountFramePasswordEdit")
  local edit2 = getglobal("ActivateAccountFrameRepeatPWEdit")
  local password1 = edit1:GetText()
  local password2 = edit2:GetText()
  CheckActivatePassWord(password1, password2)
end

function StrA2_OnFinishChar(...)
  local edit1 = getglobal("ActivateAccountFramePasswordEdit")
  local edit2 = getglobal("ActivateAccountFrameRepeatPWEdit")
  local password1 = edit1:GetText()
  local password2 = edit2:GetText()
  CheckActivatePassWord(password1, password2)
end

function StrA1_OnTabPressed(...)
  SetCurEditBox("ActivateAccountFrameStrA2")
end

function StrA2_OnTabPressed(...)
  SetCurEditBox("ActivateAccountFramePasswordEdit")
end

function ActiveTipsFrame_OnShow()
  local active = AccountManager:getActive()
  local text = ""
  if 800 <= active then
    text = GetS(349)
  elseif 700 <= active then
    text = GetS(348)
  elseif 600 <= active then
    text = GetS(347)
  elseif 500 <= active then
    text = GetS(346)
  elseif 400 <= active then
    text = GetS(345)
  elseif 300 <= active then
    text = GetS(344)
  elseif 200 <= active then
    text = GetS(343)
  elseif 100 <= active then
    text = GetS(342)
  else
    text = GetS(341)
  end
  getglobal("ActiveTipsFrameTips"):SetText(text, 255, 255, 255)
end

function ActiveTipsFrame_Onclick()
  getglobal("ActiveTipsFrame"):Hide()
end

function AccountFrameSwitchAcountBtn_OnClick()
  local netState = GetClientInfo():getNetworkState()
  if netState == 0 then
    ShowGameTips(GetS(161), 3)
    return
  end
  if IsEnableNewLogin and IsEnableNewLogin() then
    if not GetInst("AccountSysConfig"):GetNewAccountSwtichStatus() then
      ShowGameTips(GetS(778), 3)
      return
    end
  elseif GetChannelConfig():getVersionParamInt("AccSwitch", 1) ~= 1 then
    ShowGameTips(GetS(778), 3)
    return
  end
  local content = getglobal("AccountLoginFrameLoginContent")
  if not content:IsShown() then
    content:Show()
    Log("LoginMethod: " .. GetIWorldConfig():getGameData("LoginMethod"))
    getglobal("AccountLoginFrameLoginBtn"):Show()
    if GetIWorldConfig():getGameData("LoginMethod") == 0 then
      getglobal("AccountLoginFrameLoginContentPasswordEdit"):Show()
      getglobal("AccountLoginFrameLoginContentPasswordTitle"):Show()
      getglobal("AccountLoginFrameLoginContentPasswordEditBkg"):Show()
      getglobal("AccountLoginFrameLoginContentQ1"):Hide()
      getglobal("AccountLoginFrameLoginContentStrQuestionTitle"):Hide()
      getglobal("AccountLoginFrameLoginContentStrAnswerTitle"):Hide()
      getglobal("AccountLoginFrameLoginContentStrAnswerBkg"):Hide()
      getglobal("AccountLoginFrameLoginContentStrAnswerCoderBtn"):Hide()
      getglobal("AccountLoginFrameLoginContentStrAnswer"):Hide()
    else
      getglobal("AccountLoginFrameLoginContentPasswordEdit"):Hide()
      getglobal("AccountLoginFrameLoginContentPasswordTitle"):Hide()
      getglobal("AccountLoginFrameLoginContentPasswordEditBkg"):Hide()
      getglobal("AccountLoginFrameLoginContentQ1"):Show()
      getglobal("AccountLoginFrameLoginContentStrQuestionTitle"):Show()
      getglobal("AccountLoginFrameLoginContentStrAnswerTitle"):Show()
      getglobal("AccountLoginFrameLoginContentStrAnswerBkg"):Show()
      getglobal("AccountLoginFrameLoginContentStrAnswerCoderBtn"):Show()
      getglobal("AccountLoginFrameLoginContentStrAnswer"):Show()
    end
    SetCurEditBox("AccountLoginFrameLoginContentMiniEdit")
  end
  local emailResetPW = getglobal("AccountLoginFrameLoginContentEmailResetPW")
  if check_apiid_ver_conditions(ns_version.email_find_back, true) then
    if not emailResetPW:IsShown() then
      emailResetPW:Show()
    end
  elseif emailResetPW:IsShown() then
    emailResetPW:Hide()
  end
  local loginTitle = getglobal("AccountLoginFrameLoginContentTitle")
  local loginMiniEdit = getglobal("AccountLoginFrameLoginContentMiniEdit")
  local loginMiniOrEmailEdit = getglobal("AccountLoginFrameLoginContentMiniOrEmailEdit")
  if GetClientInfo():GetAppId() > 300 then
    loginTitle:SetText(GetS(6560))
    loginMiniEdit:Hide()
    loginMiniOrEmailEdit:Show()
  else
    loginTitle:SetText(GetS(3070))
    loginMiniEdit:Show()
    loginMiniOrEmailEdit:Hide()
  end
  local FaceBookLoginBtn = getglobal("AccountLoginFrameFaceBookLoginBtn")
  if GetFacebookEntranceConfig() then
    if not FaceBookLoginBtn:IsShown() then
      FaceBookLoginBtn:Show()
    end
  elseif FaceBookLoginBtn:IsShown() then
    FaceBookLoginBtn:Hide()
  end
  if isAbroadEvn() then
    local ResetPWBtn = getglobal("AccountLoginFrameLoginContentResetPW")
    if ResetPWBtn:IsShown() then
      ResetPWBtn:Hide()
    end
  end
  if GetChannelConfig():getVersionParamInt("MobileBinding", 1) ~= 1 then
    getglobal("AccountLoginFrameLoginContentResetPW"):Hide()
  end
  local content = getglobal("SecuritySettingContent")
  if content:IsShown() then
    content:Hide()
  end
  if getkv("DropDown_OnClick") then
    DropDown_Hide()
  end
  local list = getglobal("AccountLoginFrameLoginContentQ1List")
  local listBkg = getglobal("AccountLoginFrameLoginContentQ1ListBkg")
  if list:IsShown() then
    list:Hide()
    listBkg:Hide()
    getglobal("AccountLoginFrameLoginContentStrAnswer"):Show()
    getglobal("AccountLoginFrameLoginContentStrAnswerCoderBtn"):Show()
  end
  getglobal("AccountLoginFrameLoginContentNumberPwdLogin"):Show()
  getglobal("AccountLoginFrameLoginContentTextPwdLogin"):Show()
  if WeChatOptionConfig() then
    getglobal("AccountLoginFrameLoginContentWeChatLogin"):Show()
  else
    getglobal("AccountLoginFrameLoginContentWeChatLogin"):Hide()
  end
  if QQOptionConfig() then
    local qqLoginBtn = getglobal("AccountLoginFrameLoginContentQQLogin")
    if not WeChatOptionConfig() then
      qqLoginBtn:SetPoint("left", "AccountLoginFrameLoginContentTextPwdLogin", "right", 24, 0)
    else
      qqLoginBtn:SetPoint("left", "AccountLoginFrameLoginContentWeChatLogin", "right", 24, 0)
    end
    qqLoginBtn:Show()
  else
    getglobal("AccountLoginFrameLoginContentQQLogin"):Hide()
  end
end

function AccountSecuritySettingsBtn_OnClick()
  statisticsGameEvent(56023)
  local netState = GetClientInfo():getNetworkState()
  if netState == 0 then
    return
  end
  local content = getglobal("SecuritySettingContent")
  if not content:IsShown() then
    content:Show()
  end
  local content = getglobal("AccountLoginFrameLoginContent")
  if content:IsShown() then
    content:Hide()
  end
  local result, result2, result3, hasBindedQQ, hasBindedWeChat
  if AccountManager.hasBindedPhone then
    result = AccountManager:hasBindedPhone()
  else
    result = -2
  end
  if AccountManager.hasBindedEmail then
    result2 = AccountManager:hasBindedEmail()
  else
    result2 = -2
  end
  if AccountManager.hasBindedFacebook then
    result3 = AccountManager:hasBindedFacebook()
  else
    result3 = -2
  end
  if AccountManager.isbindopenid then
    hasBindedQQ = AccountManager:isbindopenid("qq")
    hasBindedWeChat = AccountManager:isbindopenid("wechat")
    if GetClientInfo():isPC() then
      if PCBindedResult.platform == "qq" then
        hasBindedQQ = PCBindedResult.bindingOrUnBind
      elseif PCBindedResult.platform == "wechat" then
        hasBindedWeChat = PCBindedResult.bindingOrUnBind
      end
    end
  elseif GetClientInfo():isPC() then
    if PCBindedResult.platform == "qq" then
      hasBindedQQ = PCBindedResult.bindingOrUnBind
    elseif PCBindedResult.platform == "wechat" then
      hasBindedWeChat = PCBindedResult.bindingOrUnBind
    end
  end
  local mobileText = getglobal("SecuritySettingContentBindedMobile")
  local emailText = getglobal("SecuritySettingContentBindedEmail")
  local faceBookText = getglobal("SecuritySettingContentBindedFaceBook")
  local qqText = getglobal("SecuritySettingContentBindedQQ")
  local weChatText = getglobal("SecuritySettingContentBindedWeChat")
  local bindedMobileIcon = getglobal("SecuritySettingContentBindedMobileIcon")
  local bindedEmailIcon = getglobal("SecuritySettingContentBindedEmailIcon")
  local bindedFaceBookIcon = getglobal("SecuritySettingContentBindedFaceBookIcon")
  local bindedQQIcon = getglobal("SecuritySettingContentBindedQQIcon")
  local bindedWeCharIcon = getglobal("SecuritySettingContentBindedWeChatIcon")
  local bindMobileButton = getglobal("SecuritySettingContentBindingMobileBtn")
  local bindEmailButton = getglobal("SecuritySettingContentBindingEmailBtn")
  local bindFaceBookButton = getglobal("SecuritySettingContentBindingFaceBookBtn")
  local bindingQQButton = getglobal("SecuritySettingContentBindingQQBtn")
  local bindingWeChatButton = getglobal("SecuritySettingContentBindingWeChatBtn")
  local unboundMobileBtn = getglobal("SecuritySettingContentUnboundMobileBtn")
  local unboundEmailBtn = getglobal("SecuritySettingContentUnboundEmailBtn")
  local unboundQQBtn = getglobal("SecuritySettingContentUnboundQQBtn")
  local unboundWeChatBtn = getglobal("SecuritySettingContentUnboundWeChatBtn")
  getglobal("SecuritySettingContentUnboundQQBtn"):Hide()
  getglobal("SecuritySettingContentUnboundWeChatBtn"):Hide()
  if result == -1 then
    mobileText:SetText(GetS(3433))
    bindedMobileIcon:Hide()
    bindMobileButton:Hide()
    unboundMobileBtn:Hide()
  elseif result == 0 then
    mobileText:SetText(GetS(3434))
    bindedMobileIcon:Hide()
    bindMobileButton:Show()
    unboundMobileBtn:Hide()
    if isAbroadEvn() then
      AbroadBindingUI()
    else
      DomesticBindingUI()
    end
  elseif result == 1 then
    mobileText:SetText(AccountManager:getBindedPhoneWithEncryption())
    bindedMobileIcon:Show()
    bindMobileButton:Hide()
    unboundMobileBtn:Show()
  end
  if result2 == -1 then
    emailText:SetText(GetS(3433))
    bindedEmailIcon:Hide()
    bindEmailButton:Hide()
  elseif result2 == 0 then
    emailText:SetText(GetS(3434))
    bindedEmailIcon:Hide()
    bindEmailButton:Show()
    unboundEmailBtn:Hide()
  elseif result2 == 1 then
    emailText:SetText(AccountManager:getBindedEmailWithEncryption())
    bindedEmailIcon:Show()
    bindEmailButton:Hide()
    unboundEmailBtn:Show()
  end
  Log("hasBindedFacebook result3 : " .. result3)
  if GetFacebookEntranceConfig() and GetClientInfo():GetAppId() ~= 999 then
    if result3 == -1 then
      faceBookText:SetText(GetS(3433))
      bindedFaceBookIcon:Hide()
      bindFaceBookButton:Hide()
    elseif result3 == 0 then
      faceBookText:SetText(GetS(3434))
      bindedFaceBookIcon:Hide()
      bindFaceBookButton:Show()
    elseif result3 == 1 then
      local userId, nickName = AccountManager:getBindedFaceBookWithEncryption()
      if userId ~= nil and nickName ~= nil then
        faceBookText:SetText(nickName)
        bindedFaceBookIcon:Show()
        bindFaceBookButton:Hide()
      else
        Log("getBindedFaceBookWithEncryption return nil")
      end
    elseif result3 == -2 then
      faceBookText:SetText(GetS(3479))
      bindedFaceBookIcon:Hide()
      bindFaceBookButton:Hide()
    end
  else
    HideBindingFaceBookBtn()
  end
  bindedQQIcon:Hide()
  if not hasBindedQQ then
    qqText:SetText(GetS(3434))
    bindedQQIcon:Hide()
    bindingQQButton:Show()
    unboundQQBtn:Hide()
  else
    qqText:SetText(GetS(3416))
    bindedQQIcon:Show()
    bindingQQButton:Hide()
    unboundQQBtn:Show()
  end
  if not hasBindedWeChat then
    weChatText:SetText(GetS(3434))
    bindedWeCharIcon:Hide()
    bindingWeChatButton:Show()
    unboundWeChatBtn:Hide()
  else
    weChatText:SetText(GetS(3416))
    bindedWeCharIcon:Show()
    bindingWeChatButton:Hide()
    unboundWeChatBtn:Show()
  end
  if isAbroadEvn() then
    AbroadBindingUI()
  else
    DomesticBindingUI()
  end
  if GetChannelConfig():getVersionParamInt("MobileBinding", 1) ~= 1 then
    HideBindingPhone()
  end
  if if_show_acc_logincheck_switch() then
    local state = 0
    if AccountSafetyCheck:GetSwitchState() then
      state = 1
    end
    getglobal("SecuritySettingContentSafetyCheckText"):Show()
    getglobal("SecuritySettingContentSafetyCheckSwitch"):Show()
    SetSwitchBtnState("SecuritySettingContentSafetyCheckSwitch", state)
  else
    unboundMobileBtn:Hide()
    unboundEmailBtn:Hide()
    getglobal("SecuritySettingContentSafetyCheckText"):Hide()
    getglobal("SecuritySettingContentSafetyCheckSwitch"):Hide()
  end
  getglobal("SecuritySettingContentSafetyCheckText"):SetText(GetS(100201), 61, 69, 70)
end

function AbroadBindingUI()
  local mobileNoTitle = getglobal("SecuritySettingContentMobileNoTitle")
  local mobileNoBkg = getglobal("SecuritySettingContentMobileNoBkg")
  local mobileText = getglobal("SecuritySettingContentBindedMobile")
  local bindMobileButton = getglobal("SecuritySettingContentBindingMobileBtn")
  local unboundBtn = getglobal("SecuritySettingContentUnboundMobileBtn")
  mobileNoTitle:Hide()
  mobileNoBkg:Hide()
  mobileText:Hide()
  bindMobileButton:Hide()
  unboundBtn:Hide()
  local emailTitle = getglobal("SecuritySettingContentEmailTitle")
  emailTitle:SetPoint("topright", "SecuritySettingContent", "topleft", 190, 0)
  getglobal("SecuritySettingContentIcon"):Show()
  getglobal("SecuritySettingContentTipRewardBkgArrow"):Show()
  getglobal("SecuritySettingContentTipRewardBkg"):Show()
  getglobal("SecuritySettingContentRewardTip"):Show()
  getglobal("SecuritySettingContentBindingQQBtn"):Hide()
  getglobal("SecuritySettingContentUnboundQQBtn"):Hide()
  getglobal("SecuritySettingContentUnboundWeChatBtn"):Hide()
  getglobal("SecuritySettingContentBindingWeChatBtn"):Hide()
  getglobal("SecuritySettingContentQQTitle"):Hide()
  getglobal("SecuritySettingContentQQBkg"):Hide()
  getglobal("SecuritySettingContentWeChatTitle"):Hide()
  getglobal("SecuritySettingContentWeChatBkg"):Hide()
  getglobal("SecuritySettingContentBindedQQ"):Hide()
  getglobal("SecuritySettingContentBindedWeChat"):Hide()
end

function IsHideQQOrWeChat()
  local isShowQQ = check_apiid_ver_conditions(ns_version.qq_binding)
  local isShowWeChat = check_apiid_ver_conditions(ns_version.wx_binding)
  if not isShowQQ then
    getglobal("SecuritySettingContentBindingQQBtn"):Hide()
    getglobal("SecuritySettingContentUnboundQQBtn"):Hide()
    getglobal("SecuritySettingContentQQTitle"):Hide()
    getglobal("SecuritySettingContentQQBkg"):Hide()
    getglobal("SecuritySettingContentBindedQQ"):Hide()
  end
  if not isShowWeChat then
    getglobal("SecuritySettingContentUnboundWeChatBtn"):Hide()
    getglobal("SecuritySettingContentBindingWeChatBtn"):Hide()
    getglobal("SecuritySettingContentWeChatTitle"):Hide()
    getglobal("SecuritySettingContentWeChatBkg"):Hide()
    getglobal("SecuritySettingContentBindedWeChat"):Hide()
  end
  if not isShowQQ then
    if not isShowWeChat then
      local checkText = getglobal("SecuritySettingContentSafetyCheckText")
      checkText:SetPoint("topright", "SecuritySettingContent", "topleft", 190, 120)
    else
      local weChatTitle = getglobal("SecuritySettingContentWeChatTitle")
      weChatTitle:SetPoint("topright", "SecuritySettingContent", "topleft", 190, 120)
      local checkText = getglobal("SecuritySettingContentSafetyCheckText")
      checkText:SetPoint("topright", "SecuritySettingContent", "topleft", 190, 180)
    end
  elseif not isShowWeChat then
    local checkText = getglobal("SecuritySettingContentSafetyCheckText")
    checkText:SetPoint("topright", "SecuritySettingContent", "topleft", 190, 180)
  end
end

function HideBindingPhone()
  local mobileNoTitle = getglobal("SecuritySettingContentMobileNoTitle")
  local mobileNoBkg = getglobal("SecuritySettingContentMobileNoBkg")
  local mobileText = getglobal("SecuritySettingContentBindedMobile")
  local bindMobileButton = getglobal("SecuritySettingContentBindingMobileBtn")
  local unboundBtn = getglobal("SecuritySettingContentUnboundMobileBtn")
  local mobileIcon = getglobal("SecuritySettingContentBindedMobileIcon")
  mobileNoTitle:Hide()
  mobileNoBkg:Hide()
  mobileText:Hide()
  bindMobileButton:Hide()
  unboundBtn:Hide()
  mobileIcon:Hide()
  local emailTitle = getglobal("SecuritySettingContentEmailTitle")
  emailTitle:SetPoint("topright", "SecuritySettingContent", "topleft", 190, 0)
end

function DomesticBindingUI()
  local icon = getglobal("SecuritySettingContentIcon")
  local arrow = getglobal("SecuritySettingContentTipRewardBkgArrow")
  local rewardBkg = getglobal("SecuritySettingContentTipRewardBkg")
  local rewardTip = getglobal("SecuritySettingContentRewardTip")
  icon:Hide()
  arrow:Hide()
  rewardBkg:Hide()
  rewardTip:Hide()
  local safetySwitch = getglobal("SecuritySettingContentSafetyCheckSwitch")
  local safetyText = getglobal("SecuritySettingContentSafetyCheckText")
  safetyText:SetPoint("topright", "SecuritySettingContent", "topleft", 190, 230)
  safetySwitch:SetPoint("left", "SecuritySettingContentSafetyCheckText", "right", 10, -5)
  HideBindingFaceBookBtn()
  IsHideQQOrWeChat()
end

local ValidateResetUin_Email = 0

function ShowEmailValidateFrame(type)
  ValidateType = type
  local emailFont = getglobal("EmailValidateFrameEmail")
  local emailEdit = getglobal("EmailValidateFrameEmailEdit")
  emailEdit:Clear()
  getglobal("EmailValidateFrameVCEdit"):Clear()
  if type == 3 then
    ValidateResetUin_Email = 0
    getglobal("EmailValidateFrameEmail"):Hide()
    getglobal("EmailValidateFrameEmailEdit"):Show()
    if DisEnableEdit then
      getglobal("EmailValidateFrameEmailEdit"):enableEdit(false)
      getglobal("EmailValidateFrameEmailEdit"):SetText(AccountSafetyManage:GetBindingEmail())
      getglobal("EmailValidateFrameEmailEdit"):SetTextColor(185, 185, 185)
    else
      getglobal("EmailValidateFrameEmailEdit"):enableEdit(true)
      getglobal("EmailValidateFrameEmailEdit"):SetText("")
      getglobal("EmailValidateFrameEmailEdit"):SetTextColor(255, 255, 255)
    end
    getglobal("EmailValidateFrameOkBtnText"):SetText(GetS(381))
  end
  if not getglobal("EmailValidateFrame"):IsShown() then
    getglobal("EmailValidateFrame"):Show()
  end
end

function EmailValidateFrame_OnShow()
  local text = getglobal("EmailValidateFrameRequestVCBtnText")
  if ValidateType == 3 and ResetRequestCoolDown_Email <= 0 then
    text:SetText(GetS(3430))
    getglobal("EmailValidateFrameRequestVCBtn"):Enable()
    getglobal("EmailValidateFrameRequestVCBtnNormal"):SetGray(false)
  else
    getglobal("EmailValidateFrameRequestVCBtn"):Disable()
    getglobal("EmailValidateFrameRequestVCBtnNormal"):SetGray(true)
  end
  TemplateEditBoxCoderBtn_OnShow(getglobal("EmailValidateFrameEmailEdit"), getglobal("EmailValidateFrameEmailCoderBtn"))
  TemplateEditBoxCoderBtn_OnShow(getglobal("EmailValidateFrameVCEdit"), getglobal("EmailValidateFrameVCCoderBtn"))
  local esp = getglobal("EmailValidateFrameSwitchPhone")
  if IsOverseasVer() or isAbroadEvn() then
    esp:Hide()
  else
    esp:SetText(GetS(32122), 55, 54, 49)
    esp:Show()
  end
end

function EmailValidateFrame_OnHide()
  DisEnableEdit = false
end

function EmailValidateFrameCloseBtn_OnClick()
  getglobal("EmailValidateFrame"):Hide()
end

function EmailValidateFrameRequestVCBtn_OnClick()
  local emailEdit = getglobal("EmailValidateFrameEmailEdit")
  local email = emailEdit:GetText()
  if emailEdit.IsCoderEditMethod and emailEdit:IsCoderEditMethod() then
    email = emailEdit:GetPassWord()
  end
  if CheckEmailValid(email) then
    local result
    result, ValidateResetUin_Email = AccountManager:send_email_verify_code(email)
    print("luoshun EmailValidateFrameRequestVCBtn_OnClick result=", result)
    if result == ErrorCode.OK then
      getglobal("EmailValidateFrameRequestVCBtn"):Disable()
      getglobal("EmailValidateFrameRequestVCBtnNormal"):SetGray(true)
      ShowGameTips(GetS(3431), 3)
      ResetRequestCoolDown_Email = 60
      CoolTimeUpdate(ResetRequestCoolDown_Email, 3)
    else
      ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
    end
  else
    ShowGameTips(GetS(6087), 3)
  end
end

function EmailValidateFrameOkBtn_OnClick()
  local vcEdit = getglobal("EmailValidateFrameVCEdit")
  local code = vcEdit:GetText()
  if vcEdit.IsCoderEditMethod and vcEdit:IsCoderEditMethod() then
    code = vcEdit:GetPassWord()
  end
  if ValidateType == 3 then
    if CheckVCValid(code) then
      local emailEdit = getglobal("EmailValidateFrameEmailEdit")
      local email = emailEdit:GetText()
      if emailEdit.IsCoderEditMethod and emailEdit:IsCoderEditMethod() then
        email = emailEdit:GetPassWord()
      end
      if AccountManager:check_email_verify_code(email, code) then
        if ValidateResetUin_Email == 0 then
          ShowGameTips(GetS(6217), 3)
        else
          getglobal("EmailValidateFrame"):Hide()
          NewAccountHelper:IntergateSetAccountLoginFrame({
            setType = NewAccountHelper.PASSWORD_MODIFY,
            tag = NewAccountHelper.ACCOUNT_TAG_EMAIL,
            number = email,
            code = code,
            uin = ValidateResetUin_Email
          })
          ShowGameTips(GetS(3575), 3)
        end
      else
        ShowGameTips(GetS(3421), 3)
      end
    else
      ShowGameTips(GetS(3421), 3)
    end
  end
end

function EmailValidateFrameSwitchPhone_OnClick()
  local disable = DisEnableEdit
  if disable then
    if AccountManager:hasBindedPhone() == 1 then
      EmailValidateFrameCloseBtn_OnClick()
      DisEnableEdit = disable
      AccountLoginFrameResetPW_OnClick()
    else
      ShowGameTipsWithoutFilter(GetS(32125))
    end
  else
    EmailValidateFrameCloseBtn_OnClick()
    AccountLoginFrameResetPW_OnClick()
  end
end

ValidateType = 0
local ValidateLoginPhone, ValidateLoginUin, ValidateLoginPassword
local ValidateResetUin = 0

function ShowPhoneValidateFrame(type, phoneNum, uin, password)
  ValidateType = type
  local phoneFont = getglobal("PhoneValidateFramePhone")
  local phoneEdit = getglobal("PhoneValidateFramePhoneEdit")
  phoneEdit:Clear()
  getglobal("PhoneValidateFrameVCEdit"):Clear()
  if type == 1 then
    local text = GetS(3566, uin)
    getglobal("PhoneValidateFrameDesc"):SetText(text)
    ValidateLoginPhone = phoneNum
    local head = string.sub(phoneNum, 1, 3)
    local tail = string.sub(phoneNum, 8, 11)
    phoneFont:SetText(head .. "****" .. tail)
    phoneFont:Show()
    phoneEdit:Hide()
    getglobal("PhoneValidateFrameOkBtnText"):SetText(GetS(3565))
    ValidateLoginUin = uin
    ValidateLoginPassword = password
  elseif type == 2 then
    getglobal("PhoneValidateFrameDesc"):SetText(GetS(3568))
    ValidateResetUin = 0
    phoneEdit:Show()
    if DisEnableEdit then
      phoneEdit:enableEdit(false)
      phoneEdit:SetText(AccountSafetyManage:GetBindingPhone())
      phoneEdit:SetTextColor(185, 185, 185)
    else
      phoneEdit:enableEdit(true)
      phoneEdit:SetText("")
      phoneEdit:SetTextColor(255, 255, 255)
    end
    phoneFont:Hide()
    getglobal("PhoneValidateFrameOkBtnText"):SetText(GetS(381))
  end
  if not getglobal("PhoneValidateFrame"):IsShown() then
    getglobal("PhoneValidateFrame"):Show()
  end
end

function PhoneValidateFrame_OnShow()
  local text = getglobal("PhoneValidateFrameRequestVCBtnText")
  if ValidateType == 1 and LoginRequestCoolDown <= 0 or ValidateType == 2 and 0 >= ResetRequestCoolDown then
    text:SetText(GetS(3430))
    getglobal("PhoneValidateFrameRequestVCBtn"):Enable()
    getglobal("PhoneValidateFrameRequestVCBtnNormal"):SetGray(false)
  else
    getglobal("PhoneValidateFrameRequestVCBtn"):Disable()
    getglobal("PhoneValidateFrameRequestVCBtnNormal"):SetGray(true)
  end
  TemplateEditBoxCoderBtn_OnShow(getglobal("PhoneValidateFramePhoneEdit"), getglobal("PhoneValidateFramePhoneCoderBtn"))
  TemplateEditBoxCoderBtn_OnShow(getglobal("PhoneValidateFrameVCEdit"), getglobal("PhoneValidateFrameVCCoderBtn"))
  local psp = getglobal("PhoneValidateFrameSwitchEmail")
  psp:SetText(GetS(32123), 55, 54, 49)
end

function PhoneValidateFrame_OnHide()
  DisEnableEdit = false
end

function PhoneValidateFrameSwitchEmail_OnClick()
  local disable = DisEnableEdit
  if disable then
    if AccountManager:hasBindedEmail() == 1 then
      PhoneValidateFrameCloseBtn_OnClick()
      DisEnableEdit = disable
      AccountLoginFrameEmailResetPW_OnClick()
    else
      ShowGameTipsWithoutFilter(GetS(32126))
    end
  else
    PhoneValidateFrameCloseBtn_OnClick()
    AccountLoginFrameEmailResetPW_OnClick()
  end
end

function PhoneValidateFrameCloseBtn_OnClick()
  getglobal("PhoneValidateFrame"):Hide()
end

function PhoneValidateFrameRequestVCBtn_OnClick()
  if ValidateType == 1 then
    if CheckMobileValid(ValidateLoginPhone) then
      local result = AccountManager:requestMobileCodeLogin(ValidateLoginPhone)
      if result == ErrorCode.OK then
        getglobal("PhoneValidateFrameRequestVCBtn"):Disable()
        getglobal("PhoneValidateFrameRequestVCBtnNormal"):SetGray(true)
        ShowGameTipsWithoutFilter(GetS(3431), 3)
        LoginRequestCoolDown = 60
        CoolTimeUpdate(LoginRequestCoolDown, 1)
      else
        ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[result]), 3)
      end
    else
      ShowGameTipsWithoutFilter(GetS(3419), 3)
    end
  elseif ValidateType == 2 then
    local phoneEdit = getglobal("PhoneValidateFramePhoneEdit")
    local mobile = phoneEdit:GetText()
    if phoneEdit.IsCoderEditMethod and phoneEdit:IsCoderEditMethod() then
      mobile = phoneEdit:GetPassWord()
    end
    if CheckMobileValid(mobile) then
      local result
      result, ValidateResetUin = AccountManager:requestMobileCodeResetPassword(mobile, ValidateResetUin)
      print("luoshun PhoneValidateFrameRequestVCBtn_OnClick result=", result)
      if result == 0 then
        getglobal("PhoneValidateFrameRequestVCBtn"):Disable()
        getglobal("PhoneValidateFrameRequestVCBtnNormal"):SetGray(true)
        ShowGameTipsWithoutFilter(GetS(3431), 3)
        ResetRequestCoolDown = 60
        CoolTimeUpdate(ResetRequestCoolDown, 2)
      else
        ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[result]), 3)
      end
    else
      ShowGameTipsWithoutFilter(GetS(3419), 3)
    end
  end
end

function PhoneValidateFrameOkBtn_OnClick()
  local vcEdit = getglobal("PhoneValidateFrameVCEdit")
  local code = vcEdit:GetText()
  if vcEdit.IsCoderEditMethod and vcEdit:IsCoderEditMethod() then
    code = vcEdit:GetPassWord()
  end
  if ValidateType == 1 then
    if CheckVCValid(code) then
      RequestLoginAccount(ValidateLoginUin, ValidateLoginPassword, code)
    else
      ShowGameTips(GetS(3421), 3)
    end
  elseif ValidateType == 2 then
    if CheckVCValid(code) then
      local phoneEdit = getglobal("PhoneValidateFramePhoneEdit")
      local phone = phoneEdit:GetText()
      if phoneEdit.IsCoderEditMethod and phoneEdit:IsCoderEditMethod() then
        phone = phoneEdit:GetPassWord()
      end
      if AccountManager:checkResetPasswordCode(phone, code, ValidateResetUin) then
        if ValidateResetUin == 0 then
          ShowGameTips(GetS(6217), 3)
        else
          getglobal("PhoneValidateFrame"):Hide()
          NewAccountHelper:IntergateSetAccountLoginFrame({
            setType = NewAccountHelper.PASSWORD_MODIFY,
            tag = NewAccountHelper.ACCOUNT_TAG_PHONE,
            number = phone,
            code = code,
            uin = ValidateResetUin
          })
          ShowGameTips(GetS(3575), 3)
        end
      else
        ShowGameTips(GetS(3421), 3)
      end
    else
      ShowGameTips(GetS(3421), 3)
    end
  end
end

function PhoneValidateFramePhoneEdit_OnEnterPressed()
end

function PhoneValidateFramePhoneEdit_OnTabPressed()
end

function PhoneValidateFrameVCEdit_OnEnterPressed()
end

function PhoneValidateFrameVCEdit_OnTabPressed()
end

function PhoneValidateFramePhoneCoderBtn_OnClick()
  TemplateEditBoxCoderBtn_OnClick(getglobal("PhoneValidateFramePhoneEdit"), getglobal("PhoneValidateFramePhoneCoderBtn"))
end

function PhoneValidateFramePhoneCoderBtn_OnShow()
  TemplateEditBoxCoderBtn_OnShow(getglobal("PhoneValidateFramePhoneEdit"), getglobal("PhoneValidateFramePhoneCoderBtn"))
end

function PhoneValidateFrameVCCoderBtn_OnClick()
  TemplateEditBoxCoderBtn_OnClick(getglobal("PhoneValidateFrameVCEdit"), getglobal("PhoneValidateFrameVCCoderBtn"))
end

function PhoneValidateFrameVCCoderBtn_OnShow()
  TemplateEditBoxCoderBtn_OnShow(getglobal("PhoneValidateFrameVCEdit"), getglobal("PhoneValidateFrameVCCoderBtn"))
end

function AccountFrameBindingMobileAcountBtn_OnClick()
  statisticsGameEvent(56024)
  ShowPhtoneBindingAwardFrame(false)
  setkv("PhtoneBindingRedHintTime", os.time())
  if PhtoneBindingAwardClass then
    PhtoneBindingAwardClass:UpdatePhtoneBindingRedTag()
  end
end

function AccountFrameUnboundMobileAcountBtn_OnClick()
  BindingType = 3
  AccountLoginFrameCloseBtn_OnClick()
  local content = getglobal("BindingPhoneEmailFrame")
  if not content:IsShown() then
    content:Show()
  end
  ResetBindingPhoneEmailFrame(3)
  getglobal("BindingPhoneEmailFrameTitleFrameTitle"):SetText(GetS(100211))
  getglobal("BindingPhoneEmailFramePhoneOrEmailTitle"):SetText(GetS(3413))
  getglobal("BindingPhoneEmailFramePhoneEdit"):Show()
  getglobal("BindingPhoneEmailFramePhoneCoderBtn"):Show()
  getglobal("BindingPhoneEmailFrameEmailEdit"):Hide()
  getglobal("BindingPhoneEmailFrameEmailCoderBtn"):Hide()
  getglobal("BindingPhoneEmailFrameFaceBookBindingBtn"):Hide()
  getglobal("BindingPhoneEmailFrameBindingBtnText"):SetText(GetS(381))
  SetCurEditBox("BindingPhoneEmailFramePhoneEdit")
end

function AccountFrameBindingEmailAcountBtn_OnClick()
  BindingType = 1
  AccountLoginFrameCloseBtn_OnClick()
  local content = getglobal("BindingPhoneEmailFrame")
  if not content:IsShown() then
    content:Show()
  end
  ResetBindingPhoneEmailFrame(2)
  getglobal("BindingPhoneEmailFrameTitleFrameTitle"):SetText(GetS(3425))
  getglobal("BindingPhoneEmailFramePhoneOrEmailTitle"):SetText(GetS(3414))
  getglobal("BindingPhoneEmailFramePhoneEdit"):Hide()
  getglobal("BindingPhoneEmailFramePhoneCoderBtn"):Hide()
  getglobal("BindingPhoneEmailFrameEmailEdit"):Show()
  getglobal("BindingPhoneEmailFrameEmailCoderBtn"):Show()
  getglobal("BindingPhoneEmailFrameBindingBtnText"):SetText(GetS(3415))
  SetCurEditBox("BindingPhoneEmailFrameEmailEdit")
  if ns_version and GetFacebookEntranceConfig() then
    getglobal("BindingPhoneEmailFrameFaceBookBindingBtn"):Show()
  else
    getglobal("BindingPhoneEmailFrameFaceBookBindingBtn"):Hide()
  end
end

function AccountFrameUnboundEmailAcountBtn_OnClick()
  BindingType = 4
  AccountLoginFrameCloseBtn_OnClick()
  local content = getglobal("BindingPhoneEmailFrame")
  if not content:IsShown() then
    content:Show()
  end
  ResetBindingPhoneEmailFrame(4)
  getglobal("BindingPhoneEmailFrameTitleFrameTitle"):SetText(GetS(100210))
  getglobal("BindingPhoneEmailFramePhoneOrEmailTitle"):SetText(GetS(3414))
  getglobal("BindingPhoneEmailFramePhoneEdit"):Hide()
  getglobal("BindingPhoneEmailFramePhoneCoderBtn"):Hide()
  getglobal("BindingPhoneEmailFrameEmailEdit"):Show()
  getglobal("BindingPhoneEmailFrameEmailCoderBtn"):Show()
  getglobal("BindingPhoneEmailFrameFaceBookBindingBtn"):Hide()
  SetCurEditBox("BindingPhoneEmailFramePhoneEdit")
  getglobal("BindingPhoneEmailFrameBindingBtnText"):SetText(GetS(381))
end

function BindingWeChatBtn_OnClick()
  if IsStandAloneMode() then
    ShowGameTipsWithoutFilter(GetS(32169))
    return
  end
  local bind_source = 0
  if g_open_accountmanagerui_source == 3 then
    bind_source = 3
  elseif g_from_activity_ui_open_account_manager_ui == 1 then
    bind_source = 2
  else
    bind_source = 1
  end
  BindingOrUnbound = 1
  if GetClientInfo():isPC() then
    local param = {
      method = "bind",
      type = "wechat",
      op = 1,
      bindfrom = "bind",
      source_open = bind_source
    }
    GetInst("UIManager"):Open("QQWeChatLoginPC", param)
  else
    SdkManager:sdkLogin(2)
  end
  GetInst("QQWeChatLoginManager"):SetLoginQQWeChatSdkUserData("wechat", "Bind", 1)
end

function UnboundWeChatBtn_OnClick()
  if IsStandAloneMode() then
    ShowGameTipsWithoutFilter(GetS(32168))
    return
  end
  local account_svr = AccountManager.account and AccountManager.account.Account
  local pwdChangeTime = account_svr.AccountBindTime or 0
  if pwdChangeTime <= 0 then
    ShowGameTipsWithoutFilter(GetS(32167))
    return
  end
  local bind_source = 0
  if g_open_accountmanagerui_source == 3 then
    bind_source = 3
  elseif g_from_activity_ui_open_account_manager_ui == 1 then
    bind_source = 2
  else
    bind_source = 1
  end
  BindingOrUnbound = 2
  if GetClientInfo():isPC() then
    local param = {
      method = "bind",
      type = "wechat",
      op = 0,
      bindfrom = "bind",
      source_open = bind_source
    }
    GetInst("UIManager"):Open("QQWeChatLoginPC", param)
  else
    SdkManager:sdkLogin(2)
  end
  GetInst("QQWeChatLoginManager"):SetLoginQQWeChatSdkUserData("wechat", "UnBind", 1)
end

function BindingQQBtn_OnClick()
  if IsStandAloneMode() then
    ShowGameTipsWithoutFilter(GetS(32169))
    return
  end
  local bind_source = 0
  if g_open_accountmanagerui_source == 3 then
    bind_source = 3
  elseif g_from_activity_ui_open_account_manager_ui == 1 then
    bind_source = 2
  else
    bind_source = 1
  end
  BindingOrUnbound = 1
  if GetClientInfo():isPC() then
    local param = {
      method = "bind",
      type = "qq",
      op = 1,
      bindfrom = "bind",
      source_open = bind_source
    }
    GetInst("UIManager"):Open("QQWeChatLoginPC", param)
  else
    SdkManager:sdkLogin(1)
  end
  GetInst("QQWeChatLoginManager"):SetLoginQQWeChatSdkUserData("qq", "Bind", 1)
end

function UnboundQQBtn_OnClick()
  if IsStandAloneMode() then
    ShowGameTipsWithoutFilter(GetS(32168))
    return
  end
  local account_svr = AccountManager.account and AccountManager.account.Account
  local pwdChangeTime = account_svr.AccountBindTime or 0
  if pwdChangeTime <= 0 then
    ShowGameTipsWithoutFilter(GetS(32167))
    return
  end
  local bind_source = 0
  if g_open_accountmanagerui_source == 3 then
    bind_source = 3
  elseif g_from_activity_ui_open_account_manager_ui == 1 then
    bind_source = 2
  else
    bind_source = 1
  end
  BindingOrUnbound = 2
  if GetClientInfo():isPC() then
    local param = {
      method = "bind",
      type = "qq",
      op = 0,
      bindfrom = "bind",
      source_open = bind_source
    }
    GetInst("UIManager"):Open("QQWeChatLoginPC", param)
  else
    SdkManager:sdkLogin(1)
  end
  GetInst("QQWeChatLoginManager"):SetLoginQQWeChatSdkUserData("qq", "UnBind", 1)
end

function FreshBindQQAndWeChatUI(bindType, result, platform)
  if bindType == 1 then
    if result == 0 then
      if platform == "qq" then
        local bindedQQIcon = getglobal("SecuritySettingContentBindedQQIcon")
        local qqText = getglobal("SecuritySettingContentBindedQQ")
        local bindingQQButton = getglobal("SecuritySettingContentBindingQQBtn")
        local unboundQQBtn = getglobal("SecuritySettingContentUnboundQQBtn")
        qqText:SetText(GetS(3416))
        bindedQQIcon:Show()
        bindingQQButton:Hide()
        unboundQQBtn:Show()
        PCBindedResult.platform = "qq"
        PCBindedResult.bindingOrUnBind = true
      elseif platform == "wechat" then
        local bindedWeCharIcon = getglobal("SecuritySettingContentBindedWeChatIcon")
        local weChatText = getglobal("SecuritySettingContentBindedWeChat")
        local bindingWeChatButton = getglobal("SecuritySettingContentBindingWeChatBtn")
        local unboundWeChatBtn = getglobal("SecuritySettingContentUnboundWeChatBtn")
        weChatText:SetText(GetS(3416))
        bindedWeCharIcon:Show()
        bindingWeChatButton:Hide()
        unboundWeChatBtn:Show()
        PCBindedResult.platform = "wechat"
        PCBindedResult.bindingOrUnBind = true
      end
    end
  elseif bindType == 0 and result == 0 then
    if platform == "qq" then
      local bindedQQIcon = getglobal("SecuritySettingContentBindedQQIcon")
      local qqText = getglobal("SecuritySettingContentBindedQQ")
      local bindingQQButton = getglobal("SecuritySettingContentBindingQQBtn")
      local unboundQQBtn = getglobal("SecuritySettingContentUnboundQQBtn")
      qqText:SetText(GetS(3434))
      bindedQQIcon:Hide()
      bindingQQButton:Show()
      unboundQQBtn:Hide()
      PCBindedResult.platform = "qq"
      PCBindedResult.bindingOrUnBind = false
    elseif platform == "wechat" then
      local bindedWeCharIcon = getglobal("SecuritySettingContentBindedWeChatIcon")
      local weChatText = getglobal("SecuritySettingContentBindedWeChat")
      local bindingWeChatButton = getglobal("SecuritySettingContentBindingWeChatBtn")
      local unboundWeChatBtn = getglobal("SecuritySettingContentUnboundWeChatBtn")
      weChatText:SetText(GetS(3434))
      bindedWeCharIcon:Hide()
      bindingWeChatButton:Show()
      unboundWeChatBtn:Hide()
      PCBindedResult.platform = "wechat"
      PCBindedResult.bindingOrUnBind = false
    end
  end
end

function PCWebWeChatAndQQCallBack(platform, bindType, result, authCode)
  local LoginQQWeChatUserData = GetInst("QQWeChatLoginManager"):GetLoginQQWeChatSdkUserData()
  if LoginQQWeChatUserData.from == "Bind" or LoginQQWeChatUserData.from == "UnBind" then
    FreshBindQQAndWeChatUI(bindType, result, platform)
  elseif LoginQQWeChatUserData.from == "BindUinAndLoginInGame" then
    if result == 0 then
      local info = {}
      if platform == "qq" then
        info.appid = "101901986"
      elseif platform == "wechat" then
        info.appid = "wx0344e7ba7bfcacaf"
      end
      info.code = authCode
      info.apiid = GetClientInfo():GetAppId()
      if LoginQQWeChatUserData.inner_from and LoginQQWeChatUserData.inner_from == 1 then
        local LoginData = GetInst("QQWeChatLoginManager"):GetBindUinAndLoginData()
        if not LoginData or not next(LoginData) then
          print("========PC BindUinAndLoginInGame OCCURS ERROR!!!===========")
          return
        end
        info.uin = tonumber(LoginData.Uin or 0)
        if LoginData.Type == "number" then
          info.passwd = LoginData.PassWord
        else
          info.key = LoginData.Question
          info.value = LoginData.PassWord
        end
        GetInst("QQWeChatLoginManager"):BindAndLogin(info, function()
          FreshBindQQAndWeChatUI(bindType, result, platform)
        end)
      else
        GetInst("QQWeChatLoginManager"):RegisterAccountAndBindLogin(info, function()
          FreshBindQQAndWeChatUI(bindType, result, platform)
        end)
      end
    end
  elseif LoginQQWeChatUserData.from == "BindUinAndLoginOutGame" and result == 0 then
    local info = {}
    if platform == "qq" then
      info.appid = "101901986"
    elseif platform == "wechat" then
      info.appid = "wx0344e7ba7bfcacaf"
    end
    info.code = authCode
    info.apiid = GetClientInfo():GetAppId()
    FreshBindQQAndWeChatUI(bindType, result, platform)
    if LoginQQWeChatUserData.inner_from and LoginQQWeChatUserData.inner_from == 1 then
      local LoginData = GetInst("QQWeChatLoginManager"):GetBindUinAndLoginData()
      if not LoginData or not next(LoginData) then
        print("========PC BindUinAndLoginOutGame OCCURS ERROR!!!===========")
        return
      end
      info.uin = tonumber(LoginData.Uin or 0)
      if LoginData.Type == "number" then
        info.passwd = LoginData.PassWord
      else
        info.key = LoginData.Question
        info.value = LoginData.PassWord
      end
      GetInst("QQWeChatLoginManager"):BindAndLogin(info)
    else
      GetInst("QQWeChatLoginManager"):RegisterAccountAndBindLogin(info)
    end
  end
  GetInst("QQWeChatLoginManager"):ResetLoginQQWeChatSdkUserData()
end

function MobileBindQQWeChatFreshUI(type)
  if type == 1 then
    local bindedQQIcon = getglobal("SecuritySettingContentBindedQQIcon")
    local qqText = getglobal("SecuritySettingContentBindedQQ")
    local bindingQQButton = getglobal("SecuritySettingContentBindingQQBtn")
    local unboundQQBtn = getglobal("SecuritySettingContentUnboundQQBtn")
    qqText:SetText(GetS(3416))
    bindedQQIcon:Show()
    bindingQQButton:Hide()
    unboundQQBtn:Show()
    local bindQQBtn = getglobal("MiniLobbyFrameTopBindQQBtn")
    if bindQQBtn and bindQQBtn:IsShown() and isIOSShouQ() then
      bindQQBtn:Hide()
    end
  elseif type == 2 then
    local bindedWeCharIcon = getglobal("SecuritySettingContentBindedWeChatIcon")
    local weChatText = getglobal("SecuritySettingContentBindedWeChat")
    local bindingWeChatButton = getglobal("SecuritySettingContentBindingWeChatBtn")
    local unboundWeChatBtn = getglobal("SecuritySettingContentUnboundWeChatBtn")
    weChatText:SetText(GetS(3416))
    bindedWeCharIcon:Show()
    bindingWeChatButton:Hide()
    unboundWeChatBtn:Show()
  end
end

function SDKLoginCallBack(type, appId, authCode, result)
  if IsEnableNewAccountSystem() then
    threadpool:work(function()
      while getglobal("LoginScreenFrameProgress"):IsShown() do
        threadpool:wait(1)
      end
      NewLoginSystem_SDKLoginCallBack(type, appId, authCode, result)
    end)
    return
  end
end

local faceBook_LoginType = -1
local is_facebook_login = false
local facebook_id, facebook_token, facebook_nickname

function ConstructorFacebookAccountInfo(loginType)
  faceBook_LoginType = loginType
  is_facebook_login = false
  facebook_id = nil
  facebook_token = nil
  facebook_nickname = nil
end

function DestructFacebookAccountInfo()
  faceBook_LoginType = -1
  is_facebook_login = false
  facebook_id = nil
  facebook_token = nil
  facebook_nickname = nil
end

function GetFacebookLoginInfo()
  return is_facebook_login, facebook_token, facebook_id, facebook_nickname
end

function AccountFrameBindingFaceBookAcountBtn_OnClick()
  if IsProtectMode() then
    ShowGameTips(GetS(20211), 3)
    return
  end
  ConstructorFacebookAccountInfo(1)
  SdkManager:sdkAccountBinding(1)
  EmailBindingAwardClass.enterBindFaceBookFlag = false
end

function BindingFaceBookGoogleFrameCloseBtn_OnClick()
  getglobal("BindingFaceBookGoogleFrame"):Hide()
end

function BindingFrameSwitchBtn_OnClick()
  if 1 == faceBook_LoginType then
    ConstructorFacebookAccountInfo(1)
    SdkManager:sdkAccountBinding(1)
    EmailBindingAwardClass.enterBindFaceBookFlag = false
  end
end

function BindingFaceBookGoogleFrameBindingBtn_OnClick()
  if 1 == faceBook_LoginType then
    local nickName = getglobal("BindingFaceBookGoogleFrameFaceBookOrGoogleId"):GetText()
    local uin = getglobal("BindingFaceBookGoogleFrameUin"):GetText()
    if AccountManager.bind_facebook then
      g_ASLog("BindingFace luoshun BindingFaceBookGoogleFrameBindingBtn_OnClick AccountManager:bind_facebook facebook_id=" .. facebook_id .. ", facebook_token=" .. facebook_token .. [[

 nickName=]] .. nickName)
      local commonParam
      if g_generateCommonParamForServer then
        local scene_info = {
          scene_id = "9999",
          card_id = "tech_login_page",
          comp_id = "Success",
          event_code = "success",
          cid_type = "",
          cid = ""
        }
        commonParam = g_generateCommonParamForServer(scene_info, ABTestMgr.GetAccountHitIdStr(ABTestConst.E_ABTestSource.Account), "user")
      end
      g_ASLog("BindingFace commonParam", commonParam)
      local code = AccountManager:bind_facebook(facebook_id, facebook_token, nickName, commonParam)
      g_ASLog("BindingFace AccountManager:bind_facebook result : " .. code)
      if code == ErrorCode.OK then
        getglobal("BindingFaceBookGoogleFrame"):Hide()
        DestructFacebookAccountInfo()
        ShowGameTips(GetS(3428), 3)
        EmailBindingAwardReportBindedResult(2, 1)
        local miniUIAccountBind = GetInst("MiniUIManager"):GetCtrl("MiniUIAccountBind")
        if GetInst("MiniUIManager"):IsShown("MiniUIAccountBind") then
          miniUIAccountBind:Refresh()
          print("BindingFaceBookGoogleFrameBindingBtn_OnClick refresh MiniUIAccountBind")
        end
      elseif t_ErrorCodeToString then
        ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
        EmailBindingAwardReportBindedResult(2, 2, code)
      else
        ShowGameTips(GetS(3436), 3)
        EmailBindingAwardReportBindedResult(2, 2, 1)
      end
    end
  end
end

function BindingFaceBookGoogleFrame_OnHide()
  getglobal("BindingFaceBookGoogleFrameFaceBookOrGoogleId"):SetText("")
  if faceBook_LoginType == 1 then
    DestructFacebookAccountInfo()
  end
  facebook_token = nil
end

function HideBindingFaceBookBtn()
  local faceBookTitle = getglobal("SecuritySettingContentFaceBookTitle")
  local faceBookBkg = getglobal("SecuritySettingContentFaceBookBkg")
  local faceBookText = getglobal("SecuritySettingContentBindedFaceBook")
  local bindFaceBookButton = getglobal("SecuritySettingContentBindingFaceBookBtn")
  local bindFaceBookIcon = getglobal("SecuritySettingContentBindedFaceBookIcon")
  faceBookTitle:Hide()
  faceBookBkg:Hide()
  faceBookText:Hide()
  bindFaceBookButton:Hide()
  bindFaceBookIcon:Hide()
end

function BindingPhoneEmailFrameFaceBookBindingBtn_OnClick()
  BindingPhoneEmailFrameCloseBtn_OnClick()
  AccountFrameBindingFaceBookAcountBtn_OnClick()
end

function AccountLoginFrameFaceBookLoginBtn_OnClick()
  standReportEvent("10000", "tech_login_page", "", "login_active", {
    standby1 = {
      login_type = 3,
      ping = AccountManager:getSelfPing()
    }
  })
  ConstructorFacebookAccountInfo(2)
  if LoginService:UseLoginV2() then
    local function callback_up()
      LoginManager.reportData.clickTime = os.time()
      
      LoginManager.reportData.loginType = 3
      LoginManager.reportData.accountType = 1
      SdkManager:sdkAccountBinding(2)
      gFacebookLoginStartTime = os.time()
      standReportEvent("10000", "tech_login_page", "", "login_active", {
        standby1 = {
          login_type = 3,
          ping = AccountManager:getSelfPing()
        }
      })
    end
    
    local content = GenerateUBBStr(GetS(6558))
    ShowCustomLoginTips(content, nil, GetS(430), GetS(3018), callback_up, nil, false, true)
  else
    MessageBox(7, GetS(6558))
    getglobal("MessageBoxFrame"):SetClientString("\230\181\183\229\164\150\229\136\135\230\141\162\229\184\144\229\143\183\228\186\140\231\186\167\231\161\174\229\174\154")
  end
  TechRecordUtils.RecordReq("10000", ETechRecordType.Login_FB)
end

function AccountLoginFrameGoogleLoginBtn_OnClick()
  CallMobileMethod("thirdAuthLogin", {loginType = "google"})
end

function AccountLoginFrameAppleLoginBtn_OnClick()
  CallMobileMethod("thirdAuthLogin", {loginType = "apple"})
end

function OnThirdAuthInfo(data)
  threadpool:work(function()
    if data.success and data.success == 1 then
      if data.loginType then
        if data.loginType == "apple" then
          local client_id = data.authInfo.client_id
          local code = data.authInfo.code
          if LoginService:UseLoginV2() then
            LoginService:startLoginV2({
              client_id = client_id,
              code = code,
              loginType = LoginService.LoginType.apple
            })
          end
        elseif data.loginType == "google" then
          local id_token = data.authInfo.id_token
          local client_id = data.authInfo.client_id
          if LoginService:UseLoginV2() then
            LoginService:startLoginV2({
              client_id = client_id,
              id_token = id_token,
              loginType = LoginService.LoginType.google
            })
          end
        end
      end
    elseif data.success == -1 then
      ShowGameTips(GetS(1000051))
    elseif data.success == 0 then
      ShowGameTips(GetS(1000052))
    end
  end)
end

function OnThirdAccountBindInfo(data)
  threadpool:work(function()
    if data.success and data.success == 1 and data.bindType then
      if data.bindType == "apple" then
        ShowNoTransparentLoadLoop()
        local code = data.authInfo.code
        local client_id = data.authInfo.client_id
        local result = AccountManager:bindApple(code, client_id, false)
        HideNoTransparentLoadLoop()
        if result == ErrorCode.OK then
          ShowGameTips(GetS(50403), 3)
          if AccountManager.data_update then
            AccountManager:data_update()
          end
          local miniUIAccountBind = GetInst("MiniUIManager"):GetCtrl("MiniUIAccountBind")
          if GetInst("MiniUIManager"):IsShown("MiniUIAccountBind") then
            miniUIAccountBind:Refresh()
          end
        else
          ShowLoginTips(GetS(t_ErrorCodeToString[result]))
        end
      elseif data.bindType == "google" then
        ShowNoTransparentLoadLoop()
        local id_token = data.authInfo.id_token
        local client_id = data.authInfo.client_id
        local result = AccountManager:bindGoogle(id_token, client_id, false)
        HideNoTransparentLoadLoop()
        if result == ErrorCode.OK then
          ShowGameTips(GetS(50402), 3)
          if AccountManager.data_update then
            AccountManager:data_update()
          end
          local miniUIAccountBind = GetInst("MiniUIManager"):GetCtrl("MiniUIAccountBind")
          if GetInst("MiniUIManager"):IsShown("MiniUIAccountBind") then
            miniUIAccountBind:Refresh()
          end
        else
          ShowLoginTips(GetS(t_ErrorCodeToString[result]))
        end
      end
    end
  end)
end

function GetFaceBookInfo(jsonstr, token)
  local function reportFacebookLoginFail(failMsg)
    local time = os.time() - LoginManager.reportData.clickTime
    
    standReportEvent("10000", "tech_login_page", "", "login_failed", {
      standby1 = {
        sec_dur = time,
        login_type = LoginManager.reportData.loginType,
        login_account_type = LoginManager.reportData.accountType,
        fail_msg = failMsg
      }
    })
  end
  
  threadpool:work(function()
    if token == "onCancel" then
      ShowGameTips(GetS(6563), 3)
      reportFacebookLoginFail(token)
      TechRecordUtils.RecordResp("10000", ETechRecordType.Login_FB, ETechRecordCode.Cancel, {detail = "onCancel", detail_code = 6563})
      return
    elseif token == "onError" then
      ShowGameTips(GetS(1000051), 3)
      reportFacebookLoginFail(token)
      TechRecordUtils.RecordResp("10000", ETechRecordType.Login_FB, ETechRecordCode.Data_ERROR, {detail = "onError", detail_code = 1000051})
      return
    else
      local token_str = ""
      if token and type(token) == "string" then
        token_str = token
      end
      if token_str == "" then
        TechRecordUtils.RecordResp("10000", ETechRecordType.Login_FB, ETechRecordCode.Data_Empty, {detail = "empty", detail_code = 1000051})
      end
    end
    local FBSwitchBtn = getglobal("BindingFaceBookGoogleFrameSwitchBtn")
    FBSwitchBtn:Hide()
    if nil ~= jsonstr and nil ~= token then
      local userDates = JSON:decode(jsonstr)
      local userId = userDates.userId
      local nickName = userDates.nickName
      ShowGameTips(GetS(6562), 3)
      local uin = AccountManager:getUin()
      local keyName = "GuideMap_" .. tostring(uin)
      setkv(keyName, 1)
      g_ASLog("binding_info Token: " .. token .. ", userId : " .. userId .. ", Uin : " .. uin .. ", faceBook_LoginType=" .. faceBook_LoginType)
      facebook_id = userId
      facebook_token = token
      facebook_nickname = nickName
      if 1 == faceBook_LoginType then
        TechRecordUtils.RecordResp("10000", ETechRecordType.Reg_FB, ETechRecordCode.OK)
        BindingFacebookAccount()
      elseif 2 == faceBook_LoginType then
        is_facebook_login = true
        if LoginService:UseLoginV2() then
          LoginService:startLoginV2({
            user_id = facebook_id,
            nickname = facebook_nickname,
            token = facebook_token,
            loginType = LoginService.LoginType.facebook
          })
          return
        end
        if AccountManager:requestEnterGame2New() then
          local result, code, msg = AccountManager:switchAccountByOpenString(facebook_id, facebook_token, facebook_nickname)
          if result and code == ErrorCode.OK then
            g_ASLog("-- facebook\232\180\166\229\143\183\229\136\135\230\141\162\230\136\144\229\138\159")
            AccountManager:enterGame2New()
            AccountManager:accountDirty()
            UpdateMiniReporUIN()
            g_ASLog("-- facebook\232\180\166\229\143\183\229\136\135\230\141\162\230\136\144\229\138\159 msg : ", msg, " IsEnableNewLogin :", IsEnableNewLogin and IsEnableNewLogin())
            if IsEnableNewLogin and IsEnableNewLogin() then
              TechRecordUtils.RecordResp("10000", ETechRecordType.Login_FB, ETechRecordCode.OK)
              LoginManager:InnerLoginLogic(msg)
            end
            local time = os.time() - LoginManager.reportData.clickTime
            standReportEvent("10000", "tech_login_page", "", "login_success", {
              standby1 = {
                sec_dur = time,
                login_type = LoginManager.reportData.loginType,
                login_account_type = LoginManager.reportData.accountType,
                ping = AccountManager:getSelfPing()
              }
            })
            ReportEventToAppsFlyerEx("10000", "tech_login_page", "", "login_success", nil, true)
            if gFunc_reportServerSingleMode then
              gFunc_reportServerSingleMode(false)
            end
          else
            if code then
              TechRecordUtils.RecordResp("10000", ETechRecordType.Login_FB, code)
            elseif result and type(result) == "string" then
              TechRecordUtils.RecordResp("10000", ETechRecordType.Login_FB, ETechRecordCode.Data_ERROR, {detail = result})
            elseif not result then
              TechRecordUtils.RecordResp("10000", ETechRecordType.Login_FB, ETechRecordCode.Data_Empty)
            else
              TechRecordUtils.RecordResp("10000", ETechRecordType.Login_FB, ETechRecordCode.Data_Code_Empty)
            end
            reportFacebookLoginFail()
            ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
          end
        else
          g_ASLog("GetFaceBookInfo 2 == faceBook_LoginType && AccountManager:requestEnterGame2New() == null")
        end
      end
    else
      TechRecordUtils.RecordResp("10000", ETechRecordType.Login_FB, ETechRecordCode.Data_ERROR, {
        detail = "not json or not token"
      })
    end
  end)
end

function BindingFacebookAccount()
  if AccountManager.bind_facebook then
    local commonParam
    if g_generateCommonParamForServer then
      local scene_info = {
        scene_id = "9999",
        card_id = "tech_login_page",
        comp_id = "Success",
        event_code = "success",
        cid_type = "",
        cid = ""
      }
      commonParam = g_generateCommonParamForServer(scene_info, ABTestMgr.GetAccountHitIdStr(ABTestConst.E_ABTestSource.Account), "user")
    end
    local code = AccountManager:bind_facebook(facebook_id, facebook_token, facebook_nickname, commonParam)
    if code == ErrorCode.OK then
      DestructFacebookAccountInfo()
      ShowGameTips(GetS(50401), 3)
      EmailBindingAwardReportBindedResult(2, 1)
      local miniUIAccountBind = GetInst("MiniUIManager"):GetCtrl("MiniUIAccountBind")
      if GetInst("MiniUIManager"):IsShown("MiniUIAccountBind") then
        miniUIAccountBind:Refresh()
        print("BindingFaceBookGoogleFrameBindingBtn_OnClick refresh MiniUIAccountBind")
      end
    elseif t_ErrorCodeToString then
      ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
      EmailBindingAwardReportBindedResult(2, 2, code)
    else
      ShowGameTips(GetS(3436), 3)
      EmailBindingAwardReportBindedResult(2, 2, 1)
    end
  end
end

function ResetBindingPhoneEmailFrame(type)
  getglobal("BindingPhoneEmailFrameChenDi"):SetHeight(480)
  getglobal("BindingPhoneEmailFramePhoneOrEmailTips"):Show()
  local tipsObj = getglobal("BindingPhoneEmailFramePhoneOrEmailTips")
  if type == 1 then
    tipsObj:SetText(GetS(3571))
  elseif type == 2 then
    tipsObj:SetText(GetS(3567))
  elseif type == 3 then
    tipsObj:SetText(GetS(100213))
  elseif type == 4 then
    tipsObj:SetText(GetS(100212))
  end
end

function BindingPhoneEmailFrameCloseBtn_OnClick()
  HidePhtoneBindingAwardFrame()
end

function BindingPhoneEmailFramePhoneEdit_OnEnterPressed()
  SetCurEditBox("BindingPhoneEmailFrameVCEdit")
end

function BindingPhoneEmailFramePhoneEdit_OnTabPressed()
  SetCurEditBox("BindingPhoneEmailFrameVCEdit")
end

function BindingPhoneEmailFrameEmailEdit_OnEnterPressed()
  SetCurEditBox("BindingPhoneEmailFrameVCEdit")
end

function BindingPhoneEmailFrameEmailEdit_OnTabPressed()
  SetCurEditBox("BindingPhoneEmailFrameVCEdit")
end

function BindingFrameRequestVCBtn_OnClick()
  if BindingType == 0 then
    local phoneEdit = getglobal("BindingPhoneEmailFramePhoneEdit")
    local mobile = phoneEdit:GetText()
    if phoneEdit.IsCoderEditMethod and phoneEdit:IsCoderEditMethod() then
      mobile = phoneEdit:GetPassWord()
    end
    if CheckMobileValid(mobile) then
      local result = AccountManager:requestMobileVerificationCode(mobile, 1)
      if result == ErrorCode.OK then
        getglobal("BindingPhoneEmailFrameRequestVCBtn"):Disable()
        getglobal("BindingPhoneEmailFrameRequestVCBtnNormal"):SetGray(true)
        ShowGameTips(GetS(3431), 3)
        RequestCoolDown = 60
        CoolTimeUpdate(RequestCoolDown, 0)
      else
        ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[result]), 3)
      end
    else
      ShowGameTips(GetS(3419), 3)
    end
  elseif BindingType == 1 then
    local emailEdit = getglobal("BindingPhoneEmailFrameEmailEdit")
    local email = emailEdit:GetText()
    if emailEdit.IsCoderEditMethod and emailEdit:IsCoderEditMethod() then
      email = emailEdit:GetPassWord()
    end
    if CheckEmailValid(email) then
      local result = AccountManager:requestEmailVerificationCode(email, 1)
      if result == 0 then
        getglobal("BindingPhoneEmailFrameRequestVCBtn"):Disable()
        getglobal("BindingPhoneEmailFrameRequestVCBtnNormal"):SetGray(true)
        ShowGameTips(GetS(3431), 3)
        RequestCoolDown = 60
        CoolTimeUpdate(RequestCoolDown, 0)
      else
        ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
      end
    else
      ShowGameTips(GetS(3420), 3)
    end
  elseif BindingType == 3 then
    local phoneEdit = getglobal("BindingPhoneEmailFramePhoneEdit")
    local mobile = phoneEdit:GetText()
    if phoneEdit.IsCoderEditMethod and phoneEdit:IsCoderEditMethod() then
      mobile = phoneEdit:GetPassWord()
    end
    if CheckMobileValid(mobile) then
      local result = AccountManager:requestMobileVerificationCode(mobile, 2)
      if result == ErrorCode.OK then
        getglobal("BindingPhoneEmailFrameRequestVCBtn"):Disable()
        getglobal("BindingPhoneEmailFrameRequestVCBtnNormal"):SetGray(true)
        ShowGameTips(GetS(3431), 3)
        RequestCoolDown = 60
        CoolTimeUpdate(RequestCoolDown, 0)
      else
        ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
      end
    else
      ShowGameTips(GetS(3419), 3)
    end
  elseif BindingType == 4 then
    local emailEdit = getglobal("BindingPhoneEmailFrameEmailEdit")
    local email = emailEdit:GetText()
    if emailEdit.IsCoderEditMethod and emailEdit:IsCoderEditMethod() then
      email = emailEdit:GetPassWord()
    end
    if CheckEmailValid(email) then
      local result = AccountManager:requestEmailVerificationCode(email, 2)
      if result == 0 then
        getglobal("BindingPhoneEmailFrameRequestVCBtn"):Disable()
        getglobal("BindingPhoneEmailFrameRequestVCBtnNormal"):SetGray(true)
        ShowGameTips(GetS(3431), 3)
        RequestCoolDown = 60
        CoolTimeUpdate(RequestCoolDown, 0)
      else
        ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
      end
    else
      ShowGameTips(GetS(3420), 3)
    end
  end
end

function BindingPhoneEmailFrameVCEdit_OnEnterPressed()
  BindingPhoneEmailFrameBindingBtn_OnClick()
end

function BindingPhoneEmailFrameVCEdit_OnTabPressed()
  local edit = getglobal("BindingPhoneEmailFramePhoneEdit")
  if edit:IsShown() then
    SetCurEditBox("BindingPhoneEmailFramePhoneEdit")
  else
    SetCurEditBox("BindingPhoneEmailFrameEmailEdit")
  end
end

function BindingPhoneEmailFrameBindingBtn_OnClick()
  if BindingType == 0 then
    local phoneEdit = getglobal("BindingPhoneEmailFramePhoneEdit")
    local mobile = phoneEdit:GetText()
    if phoneEdit.IsCoderEditMethod and phoneEdit:IsCoderEditMethod() then
      mobile = phoneEdit:GetPassWord()
    end
    if CheckMobileValid(mobile) then
      local vcEdit = getglobal("BindingPhoneEmailFrameVCEdit")
      local vc = vcEdit:GetText()
      if vcEdit.IsCoderEditMethod and vcEdit:IsCoderEditMethod() then
        vc = vcEdit:GetPassWord()
      end
      if CheckVCValid(vc) then
        local code = AccountManager:requestMobileVerifyCode(mobile, vc, 1)
        if code == ErrorCode.OK then
          getglobal("BindingPhoneEmailFrame"):Hide()
          ShowGameTips(GetS(3428), 3)
          BpReportEventOnHold("authphone")
        elseif t_ErrorCodeToString then
          ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
        else
          ShowGameTips(GetS(3421), 3)
        end
        if AccountManager.data_update then
          AccountManager:data_update()
        end
      else
        ShowGameTips(GetS(3421), 3)
      end
    else
      ShowGameTips(GetS(3419), 3)
    end
  elseif BindingType == 1 then
    local emailEdit = getglobal("BindingPhoneEmailFrameEmailEdit")
    local email = emailEdit:GetText()
    if emailEdit.IsCoderEditMethod and emailEdit:IsCoderEditMethod() then
      email = emailEdit:GetPassWord()
    end
    if CheckEmailValid(email) then
      local vcEdit = getglobal("BindingPhoneEmailFrameVCEdit")
      local vc = vcEdit:GetText()
      if vcEdit.IsCoderEditMethod and vcEdit:IsCoderEditMethod() then
        vc = vcEdit:GetPassWord()
      end
      if CheckVCValid(vc) then
        local code = AccountManager:requestVerifyEmail(email, vc, 1)
        if code == ErrorCode.OK then
          getglobal("BindingPhoneEmailFrame"):Hide()
          ShowGameTips(GetS(3428), 3)
          BpReportEventOnHold("authmail")
        elseif t_ErrorCodeToString then
          ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
        else
          ShowGameTips(GetS(3421), 3)
        end
      else
        ShowGameTips(GetS(3421), 3)
      end
    else
      ShowGameTips(GetS(3420), 3)
    end
  elseif BindingType == 3 then
    local phoneEdit = getglobal("BindingPhoneEmailFramePhoneEdit")
    local mobile = phoneEdit:GetText()
    if phoneEdit.IsCoderEditMethod and phoneEdit:IsCoderEditMethod() then
      mobile = phoneEdit:GetPassWord()
    end
    if CheckMobileValid(mobile) then
      local vcEdit = getglobal("BindingPhoneEmailFrameVCEdit")
      local vc = vcEdit:GetText()
      if vcEdit.IsCoderEditMethod and vcEdit:IsCoderEditMethod() then
        vc = vcEdit:GetPassWord()
      end
      if CheckVCValid(vc) then
        local code = AccountManager:requestMobileVerifyCode(mobile, vc, 2)
        if code == ErrorCode.OK then
          getglobal("BindingPhoneEmailFrame"):Hide()
          ShowGameTips(GetS(100214), 3)
        else
        end
      else
        ShowGameTips(GetS(3421), 3)
      end
    else
      ShowGameTips(GetS(3419), 3)
    end
    if AccountManager.data_update then
      IdentityNameAuthClass:SetStatisticsPopupScene(IdentityNameAuthClass.StatisticsPopupScene.bindedPhone)
      AccountManager:data_update()
    end
  elseif BindingType == 4 then
    local emailEdit = getglobal("BindingPhoneEmailFrameEmailEdit")
    local email = emailEdit:GetText()
    if emailEdit.IsCoderEditMethod and emailEdit:IsCoderEditMethod() then
      email = emailEdit:GetPassWord()
    end
    if CheckEmailValid(email) then
      local vcEdit = getglobal("BindingPhoneEmailFrameVCEdit")
      local vc = vcEdit:GetText()
      if vcEdit.IsCoderEditMethod and vcEdit:IsCoderEditMethod() then
        vc = vcEdit:GetPassWord()
      end
      if CheckVCValid(vc) then
        print("BindingPhoneEmailFrameBindingBtn_OnClick4", email, vc)
        local code = AccountManager:requestVerifyEmail(email, vc, 2)
        if code == ErrorCode.OK then
          getglobal("BindingPhoneEmailFrame"):Hide()
          ShowGameTips(GetS(100214), 3)
        else
        end
      else
        ShowGameTips(GetS(3421), 3)
      end
    else
      ShowGameTips(GetS(3420), 3)
    end
  end
end

function BindingPhoneEmailFrame_OnLoad()
end

function BindingPhoneEmailFrame_OnShow()
  local getglobal = _G.getglobal
  getglobal("BindingPhoneEmailFrameRequestVCBtn"):Enable()
  getglobal("BindingPhoneEmailFrameRequestVCBtnNormal"):SetGray(false)
  local buttonText = getglobal("BindingPhoneEmailFrameRequestVCBtnText")
  buttonText:SetText(GetS(3417))
  SetArchiveDealMsg(false)
  if RequestCoolDown > 0 then
    local buttonText = getglobal("BindingPhoneEmailFrameRequestVCBtnText")
    buttonText:SetText(GetS(3430) .. "(" .. math.floor(RequestCoolDown) .. ")")
    getglobal("BindingPhoneEmailFrameRequestVCBtn"):Disable()
    getglobal("BindingPhoneEmailFrameRequestVCBtnNormal"):SetGray(true)
  else
    buttonText:SetText(GetS(3430))
    getglobal("BindingPhoneEmailFrameRequestVCBtn"):Enable()
    getglobal("BindingPhoneEmailFrameRequestVCBtnNormal"):SetGray(false)
  end
  TemplateEditBoxCoderBtn_OnShow(getglobal("BindingPhoneEmailFramePhoneEdit"), getglobal("BindingPhoneEmailFramePhoneCoderBtn"))
  TemplateEditBoxCoderBtn_OnShow(getglobal("BindingPhoneEmailFrameEmailEdit"), getglobal("BindingPhoneEmailFrameEmailCoderBtn"))
  TemplateEditBoxCoderBtn_OnShow(getglobal("BindingPhoneEmailFrameVCEdit"), getglobal("BindingPhoneEmailFrameVCCoderBtn"))
end

function BindingPhoneEmailFrame_OnHide()
  getglobal("BindingPhoneEmailFramePhoneEdit"):Clear()
  getglobal("BindingPhoneEmailFrameEmailEdit"):Clear()
  getglobal("BindingPhoneEmailFrameVCEdit"):Clear()
  BindingType = -1
  SetArchiveDealMsg(true)
end

function BindingPhoneEmailFrame_OnUpdate()
end

function GetMobileVCBtn_OnClick()
  local mobile = getglobal("bindingMobileNumberEdit"):GetText()
  if CheckMobileValid(mobile) then
    if AccountManager:requestMobileVerificationCode(mobile) then
      ShowGameTips(GetS(3427), 3)
    end
  else
    ShowGameTips(GetS(3419), 3)
  end
end

function AccountBindingMobileBtn_OnClick()
  local mobile = getglobal("bindingMobileNumberEdit"):GetText()
  if CheckMobileValid(mobile) then
    local vc = getglobal("bindingMobileVCEdit"):GetText()
    if CheckVCValid(vc) then
      if AccountManager:requestBindingMobile(mobile, vc) then
        AccountManager:addFeedBack()
      end
    else
      ShowGameTips(GetS(3421), 3)
    end
  else
    ShowGameTips(GetS(3419), 3)
  end
end

function GetEmailVCBtn_OnClick()
  local email = getglobal("bindingEmailAddressEdit"):GetText()
  if CheckEmailValid(email) then
    if AccountManager:requestEmailVerificationCode(email) then
      AccountManager:addFeedBack()
    end
  else
    ShowGameTips(GetS(3420), 3)
  end
end

function AccountBindingEmailBtn_OnClick()
  local email = getglobal("bindingEmailAddressEdit"):GetText()
  local vc = getglobal("bindingEmailVCEdit"):GetText()
  if CheckEmailValid(email) then
    if CheckVCValid(vc) then
      if AccountManager:requestBindingEmail(mobile, vc) then
        AccountManager:addFeedBack()
      else
      end
    else
      ShowGameTips(GetS(3421), 3)
    end
  else
    ShowGameTips(GetS(3420), 3)
  end
end

function CheckMobileValid(mobile)
  return string.match(mobile, "[1][3,4,5,6,7,8,9]%d%d%d%d%d%d%d%d%d") == mobile
end

function CheckEmailValid(email)
  return string.match(email, "[A-Za-z0-9%_%.%%%+%-]+@[A-Za-z0-9%.%%%+%-]+%.%w%w%w?%w?") == email
end

function CheckVCValid(vc)
  return string.match(vc, "%d%d%d%d%d%d") == vc
end

function CheckMinihaoValid(minihao)
  return string.match(minihao, "[0-9]+") == minihao
end

function BindingPhoneEmailFramePhoneCoderBtn_OnClick()
  TemplateEditBoxCoderBtn_OnClick(getglobal("BindingPhoneEmailFramePhoneEdit"), this)
end

function BindingPhoneEmailFramePhoneCoderBtn_OnShow()
  TemplateEditBoxCoderBtn_OnShow(getglobal("BindingPhoneEmailFramePhoneEdit"), this)
end

function BindingPhoneEmailFrameEmailCoderBtn_OnClick()
  TemplateEditBoxCoderBtn_OnClick(getglobal("BindingPhoneEmailFrameEmailEdit"), this)
end

function BindingPhoneEmailFrameEmailCoderBtn_OnShow()
  TemplateEditBoxCoderBtn_OnShow(getglobal("BindingPhoneEmailFrameEmailEdit"), this)
end

function BindingPhoneEmailFrameVCCoderBtn_OnClick()
  TemplateEditBoxCoderBtn_OnClick(getglobal("BindingPhoneEmailFrameVCEdit"), this)
end

function BindingPhoneEmailFrameVCCoderBtn_OnShow()
  TemplateEditBoxCoderBtn_OnShow(getglobal("BindingPhoneEmailFrameVCEdit"), this)
end

TP4399LoginType = 0
local tp_info = {}

function ClearTPInfo()
  tp_info = {}
end

function IsTPLogin()
  if next(tp_info) == nil then
    Log("IsTPLogin false")
    return false
  else
    Log("IsTPLogin true")
    return true
  end
end

function action_SetAccountAuth_SandBox(uid, token, sign)
  local result = AccountManager:setAccountAuth_SandBox(uid, token, sign)
  if SandboxMgr then
    local ret = {result}
    SandboxMgr:doActionRet(GE_SET_GAME_ACCOUNTAUTH, JSON:encode(ret))
  end
end

function LoginResult4399(result, uid, token, userName)
  Log("LoginResult4399:" .. result .. " " .. uid .. " " .. token .. " " .. userName)
  ClearTPInfo()
  if TP4399LoginType > 0 then
    if result == -1 then
      ShowGameTips(GetS(3740), 3)
    elseif result == 1 then
      tp_info = {
        UID = uid,
        Token = token,
        UserName = userName
      }
      if TP4399LoginType == 1 then
        getglobal("Login4399Frame"):Show()
      elseif TP4399LoginType == 2 then
        if StorePayInfo.OnePayInfo then
          local t = StorePayInfo.OnePayInfo
          SdkPay(t.Name, t.Money, t.TradeId, t.Type)
        end
      elseif TP4399LoginType == 3 then
        local md5 = gFunc_getmd5("4399Game" .. tp_info.UID)
        local openString = "state=" .. md5 .. "&uid=" .. tp_info.UID
        Log("4399:changeAccount: accoutname:" .. tp_info.UserName .. "  openString:" .. openString)
        local m_userName = "4399Game" .. tp_info.UserName
        local result, code, msg = AccountManager:switchAccountByOpenString(m_userName, openString)
        if code == ErrorCode.OK and msg and type(msg) == "string" and IsEnableNewLogin and IsEnableNewLogin() then
          LoginManager:InnerLoginLogic(msg)
        end
      end
    end
  end
end

function Login4399FrameCloseBtn_OnClick()
  getglobal("Login4399Frame"):Hide()
end

function Login4399FrameBindingBtn_OnClick()
  if AccountManager:isBindTPAccount() then
    ShowGameTips(GetS(3751), 3)
    getglobal("Login4399Frame"):Hide()
  elseif IsTPLogin() then
    local md5 = gFunc_getmd5("4399Game" .. tp_info.UID)
    local openString = "state=" .. md5 .. "&uid=" .. tp_info.UID
    Log("bindRealAccount: accoutname:" .. tp_info.UserName .. "  openString:" .. openString)
    local userName = "4399Game" .. tp_info.UserName
    local result = CSMgr:bindRealAccount(userName, openString)
    Log("bindRealAccount result:" .. result)
    if result == -1 then
      return
    elseif result == 0 then
      text = GetS(3428)
      getglobal("Login4399Frame"):Hide()
      Update4399LoginBtn()
    elseif result == 7 then
      text = GetS(3744)
    else
      text = GetS(3272)
    end
    ShowGameTips(text, 3)
  else
    TP4399LoginType = 1
    SdkManager:sdkLogin()
  end
end

function Login4399FrameSwitchBtn_OnClick()
  TP4399LoginType = 1
  SdkManager:sdkSwitch()
  getglobal("Login4399Frame"):Hide()
end

function Login4399Frame_OnLoad()
  Login4399Frame_AddGameEvent()
end

function Login4399Frame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.TPLogin, function(context)
    NewEventBridgeOldEvent(GameEventType.TPLogin, context)
    arg1 = GameEventType.TPLogin
    Login4399Frame_OnEvent()
  end)
end

function Login4399Frame_OnEvent()
  if arg1 == "GE_TPLOGIN" then
    local ge = GameEventQue:getCurEvent()
    local result = ge.body.tplogin.result
    local uid = ge.body.tplogin.uid
    local token = ge.body.tplogin.token
    local username = ge.body.tplogin.username
    LoginResult4399(result, uid, token, username)
  end
end

function Login4399Frame_OnShow()
  getglobal("Login4399FrameSwitchBtn"):Hide()
  if AccountManager:isBindTPAccount() then
    getglobal("Login4399FrameBindingBtn"):SetPoint("bottom", "Login4399FrameChenDi", "bottom", 0, -10)
    local name = string.gsub(AccountManager:getAccountName(), "4399Game", "")
    getglobal("Login4399FrameDesc"):SetText(GetS(3742, name, AccountManager:getUin()), 98, 65, 48)
    getglobal("Login4399FrameBindingBtnText"):SetText(GetS(3010))
  elseif IsTPLogin() then
    getglobal("Login4399FrameDesc"):SetText(GetS(3743, tp_info.UserName, AccountManager:getUin()), 98, 65, 48)
    getglobal("Login4399FrameBindingBtnText"):SetText(GetS(3415))
    getglobal("Login4399FrameBindingBtn"):SetPoint("bottom", "Login4399FrameChenDi", "bottom", -180, -10)
    getglobal("Login4399FrameSwitchBtn"):Show()
  else
    TP4399LoginType = 1
    SdkManager:sdkLogin()
  end
end

function Check4399AccountFrameCloseBtn_OnClick()
  getglobal("Check4399AccountFrame"):Hide()
end

function Check4399AccountFrame_OnShow()
  local InfoText = getglobal("Check4399AccountFrameInfoText")
  if nil ~= InfoText then
    InfoText:SetText(GetS(5231), 98, 65, 48)
  end
end

function Check4399AccountFrameCheckBtn_OnClick()
  local EditText = getglobal("Check4399AccountFrameEdit"):GetText()
  if nil == EditText or 0 == #EditText then
    MessageBox(4, GetS(5234))
    return
  end
  if AccountManager:bindcheck(EditText) then
    TP4399LoginType = 3
    SdkManager:sdkSwitch()
  else
    MessageBox(4, GetS(5235))
  end
end

function CoolTimeUpdate(time, type_coro)
  threadpool:work(function()
    while 0 <= time do
      time = time - 1
      print("luoshun time", time, type_coro)
      UpdateVerifyCodeCoolDown(type_coro)
      threadpool:wait(1)
    end
  end)
end

function UpdateVerifyCodeCoolDown(type_coro)
  if RequestCoolDown > 0 and type_coro == 0 then
    RequestCoolDown = RequestCoolDown - 1
    local content = getglobal("BindingPhoneEmailFrame")
    if content:IsShown() then
      local buttonText = getglobal("BindingPhoneEmailFrameRequestVCBtnText")
      buttonText:SetText(GetS(3430) .. "(" .. RequestCoolDown .. ")")
      if RequestCoolDown <= 0 then
        buttonText:SetText(GetS(3430))
        getglobal("BindingPhoneEmailFrameRequestVCBtn"):Enable()
        getglobal("BindingPhoneEmailFrameRequestVCBtnNormal"):SetGray(false)
      end
    end
  end
  if 0 < LoginRequestCoolDown and type_coro == 1 then
    LoginRequestCoolDown = LoginRequestCoolDown - 1
    if getglobal("PhoneValidateFrame") then
      local text = getglobal("PhoneValidateFrameRequestVCBtnText")
      if 0 >= LoginRequestCoolDown then
        text:SetText(GetS(3430))
        getglobal("PhoneValidateFrameRequestVCBtn"):Enable()
        getglobal("PhoneValidateFrameRequestVCBtnNormal"):SetGray(false)
      else
        text:SetText(GetS(3430) .. "(" .. LoginRequestCoolDown .. ")")
      end
    end
  end
  if 0 < ResetRequestCoolDown and type_coro == 2 then
    ResetRequestCoolDown = ResetRequestCoolDown - 1
    print("luoshun ResetRequestCoolDown=", ResetRequestCoolDown)
    local text = getglobal("PhoneValidateFrameRequestVCBtnText")
    if 0 >= ResetRequestCoolDown then
      text:SetText(GetS(3430))
      getglobal("PhoneValidateFrameRequestVCBtn"):Enable()
      getglobal("PhoneValidateFrameRequestVCBtnNormal"):SetGray(false)
    else
      text:SetText(GetS(3430) .. "(" .. ResetRequestCoolDown .. ")")
    end
  end
  if 0 < ResetRequestCoolDown_Email and type_coro == 3 then
    ResetRequestCoolDown_Email = ResetRequestCoolDown_Email - 1
    local text1 = getglobal("EmailValidateFrameRequestVCBtnText")
    if 0 >= ResetRequestCoolDown_Email then
      text1:SetText(GetS(3430))
      getglobal("EmailValidateFrameRequestVCBtn"):Enable()
      getglobal("EmailValidateFrameRequestVCBtnNormal"):SetGray(false)
      print("luoshun ResetRequestCoolDown_Email=", ResetRequestCoolDown_Email)
    else
      text1:SetText(GetS(3430) .. "(" .. ResetRequestCoolDown_Email .. ")")
      print("luoshun ResetRequestCoolDown_Email=", ResetRequestCoolDown_Email)
    end
  end
  if 0 < RequestLodinCoolDown and type_coro == 4 then
    RequestLodinCoolDown = RequestLodinCoolDown - 1
    local text1 = getglobal("LoginSafetyCheckFrameRequestVCBtnText")
    if 0 >= RequestLodinCoolDown then
      text1:SetText(GetS(3430))
      getglobal("LoginSafetyCheckFrameRequestVCBtn"):Enable()
      getglobal("LoginSafetyCheckFrameRequestVCBtnNormal"):SetGray(false)
    else
      text1:SetText(GetS(3430) .. "(" .. RequestLodinCoolDown .. ")")
    end
  end
end

function AccountLoginFrameLoginContentPassWordCoderBtn_OnShow()
  TemplateEditBoxCoderBtn_OnShow(getglobal("AccountLoginFrameLoginContentPasswordEdit"), this)
end

function AccountLoginFrameLoginContentPassWordCoderBtn_OnClick()
  TemplateEditBoxCoderBtn_OnClick(getglobal("AccountLoginFrameLoginContentPasswordEdit"), this)
end

function AccountLoginFrameLoginContentStrAnswerCoderBtn_OnShow()
  TemplateEditBoxCoderBtn_OnShow(getglobal("AccountLoginFrameLoginContentStrAnswer"), this)
end

function AccountLoginFrameLoginContentStrAnswerCoderBtn_OnClick()
  TemplateEditBoxCoderBtn_OnClick(getglobal("AccountLoginFrameLoginContentStrAnswer"), this)
end

function DropDown_Hide()
  setkv("DropDown_OnClick", false)
  DropDown_OnClick()
end

function QQOptionConfig()
  return check_apiid_ver_conditions(ns_version.QQ_Entry_Option)
end

function WeChatOptionConfig()
  return check_apiid_ver_conditions(ns_version.WeChat_Entry_Option)
end

function DropDown_OnClick()
  local datadef = AccountManager:get_account_history_list()
  local mininum = #datadef
  if 10 < mininum then
    mininum = 10
  end
  if mininum < 3 then
    getglobal("AccountLoginFrameLoginContentDropDownBoxPlane"):SetSize(200, 204)
  else
    getglobal("AccountLoginFrameLoginContentDropDownBoxPlane"):SetSize(200, mininum * 68)
  end
  for i = 1, mininum do
    getglobal("AccountLoginFrameLoginContentDropDownBoxDropDownBox" .. i):SetPoint("topleft", "AccountLoginFrameLoginContentDropDownBoxPlane", "topleft", 0, (i - 1) * 68)
    if datadef[i].NickName ~= nil and datadef[i].Uin ~= nil then
      getglobal("AccountLoginFrameLoginContentDropDownBoxDropDownBox" .. i .. "Title1"):SetText(ReplaceFilterString(datadef[i].NickName))
      getglobal("AccountLoginFrameLoginContentDropDownBoxDropDownBox" .. i .. "Title2"):SetText(datadef[i].Uin)
      getglobal("AccountLoginFrameLoginContentDropDownBoxDropDownBox" .. i):Show()
    end
  end
  if getglobal("AccountLoginFrameLoginContentDropDownBkg"):IsShown() then
    setkv("DropDown_OnClick", false)
    getglobal("AccountLoginFrameLoginContentDropDownBkg"):Hide()
    getglobal("AccountLoginFrameLoginBtn"):Show()
    getglobal("AccountLoginFrameLoginContentNumberPwdLogin"):Show()
    getglobal("AccountLoginFrameLoginContentTextPwdLogin"):Show()
    if WeChatOptionConfig() then
      getglobal("AccountLoginFrameLoginContentWeChatLogin"):Show()
    end
    if QQOptionConfig() then
      getglobal("AccountLoginFrameLoginContentQQLogin"):Show()
    end
    if GetIWorldConfig():getGameData("LoginMethod") == 0 then
      getglobal("AccountLoginFrameLoginContentPassWordCoderBtn"):Show()
      getglobal("AccountLoginFrameLoginContentPasswordEdit"):Show()
      getglobal("AccountLoginFrameLoginContentPasswordEditBkg"):Show()
    else
      getglobal("AccountLoginFrameLoginContentQ1"):Show()
      getglobal("AccountLoginFrameLoginContentStrAnswerCoderBtn"):Show()
      getglobal("AccountLoginFrameLoginContentStrAnswer"):Show()
      getglobal("AccountLoginFrameLoginContentStrAnswerBkg"):Show()
    end
    for i = 1, 10 do
      getglobal("AccountLoginFrameLoginContentDropDownBoxDropDownBox" .. i):Hide()
    end
  else
    setkv("DropDown_OnClick", true)
    getglobal("AccountLoginFrameLoginContentDropDownBkg"):Show()
    getglobal("AccountLoginFrameLoginContentDropDownBox"):Show()
    getglobal("AccountLoginFrameLoginBtn"):Hide()
    getglobal("AccountLoginFrameLoginContentNumberPwdLogin"):Hide()
    getglobal("AccountLoginFrameLoginContentTextPwdLogin"):Hide()
    getglobal("AccountLoginFrameLoginContentWeChatLogin"):Hide()
    getglobal("AccountLoginFrameLoginContentQQLogin"):Hide()
    if getglobal("AccountLoginFrameLoginContentPasswordTitle"):IsShown() then
      getglobal("AccountLoginFrameLoginContentPassWordCoderBtn"):Hide()
      getglobal("AccountLoginFrameLoginContentPasswordEdit"):Hide()
      getglobal("AccountLoginFrameLoginContentPasswordEditBkg"):Hide()
    else
      getglobal("AccountLoginFrameLoginContentQ1"):Hide()
      getglobal("AccountLoginFrameLoginContentQ1List"):Hide()
      getglobal("AccountLoginFrameLoginContentQ1ListBkg"):Hide()
      getglobal("AccountLoginFrameLoginContentStrAnswerCoderBtn"):Hide()
      getglobal("AccountLoginFrameLoginContentStrAnswer"):Hide()
      getglobal("AccountLoginFrameLoginContentStrAnswerBkg"):Hide()
    end
  end
end

function DropdownBox_OnClick()
  DropDown_OnClick()
  local btnName = this:GetName()
  local num = tonumber(string.sub(btnName, -1))
  if num == 0 then
    num = 10
  end
  local datadef = AccountManager:get_account_history_list()
  if datadef ~= nil and AccountManager:requestEnterGame2New() then
    local uin = datadef[num].Uin
    if type(uin) == "number" and 1000 <= uin then
      ns_playercenter.uin = uin
      ns_playercenter.func.WWW_get_player_profile(uin, refresh_WWW_get_self_profile)
    end
    local result, errorcode = AccountManager:switch_account_by_history(uin, datadef[num].Passwd)
    if errorcode and errorcode == ErrorCode.OK then
      AccountManager:enterGame2New()
      AccountManager:accountDirty()
      getglobal("LoginScreenFrame"):Hide()
    end
  end
end

function AccountLoginFrameLayout(isNumberPwd)
  local frameWorkHeight = 496
  local contentBkgHeight = 370
  local loginContainerHeight = 256
  local loginMethod = getglobal("AccountLoginFrameLoginContentLoginMethodTitle")
  local numLoginBtn = getglobal("AccountLoginFrameLoginContentNumberPwdLogin")
  local textLoginBtn = getglobal("AccountLoginFrameLoginContentTextPwdLogin")
  local wechatLoginBtn = getglobal("AccountLoginFrameLoginContentWeChatLogin")
  local qqLoginBtn = getglobal("AccountLoginFrameLoginContentQQLogin")
  local LoginBtn = getglobal("AccountLoginFrameLoginBtn")
  local facebookBtn = getglobal("AccountLoginFrameFaceBookLoginBtn")
  if isNumberPwd then
    frameWorkHeight = 496
    contentBkgHeight = 370
    loginContainerHeight = 256
    getglobal("AccountLoginFrameChenDi"):SetHeight(frameWorkHeight)
    getglobal("AccountLoginFramecontentBkg"):SetHeight(contentBkgHeight)
    getglobal("AccountLoginFrameLoginContent"):SetHeight(loginContainerHeight)
    loginMethod:SetPoint("topright", "AccountLoginFrameLoginContentPasswordTitle", "topright", 0, 60)
  else
    frameWorkHeight = 566
    contentBkgHeight = 440
    loginContainerHeight = 326
    getglobal("AccountLoginFrameChenDi"):SetHeight(frameWorkHeight)
    getglobal("AccountLoginFramecontentBkg"):SetHeight(contentBkgHeight)
    getglobal("AccountLoginFrameLoginContent"):SetHeight(loginContainerHeight)
    loginMethod:SetPoint("topright", "AccountLoginFrameLoginContentStrAnswerTitle", "topright", 0, 60)
  end
  numLoginBtn:SetPoint("left", "AccountLoginFrameLoginContentLoginMethodTitle", "right", 27, 0)
  textLoginBtn:SetPoint("left", "AccountLoginFrameLoginContentNumberPwdLogin", "right", 24, 0)
  if WeChatOptionConfig() then
    wechatLoginBtn:SetPoint("left", "AccountLoginFrameLoginContentTextPwdLogin", "right", 24, 0)
    wechatLoginBtn:Show()
  end
  if QQOptionConfig() then
    if not WeChatOptionConfig() then
      qqLoginBtn:SetPoint("left", "AccountLoginFrameLoginContentTextPwdLogin", "right", 24, 0)
    else
      qqLoginBtn:SetPoint("left", "AccountLoginFrameLoginContentWeChatLogin", "right", 24, 0)
    end
    qqLoginBtn:Show()
  end
  LoginBtn:SetPoint("bottom", "AccountLoginFramecontentBkg", "bottom", 9, -20)
  facebookBtn:SetPoint("center", "AccountLoginFrameLoginBtn", "center", -240, 15)
end

function AccountLoginFramePWSwitchBtn_OnClick(...)
  local StrQuestion = getglobal("AccountLoginFrameLoginContentQ1")
  local QTitle = getglobal("AccountLoginFrameLoginContentStrQuestionTitle")
  local ABkg = getglobal("AccountLoginFrameLoginContentStrAnswerBkg")
  local ATitle = getglobal("AccountLoginFrameLoginContentStrAnswerTitle")
  local Answer = getglobal("AccountLoginFrameLoginContentStrAnswer")
  local AnswerCoderBtn = getglobal("AccountLoginFrameLoginContentStrAnswerCoderBtn")
  local PWTitle = getglobal("AccountLoginFrameLoginContentPasswordTitle")
  local PWBkg = getglobal("AccountLoginFrameLoginContentPasswordEditBkg")
  local PWEdit = getglobal("AccountLoginFrameLoginContentPasswordEdit")
  local PWCoderBtn = getglobal("AccountLoginFrameLoginContentPassWordCoderBtn")
  local list = {
    "AccountLoginFrameLoginContentQ1List",
    "AccountLoginFrameLoginContentQ1ListBkg",
    "AccountLoginFrameLoginContentDropDownBkg"
  }
  local clientID = this:GetClientID()
  for i = 1, #list do
    if getglobal(list[i]):IsShown() then
      if i == 3 then
        DropDown_OnClick()
      else
        getglobal(list[i]):Hide()
      end
    end
  end
  if GetIWorldConfig():getGameData("LoginMethod") == 1 and clientID == 112 then
    Log("change to digitalpassword-logining:")
    GetIWorldConfig():setGameData("LoginMethod", 0)
    StrQuestion:Hide()
    QTitle:Hide()
    ABkg:Hide()
    ATitle:Hide()
    Answer:Hide()
    AnswerCoderBtn:Hide()
    PWTitle:Show()
    PWBkg:Show()
    PWEdit:Show()
    PWCoderBtn:Show()
    getglobal("AccountLoginFrameLoginContentTextPwdLogin"):Enable()
    getglobal("AccountLoginFrameLoginContentNumberPwdLogin"):Disable()
    AccountLoginFrameLayout(true)
  elseif GetIWorldConfig():getGameData("LoginMethod") == 0 and clientID == 113 then
    Log("change to textpassword-logining:")
    GetIWorldConfig():setGameData("LoginMethod", 1)
    StrQuestion:Show()
    QTitle:Show()
    ABkg:Show()
    ATitle:Show()
    Answer:Show()
    AnswerCoderBtn:Show()
    PWTitle:Hide()
    PWBkg:Hide()
    PWEdit:Hide()
    PWCoderBtn:Hide()
    getglobal("AccountLoginFrameLoginContentTextPwdLogin"):Disable()
    getglobal("AccountLoginFrameLoginContentNumberPwdLogin"):Enable()
    AccountLoginFrameLayout(false)
  end
end

function AccountLoginFrameStrQDropDown_OnClick(...)
  local list = getglobal("AccountLoginFrameLoginContentQ1List")
  local listBkg = getglobal("AccountLoginFrameLoginContentQ1ListBkg")
  if list:IsShown() then
    list:Hide()
    listBkg:Hide()
    getglobal("AccountLoginFrameLoginContentStrAnswer"):Show()
    getglobal("AccountLoginFrameLoginContentStrAnswerCoderBtn"):Show()
    getglobal("AccountLoginFrameLoginContentNumberPwdLogin"):Show()
    getglobal("AccountLoginFrameLoginContentTextPwdLogin"):Show()
    if WeChatOptionConfig() then
      getglobal("AccountLoginFrameLoginContentWeChatLogin"):Show()
    end
    if QQOptionConfig() then
      getglobal("AccountLoginFrameLoginContentQQLogin"):Show()
    end
  else
    list:Show()
    listBkg:Show()
    getglobal("AccountLoginFrameLoginContentStrAnswer"):Hide()
    getglobal("AccountLoginFrameLoginContentStrAnswerCoderBtn"):Hide()
    getglobal("AccountLoginFrameLoginContentNumberPwdLogin"):Hide()
    getglobal("AccountLoginFrameLoginContentTextPwdLogin"):Hide()
    getglobal("AccountLoginFrameLoginContentWeChatLogin"):Hide()
    getglobal("AccountLoginFrameLoginContentQQLogin"):Hide()
  end
end

function StrQuestionTemplate1_OnClick(...)
  local name = this:GetName()
  local qName = getglobal(name .. "Content"):GetText()
  getglobal("AccountLoginFrameLoginContentQ1Content"):SetText(qName)
  getglobal("AccountLoginFrameLoginContentQ1Content"):SetTextColor(185, 185, 185)
  getglobal("AccountLoginFrameLoginContentStrAnswer"):Show()
  getglobal("AccountLoginFrameLoginContentStrAnswerCoderBtn"):Show()
  getglobal("AccountLoginFrameLoginContentNumberPwdLogin"):Show()
  getglobal("AccountLoginFrameLoginContentTextPwdLogin"):Show()
  if WeChatOptionConfig() then
    getglobal("AccountLoginFrameLoginContentWeChatLogin"):Show()
  end
  if QQOptionConfig() then
    getglobal("AccountLoginFrameLoginContentQQLogin"):Show()
  end
  getglobal("AccountLoginFrameLoginContentQ1ListBkg"):Hide()
  getglobal("AccountLoginFrameLoginContentQ1List"):Hide()
end

function AccountLoginFrameStrQuestion_OnUpdate(...)
end

function StrAnswer_OnFocusLost(...)
end

function StrAnswer_OnEnterPressed(...)
end

function AccountLoginFrameQList_OnShow(...)
end

function AccountLoginFrameQuestion_OnHide(...)
  local answer = getglobal("AccountLoginFrameLoginContentStrAnswer")
  local question = getglobal("AccountLoginFrameLoginContentQ1Content")
  question:SetTextColor(185, 185, 185)
  question:SetText(GetS(9016))
  answer:Clear()
end

function AccountFrameSafetyCheckAcountBtn_OnClick()
  getglobal("AccountLoginFrameSafetyCheckTips"):Show()
end

function AccountFrameSafetyCheckAcountTipsBtn_OnClick()
  getglobal("AccountLoginFrameSafetyCheckTips"):Hide()
end

function EmailValidateFrameEmailEdit_OnEnterPressed()
end

function EmailValidateFrameEmailEdit_OnTabPressed()
end

function EmailValidateFrameVCEdit_OnEnterPressed()
end

function EmailValidateFrameVCEdit_OnTabPressed()
end

function EmailValidateFrameEmailCoderBtn_OnClick()
  TemplateEditBoxCoderBtn_OnClick(getglobal("EmailValidateFrameEmailEdit"), this)
end

function EmailValidateFrameEmailCoderBtn_OnShow()
  TemplateEditBoxCoderBtn_OnShow(getglobal("EmailValidateFrameEmailEdit"), this)
end

function EmailValidateFrameVCCoderBtn_OnClick()
  TemplateEditBoxCoderBtn_OnClick(getglobal("EmailValidateFrameVCEdit"), this)
end

function EmailValidateFrameVCCoderBtn_OnShow()
  TemplateEditBoxCoderBtn_OnShow(getglobal("EmailValidateFrameVCEdit"), this)
end

function LoginSafetyCheckFrame_OnShow()
  AccountSafetyCheck.VCCheckState = LoginSafetyCheck.State.Show
  UpLoginSafetyCheckFrame(AccountSafetyUIManage.CheckType)
  TemplateEditBoxCoderBtn_OnShow(getglobal("LoginSafetyCheckFramePhoneEdit"), getglobal("LoginSafetyCheckFramePhoneCoderBtn"))
  TemplateEditBoxCoderBtn_OnShow(getglobal("LoginSafetyCheckFrameEmailEdit"), getglobal("LoginSafetyCheckFrameEmailCoderBtn"))
  TemplateEditBoxCoderBtn_OnShow(getglobal("LoginSafetyCheckFrameVCEdit"), getglobal("LoginSafetyCheckFrameVCCoderBtn"))
end

function LoginSafetyCheckFrame_OnHide()
  AccountSafetyCheck.VCCheckState = LoginSafetyCheck.State.Hide
end

function UpLoginSafetyCheckFrame(type)
  if type == 1 or type == 3 then
    getglobal("LoginSafetyCheckFrameCheckTypeShiftText"):SetText("#L" .. GetS(100208))
    getglobal("LoginSafetyCheckFramePhoneOrEmailTitle"):SetText(GetS(3413))
    getglobal("LoginSafetyCheckFramePhoneEdit"):SetText("")
    getglobal("LoginSafetyCheckFramePhoneEdit"):Show()
    getglobal("LoginSafetyCheckFramePhoneCoderBtn"):Show()
    getglobal("LoginSafetyCheckFrameEmailEdit"):Hide()
    getglobal("LoginSafetyCheckFrameEmailCoderBtn"):Hide()
  else
    getglobal("LoginSafetyCheckFrameCheckTypeShiftText"):SetText("#L" .. GetS(100207))
    getglobal("LoginSafetyCheckFramePhoneOrEmailTitle"):SetText(GetS(3414))
    getglobal("LoginSafetyCheckFrameEmailEdit"):SetText("")
    getglobal("LoginSafetyCheckFramePhoneEdit"):Hide()
    getglobal("LoginSafetyCheckFramePhoneCoderBtn"):Hide()
    getglobal("LoginSafetyCheckFrameEmailEdit"):Show()
    getglobal("LoginSafetyCheckFrameEmailCoderBtn"):Show()
  end
  getglobal("LoginSafetyCheckFrameVCEdit"):SetText("")
end

function LoginSafetyCheckFrameCloseBtn_OnClick()
  getglobal("LoginSafetyCheckFrame"):Hide()
end

function LoginSafetyCheckTypeShiftTextBtn_OnClick()
  local type = AccountSafetyUIManage.CheckType
  if type == 1 then
    AccountSafetyUIManage.CheckType = 2
  elseif type == 2 then
    AccountSafetyUIManage.CheckType = 1
  elseif type == 3 then
    AccountSafetyUIManage.CheckType = 4
  elseif type == 4 then
    AccountSafetyUIManage.CheckType = 3
  end
  UpLoginSafetyCheckFrame(AccountSafetyUIManage.CheckType)
end

function LoginSafetyCheckFrameRequestVCBtn_OnClick()
  local type = AccountSafetyUIManage.CheckType
  print("LoginSafetyCheckFrameRequestVCBtn_OnClick0", type)
  if type == 1 then
    local phoneEdit = getglobal("LoginSafetyCheckFramePhoneEdit")
    local mobile = phoneEdit:GetText()
    if phoneEdit.IsCoderEditMethod and phoneEdit:IsCoderEditMethod() then
      mobile = phoneEdit:GetPassWord()
    end
    if CheckMobileValid(mobile) then
      print("LoginSafetyCheckFrameRequestVCBtn_OnClick1", mobile)
      local result = AccountManager:requestMobileVerificationCode(mobile, 3)
      print("LoginSafetyCheckFrameRequestVCBtn_OnClick2", result)
      if result == ErrorCode.OK then
        getglobal("LoginSafetyCheckFrameRequestVCBtn"):Disable()
        getglobal("LoginSafetyCheckFrameRequestVCBtnNormal"):SetGray(true)
        ShowGameTips(GetS(3431), 3)
        RequestLodinCoolDown = 60
        CoolTimeUpdate(RequestLodinCoolDown, 4)
      elseif result == ErrorCode.PRECHECK_SMS_PHONENUM_BINDED_DIFF then
        ShowGameTips(GetS(3419), 3)
      else
        ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
      end
    else
      ShowGameTips(GetS(3419), 3)
    end
  elseif type == 2 then
    local emailEdit = getglobal("LoginSafetyCheckFrameEmailEdit")
    local email = emailEdit:GetText()
    if emailEdit.IsCoderEditMethod and emailEdit:IsCoderEditMethod() then
      email = emailEdit:GetPassWord()
    end
    if CheckEmailValid(email) then
      local result = AccountManager:requestEmailVerificationCode(email, 3)
      if result == 0 then
        getglobal("LoginSafetyCheckFrameRequestVCBtn"):Disable()
        getglobal("LoginSafetyCheckFrameRequestVCBtnNormal"):SetGray(true)
        ShowGameTips(GetS(3431), 3)
        RequestLodinCoolDown = 60
        CoolTimeUpdate(RequestLodinCoolDown, 4)
      elseif result == ErrorCode.PRECHECK_SMS_EMAIL_BINDED_DIFF then
        ShowGameTips(GetS(3420), 3)
      else
        ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
      end
    else
      ShowGameTips(GetS(3420), 3)
    end
  elseif type == 3 then
    local phoneEdit = getglobal("LoginSafetyCheckFramePhoneEdit")
    local mobile = phoneEdit:GetText()
    if phoneEdit.IsCoderEditMethod and phoneEdit:IsCoderEditMethod() then
      mobile = phoneEdit:GetPassWord()
    end
    if CheckMobileValid(mobile) then
      print("LoginSafetyCheckFrameRequestVCBtn_OnClick1", mobile)
      local result = AccountManager:requestMobileVerificationCode(mobile, 4)
      print("LoginSafetyCheckFrameRequestVCBtn_OnClick2", result)
      if result == ErrorCode.OK then
        getglobal("LoginSafetyCheckFrameRequestVCBtn"):Disable()
        getglobal("LoginSafetyCheckFrameRequestVCBtnNormal"):SetGray(true)
        ShowGameTips(GetS(3431), 3)
        RequestLodinCoolDown = 60
        CoolTimeUpdate(RequestLodinCoolDown, 4)
      elseif result == ErrorCode.PRECHECK_SMS_PHONENUM_BINDED_DIFF then
        ShowGameTips(GetS(3419), 3)
      else
        ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
      end
    else
      ShowGameTips(GetS(3419), 3)
    end
  elseif type == 4 then
    local emailEdit = getglobal("LoginSafetyCheckFrameEmailEdit")
    local email = emailEdit:GetText()
    if emailEdit.IsCoderEditMethod and emailEdit:IsCoderEditMethod() then
      email = emailEdit:GetPassWord()
    end
    if CheckEmailValid(email) then
      local result = AccountManager:requestEmailVerificationCode(email, 4)
      if result == 0 then
        getglobal("LoginSafetyCheckFrameRequestVCBtn"):Disable()
        getglobal("LoginSafetyCheckFrameRequestVCBtnNormal"):SetGray(true)
        ShowGameTips(GetS(3431), 3)
        RequestLodinCoolDown = 60
        CoolTimeUpdate(RequestLodinCoolDown, 4)
      elseif result == ErrorCode.PRECHECK_SMS_EMAIL_BINDED_DIFF then
        ShowGameTips(GetS(3420), 3)
      else
        ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
      end
    else
      ShowGameTips(GetS(3420), 3)
    end
  end
end

function LoginSafetyCheckFrameBindingBtn_OnClick()
  local type = AccountSafetyUIManage.CheckType
  print("LoginSafetyCheckFrameBindingBtn_OnClick1", type)
  if type == 1 then
    local phoneEdit = getglobal("LoginSafetyCheckFramePhoneEdit")
    local mobile = phoneEdit:GetText()
    if phoneEdit.IsCoderEditMethod and phoneEdit:IsCoderEditMethod() then
      mobile = phoneEdit:GetPassWord()
    end
    if CheckMobileValid(mobile) then
      local vcEdit = getglobal("LoginSafetyCheckFrameVCEdit")
      local vc = vcEdit:GetText()
      if vcEdit.IsCoderEditMethod and vcEdit:IsCoderEditMethod() then
        vc = vcEdit:GetPassWord()
      end
      if CheckVCValid(vc) then
        local code = AccountManager:requestMobileVerifyCode(mobile, vc, 3)
        if code == ErrorCode.OK then
          getglobal("LoginSafetyCheckFrame"):Hide()
          AccountSafetyCheck.VCCheckState = LoginSafetyCheck.State.Succeed
        else
          AccountSafetyCheck.VCCheckState = LoginSafetyCheck.State.Failure
        end
      else
        ShowGameTips(GetS(3421), 3)
      end
    else
      ShowGameTips(GetS(3419), 3)
    end
  elseif type == 2 then
    local emailEdit = getglobal("LoginSafetyCheckFrameEmailEdit")
    local email = emailEdit:GetText()
    if emailEdit.IsCoderEditMethod and emailEdit:IsCoderEditMethod() then
      email = emailEdit:GetPassWord()
    end
    if CheckEmailValid(email) then
      local vcEdit = getglobal("LoginSafetyCheckFrameVCEdit")
      local vc = vcEdit:GetText()
      if vcEdit.IsCoderEditMethod and vcEdit:IsCoderEditMethod() then
        vc = vcEdit:GetPassWord()
      end
      if CheckVCValid(vc) then
        print("LoginSafetyCheckFrameBindingBtn_OnClick", email, vc)
        local code = AccountManager:requestVerifyEmail(email, vc, 3)
        if code == ErrorCode.OK then
          getglobal("LoginSafetyCheckFrame"):Hide()
          AccountSafetyCheck.VCCheckState = LoginSafetyCheck.State.Succeed
        else
          AccountSafetyCheck.VCCheckState = LoginSafetyCheck.State.Failure
        end
      else
        ShowGameTips(GetS(3421), 3)
      end
    else
      ShowGameTips(GetS(3420), 3)
    end
  elseif type == 3 then
    local phoneEdit = getglobal("LoginSafetyCheckFramePhoneEdit")
    local mobile = phoneEdit:GetText()
    if phoneEdit.IsCoderEditMethod and phoneEdit:IsCoderEditMethod() then
      mobile = phoneEdit:GetPassWord()
    end
    if CheckMobileValid(mobile) then
      local vcEdit = getglobal("LoginSafetyCheckFrameVCEdit")
      local vc = vcEdit:GetText()
      if vcEdit.IsCoderEditMethod and vcEdit:IsCoderEditMethod() then
        vc = vcEdit:GetPassWord()
      end
      if CheckVCValid(vc) then
        local code = AccountManager:requestMobileVerifyCode(mobile, vc, 4)
        if code == ErrorCode.OK then
          getglobal("LoginSafetyCheckFrame"):Hide()
          local state = 0
          if AccountSafetyCheck:GetSwitchState() then
            state = 1
          end
          SetSwitchBtnState("SecuritySettingContentSafetyCheckSwitch", state)
          AccountSafetyCheck.VCCheckState = LoginSafetyCheck.State.Succeed
        else
          AccountSafetyCheck.VCCheckState = LoginSafetyCheck.State.Failure
        end
      else
        ShowGameTips(GetS(3421), 3)
      end
    else
      ShowGameTips(GetS(3419), 3)
    end
  elseif type == 4 then
    local emailEdit = getglobal("LoginSafetyCheckFrameEmailEdit")
    local email = emailEdit:GetText()
    if emailEdit.IsCoderEditMethod and emailEdit:IsCoderEditMethod() then
      email = emailEdit:GetPassWord()
    end
    if CheckEmailValid(email) then
      local vcEdit = getglobal("LoginSafetyCheckFrameVCEdit")
      local vc = vcEdit:GetText()
      if vcEdit.IsCoderEditMethod and vcEdit:IsCoderEditMethod() then
        vc = vcEdit:GetPassWord()
      end
      if CheckVCValid(vc) then
        print("LoginSafetyCheckFrameBindingBtn_OnClick", email, vc)
        local code = AccountManager:requestVerifyEmail(email, vc, 4)
        if code == ErrorCode.OK then
          getglobal("LoginSafetyCheckFrame"):Hide()
          local state = 0
          if AccountSafetyCheck:GetSwitchState() then
            state = 1
          end
          SetSwitchBtnState("SecuritySettingContentSafetyCheckSwitch", state)
          AccountSafetyCheck.VCCheckState = LoginSafetyCheck.State.Succeed
        else
          AccountSafetyCheck.VCCheckState = LoginSafetyCheck.State.Failure
        end
      else
        ShowGameTips(GetS(3421), 3)
      end
    else
      ShowGameTips(GetS(3420), 3)
    end
  end
end

function SetLoginSafetyCheckSwitchState()
  if not AccountManager:isBindAccount() then
    ShowGameTips(GetS(100202))
    return false
  end
  print("SetLoginSafetyCheckSwitchState", AccountManager:hasBindedPhone(), AccountManager:hasBindedEmail(), AccountManager:hasBindedFacebook())
  if AccountManager:hasBindedPhone() == 0 and AccountManager:hasBindedEmail() == 0 and AccountManager:hasBindedFacebook() == 0 then
    ShowGameTips(GetS(100203))
    return false
  end
  local state = false
  if not AccountSafetyCheck:GetSwitchState() then
    state = true
  end
  ShowLoginSafetyCheckFrame(2)
  return
end

function ShowLoginSafetyCheckFrame(frameType)
  local title = getglobal("LoginSafetyCheckFrameTitleFrameTitle")
  local tips = getglobal("LoginSafetyCheckFramePhoneOrEmailTips")
  local btnName = getglobal("LoginSafetyCheckFrameBindingBtnText")
  frameType = frameType or 1
  if frameType == 2 then
    AccountSafetyUIManage.CheckType = 3
    if IsOverseasVer() or isAbroadEvn() then
      AccountSafetyUIManage.CheckType = 4
      getglobal("LoginSafetyCheckFrameCheckTypeShiftText"):Hide()
    end
    title:SetText(GetS(100228))
    tips:SetText(GetS(100229))
    btnName:SetText(GetS(969))
  else
    AccountSafetyUIManage.CheckType = 1
    if IsOverseasVer() or isAbroadEvn() then
      AccountSafetyUIManage.CheckType = 2
      getglobal("LoginSafetyCheckFrameCheckTypeShiftText"):Hide()
    end
    title:SetText(GetS(100205))
    tips:SetText(GetS(100206))
    btnName:SetText(GetS(3565))
  end
  if _G.IsEnableNewAccountSystem and IsEnableNewAccountSystem() then
    if frameType == 1 then
      OpenLoginSafetyPanel("LoginSafety")
    end
  else
    getglobal("LoginSafetyCheckFrame"):Show()
  end
end

function LoginSafetyCheckFramePhoneCoderBtn_OnClick()
  TemplateEditBoxCoderBtn_OnClick(getglobal("LoginSafetyCheckFramePhoneEdit"), this)
end

function LoginSafetyCheckFramePhoneCoderBtn_OnShow()
  TemplateEditBoxCoderBtn_OnShow(getglobal("LoginSafetyCheckFramePhoneEdit"), this)
end

function LoginSafetyCheckFrameEmailCoderBtn_OnClick()
  TemplateEditBoxCoderBtn_OnClick(getglobal("LoginSafetyCheckFrameEmailEdit"), this)
end

function LoginSafetyCheckFrameEmailCoderBtn_OnShow()
  TemplateEditBoxCoderBtn_OnShow(getglobal("LoginSafetyCheckFrameEmailEdit"), this)
end

function LoginSafetyCheckFrameVCCoderBtn_OnClick()
  TemplateEditBoxCoderBtn_OnClick(getglobal("LoginSafetyCheckFrameVCEdit"), this)
end

function LoginSafetyCheckFrameVCCoderBtn_OnShow()
  TemplateEditBoxCoderBtn_OnShow(getglobal("LoginSafetyCheckFrameVCEdit"), this)
end

local PEGuidanceHappened = false

function PasswordErrorGuidance()
  PEGuidanceHappened = true
  local lsfIsShow = getglobal("LoginScreenFrame"):IsShown()
  local accSwitch = GetChannelConfig():getVersionParamInt("AccSwitch", 1)
  if IsEnableNewLogin and IsEnableNewLogin() then
    local newSwitch = GetInst("AccountSysConfig"):GetNewAccountSwtichStatus()
    print("PasswordErrorGuidance newSwitch", newSwitch)
    accSwitch = newSwitch and 1 or 0
  end
  local loginBtn = check_apiid_ver_conditions(ns_version.login_btn)
  ShowGameTipsWithoutFilter(GetS(25819))
  if not lsfIsShow and 1 ~= accSwitch then
  elseif lsfIsShow and not loginBtn then
  else
    LoginScreenFrameSwitchUserBtn_OnClick()
  end
end

function GetPEGuidanceHappened()
  return PEGuidanceHappened
end

function SetPEGuidanceHappened(state)
  PEGuidanceHappened = state
end

function AccountLoginFrameWeChatLogin_OnClick()
  if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
    return
  end
  if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
    return
  end
  print("===AccountLoginFrameWeChatLogin_OnClick===")
  local isInGame = 0
  if not getglobal("LoginScreenFrame"):IsShown() then
    isInGame = 1
  end
  local bind_source = 0
  if g_open_accountmanagerui_source == 3 then
    bind_source = 3
  else
    bind_source = 1
  end
  GetInst("QQWeChatLoginManager"):SetLoginQQWeChatSdkUserData("wechat", "Login", isInGame)
  if GetClientInfo():isPC() then
    local param = {
      method = "login",
      type = "wechat",
      op = 0,
      source_open = bind_source
    }
    GetInst("UIManager"):Open("QQWeChatLoginPC", param)
  else
    SdkManager:sdkLogin(2)
  end
end

function AccountLoginFrameQQLogin_OnClick()
  if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
    return
  end
  if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
    return
  end
  print("===AccountLoginFrameQQLogin_OnClick===")
  local isInGame = 0
  if not getglobal("LoginScreenFrame"):IsShown() then
    isInGame = 1
  end
  local bind_source = 0
  if g_open_accountmanagerui_source == 3 then
    bind_source = 3
  else
    bind_source = 1
  end
  GetInst("QQWeChatLoginManager"):SetLoginQQWeChatSdkUserData("qq", "Login", isInGame)
  if GetClientInfo():isPC() then
    local param = {
      method = "login",
      type = "qq",
      op = 0,
      source_open = bind_source
    }
    GetInst("UIManager"):Open("QQWeChatLoginPC", param)
  else
    SdkManager:sdkLogin(1)
  end
end

function AccountLoginFrameKuaishouLogin_OnClick()
  if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
    return
  end
  if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
    return
  end
  print("===AccountLoginFrameKuaishouLogin_OnClick===")
  local isInGame = 0
  if not getglobal("LoginScreenFrame"):IsShown() then
    isInGame = 1
  end
  local bind_source = 0
  if g_open_accountmanagerui_source == 3 then
    bind_source = 3
  else
    bind_source = 1
  end
  GetInst("QQWeChatLoginManager"):SetLoginQQWeChatSdkUserData("kuaishou", "Login", isInGame)
  if GetClientInfo():isAndroid() then
    threadpool:work(function()
      InvocationBuilder():setSignature("()V"):setClassName("org/appplay/platformsdk/MobileSDK"):setMethodName("KuaiShouLogout"):build():invokeStatic()
      threadpool:wait(1)
      InvocationBuilder():setSignature("()V"):setClassName("org/appplay/platformsdk/MobileSDK"):setMethodName("KuaiShouSwitchUserLogin"):build():invokeStatic()
    end)
  end
end

function AccountLoginFrame_OnEvent_logoutClearData()
  LoginService:SetLoginStatus(LoginService.LoginStatus.Logout)
  GetInst("UIManager"):DelCtrl("Shop")
  gClearLoopReqRewardDataCount()
  gResetFriendFirstShow()
  gResetAddGroupList()
  gUnRegisterServiceListeners()
  GetInst("MiniUIGuideMgr"):ResetGuideData()
  BindingOrUnbound = 0
  PCBindedResult = {platform = "", bindingOrUnBind = false}
  ResetMapService()
  if GetInst("UIManager"):GetCtrl("NSearchPlatform") then
    GetInst("UIManager"):GetCtrl("NSearchPlatform"):ResetSearch()
  end
  GetInst("BPMissionCfg"):SetNewLoginAccount(true)
  ShopClear()
  GetInst("ResourceService"):ClearServerData()
  if GetInst("UIManager"):GetCtrl("OfficialRewardCenter") then
    ResetGuanBanFuliData()
  end
  if GetInst("UIManager"):GetCtrl("ArchiveUseAction") then
    GetInst("UIManager"):DelCtrl("ArchiveUseAction")
  end
  if ARMotionCapture.ClearData then
    ARMotionCapture:ClearData()
  end
  local worldListRecentlyOpened = AccountManager:getMyRecentlyOpenedWorldList()
  if worldListRecentlyOpened then
    worldListRecentlyOpened:ResetDirtyFlag()
  end
  if AccountManager and AccountManager.resetCurWorldPassPortEndTime then
    AccountManager.resetCurWorldPassPortEndTime()
  end
  ResetOtherUserFlag()
  mapservice.selfMapInfoList = {}
  HideAccountRelevantFrame()
  if check_apiid_ver_conditions(ns_version.back_conf, false) then
    GetInst("ComeBackSysConfig"):SetSwitchAccountStatus(true)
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
  GetClientInfo():setAccount(1, "")
  MapServiceOnSwitchAccount()
  FriendServiceRefreshOnLogouAccount()
  AttentionConnoisseruOnSwitchAccount()
  CurPlaneLv = 0
  reset_login_sign()
  ns_ma.clear_data()
  ns_sift.func.cleanData()
  if ns_data then
    ns_data.self_profile = nil
    ns_data.player_map_prefs = nil
    ns_data.prize_comment_history = nil
    ns_data.mod_unlock_list = nil
  end
  ArchievementGetInstance().func:clearkvCache()
  local roomlist = {}
  CSCollectRoom:ResetList(roomlist, true)
  SwitchAccountHandle()
  MiniWorksSwitchAccountHandel()
  SetPEGuidanceHappened(false)
  if GetIWorldConfig():hasGameData("FirstOpenModsFrame") then
    GetIWorldConfig():setGameData("FirstOpenModsFrame", 0)
  end
  if GetInst("UIManager"):GetCtrl("KuaiShouBindMessageBox") then
    GetInst("UIManager"):DelCtrl("KuaiShouBindMessageBox")
  end
  GetInst("countryTreasureDataMgr"):Reset()
  GetInst("ActivityTimeLimitRechargeManager"):ClearUserData()
  AccountManager:setUserName(nil)
  AccountManager:setV2Token(nil)
  MiniMutualParams:SetAuth("")
  if AccountManager.account and AccountManager.account.islogin ~= nil then
    AccountManager.account.islogin = false
  end
  if gFunc_clearCountry then
    gFunc_clearCountry()
  end
  ns_sift.pop_advert_data = nil
  CanViewNoticeService:ReqNoticeInfo()
  CanViewMarketActivityMgr:OnSwitchAccount()
  GetInst("eventMgr"):dispatch(EnumGameEvent.MiniLobby_On_Switch_Account)
end

function CheckLoginPasswordInvalid(password)
  if not password then
    return false
  end
  local hasInvalidCode = false
  for i = 1, #password do
    local charcode = tonumber(string.byte(password, i, i))
    if charcode < 33 or 126 < charcode then
      hasInvalidCode = true
      break
    end
  end
  return hasInvalidCode == false
end

function CheckV2PasswordInvalid(password, minLen, maxLen)
  minLen = minLen or 8
  maxLen = maxLen or 16
  if minLen > #password or maxLen < #password then
    return 1, 1000090
  end
  local havenum = false
  local haveyinwenb = false
  local haveyinwend = false
  local havefuhao = false
  local havecount = 0
  for i = 1, #password do
    local charcode = tonumber(string.byte(password, i, i))
    if 48 <= charcode and charcode <= 57 then
      havenum = true
    elseif 65 <= charcode and charcode <= 90 then
      haveyinwenb = true
    elseif 97 <= charcode and charcode <= 122 then
      haveyinwend = true
    elseif charcode ~= 32 and charcode < 127 then
      havefuhao = true
    else
      havecount = -5
      break
    end
  end
  if havenum then
    havecount = havecount + 1
  end
  if haveyinwenb then
    havecount = havecount + 1
  end
  if haveyinwend then
    havecount = havecount + 1
  end
  if havefuhao then
    havecount = havecount + 1
  end
  if #password <= 0 then
    return 1, 32116
  end
  if havecount < 3 and haveyinwenb and haveyinwend or havecount < 2 then
    return 2, 1000104
  end
  if password and minLen <= #password and maxLen >= #password and 2 <= havecount then
    if havecount == 2 then
      return 0, 32118
    else
      return 0, 32119
    end
  else
    return 1, 32117
  end
end

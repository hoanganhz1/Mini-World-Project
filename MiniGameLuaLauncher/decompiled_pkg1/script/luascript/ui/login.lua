if not loadwwwcache then
  return
end
local class = loadwwwcache("class")
loadwwwcache("ui.base")
class.define("LoginScreenFrame", {
  OnInit = function(self)
    self:refresh({
      OnClick = function(this, arg1, arg2, arg3, arg4)
        if isEducationalVersion then
          return
        end
        print("LoginScreenFrame OnClick", this)
        local clickTime = os.time()
        standReportEvent("10000", "tech_login_page", "", "login_active", {
          standby1 = {
            login_type = 1,
            ping = AccountManager:getSelfPing()
          }
        })
        statisticsGameEventNew(954, GetClientInfo():getDeviceID() or "", GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
        StatisticsTools:send(true, true)
        if isShouQPlatform and isShouQPlatform() then
          if not isShouQAuthorize() then
            Log("return isShouQAuthorize")
            return
          elseif GetClientInfo():getNetworkState() == 0 and not LocalHasAccount() then
            Log("return getNetworkState == 0")
            return
          end
        end
        if _G.IsEnableNewAccountSystem and _G.IsEnableNewAccountSystem() then
          return
        end
        if isEnterGame then
          return
        end
        if getglobal("LoginScreenFrameProgress"):IsShown() or not isLoadFinish then
          return
        end
        if GetClientInfo():getDataTransferState() ~= 0 then
          waitForTransferData = true
          return
        end
        if IsEnableNewLogin and IsEnableNewLogin() and LoginManager:InterruptPrivatePolicyCheck() then
          return
        elseif IsOverseasVer() or GetClientInfo():isPC() then
        else
          local CltVersion = LuaInterface and LuaInterface.getCltVersion and LuaInterface:getCltVersion() or 0
          if CltVersion and 7168 <= CltVersion and getglobal("LoginScreenFrameAgreementContent"):IsShown() and not getglobal("LoginScreenFrameAgreementTickIcon"):IsShown() then
            ShowGameTips(GetS(3837), 3)
            if AnimMgr.stopByName then
              AnimMgr:stopByName("LoginScreenFrameAgreementTick")
            end
            if AnimMgr.playBlink then
              AnimMgr:playBlink("LoginScreenFrameAgreementTick", 1, 0.5)
            end
            return
          end
        end
        if getglobal("LoginScreenFrameInput"):IsShown() then
          return
        end
        if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
          if EnterStandAloneMode then
            EnterStandAloneMode(50211)
          end
          return
        end
        if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
          return
        end
        if HasNotCurrentAndHasHistory then
          if NewAccountSwitchCfg and NewAccountSwitchCfg:IsOpen() then
            NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_SWITCH, {})
          elseif _G.IsEnableNewAccountSystem and _G.IsEnableNewAccountSystem() then
            GetInst("UIManager"):Open("SwitchAccountUI")
          end
          return
        end
        if ConstructorFacebookAccountInfo and SdkManager.sdkAccountBinding and AccountManager.check_facebook_login and AccountManager:check_facebook_login() then
          ConstructorFacebookAccountInfo(2)
          if GetClientInfo():GetAppId() == 303 or GetClientInfo():GetAppId() == 345 or GetClientInfo():GetAppId() == 346 then
            SdkManager:sdkAccountBinding(2)
          end
        end
        if statisticsGameEvent then
          statisticsGameEvent(901, "%s", "requestEnterGame", "save", true, "save_uin", true, "%s", os.date("%Y%m%d%H%M%S", os.time()))
          if GetClientInfo():getNetworkState() == 0 then
            statisticsGameEvent(10300, "%s", "OfflineLoginEnterGame", "save", true)
          end
        end
        local GoogleAnalytics = _G.GoogleAnalytics
        if GoogleAnalytics then
          GoogleAnalytics:CreatePostBuilder():SetAction(GoogleAnalytics.Actions.LOGIN):Post()
        end
        
        local function doLogin()
          if AccountManager:requestEnterGame2New() then
            isEnterGame = true
            ShowNoTransparentLoadLoop()
            local code, msg, is_sdk_login = AccountManager:requestEnterGame()
            isEnterGame = false
            if AccountManager.check_written_off and AccountManager:check_written_off() then
              local cur_uin = AccountManager:getUin()
              if is_sdk_login then
                MessageBox(4, GetS(35518, cur_uin), function(btn)
                  if btn == "center" then
                    GetClientApp():GameExit(false)
                  end
                end)
              else
                local isIos = GetClientInfo():isApple()
                MessageBox(isIos and 47 or 46, GetS(35522, cur_uin), function(btn)
                  if btn == "left" then
                    GetClientApp():GameExit(false)
                  elseif btn == "right" or btn == "center" then
                    AccountManager:save_to_file("current", {})
                    AccountManager:delete_file("current")
                    AccountManager:delete_file("tmp1")
                    AccountManager:delete_file(string.format("account_%d", cur_uin))
                    os.remove(string.format("./data/u%d.acc", cur_uin))
                    if isIos then
                      GetClientInfo():saveUserAccountInfo({
                        data = {},
                        url = LuaInterface:geturl()
                      })
                    end
                    doLogin()
                  end
                end)
              end
              return
            end
            if code == ErrorCode.OK then
              standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "LogIn", "click", {standby3 = "1"})
              if LoginForceRealNameIns then
                LoginForceRealNameIns:CheckRealNameSuccess(true)
              end
              isInMainGame = true
              if StatisticsTools.appsFlyer then
                local apiId = GetClientInfo():GetAppId()
                if apiId == 345 or apiId == 346 or apiId == 303 or apiId == 307 or apiId == 310 or apiId == 313 or apiId == 336 or apiId == 399 then
                  StatisticsTools:appsFlyer("login")
                end
              end
              local uin = AccountManager:getUin()
              local nickName = AccountManager:getNickName()
              GetClientInfo():setAccount(uin, nickName)
              if not AccountManager:getNoviceGuideState("guideagreement") then
                AccountManager:setNoviceGuideState("guideagreement", true)
              end
              if StatisticsTools and StatisticsTools.reportFirebaseAnalytic then
                print("reportFirebaseAnalytic login_success")
                local params = {}
                params.login_from = "start_page"
                params.location = "log_in"
                local json = JSON:encode(params)
                StatisticsTools:reportFirebaseAnalytic("login_success", json)
              end
              AccountManager:enterGame2New()
              AccountManager:accountDirty()
              if AccountGameModeClass and AccountGameModeClass.ResetGameMode then
                AccountGameModeClass:ResetGameMode()
                if AccountGameModeClass.VisitorModeShowAuth then
                  AccountGameModeClass:VisitorModeShowAuth()
                end
              elseif GameModeClass and GameModeClass.ResetGameMode then
                GameModeClass:ResetGameMode()
              end
              if msg == "first_login" or nickName == "" then
                local loginDuration = os.time() - clickTime
                standReportEvent("10000", "tech_login_page", "", "login_success", {
                  standby1 = {
                    sec_dur = loginDuration,
                    login_type = 1,
                    login_account_type = 2,
                    ping = AccountManager:getSelfPing()
                  }
                })
                if ReportEventToAppsFlyerEx then
                  ReportEventToAppsFlyerEx("10000", "tech_login_page", "", "login_success", nil, true)
                end
                if gFunc_reportServerSingleMode then
                  gFunc_reportServerSingleMode(false)
                end
                getglobal("LoginScreenFrame"):Hide()
                if IsInIosSpecialReview and IsInIosSpecialReview() then
                  CreateRoleForIosReview()
                elseif NewbieGuideManager then
                  NewbieGuideManager:InitFirstNoviceFlag()
                  NewbieGuideManager:StartCreateRole()
                else
                  EnterCreateRoleView()
                end
                if t_autojump_service and t_autojump_service.play_together.anchorUin > 0 then
                  t_autojump_service.play_together.OnRespPlayTogether("frist_login")
                end
              else
                local loginDuration = os.time() - clickTime
                standReportEvent("10000", "tech_login_page", "", "login_success", {
                  standby1 = {
                    sec_dur = loginDuration,
                    login_type = 1,
                    login_account_type = 1,
                    ping = AccountManager:getSelfPing()
                  }
                })
                if ReportEventToAppsFlyerEx then
                  ReportEventToAppsFlyerEx("10000", "tech_login_page", "", "login_success", nil, true)
                end
                if gFunc_reportServerSingleMode then
                  gFunc_reportServerSingleMode(false)
                end
                if NewbieGuideManagerExt then
                  NewbieGuideManagerExt:InitAbTestFlag()
                  NewbieGuideManagerExt:InitPlayerNoviceFlagData()
                end
                if t_autojump_service == nil or t_autojump_service.play_together.anchorUin == 0 then
                  if CoroutineLoadRecommend then
                    CoroutineLoadRecommend()
                  end
                  getglobal("LoginScreenFrame"):Hide()
                end
                BuddyManager:getOfflineChat()
                if t_autojump_service == nil or t_autojump_service.play_together.anchorUin == 0 then
                  if IsInIosSpecialReview and IsInIosSpecialReview() then
                    if ShowLobby then
                      ShowLobby()
                    else
                      getglobal("LobbyFrame"):Show()
                    end
                  else
                    if NewbieGuideManager and NewbieGuideManager:IsSwitch() and SetGuideStep then
                      SetGuideStep(1)
                      enterGuideAgain = true
                      NewbieGuideManager:StartGoInGame()
                    elseif GetGuideStep and EnterGuideWorld then
                      local guideStep = GetGuideStep()
                      if guideStep and guideStep == 1 then
                        enterGuideAgain = true
                        EnterGuideWorld()
                      elseif guideStep and guideStep == 2 then
                        local worldInfo = AccountManager:getMyWorldList():getWorldDesc(0)
                        if worldInfo then
                          AccountManager:requestEnterWorld(worldInfo.worldid, false)
                          ShowLoadingFrame()
                          GameUIGuideStep = 1
                        end
                      else
                        if guideStep == 3 then
                          GameUIGuideStep = 1
                        elseif guideStep == 4 then
                          GameUIGuideStep = 2
                        elseif guideStep == 5 then
                          GameUIGuideStep = 3
                        elseif guideStep == 6 then
                          GameUIGuideStep = 4
                        elseif guideStep == 7 then
                          if CloseMiniLobbyGuide then
                            CloseMiniLobbyGuide()
                          else
                            MiniLobbyFrameGuideContentCloseBtn_OnClick()
                          end
                        end
                        if gIsSingleGame then
                          if ShowLobby then
                            ShowLobby()
                          else
                            getglobal("LobbyFrame"):Show()
                          end
                        elseif ShowMiniLobby then
                          ShowMiniLobby()
                        else
                          getglobal("MiniLobbyFrame"):Show()
                        end
                      end
                    elseif gIsSingleGame then
                      if ShowLobby then
                        ShowLobby()
                      else
                        getglobal("LobbyFrame"):Show()
                      end
                    elseif ShowMiniLobby then
                      ShowMiniLobby()
                    else
                      getglobal("MiniLobbyFrame"):Show()
                    end
                    if OnLoginAccountSvrSuccess and type(OnLoginAccountSvrSuccess) == "function" then
                      OnLoginAccountSvrSuccess()
                    end
                  end
                end
                if FriendServiceRefreshOnLogin then
                  FriendServiceRefreshOnLogin()
                end
                if 1 < uin and GetClientInfo():getApiId() == 15 then
                  local coinNum = AccountManager:getAccountData():getMiniCoin()
                  SdkManager:setSdkRoleInfo(nickName, "createRole", uin, coinNum)
                end
                if t_autojump_service and t_autojump_service.play_together.anchorUin > 0 then
                  HideNoTransparentLoadLoop()
                  if AccountManager:isLogin() then
                    print("kekeke AutoJoinRoom login roomserver")
                    if login2JoinRoom then
                      login2JoinRoom()
                    else
                      t_autojump_service.play_together.LoginRoomServer()
                    end
                  else
                    t_autojump_service.play_together.OnRespPlayTogether("login_fail")
                  end
                end
              end
            else
              standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "LogIn", "click", {standby3 = "2"})
              if code then
                ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
                if EnterStandAloneMode then
                  EnterStandAloneMode(50211)
                end
              end
              if t_autojump_service and t_autojump_service.play_together.anchorUin > 0 then
                t_autojump_service.play_together.OnRespPlayTogether("login_fail")
              end
              local loginDuration = os.time() - clickTime
              standReportEvent("10000", "tech_login_page", "", "login_failed", {
                standby1 = {
                  sec_dur = loginDuration,
                  login_type = 1,
                  login_account_type = 1,
                  fail_msg = code
                }
              })
            end
            HideNoTransparentLoadLoop()
          else
            MessageBox(4, DefMgr:getStringDef(158))
            getglobal("MessageBoxFrame"):SetClientString("\229\173\152\229\130\168\231\169\186\233\151\180\228\184\141\229\164\159")
            if t_autojump_service and t_autojump_service.play_together.anchorUin > 0 then
              t_autojump_service.play_together.OnRespPlayTogether("storage_not_enough")
            end
          end
        end
        
        if StatisticsTools and StatisticsTools.reportFirebaseAnalytic then
          StatisticsTools:reportFirebaseAnalytic("miniworld_enter_click", nil)
          print("reportFirebaseAnalytic login")
          local params = {}
          params.login_from = "start_page"
          params.location = "log_in"
          local json = JSON:encode(params)
          StatisticsTools:reportFirebaseAnalytic("login", json)
        end
        doLogin()
      end,
      Input = {
        UserNameEdit = {
          text = delegate(function()
            local current = AccountManager:load_from_file("current")
            local Uin = current and current.Uin or LuaInterface:getUin() or 0
            if Uin ~= 0 then
              if getShortUin then
                Uin = getShortUin(Uin)
              end
              return tostring(Uin)
            else
              return ""
            end
          end)
        },
        PasswordEdit = {
          password = delegate(function()
            local current = AccountManager:load_from_file("current")
            local passwd = current and current.Passwd or ""
            return passwd
          end)
        },
        LoginBtn = {
          OnClick = function()
            print("LoginScreenFrame.Input.LoginBtn.OnClick")
            if isEnterGame then
              return
            end
            if getglobal("LoginScreenFrameProgress"):IsShown() or not isLoadFinish then
              return
            end
            if GetClientInfo():getDataTransferState() ~= 0 then
              waitForTransferData = true
              return
            end
            if IsEnableNewLogin and IsEnableNewLogin() and LoginManager:InterruptPrivatePolicyCheck() then
              return
            elseif IsOverseasVer() or GetClientInfo():isPC() then
            else
              local CltVersion = LuaInterface and LuaInterface.getCltVersion and LuaInterface:getCltVersion() or 0
              if CltVersion and 7168 <= CltVersion and getglobal("LoginScreenFrameAgreementContent"):IsShown() and not getglobal("LoginScreenFrameAgreementTickIcon"):IsShown() then
                ShowGameTips(GetS(3837), 3)
                if AnimMgr.stopByName then
                  AnimMgr:stopByName("LoginScreenFrameAgreementTick")
                end
                if AnimMgr.playBlink then
                  AnimMgr:playBlink("LoginScreenFrameAgreementTick", 1, 0.5)
                end
                return
              end
            end
            if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
              if EnterStandAloneMode then
                EnterStandAloneMode(50211)
              end
              return
            end
            if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
              return
            end
            if statisticsGameEvent then
              statisticsGameEvent(901, "requestEnterGame", "save", true, "save_uin", true, "%s", os.date("%Y%m%d%H%M%S", os.time()))
            end
            if AccountManager:requestEnterGame2New() then
              isEnterGame = true
              ShowNoTransparentLoadLoop()
              local name = getglobal("LoginScreenFrameInputUserNameEdit"):GetText()
              local passwd = getglobal("LoginScreenFrameInputPasswordEdit"):GetPassWord()
              if getLongUin then
                name = getLongUin(name)
              end
              local uin = tonumber(name)
              if not uin then
                return
              end
              print("\232\190\147\229\133\165\231\154\132Uin", uin)
              if uin <= 1000 then
                print("Uin\229\176\143\228\186\1421000,\232\130\175\229\174\154\228\184\141\230\152\175\229\144\136\230\179\149\231\154\132")
                HideNoTransparentLoadLoop()
                return
              end
              local _, code, msg = AccountManager:setAccountPasswd(uin, passwd, "")
              isEnterGame = false
              if code == ErrorCode.OK then
                if LoginForceRealNameIns then
                  LoginForceRealNameIns:CheckRealNameSuccess(true)
                end
                isInMainGame = true
                if CoroutineLoadRecommend then
                  CoroutineLoadRecommend()
                end
                getglobal("LoginScreenFrame"):Hide()
                local uin = AccountManager:getUin()
                local nickName = AccountManager:getNickName()
                GetClientInfo():setAccount(uin, nickName)
                if not AccountManager:getNoviceGuideState("guideagreement") then
                  AccountManager:setNoviceGuideState("guideagreement", true)
                end
                AccountManager:enterGame2New()
                AccountManager:accountDirty()
                if msg == "first_login" or nickName == "" then
                  if NewbieGuideManager then
                    NewbieGuideManager:InitFirstNoviceFlag()
                    NewbieGuideManager:StartCreateRole()
                  else
                    EnterCreateRoleView()
                  end
                  if statisticsGameEvent then
                    statisticsGameEvent(901, "EnterSelectRole", "%s", os.date("%Y%m%d%H%M%S", os.time()), "save", true, "save_uin", true)
                  end
                  if GetClientInfo():getNetworkState() == 0 and statisticsGameEvent then
                    statisticsGameEvent("NoNetEnterSelectRole")
                  end
                else
                  BuddyManager:getOfflineChat()
                  if ShowMiniLobby then
                    ShowMiniLobby()
                  else
                    getglobal("MiniLobbyFrame"):Show()
                  end
                  if FriendServiceRefreshOnLogin then
                    FriendServiceRefreshOnLogin()
                  end
                end
                if OWorldList and OWorldList:getInstance().onLogin then
                  OWorldList:getInstance():onLogin(uin)
                elseif CSMgr.onLogin then
                  CSMgr:onLogin(uin)
                end
              elseif EnterStandAloneMode then
                EnterStandAloneMode(50211)
              end
              HideNoTransparentLoadLoop()
            else
              MessageBox(4, DefMgr:getStringDef(158))
              getglobal("MessageBoxFrame"):SetClientString("\229\173\152\229\130\168\231\169\186\233\151\180\228\184\141\229\164\159")
            end
          end
        }
      },
      Apply = {
        Done = {
          OnClick = function()
            print("\232\190\147\229\133\165\229\175\134\231\160\129\230\179\168\229\134\140")
            if getglobal("LoginScreenFrameApplyPasswordEdit1"):GetText() ~= getglobal("LoginScreenFrameApplyPasswordEdit2"):GetText() then
              ShowGameTips("\228\184\164\230\172\161\232\190\147\229\133\165\228\184\141\228\184\128\232\135\180", 3)
              return
            end
            if getglobal("LoginScreenFrameApplyPasswordEdit1"):GetText() == "" then
              ShowGameTips("\229\175\134\231\160\129\228\184\141\232\131\189\228\184\186\231\169\186", 3)
              return
            end
            if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
              if EnterStandAloneMode then
                EnterStandAloneMode(50211)
              end
              return
            end
            if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
              return
            end
            if AccountManager:requestEnterGame2New() then
              isEnterGame = true
              ShowNoTransparentLoadLoop()
              local passwd = getglobal("LoginScreenFrameApplyPasswordEdit1"):GetText()
              local code, msg = AccountManager:requestEnterGameByInputuin(0, passwd)
              isEnterGame = false
              if code == ErrorCode.OK then
                isInMainGame = true
                if CoroutineLoadRecommend then
                  CoroutineLoadRecommend()
                end
                getglobal("LoginScreenFrame"):Hide()
                local uin = AccountManager:getUin()
                local nickName = AccountManager:getNickName()
                GetClientInfo():setAccount(uin, nickName)
                AccountManager:enterGame2New()
                AccountManager:accountDirty()
                if msg == "first_login" or nickName == "" then
                  if NewbieGuideManager then
                    NewbieGuideManager:InitFirstNoviceFlag()
                    NewbieGuideManager:StartCreateRole()
                  else
                    EnterCreateRoleView()
                  end
                  StatisticsTools:gameEvent("EnterSelectRole")
                  local k = "OpenSelectRoleFrame"
                  local v = "1"
                  local http_req_url = g_http_root .. "miniw/php_cmd?act=report&" .. http_getS1(uin) .. "&k=" .. k .. "&v=" .. v
                  ns_http.func.rpc(http_req_url, nil)
                  if GetClientInfo():getNetworkState() == 0 then
                    StatisticsTools:gameEvent("NoNetworkEnterSelectRole")
                  end
                else
                  BuddyManager:getOfflineChat()
                  if ShowMiniLobby then
                    ShowMiniLobby()
                  else
                    getglobal("MiniLobbyFrame"):Show()
                  end
                end
              else
                ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
                if EnterStandAloneMode then
                  EnterStandAloneMode(50211)
                end
              end
              HideNoTransparentLoadLoop()
            else
              MessageBox(4, DefMgr:getStringDef(158))
              getglobal("MessageBoxFrame"):SetClientString("\229\173\152\229\130\168\231\169\186\233\151\180\228\184\141\229\164\159")
            end
          end
        }
      },
      EnterGameBtn = {
        OnClick = function()
          statisticsGameEventNew(954, GetClientInfo():getDeviceID() or "", GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
          StatisticsTools:send(true, true)
          standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "LogIn", "click")
          if isShouQPlatform and isShouQPlatform() and not isIOSShouQLogin then
            if not isShouQAuthorize() then
              Log("return isShouQAuthorize")
              return
            elseif GetClientInfo():getNetworkState() == 0 and not LocalHasAccount() then
              Log("return getNetworkState == 0")
              return
            end
          end
          if isDouyinCloudPlatform and isDouyinCloudPlatform() then
            getglobal("LoginScreenFrameEnterGameBtn"):Hide()
            GetClientInfo():CheckDouYinToken()
            threadpool:work(function()
              threadpool:wait(2)
              DouyinCloudLoginUpdateView()
            end)
            return
          end
          if isEnterGame then
            return
          end
          if getglobal("LoginScreenFrameProgress"):IsShown() or not isLoadFinish then
            return
          end
          if GetClientInfo():getDataTransferState() ~= 0 then
            waitForTransferData = true
            return
          end
          if IsEnableNewLogin and IsEnableNewLogin() and LoginManager:InterruptPrivatePolicyCheck() then
            return
          elseif IsOverseasVer() or GetClientInfo():isPC() then
          else
            local CltVersion = LuaInterface and LuaInterface.getCltVersion and LuaInterface:getCltVersion() or 0
            if CltVersion and 7168 <= CltVersion and getglobal("LoginScreenFrameAgreementContent"):IsShown() and not getglobal("LoginScreenFrameAgreementTickIcon"):IsShown() then
              ShowGameTips(GetS(3837), 3)
              if AnimMgr.stopByName then
                AnimMgr:stopByName("LoginScreenFrameAgreementTick")
              end
              if AnimMgr.playBlink then
                AnimMgr:playBlink("LoginScreenFrameAgreementTick", 1, 0.5)
              end
              return
            end
          end
          if getglobal("LoginScreenFrameInput"):IsShown() then
            return
          end
          if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
            if EnterStandAloneMode then
              EnterStandAloneMode(50211)
            end
            return
          end
          if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
            return
          end
          if HasNotCurrentAndHasHistory then
            if NewAccountSwitchCfg and NewAccountSwitchCfg:IsOpen() then
              NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_SWITCH, {})
            elseif _G.IsEnableNewAccountSystem and _G.IsEnableNewAccountSystem() then
              GetInst("UIManager"):Open("SwitchAccountUI")
            end
            return
          end
          if ConstructorFacebookAccountInfo and AccountManager.check_facebook_login and AccountManager:check_facebook_login() then
            ConstructorFacebookAccountInfo(2)
            if GetClientInfo():GetAppId() == 303 or GetClientInfo():GetAppId() == 345 or GetClientInfo():GetAppId() == 346 then
              SdkManager:sdkAccountBinding(2)
            end
          end
          if statisticsGameEvent then
            statisticsGameEvent(901, "%s", "requestEnterGame", "save", true, "save_uin", true, "%s", os.date("%Y%m%d%H%M%S", os.time()))
            if GetClientInfo():getNetworkState() == 0 then
              statisticsGameEvent(10300, "%s", "OfflineLoginEnterGame", "save", true)
            end
          end
          local GoogleAnalytics = _G.GoogleAnalytics
          if GoogleAnalytics then
            GoogleAnalytics:CreatePostBuilder():SetAction(GoogleAnalytics.Actions.LOGIN):Post()
          end
          
          local function doLogin()
            if AccountManager:requestEnterGame2New() then
              isEnterGame = true
              ShowNoTransparentLoadLoop()
              local cost_time = os.time()
              print("steam\231\153\187\229\189\149 login request")
              local code, msg, is_sdk_login, realCode = AccountManager:requestEnterGame()
              print("steam\231\153\187\229\189\149 login resp code=", code, ",msg=", msg, ",is_sdk_login=", is_sdk_login, ",realCode", realCode, ",cost=", os.time() - cost_time)
              isEnterGame = false
              if AccountManager.check_written_off and AccountManager:check_written_off() then
                local cur_uin = AccountManager:getUin()
                if is_sdk_login then
                  MessageBox(4, GetS(35518, cur_uin), function(btn)
                    if btn == "center" then
                      GetClientApp():GameExit(false)
                    end
                  end)
                else
                  local isIos = GetClientInfo():isApple()
                  MessageBox(isIos and 47 or 46, GetS(35522, cur_uin), function(btn)
                    if btn == "left" then
                      GetClientApp():GameExit(false)
                    elseif btn == "right" or btn == "center" then
                      AccountManager:save_to_file("current", {})
                      AccountManager:delete_file("current")
                      AccountManager:delete_file("tmp1")
                      AccountManager:delete_file(string.format("account_%d", cur_uin))
                      os.remove(string.format("./data/u%d.acc", cur_uin))
                      if isIos then
                        GetClientInfo():saveUserAccountInfo({
                          data = {},
                          url = LuaInterface:geturl()
                        })
                      end
                      doLogin()
                    end
                  end)
                end
                return
              end
              if code == ErrorCode.OK then
                if LoginForceRealNameIns then
                  LoginForceRealNameIns:CheckRealNameSuccess(true)
                end
                isInMainGame = true
                if StatisticsTools.appsFlyer then
                  local apiId = GetClientInfo():GetAppId()
                  if apiId == 345 or apiId == 346 or apiId == 303 or apiId == 307 or apiId == 310 or apiId == 313 or apiId == 336 or apiId == 399 then
                    StatisticsTools:appsFlyer("login")
                  end
                end
                local uin = AccountManager:getUin()
                local nickName = AccountManager:getNickName()
                GetClientInfo():setAccount(uin, nickName)
                if not AccountManager:getNoviceGuideState("guideagreement") then
                  AccountManager:setNoviceGuideState("guideagreement", true)
                end
                AccountManager:enterGame2New()
                AccountManager:accountDirty()
                if AccountGameModeClass and AccountGameModeClass.ResetGameMode then
                  AccountGameModeClass:ResetGameMode()
                  AccountGameModeClass:VisitorModeShowAuth()
                elseif GameModeClass and GameModeClass.ResetGameMode then
                  GameModeClass:ResetGameMode()
                end
                if msg == "first_login" or nickName == "" then
                  getglobal("LoginScreenFrame"):Hide()
                  print("first_login, account", AccountManager:getUin())
                  if IsInIosSpecialReview and IsInIosSpecialReview() then
                    if NewbieGuideManager then
                      local CltVersion = LuaInterface and LuaInterface.getCltVersion and LuaInterface:getCltVersion() or 0
                      if CltVersion and 67328 <= CltVersion then
                        NewbieGuideManager:InitAbTestFlag(true, function()
                          CreateRoleForIosReview()
                        end)
                      else
                        CreateRoleForIosReview()
                      end
                    else
                      CreateRoleForIosReview()
                    end
                  elseif NewbieGuideManager then
                    local CltVersion = LuaInterface and LuaInterface.getCltVersion and LuaInterface:getCltVersion() or 0
                    if CltVersion and 67328 <= CltVersion then
                      NewbieGuideManager:InitAbTestFlag(true, function()
                        NewbieGuideManager:InitFirstNoviceFlag()
                        NewbieGuideManager:StartCreateRole()
                      end)
                    else
                      NewbieGuideManager:InitAbTestFlag()
                      NewbieGuideManager:InitFirstNoviceFlag()
                      NewbieGuideManager:StartCreateRole()
                    end
                  else
                    EnterCreateRoleView()
                  end
                  if t_autojump_service and 0 < t_autojump_service.play_together.anchorUin then
                    t_autojump_service.play_together.OnRespPlayTogether("frist_login")
                  end
                else
                  if NewbieGuideManagerExt then
                    NewbieGuideManagerExt:InitAbTestFlag()
                    NewbieGuideManagerExt:InitPlayerNoviceFlagData()
                  end
                  if t_autojump_service == nil or t_autojump_service.play_together.anchorUin == 0 then
                    if CoroutineLoadRecommend then
                      CoroutineLoadRecommend()
                    end
                    getglobal("LoginScreenFrame"):Hide()
                  end
                  BuddyManager:getOfflineChat()
                  if t_autojump_service == nil or t_autojump_service.play_together.anchorUin == 0 then
                    if IsInIosSpecialReview and IsInIosSpecialReview() then
                      if ShowLobby then
                        ShowLobby()
                      else
                        getglobal("LobbyFrame"):Show()
                      end
                    else
                      if NewbieGuideManager and NewbieGuideManager:IsSwitch() and SetGuideStep then
                        SetGuideStep(1)
                        enterGuideAgain = true
                        NewbieGuideManager:StartGoInGame()
                      elseif GetGuideStep and EnterGuideWorld then
                        local guideStep = GetGuideStep()
                        if guideStep and guideStep == 1 then
                          enterGuideAgain = true
                          EnterGuideWorld()
                        elseif guideStep and guideStep == 2 then
                          local worldInfo = AccountManager:getMyWorldList():getWorldDesc(0)
                          if worldInfo then
                            AccountManager:requestEnterWorld(worldInfo.worldid, false)
                            ShowLoadingFrame()
                            GameUIGuideStep = 1
                          end
                        else
                          if guideStep == 3 then
                            GameUIGuideStep = 1
                          elseif guideStep == 4 then
                            GameUIGuideStep = 2
                          elseif guideStep == 5 then
                            GameUIGuideStep = 3
                          elseif guideStep == 6 then
                            GameUIGuideStep = 4
                          elseif guideStep == 7 then
                            if CloseMiniLobbyGuide then
                              CloseMiniLobbyGuide()
                            else
                              MiniLobbyFrameGuideContentCloseBtn_OnClick()
                            end
                          end
                          if gIsSingleGame then
                            getglobal("LoginScreenFrame"):Hide()
                            if ShowLobby then
                              ShowLobby()
                            else
                              getglobal("LobbyFrame"):Show()
                            end
                          elseif ShowMiniLobby then
                            getglobal("LoginScreenFrame"):Show()
                            LoginService:SetLoginStatus(LoginService.LoginStatus.Login)
                            ShowMiniLobby(true)
                            getglobal("LoginScreenFrame"):Hide()
                          else
                            getglobal("MiniLobbyFrame"):Show()
                          end
                          if DeepLinkQueue and DeepLinkQueue.dequeue then
                            DeepLinkQueue:dequeue()
                          end
                        end
                      else
                        if gIsSingleGame then
                          if ShowLobby then
                            ShowLobby()
                          else
                            getglobal("LobbyFrame"):Show()
                          end
                        elseif ShowMiniLobby then
                          ShowMiniLobby()
                        else
                          getglobal("MiniLobbyFrame"):Show()
                        end
                        if DeepLinkQueue and DeepLinkQueue.dequeue then
                          DeepLinkQueue:dequeue()
                        end
                      end
                      if OnLoginAccountSvrSuccess and type(OnLoginAccountSvrSuccess) == "function" then
                        OnLoginAccountSvrSuccess()
                      end
                    end
                  end
                  if FriendServiceRefreshOnLogin then
                    FriendServiceRefreshOnLogin()
                  end
                  if 1 < uin and GetClientInfo():getApiId() == 15 then
                    local coinNum = AccountManager:getAccountData():getMiniCoin()
                    SdkManager:setSdkRoleInfo(nickName, "createRole", uin, coinNum)
                  end
                  if t_autojump_service and 0 < t_autojump_service.play_together.anchorUin then
                    HideNoTransparentLoadLoop()
                    if AccountManager:isLogin() then
                      print("kekeke AutoJoinRoom login roomserver")
                      if login2JoinRoom then
                        login2JoinRoom()
                      else
                        t_autojump_service.play_together.LoginRoomServer()
                      end
                    else
                      t_autojump_service.play_together.OnRespPlayTogether("login_fail")
                    end
                  end
                end
              else
                if code then
                  if realCode and realCode == ErrorCode.NETWORK_ERROR then
                  else
                    ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
                  end
                  if EnterStandAloneMode then
                    EnterStandAloneMode(50211)
                  end
                end
                if t_autojump_service and 0 < t_autojump_service.play_together.anchorUin then
                  t_autojump_service.play_together.OnRespPlayTogether("login_fail")
                end
              end
              HideNoTransparentLoadLoop()
            else
              MessageBox(4, DefMgr:getStringDef(158))
              getglobal("MessageBoxFrame"):SetClientString("\229\173\152\229\130\168\231\169\186\233\151\180\228\184\141\229\164\159")
              if t_autojump_service and 0 < t_autojump_service.play_together.anchorUin then
                t_autojump_service.play_together.OnRespPlayTogether("storage_not_enough")
              end
            end
          end
          
          doLogin()
        end
      },
      ThirdLoginBtn = {
        OnClick = function()
          statisticsGameEventNew(954, GetClientInfo():getDeviceID() or "", GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
          StatisticsTools:send(true, true)
          standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "ThirdLogInButton", "click")
          if isShouQPlatform and isShouQPlatform() then
            if not isShouQAuthorize() then
              Log("return isShouQAuthorize")
              return
            elseif GetClientInfo():getNetworkState() == 0 and not LocalHasAccount() then
              Log("return getNetworkState == 0")
              return
            end
          end
          if isEnterGame then
            return
          end
          if getglobal("LoginScreenFrameProgress"):IsShown() or not isLoadFinish then
            return
          end
          if GetClientInfo():getDataTransferState() ~= 0 then
            waitForTransferData = true
            return
          end
          if IsEnableNewLogin and IsEnableNewLogin() and LoginManager:InterruptPrivatePolicyCheck() then
            return
          elseif IsOverseasVer() or GetClientInfo():isPC() then
          else
            local CltVersion = LuaInterface and LuaInterface.getCltVersion and LuaInterface:getCltVersion() or 0
            if CltVersion and 7168 <= CltVersion and getglobal("LoginScreenFrameAgreementContent"):IsShown() and not getglobal("LoginScreenFrameAgreementTickIcon"):IsShown() then
              ShowGameTips(GetS(3837), 3)
              if AnimMgr.stopByName then
                AnimMgr:stopByName("LoginScreenFrameAgreementTick")
              end
              if AnimMgr.playBlink then
                AnimMgr:playBlink("LoginScreenFrameAgreementTick", 1, 0.5)
              end
              return
            end
          end
          if getglobal("LoginScreenFrameInput"):IsShown() then
            return
          end
          if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
            if EnterStandAloneMode then
              EnterStandAloneMode(50211)
            end
            return
          end
          if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
            return
          end
          if HasNotCurrentAndHasHistory then
            if NewAccountSwitchCfg and NewAccountSwitchCfg:IsOpen() then
              NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_SWITCH, {})
            elseif _G.IsEnableNewAccountSystem and _G.IsEnableNewAccountSystem() then
              GetInst("UIManager"):Open("SwitchAccountUI")
            end
            return
          end
          if ConstructorFacebookAccountInfo and AccountManager.check_facebook_login and AccountManager:check_facebook_login() then
            ConstructorFacebookAccountInfo(2)
            if GetClientInfo():GetAppId() == 303 or GetClientInfo():GetAppId() == 345 or GetClientInfo():GetAppId() == 346 then
              SdkManager:sdkAccountBinding(2)
            end
          end
          if statisticsGameEvent then
            statisticsGameEvent(901, "%s", "requestEnterGame", "save", true, "save_uin", true, "%s", os.date("%Y%m%d%H%M%S", os.time()))
            if GetClientInfo():getNetworkState() == 0 then
              statisticsGameEvent(10300, "%s", "OfflineLoginEnterGame", "save", true)
            end
          end
          local GoogleAnalytics = _G.GoogleAnalytics
          if GoogleAnalytics then
            GoogleAnalytics:CreatePostBuilder():SetAction(GoogleAnalytics.Actions.LOGIN):Post()
          end
          
          local function doLogin()
            if AccountManager:requestEnterGame2New() then
              isEnterGame = true
              ShowNoTransparentLoadLoop()
              local code, msg, is_sdk_login, realCode = AccountManager:requestEnterGame()
              print("\229\190\174\231\171\175\231\153\187\229\189\149 doLogin step0 code=", code, ",msg=", msg, ",realCode=", realCode)
              isEnterGame = false
              if AccountManager.check_written_off and AccountManager:check_written_off() then
                local cur_uin = AccountManager:getUin()
                if is_sdk_login then
                  MessageBox(4, GetS(35518, cur_uin), function(btn)
                    if btn == "center" then
                      GetClientApp():GameExit(false)
                    end
                  end)
                else
                  local isIos = GetClientInfo():isApple()
                  MessageBox(isIos and 47 or 46, GetS(35522, cur_uin), function(btn)
                    if btn == "left" then
                      GetClientApp():GameExit(false)
                    elseif btn == "right" or btn == "center" then
                      AccountManager:save_to_file("current", {})
                      AccountManager:delete_file("current")
                      AccountManager:delete_file("tmp1")
                      AccountManager:delete_file(string.format("account_%d", cur_uin))
                      os.remove(string.format("./data/u%d.acc", cur_uin))
                      if isIos then
                        GetClientInfo():saveUserAccountInfo({
                          data = {},
                          url = LuaInterface:geturl()
                        })
                      end
                      doLogin()
                    end
                  end)
                end
                return
              end
              if code == ErrorCode.OK then
                if LoginForceRealNameIns then
                  LoginForceRealNameIns:CheckRealNameSuccess(true)
                end
                isInMainGame = true
                if StatisticsTools.appsFlyer then
                  local apiId = GetClientInfo():GetAppId()
                  if apiId == 345 or apiId == 346 or apiId == 303 or apiId == 307 or apiId == 310 or apiId == 313 or apiId == 336 or apiId == 399 then
                    StatisticsTools:appsFlyer("login")
                  end
                end
                local uin = AccountManager:getUin()
                local nickName = AccountManager:getNickName()
                GetClientInfo():setAccount(uin, nickName)
                if not AccountManager:getNoviceGuideState("guideagreement") then
                  AccountManager:setNoviceGuideState("guideagreement", true)
                end
                AccountManager:enterGame2New()
                AccountManager:accountDirty()
                if AccountGameModeClass and AccountGameModeClass.ResetGameMode then
                  AccountGameModeClass:ResetGameMode()
                  AccountGameModeClass:VisitorModeShowAuth()
                elseif GameModeClass and GameModeClass.ResetGameMode then
                  GameModeClass:ResetGameMode()
                end
                if msg == "first_login" or nickName == "" then
                  getglobal("LoginScreenFrame"):Hide()
                  if IsInIosSpecialReview and IsInIosSpecialReview() then
                    CreateRoleForIosReview()
                  elseif NewbieGuideManager then
                    NewbieGuideManager:InitFirstNoviceFlag()
                    NewbieGuideManager:StartCreateRole()
                  else
                    EnterCreateRoleView()
                  end
                  if t_autojump_service and t_autojump_service.play_together.anchorUin > 0 then
                    t_autojump_service.play_together.OnRespPlayTogether("frist_login")
                  end
                else
                  if NewbieGuideManagerExt then
                    NewbieGuideManagerExt:InitAbTestFlag()
                    NewbieGuideManagerExt:InitPlayerNoviceFlagData()
                  end
                  if t_autojump_service == nil or t_autojump_service.play_together.anchorUin == 0 then
                    if CoroutineLoadRecommend then
                      CoroutineLoadRecommend()
                    end
                    getglobal("LoginScreenFrame"):Hide()
                  end
                  BuddyManager:getOfflineChat()
                  if t_autojump_service == nil or t_autojump_service.play_together.anchorUin == 0 then
                    if IsInIosSpecialReview and IsInIosSpecialReview() then
                      if ShowLobby then
                        ShowLobby()
                      else
                        getglobal("LobbyFrame"):Show()
                      end
                    else
                      if NewbieGuideManager and NewbieGuideManager:IsSwitch() and SetGuideStep then
                        SetGuideStep(1)
                        enterGuideAgain = true
                        NewbieGuideManager:StartGoInGame()
                      elseif GetGuideStep and EnterGuideWorld then
                        local guideStep = GetGuideStep()
                        if guideStep and guideStep == 1 then
                          enterGuideAgain = true
                          EnterGuideWorld()
                        elseif guideStep and guideStep == 2 then
                          local worldInfo = AccountManager:getMyWorldList():getWorldDesc(0)
                          if worldInfo then
                            AccountManager:requestEnterWorld(worldInfo.worldid, false)
                            ShowLoadingFrame()
                            GameUIGuideStep = 1
                          end
                        else
                          if guideStep == 3 then
                            GameUIGuideStep = 1
                          elseif guideStep == 4 then
                            GameUIGuideStep = 2
                          elseif guideStep == 5 then
                            GameUIGuideStep = 3
                          elseif guideStep == 6 then
                            GameUIGuideStep = 4
                          elseif guideStep == 7 then
                            if CloseMiniLobbyGuide then
                              CloseMiniLobbyGuide()
                            else
                              MiniLobbyFrameGuideContentCloseBtn_OnClick()
                            end
                          end
                          if gIsSingleGame then
                            getglobal("LoginScreenFrame"):Hide()
                            if ShowLobby then
                              ShowLobby()
                            else
                              getglobal("LobbyFrame"):Show()
                            end
                          elseif ShowMiniLobby then
                            getglobal("LoginScreenFrame"):Show()
                            LoginService:SetLoginStatus(LoginService.LoginStatus.Login)
                            ShowMiniLobby(true)
                            getglobal("LoginScreenFrame"):Hide()
                          else
                            getglobal("MiniLobbyFrame"):Show()
                          end
                        end
                      elseif gIsSingleGame then
                        if ShowLobby then
                          ShowLobby()
                        else
                          getglobal("LobbyFrame"):Show()
                        end
                      elseif ShowMiniLobby then
                        ShowMiniLobby()
                      else
                        getglobal("MiniLobbyFrame"):Show()
                      end
                      if OnLoginAccountSvrSuccess and type(OnLoginAccountSvrSuccess) == "function" then
                        OnLoginAccountSvrSuccess()
                      end
                    end
                  end
                  if FriendServiceRefreshOnLogin then
                    FriendServiceRefreshOnLogin()
                  end
                  if 1 < uin and GetClientInfo():getApiId() == 15 then
                    local coinNum = AccountManager:getAccountData():getMiniCoin()
                    SdkManager:setSdkRoleInfo(nickName, "createRole", uin, coinNum)
                  end
                  if t_autojump_service and t_autojump_service.play_together.anchorUin > 0 then
                    HideNoTransparentLoadLoop()
                    if AccountManager:isLogin() then
                      print("kekeke AutoJoinRoom login roomserver")
                      if login2JoinRoom then
                        login2JoinRoom()
                      else
                        t_autojump_service.play_together.LoginRoomServer()
                      end
                    else
                      t_autojump_service.play_together.OnRespPlayTogether("login_fail")
                    end
                  end
                end
              else
                if code then
                  ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
                  if EnterStandAloneMode then
                    EnterStandAloneMode(50211)
                  end
                end
                if t_autojump_service and t_autojump_service.play_together.anchorUin > 0 then
                  t_autojump_service.play_together.OnRespPlayTogether("login_fail")
                end
              end
              HideNoTransparentLoadLoop()
            else
              MessageBox(4, DefMgr:getStringDef(158))
              getglobal("MessageBoxFrame"):SetClientString("\229\173\152\229\130\168\231\169\186\233\151\180\228\184\141\229\164\159")
              if t_autojump_service and t_autojump_service.play_together.anchorUin > 0 then
                t_autojump_service.play_together.OnRespPlayTogether("storage_not_enough")
              end
            end
          end
          
          doLogin()
        end
      }
    })
    self:hook("LoginFrame_OnClick();", "OnClick")
    self:hook("LoginBtn_OnClick();", "Input.LoginBtn.OnClick")
    self:hook("ApllyDone_OnClick();", "Apply.Done.OnClick")
    if _G.IsEnableNewAccountSystem and _G.IsEnableNewAccountSystem() then
      self:hook("NewLoginBtn_OnClick();", "EnterGameBtn.OnClick")
      self:hook("ThirdLoginBtn_OnClick();", "ThirdLoginBtn.OnClick")
    end
    print("Login UI OnInit OK", self)
  end
}, class.BaseUI)
class.define("GameUpdateFrame", {
  OnInit = function(self)
    self:refresh({
      OkBtnOnClick = function(this)
        print("hook GameUpdateFrame OkBtnOnClick")
        getglobal("GameUpdateFrame"):Hide()
        local text = getglobal("GameUpdateFrameUpdateGameBtnText")
        local name = text:GetText()
        if string.find(name, GetS(157)) then
          GetClientApp():StartUpdate()
        elseif string.find(name, GetS(3011)) then
          if getglobal("LoginScreenFrameProgress"):IsShown() then
            return
          end
          if getglobal("LoginScreenFrame"):IsShown() then
            self.root:get("LoginScreenFrame").OnClick()
          end
        end
      end
    })
    self:hook("GameUpdateFrameUpdateGameBtn_OnClick();", "OkBtnOnClick")
  end
}, class.BaseUI)
class.define("InputRoleNameFrame", {
  OnInit = function(self)
    self:refresh({
      OkBtn = {
        OnClick = function(this)
          InputRoleNameFrameOkBtn_OnClick()
        end
      }
    })
    self:hook("InputRoleNameFrameOkBtn_OnClick();", "OkBtn.OnClick")
  end
}, class.BaseUI)
MiniLog("\229\138\160\232\189\189 login from luascript/ui")

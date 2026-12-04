IsFirstLogin = false
isEnterGame = false
isLoadFinish = false
waitForTransferData = false
isInMainGame = false
local startLoadTime = 0

function getStartLoadTime()
  return startLoadTime
end

function setStartLoadTime(time)
  startLoadTime = time
end

function LoginFrame_OnLoad()
  getglobal("LoginScreenFrameDesc"):Hide()
  getglobal("LoginScreenFrameDesc1"):Hide()
  setStartLoadTime(MINIW__GetTimePassedSinceAppInit())
  standReportEvent("10000", "tech_login_page", "", "app_active", {
    standby1 = {
      adid = MINIW__GetIDFA(),
      sec_dur = MINIW__GetTimePassedSinceAppInit(),
      af_id = MINIW__GetFlyerUID and MINIW__GetFlyerUID() or nil
    }
  })
  getglobal("LoginScreenFrameInputTitleFrameName"):SetText(GetS(4882))
  getglobal("LoginScreenFrameInputTitleFrameBkgClose"):Hide()
  InitServerUrls()
  this:RegisterEvent("GE_IP_COUNTRY_FRESH")
  LoginFrame_AddGameEvents()
  this:setUpdateTime(0.05)
  if gIsSingleGame then
    getglobal("LoginScreenFrame"):Show()
    getglobal("LoginScreenFrameInputApllyBtn"):Hide()
  else
    if t_autojump_service.autotype ~= "auz" then
      getglobal("LoginScreenFrame"):Show()
      if not GetClientInfo():hasLoadGameVersionXml() then
        local downloadXmlRoot = "data/http/config/version.xml"
        local url = GetConfigXmlUrl()
        ns_http.func.downloadXmlConfig(url, downloadXmlRoot, DownLoadXmlConfigResult_https)
      end
      Log("guan LoginFrame_OnLoad")
      WWW_get_cf_info_first()
      getglobal("LoginScreenFrameInputApllyBtn"):Hide()
    end
    CheckStartAdv()
  end
  TechRecordUtils.RecordReq("10000", ETechRecordType.App_Loading, nil, {request_id = loading_request_id})
end

function GetConfigXmlUrl(ishttps)
  local a_ = GetClientInfo():getApiId()
  local env_ = get_game_env()
  if isAbroadEvn() then
    local verName = ""
    if 400 <= a_ and a_ < 500 then
      verName = "version_pc_" .. a_ .. ".xml"
    elseif a_ == 345 or a_ == 346 then
      verName = "version_10_ios.xml"
    elseif a_ == 999 then
      verName = "version_999.xml"
    else
      verName = "version_" .. get_game_env() .. ".xml"
    end
    local url = ""
    if ishttps then
      url = ClientUrl:GetUrlString("HttpsVersion")
    else
      url = ClientUrl:GetUrlString("HttpVersion")
    end
    if env_ == 11 then
      verName = "env11_version_999.xml"
    elseif GetClientInfo():isPC() then
      url = url .. "pc/"
    end
    Log(verName)
    url = url .. verName
    return url
  else
    Log("Error login.lua should not run case CN")
    local verName = ""
    if a_ == 110 or a_ == 112 or a_ == 113 or a_ == 115 then
      verName = "version_pc.xml"
    elseif a_ == 199 then
      verName = "version_pc_beta.xml"
    elseif GetClientInfo():isQQGamePcApi(a_) then
      verName = "version_pc_qq.xml"
    elseif a_ == 998 then
      verName = "version_pc_banshu.xml"
    elseif a_ == 121 then
      verName = "version_pc_4399.xml"
    elseif a_ == 122 then
      verName = "version_pc_7k7k.xml"
    elseif a_ == 109 then
      verName = "version_pc_qqzone.xml"
    elseif a_ == 123 then
      verName = "version_pc_2144.xml"
    elseif a_ == 124 then
      verName = "version_pc_feihuo.xml"
    elseif a_ == 125 then
      verName = "version_pc_xunlei.xml"
    elseif a_ == 126 then
      verName = "version_pc_360.xml"
    elseif a_ == 127 then
      verName = "version_pc_aipai.xml"
    elseif a_ == 129 then
      verName = "version_pc_funnycore.xml"
    else
      verName = "version_999.xml"
    end
    Log(verName)
    if ishttps then
      return "https://static-www.mini1.cn/version/pc/" .. verName
    else
      return "http://static-www.mini1.cn/version/pc/" .. verName
    end
  end
end

function DownLoadXmlConfigResult_https(configText)
  if configText ~= nil and type(configText) == "string" and configText ~= "" then
    GetClientInfo():onLoadGameVersionXmlAfterDownload(configText)
    Log("call DownLoadXmlConfigResult_https ok")
  else
    Log("call DownLoadXmlConfigResult_https fail")
    local downloadXmlRoot = "data/http/config/version.xml"
    local url = GetConfigXmlUrl(true)
    ns_http.func.downloadXmlConfig(url, downloadXmlRoot, DownLoadXmlConfigResult_http)
  end
end

function DownLoadXmlConfigResult_http(configText)
  if configText ~= nil and type(configText) == "string" and configText ~= "" then
    GetClientInfo():onLoadGameVersionXmlAfterDownload(configText)
    Log("call DownLoadXmlConfigResult_http ok")
  else
    Log("call DownLoadXmlConfigResult_http fail")
  end
end

Account_Errors = {
  146,
  3115,
  525,
  526,
  527,
  3116
}

function CreateRoleForIosReview()
  Log("CreateRoleForIosReview")
  local nameText = DefMgr:getRandomName(0)
  if AccountManager:requestModifyRole(nameText, 1, 0, false) then
    if GetClientInfo():getApiId() == 53 then
      local nickName = AccountManager:getNickName()
      local worldName = nickName .. GetS(59)
      local worldType = 0
      if AccountManager:requestCreateWorld(worldType, worldName, 1, "", AccountManager:getRoleModel()) then
        ShowLoadingFrame()
      else
        ShowLobby()
      end
    else
      ShowLobby()
    end
  end
end

function LoginFrame_AddGameEvents()
  SubscribeGameEvent(nil, GameEventType.EnterGame, function(context)
    arg1 = GameEventType.EnterGame
    NewEventBridgeOldEvent(GameEventType.EnterGame, context)
    LoginFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.EnterGameNew, function(context)
    arg1 = GameEventType.EnterGameNew
    NewEventBridgeOldEvent(GameEventType.EnterGameNew, context)
    LoginFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.LoadProgress, function(context)
    this = getglobal("LoginScreenFrame")
    arg1 = GameEventType.LoadProgress
    NewEventBridgeOldEvent(GameEventType.LoadProgress, context)
    LoginFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.HttpDownloadProgress, function(context)
    arg1 = GameEventType.HttpDownloadProgress
    NewEventBridgeOldEvent(GameEventType.HttpDownloadProgress, context)
    threadpool:work(function()
      LoginFrame_OnEvent()
    end)
  end)
  SubscribeGameEvent(nil, GameEventType.HttpUploadFileProgress, function(context)
    arg1 = GameEventType.HttpUploadFileProgress
    NewEventBridgeOldEvent(GameEventType.HttpUploadFileProgress, context)
    LoginFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.HttpDownloadFileProgress, function(context)
    arg1 = GameEventType.HttpDownloadFileProgress
    NewEventBridgeOldEvent(GameEventType.HttpDownloadFileProgress, context)
    LoginFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.PlayerCenterArchievementReport, function(context)
    arg1 = GameEventType.PlayerCenterArchievementReport
    NewEventBridgeOldEvent(GameEventType.PlayerCenterArchievementReport, context)
    LoginFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.TPLogin, function(context)
    arg1 = GameEventType.TPLogin
    NewEventBridgeOldEvent(GameEventType.TPLogin, context)
    LoginFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.RefreshIPCountry, function(context)
    RefreshCountryShow()
  end)
end

function LoginFrame_OnEvent()
  g_ASLog("--LoginFrame_OnEvent--1-->>", arg1)
  local ge = GameEventQue:getCurEvent()
  if arg1 == "GE_ENTER_GAME" then
    if ge.body.entergame.result == 0 then
      isInMainGame = true
      getglobal("LoginScreenFrame"):Hide()
      IsFirstLogin = ge.body.entergame.firsttime
      local uin = AccountManager:getUin()
      local nickName = AccountManager:getNickName()
      GetClientInfo():setAccount(uin, nickName)
      if not AccountManager:getNoviceGuideState("guideagreement") then
        AccountManager:setNoviceGuideState("guideagreement", true)
      end
      if IsFirstLogin then
        if IsInIosSpecialReview() or GetClientInfo():isEducationLiteGame() then
          CreateRoleForIosReview()
        else
          EnterCreateRoleView()
          StatisticsTools:gameEvent("EnterSelectRole")
          local k = "OpenSelectRoleFrame"
          local v = "1"
          local http_req_url = g_http_root .. "miniw/php_cmd?act=report&" .. http_getS1() .. "&k=" .. k .. "&v=" .. v
          ns_http.func.rpc(http_req_url, nil, nil, nil, true)
          if GetClientInfo():getNetworkState() == 0 then
            StatisticsTools:gameEvent("NoNetworkEnterSelectRole")
          end
        end
      else
        BuddyManager:getOfflineChat()
        ShowMiniLobby()
        DeepLinkQueue:dequeue()
      end
      if GetClientInfo():isEducationLiteGame() then
        HideLobby()
      end
    else
      isEnterGame = false
      local i = ge.body.entergame.result
      if i < 0 then
        i = 0
      end
      ShowGameTips(GetS(Account_Errors[i + 1]), 3)
    end
  elseif arg1 == "GE_ENTER_GAME_NEW" then
    if ModMgr then
      ModMgr:reloadCustomMods()
    end
    PlayerArchiveInit()
    SetPlayerPurchaseFlag(false)
    OpenNewBPPersistentTask()
    GetInst("AdService"):InitAllAdConfig()
    ReqSyncWorldListFromServer(AccountManager:getUin(), nil, true)
  elseif arg1 == "GE_LOAD_PROGRESS" then
    if this:IsShown() then
      local RealLoadingProgress = ge.body.loadprogress.progress
      local value = RealLoadingProgress / 100
      if 1 < value then
        value = 1
      end
      if value < 0 then
        DebugGuideLog("\229\138\160\232\189\189\229\188\149\229\175\188\233\133\141\231\189\174\230\150\135\228\187\182")
        MainLobbyMgr:SetLobbyMgrStatus(G_LobbyMgrStatus.PreLoad)
        GetInst("GuideConfig"):LoadGuideConfigFile()
        if TechRecordUtils then
          TechRecordUtils.RecordResp("10000", ETechRecordType.App_Loading, ETechRecordCode.OK, nil, nil, {request_id = loading_request_id})
        end
        local loadDuration = MINIW__GetTimePassedSinceAppInit() - getStartLoadTime()
        local af_id = MINIW__GetFlyerUID and MINIW__GetFlyerUID() or nil
        pcall(standReportEvent, "10000", "tech_login_page", "", "page_load_success", {
          standby1 = {
            sec_dur = loadDuration,
            adid = MINIW__GetIDFA(),
            af_id = af_id
          }
        })
        pcall(gFunc_LogTimeStamp, "Check init finish Start")
        local config = loadwwwcache("config")
        local isUpdate = 2
        local ret1_, ret2_, ret3_ = g_check_init_finish()
        if config and config.hotfix and ret3_ and 1 < ret3_ then
          isUpdate = 1
        end
        pcall(statisticsGameEventNew, 980, GetClientInfo():getDeviceID(), GetClientInfo():isFirstEnterGame() and 1 or 2, isUpdate, tostring(get_game_lang()))
        StatisticsTools:send(true, true)
        threadpool:delay(3, function()
          if GetInst("gameSetAdvancedManager"):IsOpenNew() then
            GetInst("gameSetAdvancedManager"):InitConfig()
          end
        end)
        threadpool:work(function()
          threadpool:wait(0)
          TechRecordUtils.RecordReq("10000", ETechRecordType.Hot_Update)
          local hret2_, hret3_ = 0, 0
          local cc_ = 0
          while true do
            local ret1_, ret2_, ret3_ = g_check_init_finish()
            Log("g_check_init_finish=" .. cc_ .. " : " .. (ret1_ and 1 or 0) .. " / " .. (ret2_ or "n") .. " / " .. (ret3_ or "n"))
            local end_ = "..."
            if cc_ % 3 == 1 then
              end_ = ".  "
            elseif cc_ % 3 == 2 then
              end_ = ".. "
            end
            if ret3_ and 1 < ret3_ then
              change_progress_bar(ret2_ / ret3_)
              getglobal("LoginScreenFrameProgressText"):SetText(GetS(847) .. " (" .. ret2_ .. "/" .. ret3_ .. ")" .. end_)
            end
            if ret1_ then
              Log("return true")
              break
            else
              cc_ = cc_ + 1
              threadpool:wait(1)
              if ret2_ == hret2_ and ret3_ == hret3_ then
              else
                cc_ = 0
                hret2_ = ret2_
                hret3_ = ret3_
              end
            end
          end
          pcall(gFunc_LogTimeStamp, "Check init finish End")
          pcall(gFunc_LogTimeStamp, "Check DynamicConfig Start")
          while true do
            if not GetInst("DynamicConfigManager") or GetInst("DynamicConfigManager"):isFirstCheckFinish() then
              if true then
                break
              else
                break
              end
            end
            local end_ = "..."
            if cc_ % 3 == 1 then
              end_ = ".  "
            elseif cc_ % 3 == 2 then
              end_ = ".. "
            end
            getglobal("LoginScreenFrameProgressText"):SetText(GetS(847) .. end_)
            cc_ = cc_ + 1
            threadpool:wait(0.5)
          end
          pcall(gFunc_LogTimeStamp, "Check DynamicConfig End")
          pcall(gFunc_LogTimeStamp, "Show Login Start")
          if LoginManager then
            LoginManager:CallJavaSwitch()
          end
          isLoadFinish = true
          if isUpdate == 1 then
            pcall(statisticsGameEventNew, 981, GetClientInfo():getDeviceID(), GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
            StatisticsTools:send(true, true)
            TechRecordUtils.RecordResp("10000", ETechRecordType.Hot_Update, ETechRecordCode.OK)
          end
          getglobal("LoginScreenFrameProgress"):Hide()
          if IsEnableNewLogin and IsEnableNewLogin() then
          else
            if not AccountManager:getNoviceGuideState("guideagreement") or GetClientInfo():isPC() or GetClientInfo():isMobile() then
              getglobal("LoginScreenFrameAgreement"):Show()
            end
            if isAbroadEvn() then
              getglobal("LoginScreenFrameAgreement"):Show()
            end
            if not GetClientInfo():isPC() then
              getglobal("LoginScreenFrameAgreement"):Show()
              if not AccountManager:getNoviceGuideState("guideagreement") then
                getglobal("LoginScreenFrameAgreementTickIcon"):Hide()
              else
                getglobal("LoginScreenFrameAgreementTickIcon"):Show()
              end
            else
              getglobal("LoginScreenFrameAgreement"):Hide()
            end
          end
          if IsBetaEnv() then
            getglobal("LoginScreenFrameInput"):Show()
          else
            ShouQLoginUpdateView()
            if IsEnableNewAccountSystem() then
              LoginScreenFrameShowLoginBtn()
            else
              getglobal("LoginScreenFrameEnterGame"):Show()
            end
            if IsEnableNewLogin and IsEnableNewLogin() then
              LoginManager:NotifyCustomEvent(LoginManager.EVENT_AUTO_LOGIN)
            else
              DouyinCloudLoginUpdateView()
              local apiId = GetClientInfo():getApiId()
              if apiId == 57 or apiId == 37 then
                getglobal("LoginScreenFrameAgreement"):Hide()
                SdkManager:sdkLogin()
              end
            end
            if not GameEnum.eModuleSwitch.eNewDeepLinkJump then
              t_autojump_service.checkScheme()
              local autotype = t_autojump_service.autotype
              print("LoginFrame_OnEvent(): t_autojump_service.play_together = " + t_autojump_service.play_together)
              print("LoginFrame_OnEvent(): t_autojump_service.play_together.anchorUin = " + t_autojump_service.play_together.anchorUin)
              if 0 < t_autojump_service.play_together.anchorUin then
                if isShouQPlatform() then
                  if isShouQAuthorize() or isIOSShouQ() then
                    ShowGameTips(GetS(1103), 3)
                    g_uiroot:get("LoginScreenFrame"):OnClick()
                  else
                    ShowGameTips(GetS(35209), 3)
                  end
                else
                  ShowGameTips(GetS(1103), 3)
                  g_uiroot:get("LoginScreenFrame"):OnClick()
                end
              elseif GameNewIntent then
                GameNewIntent(t_autojump_service.scheme_json)
              end
            end
            local af_id = MINIW__GetFlyerUID and MINIW__GetFlyerUID() or nil
            pcall(standReportEvent, "10000", "tech_login_page", "", "page_show", {
              standby1 = {
                adid = MINIW__GetIDFA and MINIW__GetIDFA() or "",
                af_id = af_id
              }
            })
          end
          pcall(gFunc_LogTimeStamp, "Show Login End")
          return
        end)
        if LoginManager and LoginManager.ContinueUpLoadGameLog then
          LoginManager:ContinueUpLoadGameLog()
        end
        return
      else
        change_progress_bar(value)
        local progress = math.floor(value * 100)
        getglobal("LoginScreenFrameProgressText"):SetText(GetS(847) .. progress .. " %")
      end
    end
  elseif arg1 == "GE_HTTP_DOWNLOAD_PROGRESS" then
    ns_http.func.handleHttpDownloadprogress()
  elseif arg1 == "GE_HTTP_UPLOADFILE_PROGRESS" then
    ns_http.func.handleHttpUploadFileProgress()
  elseif arg1 == "GE_HTTP_DOWNLOADFILE_PROGRESS" then
    ns_http.func.handleHttpDownloadFileProgress()
  elseif arg1 == "GE_PLAYERCENTER_ARCHIEVEMENT_REPORT" then
    print("archievement_event:")
    local nType = ge.body.playercenterArchievementInfo.nType
    local nData = ge.body.playercenterArchievementInfo.nData
    local uin = ge.body.playercenterArchievementInfo.uin
    local param = {}
    print(nType, nData, uin)
    if nType == 1001 then
      param.add = 1
      param.pos = nData
      if uin and uin ~= AccountManager:getUin() then
        param.uin = uin
      end
    elseif nType == 1002 then
      param.add = 1
      param.pos = nData
      if uin and uin ~= AccountManager:getUin() then
        param.uin = uin
      end
    elseif nType == 1003 then
      param.count = nData
    elseif nType == 1004 then
      param.add = 1
      param.pos = nData
    end
    ArchievementGetInstance().func:Report2Server(nType, param)
  elseif arg1 == "GE_TPLOGIN" then
    g_ASLog("binks LoginHonourFrame_OnEvent 1.1")
    local ge = GameEventQue:getCurEvent()
    local result = ge.body.tplogin.result
    local uid = ge.body.tplogin.uid
    local token = ge.body.tplogin.token
    if ge then
      g_ASLog("binks LoginHonourFrame_OnEvent 2 result ge.body", ge.body)
      g_ASLog("binks LoginHonourFrame_OnEvent 2 result ", ge.body.tplogin.result)
      g_ASLog("binks LoginHonourFrame_OnEvent 2 openId ", ge.body.tplogin.uid)
      g_ASLog("binks LoginHonourFrame_OnEvent 2 code ", ge.body.tplogin.token)
    end
    if result == 2 then
      g_ASLog("binks LoginHonourFrame_OnEvent 1.1.1")
      LoginManager:setChannelSDKData({openId = uid, code = token})
      LoginManager:requsetUinByHonorCode()
    else
      LoginManager:RefreshLoginBtShow()
    end
  else
    Log("ERROR: unknown event:" .. (arg1 or "nil"))
    local loadDuration = MINIW__GetTimePassedSinceAppInit() - getStartLoadTime()
    standReportEvent("10000", "tech_login_page", "", "page_load_failed", {
      standby1 = {sec_dur = loadDuration, fail_msg = ""}
    })
    TechRecordUtils.RecordResp("10000", ETechRecordType.App_Loading, ETechRecordCode.TimeOut, nil, nil, {request_id = loading_request_id})
  end
end

function change_progress_bar(value)
  local offsetX = value * 500
  getglobal("LoginScreenFrameProgressBar"):SetValue(value)
  getglobal("LoginScreenFrameProgressBarCursorTex"):SetPoint("left", "LoginScreenFrameProgressBar", "left", 512 * value - 2, 0)
end

local WaitTimeStandAlone = 10

function StandAloneFrame_OnLoad()
end

function StandAloneFrame_OnShow()
end

function StandAloneFrame_OnHide()
end

function StandAloneFrame_OnUpdate()
end

local oldMusicOpen = 0

function LoginFrame_OnShow()
  standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "-", "view")
  standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "Announcement", "view")
  standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "LogIn", "view")
  local apiId = GetClientInfo():GetAppId()
  Log("LoginFrame apiId=" .. apiId)
  if IsBetaEnv() then
    getglobal("BetaFrame"):Show()
  else
    getglobal("BetaFrame"):Hide()
  end
  getglobal("LoginScreenFrameEnterGame"):SetSize(329, 59)
  isEnterGame = false
  isLoadFinish = false
  GetMusicManager():PlayMusic("sounds/music/theme1.ogg")
  RefreshCountryShow()
  getglobal("LoginScreenFrameTipsBkg"):Hide()
  getglobal("LoginScreenFrameTips"):Hide()
  if not isAbroadEvn() then
    showDownloadQRCode()
  end
  local smoke = getglobal("AnimationBarSmoke")
  local zombie = getglobal("AnimationBarZombie")
  local chicken = getglobal("AnimationBarChicken")
  smoke:SetUVAnimation(120, true)
  zombie:SetUVAnimation(100, true)
  chicken:SetUVAnimation(120, true)
  smoke:Show()
  zombie:Show()
  chicken:Show()
  if isAbroadEvn() then
  elseif GetClientInfo():isPC() then
    getglobal("LoginScreenFrameBkg"):SetSize(1296, 720)
  end
  isEducationalVersion = GetClientInfo():isEducationLiteGame()
  if not IsOverseasVer() and not GetClientInfo():isEducationLiteGame() then
    local hour = tonumber(os.date("%H", AccountManager:getSvrTime()))
    if 0 <= hour and hour < 7 then
      MessageBox(4, GetS(1332))
    end
  end
  local game_env = get_game_env()
  if game_env == 0 then
    getglobal("LoginScreenFrameAgeTag"):Show()
  else
    getglobal("LoginScreenFrameAgeTag"):Hide()
  end
  ShowChannelLogo()
  if IsIosPlatform() then
    local screenFrameDesc = getglobal("LoginScreenFrameDesc")
    screenFrameDesc:SetAnchorOffset(screenFrameDesc:GetAnchorOffsetX(), -45)
  end
  if IsEnableNewLogin and IsEnableNewLogin() then
  else
    if GetClientInfo():getApiId() == 15 then
      getglobal("LoginScreenFrameSdkLoginBtn"):Show()
      getglobal("LoginScreenFrameSdkLoginBtnName"):SetText("360\231\153\187\229\189\149")
    elseif GetClientInfo():getApiId() == 13 then
      getglobal("LoginScreenFrameSdkLoginBtn"):Show()
      getglobal("LoginScreenFrameSdkLoginBtnName"):SetText("\230\184\160\233\129\147\232\180\166\229\143\183" .. GetS(1111))
    else
      getglobal("LoginScreenFrameSdkLoginBtn"):Hide()
    end
    local btn1 = getglobal("LoginScreenFrameSwitchUserBtn")
    local btn2 = getglobal("LoginScreenFrameNoticeBtn")
    local btn3 = getglobal("LoginScreenFrameLangBtn")
    if isEducationalVersion then
      if btn1 then
        btn1:Hide()
      end
      if btn2 then
        btn2:Hide()
      end
      if btn3 then
        btn3:Hide()
      end
    end
  end
  local loading_effect = "particles/ui_jiazai.ent"
  if getglobal("LoginScreenFrameBkgAnim") and gFunc_isFileExist(loading_effect) then
    getglobal("LoginScreenFrameBkgAnim"):deleteBackgroundEffect(loading_effect)
    getglobal("LoginScreenFrameBkgAnim"):addBackgroundEffect(loading_effect, 0, 100, -300, 0.65)
  end
end

function LoginFrame_OnHide()
end

function LoginFrame_OnClick()
  Log("call LoginFrame_OnClick")
  if isShouQPlatform() then
    if not isShouQAuthorize() then
      Log("return isShouQAuthorize")
      return
    elseif GetClientInfo():getNetworkState() == 0 and not LocalHasAccount() then
      Log("return getNetworkState == 0")
      return
    end
  end
  if IsEnableNewAccountSystem() and HasNotCurrentAndHasHistory then
    GetInst("UIManager"):Open("SwitchAccountUI")
    return
  end
  if isEnterGame then
    Log("return isEnterGame")
    return
  end
  if getglobal("LoginScreenFrameProgress"):IsShown() or not isLoadFinish then
    Log("return isLoadFinish")
    return
  end
  if GetClientInfo():getDataTransferState() ~= 0 then
    waitForTransferData = true
    Log("return getDataTransferState")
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
  isEnterGame = true
  EnterGame()
end

function RefreshCountryShow()
  local gOSCountry = get_game_country_os()
  local gIPCountry = get_country_ip()
  local gLogicCountry = get_game_country()
  gOSCountry = gOSCountry or ""
  gIPCountry = gIPCountry or ""
  gLogicCountry = gLogicCountry or ""
  local desc_ = "[" .. (string.len(gLogicCountry) ~= 0 and gLogicCountry or "") .. (string.len(gOSCountry) ~= 0 and "." .. gOSCountry or "") .. (string.len(gIPCountry) ~= 0 and "." .. gIPCountry or "") .. "]" .. "[global]" .. " " .. GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion()) .. "." .. get_game_env()
  desc_ = desc_ .. getPatchVerStr()
  if ns_hotfix.isPatchEnable() then
    desc_ = desc_ .. "h"
  end
  getglobal("LoginScreenFrameVersion"):SetText(desc_)
end

function LoginScreenFrameAgeTag_OnClick()
  if GetInst("MiniUIManager") ~= nil then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/common_comp",
      "miniui/miniworld/c_login"
    })
    GetInst("MiniUIManager"):OpenUI("main_popuptips_12", "miniui/miniworld/login", "MiniUITipsMain", {closeCan = true, sortingOrder = 200})
  end
end

function LoginBtn_OnClick()
  local name = getglobal("LoginScreenFrameInputUserNameEdit"):GetText()
  if name == "" then
  else
    name = getLongUin(name)
    ClientCurGame:requestLogin(name, getglobal("LoginScreenFrameInputPasswordEdit"):GetPassWord())
  end
end

function WebSocketCallback(s, packdata, isbin)
  local mp = gPackages.MessagePack
  local d = mp.unpack(packdata)
  Log("unpack = (" .. d[1] .. ", " .. d[2] .. ", " .. d[3] .. ")")
end

function TestMsgPacker()
  local s = LuaWebSocketMgr:openLuaWebSocket("ws://103.243.25.218:9010/ajaxchattest")
  s:setLuaCallback("WebSocketCallback")
  local mydata = {
    1,
    "dddd",
    4.2
  }
  local mp = gPackages.MessagePack
  mp.set_number("float")
  local packdata = mp.pack(mydata)
  s:send(packdata, string.len(packdata))
  while true do
    s:tick()
  end
  LuaWebSocketMgr:closeLuaWebSocket(s)
end

function EnterGame()
  if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
    return
  end
  if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
    return
  end
  if GetClientInfo():getApiId() == 47 then
    if not AccountManager:requestEnterGameByOpenstring(SdkManager:getTpLoginAccount(), SdkManager:getTpLoginAccountParams()) then
      MessageBox(4, StringDefCsv:get(158))
      getglobal("MessageBoxFrame"):SetClientString("\229\173\152\229\130\168\231\169\186\233\151\180\228\184\141\229\164\159")
    end
  elseif GetClientInfo():isQQGamePcApi(GetClientInfo():GetAppId()) or GetClientInfo():GetAppId() == 121 or GetClientInfo():GetAppId() == 122 or GetClientInfo():GetAppId() == 124 or GetClientInfo():GetAppId() == 125 or GetClientInfo():GetAppId() == 126 then
    if not AccountManager:requestEnterGameByOpenstring(SdkManager:getTpLoginAccount(), SdkManager:getTpLoginAccountParams()) then
      AccountManager:requestEnterGameByOpenstring(SdkManager:getTpLoginAccount(), SdkManager:getTpLoginAccountParams())
    end
  elseif not AccountManager:requestEnterGame() then
    MessageBox(4, StringDefCsv:get(158))
    getglobal("MessageBoxFrame"):SetClientString("\229\173\152\229\130\168\231\169\186\233\151\180\228\184\141\229\164\159")
  end
end

local alphaIncSpeed = 0.025
local changeAlpha = alphaIncSpeed
local curAlpha = 0
local angleSpeed = 10
local angle = 0
local EnterGameScale = 1
local ScaleSpeed = 0.005
local MOVE_WIDTH_TICK = 2

function LoginFrame_OnUpdate()
  if getglobal("LoginScreenFrameEnterGame"):IsShown() then
    EnterGameScale = EnterGameScale + ScaleSpeed
    if 1 < EnterGameScale then
      EnterGameScale = 1
      ScaleSpeed = -0.01
    elseif EnterGameScale < 0.9 then
      EnterGameScale = 0.9
      ScaleSpeed = 0.005
    end
    getglobal("LoginScreenFrameEnterGame"):SetScale(EnterGameScale)
  end
  if waitForTransferData then
    local transferState = GetClientInfo():getDataTransferState()
    if transferState == 0 then
      waitForTransferData = false
      getglobal("MessageBoxFrame"):Hide()
      isEnterGame = true
      EnterGame()
    elseif transferState == 1 then
      waitForTransferData = true
      MessageBox(14, GetS(3695))
      getglobal("MessageBoxFrame"):SetClientString("\230\173\163\229\156\168\232\189\172\231\167\187\230\149\176\230\141\174")
    elseif transferState == 2 then
      waitForTransferData = false
      MessageBox(4, GetS(3696))
      getglobal("MessageBoxFrame"):SetClientString("\230\149\176\230\141\174\232\189\172\231\167\187\229\174\140\230\136\144")
    end
  end
end

function OverseaPolisyFrame_OnShow()
  getglobal("OverseaPolisyFrameTitleFrameName"):SetText(GetS(9214))
  getglobal("OverseaPolisyFrameTitleFrameBkgClose"):Hide()
  standReportEvent("36", "tech_popup_page", "", "view")
end

function OverseaPolisyFrame_OnUpdate()
end

function LoginScreenFrameNoticeBtn_OnClick()
  if ns_start_notice.txt and #ns_start_notice.txt > 0 then
    SetNoticeInfoLua()
  else
    ShowGameTips(GetS(242), 3)
  end
  standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "Announcement", "click")
end

function LoginScreenFrameAgreementBtn_OnClick()
  getglobal("AgreementFrame"):Show()
end

function SetNoticeInfoLua()
  if GetClientInfo():isEducationLiteGame() then
    return
  end
  Log("call SetNoticeInfoLua")
  local btnText = getglobal("GameUpdateFrameUpdateGameBtnText")
  local title = getglobal("GameUpdateFrameTitleFrameName")
  local content = ns_start_notice.txt or ""
  local type = ns_start_notice.type or 0
  local NoticeCode = ns_start_notice.NoticeCode or "0.0.0"
  getglobal("UpdateContentBoxContent"):SetText(content, 61, 69, 70)
  getglobal("GameUpdateFrameCloseBtn"):Show()
  if type == 1 then
    local version = NoticeCode
    title:SetText(version .. GetS(241))
    btnText:SetText(GetS(157))
  else
    title:SetText(GetS(228))
    if getglobal("LoginScreenFrame"):IsShown() then
      btnText:SetText(GetS(3011))
      btnText:SetTextColor(55, 54, 51)
    else
      btnText:SetText(GetS(226))
    end
  end
  GameUpdateFrame_DisplayIt()
end

function LoginScreenFrameSdkLoginBtn_OnClick()
  local ApiId = GetClientInfo():getApiId()
  if ApiId == 13 or ApiId == 15 or ApiId == 313 then
    SdkManager:sdkLogin()
  end
end

function LoginScreenFrameQQLoginBtn_OnClick()
  if isShouQPlatform() then
    if not isShouQAuthorize() then
      InvocationBuilder():setSignature("()V"):setClassName("org/appplay/platformsdk/MobileSDK"):setMethodName("ShouQTencentLogin"):build():invokeStatic()
      return
    elseif GetClientInfo():getNetworkState() == 0 and not LocalHasAccount() then
      ShowGameTips(GetS(35206))
      return
    end
  end
end

function AddClickPos(x, y)
  if ClientCurGame and ClientCurGame.createClickPos then
    ClientCurGame:createClickPos(x, y)
  end
  if GetClientInfo():isMobile() and HasUIFrame("ChatInputFrame") and getglobal("ChatInputFrame"):IsShown() then
    getglobal("ChatInputFrame"):Hide()
    UIFrameMgr:setCurEditBox(nil)
  end
end

function LoginScreenFrameAgreementTick_OnClick()
  local tick = getglobal("LoginScreenFrameAgreementTickIcon")
  if tick:IsShown() then
    tick:Hide()
  else
    tick:Show()
  end
end

function LoginScreenFrameAgreement_OnShow()
  getglobal("LoginScreenFrameAgreementContent"):SetText(GetS(3835), 237, 231, 217)
end

function LoginScreenFrameAgreementContent_OnClick()
  Log("LoginScreenFrameAgreementContent_OnClick:")
  if arg1 then
    local url = "http://www.mini1.cn/index.php/privacyPolicy"
    local appid = GetClientInfo():getApiId()
    local pc = GetClientInfo():isPC()
    if IsOverseasVer() or isAbroadEvn() then
      if arg1 == "Terms of Use" or arg1 == "\227\128\138\230\184\184\230\136\143\232\174\184\229\143\175\229\143\138\230\156\141\229\138\161\229\141\143\232\174\174\227\128\139" then
        Log("Link3:")
        url = gb_oversea_agreement_web_url
      elseif arg1 == "Privacy Policy" or arg1 == "\233\154\144\231\167\129\229\141\143\232\174\174" then
        Log("Link4:")
        url = gb_oversea_privacy_web_url
      end
      SdkManager:BrowserShowWebpage(url)
    else
      local mobilePrivacyIdx
      if arg1 == "\227\128\138\230\184\184\230\136\143\232\174\184\229\143\175\229\143\138\230\156\141\229\138\161\229\141\143\232\174\174\227\128\139" or arg1 == "Terms of Use" then
        Log("Link1:")
        url = "http://www.mini1.cn/index.php/licenseAgreement"
        mobilePrivacyIdx = g_Article_Agreement_Url_Index
      elseif arg1 == "\233\154\144\231\167\129\229\141\143\232\174\174" or arg1 == "Privacy Policy" then
        Log("Link2:")
        url = "http://www.mini1.cn/index.php/privacyPolicy"
        mobilePrivacyIdx = g_Privacy_Agreement_Url_Index
      elseif arg1 == "\229\132\191\231\171\165\233\154\144\231\167\129\230\148\191\231\173\150" then
        url = "https://www.mini1.cn/children.html"
        mobilePrivacyIdx = g_Children_Privacy_Agreement_Url_Index
      end
      if mobilePrivacyIdx then
        if GetClientInfo():isAndroid() then
          if MINIW__JumpPolicyPage then
            MINIW__JumpPolicyPage(mobilePrivacyIdx)
          end
        elseif GetClientInfo():isApple() then
          if SdkManager.JumpPolicyPage then
            SdkManager:JumpPolicyPage(mobilePrivacyIdx)
          end
        else
          SdkManager:BrowserShowWebpage(url)
        end
      else
        SdkManager:BrowserShowWebpage(url)
      end
    end
  end
end

function LoginScreenFrameAgreement_OnClick()
  if gIsSingleGame then
    local msgframe = getglobal("AgreementFrame")
    if msgframe then
      msgframe:SetClientUserData(1, 100503)
      msgframe:SetClientUserData(2, 100501)
      msgframe:Show()
    end
    return
  end
  if arg1 then
    local appid = GetClientInfo():getApiId()
    local pc = GetClientInfo():isPC()
    if IsOverseasVer() or isAbroadEvn() then
      Log("Link3:")
      local url = gb_oversea_agreement_web_url
      if url then
        SdkManager:BrowserShowWebpage(url)
      end
    else
      local monilePrivacyIdx
      local url = "http://www.mini1.cn/index.php/privacyPolicy"
      if arg1 == "\230\184\184\230\136\143\232\174\184\229\143\175\229\143\138\230\156\141\229\138\161\229\141\143\232\174\174" then
        Log("Link1:")
        url = "http://www.mini1.cn/index.php/licenseAgreement"
        monilePrivacyIdx = g_Article_Agreement_Url_Index
      end
      if monilePrivacyIdx then
        if GetClientInfo():isAndroid() then
          if MINIW__JumpPolicyPage then
            MINIW__JumpPolicyPage(monilePrivacyIdx)
          end
        elseif GetClientInfo():isApple() then
          if SdkManager.JumpPolicyPage then
            SdkManager:JumpPolicyPage(monilePrivacyIdx)
          end
        elseif url then
          SdkManager:BrowserShowWebpage(url)
        end
      elseif url then
        SdkManager:BrowserShowWebpage(url)
      end
    end
  end
end

function LoginScreenFrameAgreement2_OnClick()
  SdkManager:BrowserShowWebpage(gb_oversea_agreement_web_url)
  statisticsGameEvent(10011, "%d", 1)
end

function LoginScreenFrameAgreement3_OnClick()
  if gIsSingleGame then
    local msgframe = getglobal("AgreementFrame")
    if msgframe then
      msgframe:SetClientUserData(1, 100504)
      msgframe:SetClientUserData(2, 100502)
      msgframe:Show()
    end
    return
  end
  if arg1 then
    if IsOverseasVer() or isAbroadEvn() then
      Log("Link4:")
      url = gb_oversea_privacy_web_url
      SdkManager:BrowserShowWebpage(url)
    else
      Log("Link2:")
      local url = "http://www.mini1.cn/index.php/privacyPolicy"
      local appid = GetClientInfo():getApiId()
      local pc = GetClientInfo():isPC()
      local mobilePrivacyIdx = g_Privacy_Agreement_Url_Index
      if mobilePrivacyIdx then
        if GetClientInfo():isAndroid() then
          if MINIW__JumpPolicyPage then
            MINIW__JumpPolicyPage(mobilePrivacyIdx)
          end
        elseif GetClientInfo():isApple() then
          if SdkManager.JumpPolicyPage then
            SdkManager:JumpPolicyPage(mobilePrivacyIdx)
          end
        else
          SdkManager:BrowserShowWebpage(url)
        end
      else
        SdkManager:BrowserShowWebpage(url)
      end
    end
  end
end

function LoginScreenFrameAgreement4_OnClick()
  local url = "https://www.mini1.cn/children.html"
  if IsOverseasVer() or isAbroadEvn() then
    SdkManager:BrowserShowWebpage(url)
  elseif GetClientInfo():isAndroid() then
    if MINIW__JumpPolicyPage then
      MINIW__JumpPolicyPage(g_Children_Privacy_Agreement_Url_Index)
    end
  elseif GetClientInfo():isApple() then
    if SdkManager.JumpPolicyPage then
      SdkManager:JumpPolicyPage(g_Children_Privacy_Agreement_Url_Index)
    end
  else
    SdkManager:BrowserShowWebpage(url)
  end
end

IsNotSetUpdateContent = true

function GameUpdateFrameClose_OnClick()
  getglobal("GameUpdateFrame"):Hide()
end

function GameUpdateFrameCopyDeviceIDBtn_OnClick()
  if get_game_env() == 1 then
    local deviceId = GetClientInfo():getDeviceID() or ""
    GetClientInfo():clickCopy(deviceId)
    ShowGameTipsWithoutFilter(deviceId)
  end
end

function GameUpdateFrameUpdateGameBtn_OnClick()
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
      EnterGame()
    end
  end
end

function GameUpdateFrame_OnLoad()
  getglobal("GameUpdateFrameTitleFrameName"):SetText(GetS(147))
end

function GameUpdateFrame_DisplayIt()
  DebugGuideLog("[GameUpdateFrame_DisplayIt]", gDebugTraceback())
  if GetInst("MiniUIGuideMgr") and (GetInst("MiniUIGuideMgr"):HasGuide() or GetInst("MiniUIGuideMgr"):HasGuideBlock()) then
    DebugGuideLog("\232\191\152\230\156\137\229\188\149\229\175\188\239\188\140\228\184\141\230\137\147\229\188\128\229\133\172\229\145\138")
    return
  end
  getglobal("GameUpdateFrame"):Show()
end

function GameUpdateFrame_OnEvent()
  if arg1 == "GE_GAME_NOTICE" then
    local ge = GameEventQue:getCurEvent()
    local type = ge.body.gameNotice.type
    local versionCode = ge.body.gameNotice.code
    local notice_showcount = ge.body.gameNotice.showcount or 0
    local notice_interval = ge.body.gameNotice.interval or 86400
    
    local function show_GameUpdateFrame()
      if isEducationalVersion then
        return
      end
      GameUpdateFrame_DisplayIt()
      local title = 0
      local close = getglobal("GameUpdateFrameCloseBtn")
      local text = getglobal("GameUpdateFrameUpdateGameBtnText")
      close:Hide()
      if type == 1 then
        local version = GetClientInfo():clientVersionToStr(versionCode)
        title = version .. GetS(241)
        if ge.body.gameNotice.forceupdate == 0 then
          close:Show()
        end
        text:SetText(GetS(157))
      elseif type == 2 then
        close:Show()
        title = GetS(228)
        NoticeMgr:setCode(versionCode)
        text:SetText(GetS(226))
      end
      getglobal("GameUpdateFrameTitleFrameName"):SetText(title)
    end
    
    Log("noticetype=" .. type)
    Log("versionCode=" .. versionCode)
    Log("notice_showcount=" .. notice_showcount)
    Log("notice_interval=" .. notice_interval)
    if 0 < notice_showcount then
      local showcount_ = GetIWorldConfig():getGameDataPath("GameData.Notice", "showcount")
      local last_time_ = GetIWorldConfig():getGameDataPath("GameData.Notice", "last_time")
      Log("GameData showcount=" .. showcount_)
      Log("GameData last_time=" .. last_time_)
      local ver_old_ = NoticeMgr:getCode()
      if ver_old_ ~= versionCode then
        Log("versioncode changed")
        last_time_ = 0
      end
      local now_ = os.time()
      if IsSameDay(now_, last_time_) then
        Log("same day")
      else
        Log("not same day")
        showcount_ = 0
      end
      if notice_showcount > showcount_ then
        if notice_interval <= now_ - last_time_ then
          showcount_ = showcount_ + 1
          GetIWorldConfig():setGameDataPath("GameData.Notice", "showcount", showcount_)
          GetIWorldConfig():setGameDataPath("GameData.Notice", "last_time", now_)
          show_GameUpdateFrame()
        else
          Log("can not show again. notice_interval=" .. now_ - last_time_ .. " / " .. notice_interval)
        end
      else
        Log("can not show again. showcount_=" .. showcount_ .. " / " .. notice_showcount)
      end
    else
      show_GameUpdateFrame()
    end
  end
end

function GameUpdateFrame_OnShow()
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("GameUpdateFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
  if get_game_env() == 1 then
    getglobal("GameUpdateFrameCopyDeviceIDBtn"):Show()
  end
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("GameUpdateFrame", {enableEscapeClose = true, onAccelKey_Escape = GameUpdateFrameClose_OnClick}, true, true)
  end
end

function GameUpdateFrame_OnHide()
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("GameUpdateFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
end

function GameUpdateFrame_OnUpdate()
  if IsNotSetUpdateContent then
    getglobal("UpdateContentBox"):resetOffsetPos()
    getglobal("UpdateContentBoxContent"):clearHistory()
    getglobal("UpdateContentBoxContent"):Clear()
    local content = ""
    if ns_start_notice.txt then
      content = ns_start_notice.txt
    end
    getglobal("UpdateContentBoxContent"):SetText(content, 61, 69, 70)
    local lines = getglobal("UpdateContentBoxContent"):GetTextLines()
    if 0 < lines then
      IsNotSetUpdateContent = false
      local lines = getglobal("UpdateContentBoxContent"):GetTextLines()
      if lines <= 14 then
        getglobal("UpdateContentBoxPlane"):SetSize(890, 561)
        getglobal("UpdateContentBoxContent"):SetSize(890, 561)
      else
        getglobal("UpdateContentBoxPlane"):SetSize(890, 561 + (lines - 14) * 27)
        getglobal("UpdateContentBoxContent"):SetSize(890, 561 + (lines - 14) * 27)
      end
    end
  end
end

function UpdateContentBoxContent_OnClick()
  if arg1 ~= "LeftButton" then
    SdkManager:BrowserShowWebpage(arg2)
  end
end

function AgreementFrameClose_OnClick()
  getglobal("UpdateContentBox"):setDealMsg(true)
  getglobal("AgreementFrame"):Hide()
end

function AgreementFrame_OnLoad()
end

function AgreementFrame_OnShow()
  getglobal("AgreementFrameBkg"):SetHeight(590)
  UITemplateBaseFuncMgr:registerFunc("AgreementFrameCloseBtn", AgreementFrameClose_OnClick, "\232\174\190\231\189\174\233\161\181\233\157\162\229\133\179\233\151\173\230\140\137\233\146\174")
  local titleId = this:GetClientUserData(1)
  local contentId = this:GetClientUserData(2)
  if 0 < titleId then
    getglobal("AgreementFrameTitleName"):SetText(GetS(titleId))
  else
    getglobal("AgreementFrameTitleName"):SetText(GetS(3838))
  end
  if getglobal("GameSetFrame"):IsShown() then
    getglobal("GameSetFrame"):Hide()
  end
  getglobal("UpdateContentBox"):setDealMsg(false)
  if 0 < contentId then
    getglobal("AgreementFrameBoxContent"):SetText(GetS(contentId), 61, 69, 70)
  elseif getglobal("ShareArchiveInfoFrame"):IsShown() then
    getglobal("AgreementFrameBoxContent"):SetText(GetS(4076), 61, 69, 70)
  elseif HasUIFrame("ShareArchive") and getglobal("ShareArchive"):IsShown() then
    getglobal("AgreementFrameBoxContent"):SetText(GetS(4076), 61, 69, 70)
  else
    getglobal("AgreementFrameBoxContent"):SetText(GetS(3836), 61, 69, 70)
  end
  local lines = getglobal("AgreementFrameBoxContent"):GetTextLines()
  getglobal("AgreementFrameBoxPlane"):SetSize(890, 10 + lines * 27)
  getglobal("AgreementFrameBoxContent"):SetSize(890, 10 + lines * 27)
end

function LoginScreenFrameLangBtn_OnClick()
  getglobal("SwitchLangFrame"):Show()
end

function LoginScreenFrameEnvBtn_OnClick()
  getglobal("JumpEnvFrame"):Show()
end

lang_now = 999
lang_list = {
  0,
  1,
  2,
  3,
  4,
  5,
  6,
  7,
  8,
  9,
  10,
  11,
  12,
  13,
  14,
  15
}
local loading_request_id = "login_request_key"

function SwithLangFrame_OnHide()
  if ClientCurGame and ClientCurGame:isInGame() then
    ClientCurGame:setOperateUI(false)
  end
end

function SwithLangFrame_OnShow()
  if ClientCurGame and ClientCurGame:isInGame() then
    ClientCurGame:setOperateUI(true)
  end
  getglobal("SwitchLangFrameTitleFrameName"):SetText(GetS(3499))
  if lang_now == 999 then
    lang_now = get_game_lang()
  end
  local isOversea = get_game_env() >= 10
  if isOversea then
    local lang_index
    if lang_now == 2 then
      lang_index = 0
    elseif lang_now > 2 then
      lang_index = lang_now - 1
    else
      lang_index = lang_now
    end
    getglobal("SwitchLangFrameLayout"):Hide()
    getglobal("SwitchLangFrameLayoutOversea"):Show()
    getglobal("SwitchLangFrameLayoutOverseaLang" .. lang_index):Checked()
  else
    getglobal("SwitchLangFrameLayoutOversea"):Hide()
    getglobal("SwitchLangFrameLayout"):Show()
    getglobal("SwitchLangFrameLayoutLang" .. lang_now):Checked()
  end
  setLangChecked(lang_now)
  Log("call SwithLangFrame_OnShow, lang_now=" .. lang_now)
  local column_ = 0
  local row_ = 0
  local show_cc = 0
  local hasExcepted = false
  for i = 0, 16 do
    local hide_lang = hidden_lang_list()
    for k, v in pairs(hide_lang) do
      local btn_name_prefix = "SwitchLangFrameLayoutLang"
      if isOversea then
        v = v - 1
        btn_name_prefix = "SwitchLangFrameLayoutOverseaLang"
      end
      if v == i then
        local btn_ = getglobal(btn_name_prefix .. v)
        if btn_ then
          btn_:Hide()
          hasExcepted = true
          break
        end
      end
    end
    if not hasExcepted then
      local btn_, txt_
      if isOversea then
        btn_ = getglobal("SwitchLangFrameLayoutOverseaLang" .. i)
        txt_ = getglobal("SwitchLangFrameLayoutOverseaLang" .. i .. "Tips")
      else
        btn_ = getglobal("SwitchLangFrameLayoutLang" .. i)
        txt_ = getglobal("SwitchLangFrameLayoutLang" .. i .. "Tips")
      end
      if get_game_lang() == gb_enumLang.LANGUAGE_THA and txt_ and isOversea and i ~= 0 and i ~= 6 and i ~= 7 then
        txt_:SetFontType("BlackFont35")
      end
      if btn_ then
        if isOversea then
          if GameLanguageCsv and GameLanguageCsv.idLanguage then
            if txt_ then
              local langIndex = lang_list[i + 1]
              local def = GameLanguageCsv:idLanguage(langIndex)
              local langTxt = def.name
              local canOperate = def.optional
              if tonumber(canOperate) == 0 then
                btn_:Hide()
              end
              txt_:SetText(langTxt)
            end
          elseif txt_ then
            if i == 0 then
              txt_:SetText(GetS(3497))
            elseif i == 1 then
              txt_:SetText(GetS(3496))
            elseif i == 15 then
              txt_:SetText("Malaysia")
            else
              txt_:SetText(GetS(973 + i))
            end
          end
        elseif i < 3 then
          txt_:SetText(GetS(3495 + i))
        elseif i == 15 then
          txt_:SetText("Malaysia")
        else
          txt_:SetText(GetS(972 + i))
        end
      end
    end
    hasExcepted = hasExcepted and false
  end
  if isOversea then
    getglobal("SwitchLangFrameLayoutOversea"):UpdateLayout()
  else
    getglobal("SwitchLangFrameLayout"):UpdateLayout()
  end
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushNoMvcUIViewTemplateToHistory("SwitchLangFrame", SwithLangFrame_OnHide)
  end
end

function setLangChecked(op)
  local isOversea = get_game_env() >= 10
  if isOversea then
    lang_list = {
      2,
      1,
      3,
      4,
      5,
      6,
      7,
      8,
      9,
      10,
      11,
      12,
      13,
      14,
      15,
      16
    }
    for k, v in pairs(lang_list) do
      local btn = getglobal("SwitchLangFrameLayoutOverseaLang" .. k - 1)
      if btn then
        if v == op then
          Log("v==" .. op)
          btn:Disable()
        else
          Log("v!=" .. op)
          btn:Enable()
          btn:DisChecked()
        end
      end
    end
  else
    for k, v in pairs(lang_list) do
      local btn = getglobal("SwitchLangFrameLayoutLang" .. v)
      if btn then
        if v == op then
          Log("v==" .. op)
          btn:Disable()
        else
          Log("v!=" .. op)
          btn:Enable()
          btn:DisChecked()
        end
      end
    end
  end
end

function SwithLangFrame_OnClick(op)
  Log("call SwithLangFrame_OnClick=" .. op .. "/" .. lang_now)
  if op == 999 then
    getglobal("SwitchLangFrame"):Hide()
  elseif lang_now == op then
  else
    getglobal("SwitchLangFrame"):Hide()
    MessageBox(5, GetS(3498), function(btn)
      if btn == "left" then
        GetIWorldConfig():setGameData("lang", op)
        g_game_lang = nil
        ns_hotfix.clearErrorProtectCountPatch()
        threadpool.delay(self, 0.5, function()
          GetClientApp():GameExit(true)
        end)
      end
    end)
  end
end

function LoginScreenFrameSwitchIsCheckBtn_OnClick()
  if not getglobal("OursValidateFrame"):IsShown() then
    OursValidateFrameInit()
  else
    getglobal("OursValidateFrame"):Hide()
  end
end

function VersionNumberInfoFrameOkBtn_OnClick()
  getglobal("VersionNumberInfoFrame"):Hide()
end

local m_IsShowLoginBtnOnLodingPage = false

function func_show_login_btn(data_)
  print("func_show_login_btn: login_btn", ns_version.login_btn)
  local apiids_cond = check_apiid_ver_conditions(ns_version.login_btn)
  print("func_show_login_btn: apiids_cond", apiids_cond)
  if apiids_cond then
    LoginFrameIsShowLoginBtn(true)
  else
    LoginFrameIsShowLoginBtn(false)
    return false
  end
end

function ShowAccountManageAndAccountLoginBtn(isshow)
  if getglobal("LoginScreenFrameAccountLoginBtn"):IsShown() and not isshow then
    getglobal("LoginScreenFrameAccountLoginBtn"):Hide()
  end
  if getglobal("LoginScreenFrameAccountManageBtn"):IsShown() and not isshow then
    getglobal("LoginScreenFrameAccountManageBtn"):Hide()
  end
  RefreshAccountManageAndAccountLoginBtnPos()
end

function RefreshAccountManageAndAccountLoginBtnPos()
  local accountLoginBtShow = getglobal("LoginScreenFrameAccountLoginBtn"):IsShown()
  local accountMgrBtShow = getglobal("LoginScreenFrameAccountManageBtn"):IsShown()
  if accountLoginBtShow or accountMgrBtShow then
    getglobal("LoginScreenFrameEnterGameBtn"):SetPoint("bottom", "LoginScreenFrame", "bottom", 0, -158)
  else
    getglobal("LoginScreenFrameEnterGameBtn"):SetPoint("bottom", "LoginScreenFrame", "bottom", 0, -117)
  end
end

function LoginFrameIsShowLoginBtn(bShow)
  if IsEnableNewAccountSystem() then
    ShowAccountManageAndAccountLoginBtn(bShow)
  elseif bShow and not isEducationalVersion then
    getglobal("LoginScreenFrameSwitchUserBtn"):Show()
    m_IsShowLoginBtnOnLodingPage = true
  else
    getglobal("LoginScreenFrameSwitchUserBtn"):Hide()
    m_IsShowLoginBtnOnLodingPage = false
  end
  if isAbroadEvn() then
  else
    getglobal("LoginScreenFrameAbroad"):Hide()
  end
end

function LoginScreenFrameSwitchUserBtn_OnClick()
  Log("LoginScreenFrameSwitchUserBtn_OnClick:")
  local hasOldAccount = GetInst("QQWeChatLoginManager"):HasLoginHistoryData()
  if hasOldAccount then
    GetInst("UIManager"):Open("QQWechatAccessTokenLogin")
  elseif _G.IsEnableNewAccountSystem and IsEnableNewAccountSystem() then
    if _G.IsUIFrameShown and not IsUIFrameShown("AccountManage") then
      OpenAccountManagePanel("MinilobbyAccountManage")
    end
  else
    getglobal("AccountLoginFrame"):Show()
    AccountFrameSwitchAcountBtn_OnClick()
  end
end

function LoginScreenFrameSetSwitchUserFrame()
  local mini = getglobal("AccountLoginFrameMini")
  local setPDBtn = getglobal("AccountLoginFrameActivateBtn")
  local setPDBtnNormal = getglobal("AccountLoginFrameActivateBtnNormal")
  local setPDBtnPushed = getglobal("AccountLoginFrameActivateBtnPushedBG")
  local bindBtn = getglobal("AccountSecuritySettingsBtn")
  local bindBtnNormal = getglobal("AccountSecuritySettingsBtnNormal")
  local bindBtnPushed = getglobal("AccountSecuritySettingsBtnPushedBG")
  if getglobal("LoginScreenFrame"):IsShown() and m_IsShowLoginBtnOnLodingPage then
    setPDBtn:Disable()
    bindBtn:Disable()
    setPDBtnNormal:SetGray(true)
    bindBtnNormal:SetGray(true)
    setPDBtnPushed:SetGray(true)
    bindBtnPushed:SetGray(true)
    mini:SetText("")
    getglobal("AccountLoginFrameLoginContentPWSwitchBtnTitle"):Hide()
  else
    setPDBtn:Enable()
    bindBtn:Enable()
    setPDBtnNormal:SetGray(false)
    bindBtnNormal:SetGray(false)
    setPDBtnPushed:SetGray(false)
    bindBtnPushed:SetGray(false)
    getglobal("AccountLoginFrameLoginContentPWSwitchBtnTitle"):Hide()
  end
end

function func_show_lang_btn(isShow)
  local getglobal = _G.getglobal
  local langBtn = getglobal("LoginScreenFrameLangBtn")
  if isShow and not isEducationalVersion then
    if IsEnableNewLogin and IsEnableNewLogin() then
    else
      langBtn:Show()
    end
  else
    langBtn:Hide()
  end
end

function setDefaultLang()
  local hide_lang = hidden_lang_list()
  local cur_lang = get_game_lang()
  for k, v in pairs(hide_lang) do
    if v == cur_lang then
      GetIWorldConfig():setGameData("lang", 1)
    end
  end
end

function ShowOverseaPolisyFrame()
  Log("ShowOverseaPolisyFrame:")
  local apiid = GetClientInfo():getApiId()
  local k = "PrivacyPolicy"
  local v = getkv(k)
  repeat
    Log("k = " .. k)
    do break end -- pseudo-goto
    if v then
      Log("Have Agreed!")
  until true
  else
    if GetClientInfo():getApiId() == 303 then
      setkv(k, true)
      return
    end
    Log("Have not Agree!")
    if IsIosPlatform() then
      local okBtn = getglobal("OverseaPolisyFrameAgreeBtn")
      getglobal("OverseaPolisyFrameRefuseBtn"):Hide()
      okBtn:SetPoint("bottom", "OverseaPolisyFrameChenDi", "bottom", 0, -20)
    end
    if IsOverseasVer() or GetClientInfo():getApiId() == 999 then
      getglobal("OverseaPolisyFrame"):Show()
      getglobal("OverseaPolisyFrameContentText"):SetText(GetS(9215), 61, 69, 70)
    else
      getglobal("OverseaPolisyFrameContentText"):SetText(GetS(9223), 61, 69, 70)
    end
    statisticsGameEvent(10010, "%d", 1)
    statisticsGameEventNew(955, GetClientInfo():getDeviceID() or "", GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    StatisticsTools:send(true, true)
  end
end

function OverseaPolisyFrameIsShown()
  if getglobal("OverseaPolisyFrame"):IsShown() then
    return true
  elseif getglobal("NewbieSelectPlayerTypeView") and getglobal("NewbieSelectPlayerTypeView"):IsShown() or getglobal("NewbieSelectSexAgeView") and getglobal("NewbieSelectSexAgeView"):IsShown() then
    return true
  else
    return false
  end
end

function updateRoleSelect()
  if getglobal("NewbieCreateRole"):IsShown() then
    GetInst("UIManager"):GetCtrl("NewbieCreateRole"):updateNameDesc()
  end
end

function ShowOverseaPolisyFrameFont()
  Log("ShowOverseaPolisyFrameFont:")
  if isAbroadEvn() or 999 == GetClientInfo():getApiId() then
  end
end

function OverseaPolisyFrameCloseBtn_OnClick()
  this:GetParentFrame():Hide()
end

function OpenPage_LicenseAndServiceAgreement()
  arg1, arg2 = GetS(100503), "1"
  OverseaPolisyFrameContentText_OnClick()
end

function OpenPage_PrivacyPolicy()
  arg1, arg2 = GetS(100504), "2"
  OverseaPolisyFrameContentText_OnClick()
end

function OpenPage_ChildPrivacyPolicy()
  arg1, arg2 = GetS(1000601), "3"
  OverseaPolisyFrameContentText_OnClick()
end

function OpenPage_ChildrenPrivacyPolicy()
  LoginScreenFrameAgreement4_OnClick()
end

function OverseaPolisyFrameContentText_OnClick()
  Log("OverseaPolisyFrameContentText_OnClick:")
  if arg1 and arg2 then
    if arg2 == "1" then
      standReportEvent("36", "NEWPLAYER_CLAUSEANDPOLICY_CONTAINER", "LicenseAndServiceAgreement", "click")
    else
      standReportEvent("36", "NEWPLAYER_CLAUSEANDPOLICY_CONTAINER", "PrivacyPolicy", "click")
    end
  end
  if gIsSingleGame then
    local msgframe = getglobal("AgreementFrame")
    if msgframe and arg1 and arg2 then
      if arg2 == "1" then
        msgframe:SetClientUserData(1, 100503)
        msgframe:SetClientUserData(2, 100501)
      else
        msgframe:SetClientUserData(1, 100504)
        msgframe:SetClientUserData(2, 100502)
      end
      msgframe:Show()
    end
    return
  end
  if IsOverseasVer() or isAbroadEvn() then
    if arg1 and arg2 then
      local url = gb_oversea_privacy_web_url
      if arg2 == "1" then
        Log("Link1:")
        url = gb_oversea_agreement_web_url
      else
        Log("Link2:")
        url = gb_oversea_privacy_web_url
      end
      SdkManager:BrowserShowWebpage(url)
    end
  elseif arg1 and arg2 then
    local url = "https://www.mini1.cn/index.php/licenseAgreement"
    if arg2 == "1" then
      Log("Link1:")
      url = "https://www.mini1.cn/index.php/licenseAgreement"
      mobilePrivacyIdx = g_Article_Agreement_Url_Index
    elseif arg2 == "2" then
      Log("Link2:")
      url = "https://www.mini1.cn/index.php/privacyPolicy"
      mobilePrivacyIdx = g_Privacy_Agreement_Url_Index
    elseif arg2 == "3" then
      url = "https://www.mini1.cn/children.html"
      mobilePrivacyIdx = g_Children_Privacy_Agreement_Url_Index
    end
    if mobilePrivacyIdx then
      if GetClientInfo():isAndroid() then
        if MINIW__JumpPolicyPage then
          MINIW__JumpPolicyPage(mobilePrivacyIdx)
        end
      elseif GetClientInfo():isApple() then
        if SdkManager.JumpPolicyPage then
          SdkManager:JumpPolicyPage(mobilePrivacyIdx)
        end
      else
        SdkManager:BrowserShowWebpage(url)
      end
    else
      SdkManager:BrowserShowWebpage(url)
    end
  end
end

function OverseaPolisyFrameRefuseBtn_OnClick()
  Log("OverseaPolisyFrameRefuseBtn_OnClick:")
  standReportEvent("36", "NEWPLAYER_CLAUSEANDPOLICY_CONTAINER", "Cancle", "click")
  standReportEvent("36", "NEWPLAYER_CLAUSEANDPOLICY_CANCLE", "-", "view")
  standReportEvent("36", "NEWPLAYER_CLAUSEANDPOLICY_CANCLE", "Confirm", "view")
  MessageBox(4, GetS(2035), function(btn)
    if btn == "left" then
    elseif btn == "center" then
      standReportEvent("36", "NEWPLAYER_CLAUSEANDPOLICY_CANCLE", "Confirm", "click")
    end
  end)
end

function OverseaPolisyFrameAgreeBtn_OnClick()
  Log("OverseaPolisyFrameAgreeBtn_OnClick:")
  local k = "PrivacyPolicy"
  local v = true
  Log("k = " .. k)
  setkv(k, v)
  this:GetParentFrame():Hide()
  ShowGameTips(GetS(9220), 3)
  standReportEvent("36", "NEWPLAYER_CLAUSEANDPOLICY_CONTAINER", "Agree", "click")
  statisticsGameEventNew(956, GetClientInfo():getDeviceID() or "", GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
  StatisticsTools:send(true, true)
end

function GetDeviceModel()
  local deviceInfoStatistics = {}
  repeat
    do
      local infoJson = GetClientInfo():getMobilePhoneInfo()
      if infoJson then
        local t_info = JSON:decode(infoJson)
        if t_info then
          deviceInfoStatistics.Model = t_info.Model
          deviceInfoStatistics.SDTotal = t_info.SDTotal
          deviceInfoStatistics.RamTotal = t_info.RamTotal
          deviceInfoStatistics.WindowWidth = t_info.WindowWidth
          deviceInfoStatistics.WindowHeigh = t_info.WindowHeigh
        else
          print("GetDeviceModel() t_info is nil")
        end
      else
        print("GetDeviceModel() infoJson is nil")
        do break end -- pseudo-goto
        print("true() is null")
      end
    end
  until true
  return JSON:encode(deviceInfoStatistics)
end

local advShowTime = 0
local advDuringTime = 1

function LoginFrameStartAdv_OnUpdate()
  local curTime = AccountManager:getSvrTime()
  if curTime - advShowTime > advDuringTime then
    getglobal("LoginScreenFrameStartAdv"):Hide()
  end
end

function CheckStartAdv()
  local startAds = getkv("ads", "game_start_ads", 101)
  local advFrame = getglobal("LoginScreenFrameStartAdv")
  if startAds == nil or #startAds == 0 then
    advFrame:Hide()
    return
  end
  local curTime = AccountManager:getSvrTime()
  local adsCount = getkv("ads_count", "game_start_ads", 101)
  for i, v in ipairs(startAds) do
    local advPath = v.file_name
    local startTime = uu.get_time_stamp(v.start_time)
    local endTime = uu.get_time_stamp(v.end_time)
    Log("CheckStartAdv:" .. advPath .. " start time: " .. startTime .. " end time: " .. endTime .. " is exist: " .. tostring(gFunc_isStdioFileExist(advPath)))
    if advPath and curTime > startTime and curTime < endTime and gFunc_isStdioFileExist(advPath) then
      getglobal("LoginScreenFrameStartAdvBkg"):SetTexture(advPath)
      advShowTime = curTime
      advDuringTime = tonumber(v.time)
      advDuringTime = 0 < advDuringTime and advDuringTime or 1
      advDuringTime = advDuringTime < 4 and advDuringTime or 3
      if adsCount == nil then
        local adsCountTable = {time = curTime, counts = 1}
        setkv("ads_count", adsCountTable, "game_start_ads", 101)
        if 0 < v.count then
          advFrame:Show()
        end
      elseif IsSameDay(curTime, adsCount.time) then
        if adsCount.counts < v.count then
          advFrame:Show()
          adsCount.counts = adsCount.counts + 1
          setkv("ads_count", adsCount, "game_start_ads", 101)
        end
      elseif 0 < v.count then
        adsCount.time = curTime
        adsCount.counts = 1
        advFrame:Show()
        setkv("ads_count", adsCount, "game_start_ads", 101)
      end
      return
    else
      advFrame:Hide()
    end
  end
end

function AdGetDeviceInfo()
  local deviceInfo = {}
  repeat
    do
      local infoJson = GetClientInfo():getMobilePhoneInfo()
      if infoJson then
        local t_info = JSON:decode(infoJson)
        deviceInfo.SystemVersion = t_info and t_info.SystemVersion and t_info.SystemVersion or ""
      else
        print("AdDevTypeAndVersion() infoJson is nil")
        do break end -- pseudo-goto
        print("true() is null")
      end
    end
  until true
  do
    local platform = GetClientInfo():getPlatformStr()
    deviceInfo.Platform = platform
  end
  return deviceInfo
end

local updatebtn_istest = false
local text_updatebtn = {
  [999] = {
    canshow = true,
    maxversion = "0.41.6",
    url = "https://mdownload.miniworldgame.com/miniwmobile/android-miniwan-blockart-ow.apk"
  },
  [310] = {
    canshow = true,
    maxversion = "0.41.5",
    url = "https://mdownload.miniworldgame.com/miniwmobile/android-miniwan-blockart-ow.apk"
  },
  [345] = {
    canshow = true,
    maxversion = "0.41.5",
    url = "https://mdownload.miniworldgame.com/miniwmobile/android-miniwan-blockart-ow.apk"
  }
}

local function isEXCurLang(ex_langs)
  if ex_langs then
    local curLang = get_game_lang()
    for i = 1, #ex_langs do
      if curLang == ex_langs[i] then
        return true
      end
    end
  end
  return false
end

function CheckCanShowUpdateBtn()
  print("CheckCanShowUpdateBtn:")
  local updatebtn_config = ns_version.updatebtn
  if updatebtn_istest then
    updatebtn_config = text_updatebtn
  end
  print("updatebtn_config = ", updatebtn_config)
  if nil == updatebtn_config then
    return false
  end
  local apiid = GetClientInfo():getApiId()
  local curConfig = updatebtn_config[apiid]
  if nil == curConfig then
    return false
  end
  local maxversion = curConfig.maxversion
  if nil == maxversion then
    return false
  end
  if curConfig.canshow then
    local _maxversion = GetClientInfo():clientVersionFromStr(maxversion)
    local curversion = GetClientInfo():GetClientVersion()
    if _maxversion <= curversion then
      return false
    end
    return true
  else
    return false
  end
end

function CheckCanPopupUpdateFrame()
  local ret = false
  if ns_version and ns_version.updatebtn then
    local apiid = GetClientInfo():getApiId()
    local curConfig = ns_version.updatebtn[apiid]
    if curConfig then
      local curConfigMaxVersion = curConfig.maxversion
      local curConfigPopup = curConfig.popup
      if curConfigMaxVersion and curConfigPopup then
        local maxversion = GetClientInfo():clientVersionFromStr(curConfigMaxVersion)
        local curversion = GetClientInfo():GetClientVersion()
        local lastTimePopupVer = container:load_from_file("update_btn_popup_maxversion") or curversion
        ret = curConfigPopup and maxversion > curversion and maxversion > lastTimePopupVer
        if ret == true then
          container:save_to_file("update_btn_popup_maxversion", maxversion)
          container:save_to_file("update_btn_popup_already", true)
        end
      end
    end
  end
  return ret
end

function LoginScreenFrame_PopupUpdateFrame()
  local apiid = GetClientInfo():getApiId()
  if Android:IsMainland(apiid) and CheckCanPopupUpdateFrame() then
    LoginScreenFrameUpdateBtn_OnClick()
  end
end

function LoginScreenFrame_ShowPrivacyUpdateDialog()
  local onlinePrivacyAgreementVersion = ns_version and ns_version.privacy_agreement_version or "0"
  print("ns_version.privacy_agreement_version\239\188\154", onlinePrivacyAgreementVersion)
  if GetClientInfo():isApple() then
    if SdkManager.ShowPrivacyUpdateDialog then
      SdkManager:ShowPrivacyUpdateDialog(onlinePrivacyAgreementVersion)
    end
  elseif MINIW__ShowPrivacyUpdateDialog then
    MINIW__ShowPrivacyUpdateDialog(onlinePrivacyAgreementVersion)
  end
end

function LoginScreenFrame_ShowUpdateBtn()
  local btn = getglobal("LoginScreenFrameUpdateBtn")
  if get_game_env() >= 10 then
    btn:Hide()
  elseif CheckCanShowUpdateBtn() then
    btn:Show()
  else
    btn:Hide()
  end
  local btnList = {
    "LoginScreenFrameEnvBtn",
    "LoginScreenFrameLangBtn",
    "LoginScreenFrameUpdateBtn"
  }
  local y = 0
  for i = 1, #btnList do
    local btn = getglobal(btnList[i])
    if btn and btn:IsShown() then
      btn:SetPoint("bottom", "LoginScreenFrameLangBox", "bottom", 0, y)
      y = y - 100
    end
  end
end

function LoginScreenFrameUpdateBtn_OnClick()
  local id = GetClientInfo():getApiId()
  if Android:IsMainland(id) then
    GetInst("UIManager"):Open("GameRequestUpdateFrame")
  else
    local updatebtn_config = ns_version.updatebtn
    if updatebtn_istest then
      updatebtn_config = text_updatebtn
    end
    if nil == updatebtn_config then
      return
    end
    local apiid = GetClientInfo():getApiId()
    local curConfig = updatebtn_config[apiid]
    if curConfig and curConfig.url then
      local url = curConfig.url
      print("url = ", url)
      SdkManager:BrowserShowWebpage(url)
    end
  end
end

function DouyinCloudLoginUpdateView()
  local apiId = GetClientInfo():getApiId()
  if apiId == 60 then
    local douyinPkgName = "com.minitech.miniworld.douyincloud"
    local douyinToken = "douyinToken"
    local qaz = Android:Localize(Android.SITUATION.JAVA2LUA)
    getglobal("LoginScreenFrameEnterGameBtn"):Hide()
    getglobal("LoginScreenFrameAccountManageBtn"):Hide()
    getglobal("LoginScreenFrameAccountLoginBtn"):Hide()
    getglobal("LoginScreenFrameAgreement"):Hide()
    if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
      getglobal("LoginScreenFrameEnterGameBtn"):Show()
      return
    end
    if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
      getglobal("LoginScreenFrameEnterGameBtn"):Show()
      return
    end
    if AccountManager.unionid_login and AccountManager:requestEnterGame2New() then
      local loginNum = 2
      local loginRet = false
      douyinToken = SdkManager:getTpLoginAccountParams()
      local info = {token = douyinToken, package_name = douyinPkgName}
      local seq = gen_gid()
      threadpool:work(function()
        loginRet = AccountManager:unionid_bind_login_dycloud({token = douyinToken, package_name = douyinPkgName})
        threadpool:notify(seq, ErrorCode.OK)
      end)
      local code = threadpool:wait(seq, 4)
      if code ~= ErrorCode.OK then
        ShowGameTipsWithoutFilter("\231\153\187\229\133\165\228\186\145\230\184\184\230\136\143\229\164\177\232\180\165\239\188\140\232\175\183\233\135\141\230\150\176\229\144\175\229\138\168\230\184\184\230\136\143")
        getglobal("LoginScreenFrameEnterGameBtn"):Show()
      end
      if loginRet == true then
        if LoginForceRealNameIns then
          LoginForceRealNameIns:CheckRealNameSuccess(false)
        end
        local uin = AccountManager:getUin()
        local nickname = AccountManager:getNickName()
        GetClientInfo():setAccount(uin, nickname)
        AccountManager:enterGame2New()
        AccountManager:accountDirty()
        HideMiniLobby()
        ShowLoadLoopFrame(false)
        LoginManager:FirstLoginProcess(nil, nickname, uin)
      else
        getglobal("LoginScreenFrameEnterGameBtn"):Show()
      end
    end
  end
end

function ShouQLoginUpdateView()
  if IsEnableNewLogin and IsEnableNewLogin() then
    return
  end
  local mrLog = Android:Localize(Android.SITUATION.PAYMENT)
  local mrTag = "AbsMobileSDK---"
  mrLog("isShouQPlatform: ", isShouQPlatform())
  mrLog("isShouQAuthorize: ", isShouQAuthorize())
  if isShouQPlatform() and isAndroidShouQ() then
    getglobal("LoginScreenFrameAgreement"):Hide()
    if isShouQAuthorize() and (GetClientInfo():getNetworkState() ~= 0 or not not LocalHasAccount()) then
      getglobal("LoginScreenFrameQQLoginBtn"):Hide()
      getglobal("LoginScreenFrameEnterGameBkg"):Show()
      if IsEnableNewAccountSystem() then
        LoginScreenFrameShowLoginBtn()
        getglobal("LoginScreenFrameEnterGameBkg"):Hide()
      else
        getglobal("LoginScreenFrameEnterGame"):Show()
      end
      getglobal("LoginScreenFrameShouQLogoutBtn"):Show()
    else
      getglobal("LoginScreenFrameShouQLogoutBtn"):Hide()
      getglobal("LoginScreenFrameQQLoginBtn"):Show()
      getglobal("LoginScreenFrameEnterGameBkg"):Hide()
      if IsEnableNewAccountSystem() then
        HideNewLoginSysBtn()
      else
        getglobal("LoginScreenFrameEnterGame"):Hide()
      end
    end
  end
end

function LoginScreenFrameShouQLogoutBtn_OnClick()
  InvocationBuilder():setClassName("org/appplay/platformsdk/MobileSDK"):setMethodName("ShouQTencentLogout"):setSignature("()V"):build():invokeStatic()
  ShouQLoginUpdateView()
end

function SetLogoutNickName(nickName)
  getglobal("LoginScreenFrameShouQLogoutBtnNickName"):SetText(nickName or "")
end

function LocalHasAccount()
  local current = AccountManager:load_from_file("current")
  if current then
    return true
  end
  return false
end

function ShowChannelLogo()
  local apiId = GetClientInfo():getApiId()
  if apiId == 56 then
    getglobal("LoginScreenFrameQQIcon"):SetTexture("ui/login_logo_qq.png")
  elseif get_game_lang() == 0 or get_game_lang() == 2 then
    getglobal("LoginScreenFrameQQIcon"):SetTexture("ui/login_logo.png")
  else
    getglobal("LoginScreenFrameQQIcon"):SetTexture("overseas_res/english/texture/login_logo.png")
  end
end

function LoginScreenFrameShowLoginBtn()
  getglobal("LoginScreenFrameNoticeBtn"):Hide()
  getglobal("LoginScreenFrameCustomServiceBtn"):Hide()
  getglobal("LoginScreenFrameStandmodeBtn"):Hide()
  if IsEnableNewLogin and IsEnableNewLogin() then
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_HOMEPAGE_DLG_SHOW)
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_HOMEPAGE_LOGINBT_REFRESH)
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_HOMEPAGE_OTHERBT_REFRESH)
    return
  end
  print("LoginScreenFrameShowLoginBtn start!")
  getglobal("LoginScreenFrameNoticeBtn"):Show()
  getglobal("LoginScreenFrameCustomServiceBtn"):Show()
  getglobal("LoginScreenFrameStandmodeBtn"):Show()
  HasNotCurrentAndHasHistory = false
  local openstring = SdkManager:getTpLoginAccountParams()
  if not openstring or openstring == "" then
    if isAndroidShouQ() then
      getglobal("LoginScreenFrameEnterGameBtn"):Hide()
    else
      getglobal("LoginScreenFrameEnterGameBtn"):Show()
    end
    getglobal("LoginScreenFrameThirdLoginBtn"):Hide()
    getglobal("LoginScreenFrameEnterGameBtnQQIcon"):Hide()
    local accountInfo = AccountManager.uin_history and AccountManager:uin_history() or nil
    local current = accountInfo and accountInfo.last_login or nil
    local history = accountInfo and accountInfo.history or nil
    print("LoginScreenFrameShowLoginBtn current", current)
    print("LoginManLoginScreenFrameShowLoginBtnager history", history)
    local visitorModeText = ""
    if current and next(current) then
      if ns_version and ns_version.login_btn and next(ns_version.login_btn) then
        local apiids_cond = check_apiid_ver_conditions(ns_version.login_btn)
        if apiids_cond then
          standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "AccountManagementButton", "view")
          getglobal("LoginScreenFrameAccountManageBtn"):Show()
        else
          getglobal("LoginScreenFrameAccountManageBtn"):Hide()
        end
      else
        standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "AccountManagementButton", "view")
        getglobal("LoginScreenFrameAccountManageBtn"):Show()
      end
      getglobal("LoginScreenFrameAccountLoginBtn"):Hide()
      local Uin = current and current.Uin or AccountManager:getUin()
      visitorModeText = table.concat({
        GetS(359),
        Uin
      })
      getglobal("LoginScreenFrameEnterGameBtnVisitorMode"):SetText(visitorModeText)
      getglobal("LoginScreenFrameEnterGameBtnText"):SetPoint("top", "LoginScreenFrameEnterGameBtn", "top", 0, 14)
      if GetClientInfo():getApiId() == 45 and current.authinfo and current.authinfo.openid_type and current.authinfo.openid_type == "qq" then
        setIsShouQLogin(true)
        local qqIcon = getglobal("LoginScreenFrameEnterGameBtnQQIcon")
        qqIcon:Show()
        local qqBtnMode = getglobal("LoginScreenFrameEnterGameBtnVisitorMode")
        local qName = getShouQNickName()
        if 15 < #qName then
          qName = string.sub(qName, 1, 15) .. "..."
        end
        local length = qqBtnMode:GetTextExtentWidth(qName)
        qqBtnMode:SetText(qName)
        qqIcon:SetPoint("center", "LoginScreenFrameEnterGameBtnVisitorMode", "center", length / 2 * -1 - 14, -3)
      end
      if not DeepLinkQueue:empty() then
        g_uiroot:get("LoginScreenFrame").EnterGameBtn:OnClick()
      end
    elseif history and next(history) then
      HasNotCurrentAndHasHistory = true
      if ns_version and ns_version.login_btn and next(ns_version.login_btn) then
        local apiids_cond = check_apiid_ver_conditions(ns_version.login_btn)
        if apiids_cond then
          standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "AccountManagementButton", "view")
          getglobal("LoginScreenFrameAccountManageBtn"):Show()
        else
          getglobal("LoginScreenFrameAccountManageBtn"):Hide()
        end
      else
        standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "AccountManagementButton", "view")
        getglobal("LoginScreenFrameAccountManageBtn"):Show()
      end
      getglobal("LoginScreenFrameAccountLoginBtn"):Hide()
      getglobal("LoginScreenFrameEnterGameBtnVisitorMode"):SetText(visitorModeText)
      getglobal("LoginScreenFrameEnterGameBtnText"):SetPoint("center", "LoginScreenFrameEnterGameBtn", "center", 0, 0)
      if not DeepLinkQueue:empty() then
        g_uiroot:get("LoginScreenFrame").EnterGameBtn:OnClick()
      end
    else
      if ns_version and ns_version.login_btn and next(ns_version.login_btn) then
        local apiids_cond = check_apiid_ver_conditions(ns_version.login_btn)
        if apiids_cond then
          standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "AccountLogIn", "view")
          getglobal("LoginScreenFrameAccountLoginBtn"):Show()
        else
          getglobal("LoginScreenFrameAccountLoginBtn"):Hide()
        end
      else
        standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "AccountLogIn", "view")
        getglobal("LoginScreenFrameAccountLoginBtn"):Show()
      end
      if GetClientInfo():getApiId() == 60 then
        getglobal("LoginScreenFrameAccountLoginBtn"):Hide()
      end
      getglobal("LoginScreenFrameAccountManageBtn"):Hide()
      getglobal("LoginScreenFrameEnterGameBtnVisitorMode"):SetText(visitorModeText)
      getglobal("LoginScreenFrameEnterGameBtnText"):SetPoint("center", "LoginScreenFrameEnterGameBtn", "center", 0, 0)
    end
  else
    getglobal("LoginScreenFrameEnterGameBtn"):Hide()
    getglobal("LoginScreenFrameAccountLoginBtn"):Hide()
    getglobal("LoginScreenFrameAccountManageBtn"):Hide()
    getglobal("LoginScreenFrameThirdLoginBtn"):Show()
    standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "ThirdLogInButton", "view")
  end
  RefreshAccountManageAndAccountLoginBtnPos()
end

function LoginScreenFrameAccontLoginBtn_OnClick()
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
  standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "AccountLogIn", "click")
  standReportEvent("45", "ACCOUNT_LOGIN_POPUP", "-", "view")
  standReportEvent("45", "ACCOUNT_LOGIN_POPUP", "Return", "view")
  standReportEvent("45", "ACCOUNT_LOGIN_POPUP", "Close", "view")
  standReportEvent("45", "ACCOUNT_LOGIN_POPUP", "LogInButton", "view")
  if IsEnableNewAccountSystem() then
    LoginMainUIInit()
  end
  GetInst("UIManager"):Open("LoginUI")
end

function LoginScreenFrameAccontManageBtn_OnClick()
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
  standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "AccountManagementButton", "click")
  if IsEnableNewAccountSystem() then
    LoginMainUIInit()
  end
  OpenAccountManagePanel("LoginAccountManage")
end

function HideNewLoginSysBtn()
  getglobal("LoginScreenFrameEnterGameBtn"):Hide()
  getglobal("LoginScreenFrameAccountLoginBtn"):Hide()
  getglobal("LoginScreenFrameAccountManageBtn"):Hide()
  getglobal("LoginScreenFrameThirdLoginBtn"):Hide()
  RefreshAccountManageAndAccountLoginBtnPos()
end

function NewLoginBtn_OnClick()
  if isShouQPlatform() and not isIOSShouQLogin then
    if not isShouQAuthorize() then
      Log("return isShouQAuthorize")
      return
    elseif GetClientInfo():getNetworkState() == 0 and not LocalHasAccount() then
      Log("return getNetworkState == 0")
      return
    end
  end
  if IsEnableNewAccountSystem() and HasNotCurrentAndHasHistory then
    GetInst("UIManager"):Open("SwitchAccountUI")
    return
  end
  if isEnterGame then
    Log("return isEnterGame")
    return
  end
  if getglobal("LoginScreenFrameProgress"):IsShown() or not isLoadFinish then
    Log("return isLoadFinish")
    return
  end
  if GetClientInfo():getDataTransferState() ~= 0 then
    waitForTransferData = true
    Log("return getDataTransferState")
    return
  end
  if (not GetClientInfo():isPC() or not AccountManager:getNoviceGuideState("guideagreement")) and not getglobal("LoginScreenFrameAgreementTickIcon"):IsShown() then
    ShowGameTips(GetS(3837), 3)
    AnimMgr:stopByName("LoginScreenFrameAgreementTick")
    AnimMgr:playBlink("LoginScreenFrameAgreementTick", 1, 0.5)
    return
  end
  isEnterGame = true
  EnterGame()
end

function ThirdLoginBtn_OnClick()
  if isShouQPlatform() then
    if not isShouQAuthorize() then
      Log("return isShouQAuthorize")
      return
    elseif GetClientInfo():getNetworkState() == 0 and not LocalHasAccount() then
      Log("return getNetworkState == 0")
      return
    end
  end
  if IsEnableNewAccountSystem() and HasNotCurrentAndHasHistory then
    GetInst("UIManager"):Open("SwitchAccountUI")
    return
  end
  if isEnterGame then
    Log("return isEnterGame")
    return
  end
  if getglobal("LoginScreenFrameProgress"):IsShown() or not isLoadFinish then
    Log("return isLoadFinish")
    return
  end
  if GetClientInfo():getDataTransferState() ~= 0 then
    waitForTransferData = true
    Log("return getDataTransferState")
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
  isEnterGame = true
  EnterGame()
end

function showDownloadQRCode()
  local apiId = GetClientInfo():getApiId()
  if apiId == 1 or apiId == 110 or apiId == 81 or apiId == 45 or IsMiniCps(apiId) and apiId ~= 69 then
    if apiId ~= 79 then
      getglobal("LoginScreenFrameDownloadQrCode"):Show()
    else
      getglobal("LoginScreenFrameDownloadQrCode"):SetTexture("ui/mobile/texture0/bigtex/wx_qr_code.png")
      getglobal("LoginScreenFrameDownloadQrCode"):Show()
    end
  else
    getglobal("LoginScreenFrameDownloadQrCode"):Hide()
  end
end

MiniLog("\229\138\160\232\189\189 login not from luascript/ui")

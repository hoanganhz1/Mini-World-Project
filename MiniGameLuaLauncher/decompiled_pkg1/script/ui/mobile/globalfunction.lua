function ClientFirstStartInit()
  Lite:InitInterceptedFunctions()
  
  InitServerUrls()
  threadpool:work(function()
    MapServiceInit()
  end)
end

function ClientLoginInit()
  local ApiId = GetClientInfo():getApiId()
  threadpool:work(function()
    ShopInit()
    WWW_get_cf_info()
    WWW_get_self_profile()
    ns_hotfix.clearErrorProtectCountPatch()
    if GetClientInfo():isPC() and DevConfigurationInfo then
      local ResolutionInfo = DevConfigurationInfo:GetResolutionInfo()
      local SystemInfo = DevConfigurationInfo:GetSystemInfo()
      local CPUInfo = DevConfigurationInfo:GetCPUInfo()
      local MemoryInfo = DevConfigurationInfo:GetMemoryInfo()
      statisticsGameEvent(10200, "%lls", SystemInfo, "%lls", CPUInfo, "%s", ResolutionInfo, "%s", MemoryInfo)
    end
    if Env ~= 1 then
      ReportWaterInfoAfterLogin()
    end
    if GetClientInfo():isPC() then
      threadpool:work(function()
        if AntiPluginHandle and g_pc_checkantiplugin_thread_onoff and ApiId ~= 999 then
          threadpool:wait(5)
          AntiPluginHandle:StartAntiPluginThread()
        end
      end)
    end
    local ip = ""
    local accountDelay = 0
    if AccountManager.get_outer_ip_and_delay then
      ip, accountDelay = AccountManager:get_outer_ip_and_delay()
      if ReportMgr and ReportMgr.setIp then
        ReportMgr:setIp(tostring(ip))
      end
    end
    if AccountManager.get_country_code then
      local country_code = AccountManager:get_country_code()
      if ReportMgr and ReportMgr.setCountry and country_code and country_code ~= "" then
        ReportMgr:setCountry(tostring(country_code))
      end
    end
    if 300 < ApiId and ip ~= "" and LoginSuccess == true then
      threadpool:work(function()
        threadpool:wait(10)
        OverseasNetworkInformationCollection(ip, accountDelay)
      end)
      LoginSuccess = false
    else
      Log("ip or accountDelay is nil")
    end
    if ApiId < 100 and not IsIosPlatform() then
      ReportCrackToolsInfo()
    end
    mapservice.searchRecordMap = getkv("works_search") or {}
    
    local function ingame_announce_tick_func()
      for idx = 1, #ns_notice_by_time do
        if hasDisplayNoticById(ns_notice_by_time[idx].id) == 0 then
          local item_start_time = ns_notice_by_time[idx].start_time
          local item_end_time = ns_notice_by_time[idx].end_time
          local now_time = getServerTime()
          if item_start_time <= now_time and item_end_time >= now_time then
            local inGameAnnounceHandle = getglobal("IngameAnnouncementFrame")
            if inGameAnnounceHandle and not inGameAnnounceHandle:IsShown() and ClientCurGame:isInGame() then
              local content_item = ns_notice_by_time[idx]
              saveInGameAnnounceRecords(ns_notice_by_time[idx].id)
              update_announcement_content(content_item)
              inGameAnnounceHandle:Show()
              statisticsGameEvent(1410, "%d", get_game_lang())
            end
          end
        end
      end
    end
    
    if 0 < #ns_notice_by_time then
      local last_announce_start_time = getLastAnnounceStartTime()
      local max_needed_interval = 0
      if not (last_announce_start_time < getServerTime()) then
        max_needed_interval = last_announce_start_time - getServerTime()
        local ingame_announce_finish_func
        
        function ingame_announce_finish_func()
        end
        
        threadpool:timer(max_needed_interval + 10, 10, ingame_announce_tick_func, ingame_announce_finish_func)
      end
    end
    FunctionLimitCtrl:Init()
    AccountGameModeClass:UpGameModeUI()
    if Android:IsAndroidChannel(ApiId) then
      js_getUrlParams()
      GetAndroidPrivacyShow()
    end
  end)
  if GetClientInfo():getNetworkState() == 1 then
    threadpool:work(function()
      threadpool:wait(5)
      GuideOfflineDataUpload()
      OfflineLoginDataUpload()
    end)
  end
  threadpool:work(function()
    WWW_get_building_bag_unlock_info()
    WWW_GetMuteData()
    WWWGetArchiveList()
    if CheckUinLogin(true) then
      ReqGetMailList(false)
    end
    loadActionBarData()
  end)
  threadpool:work(function()
    threadpool:wait(0.3)
    BreakLawMapControl:LoadBreakLawMapInfo()
  end)
  threadpool:work(function()
    threadpool:wait(5)
    ArchievementGetInstance().func:checkLoginCount()
  end)
  threadpool:work(function()
    local hascheck = false
    math.randomseed(os.time())
    if math.random(2) == 1 then
      CheckSkinUpdateTipShow()
      hascheck = true
    end
    if hascheck == false then
      math.randomseed(os.time())
      if math.random(3) == 1 then
        CheckSkinUpdateTipShow()
        hascheck = true
      end
    end
  end)
  threadpool:work(function()
    threadpool:wait(2)
    if SingleEditorFrame_Switch_New then
      CustomModelMgr:copyEquipCustomModel2StudioPath()
      CustomModelMgr:loadEquipCustomModel()
      FullyCustomModelMgr:loadEquipFullyCustomModel()
    end
  end)
  threadpool:work(function()
    threadpool:wait(3)
    VehicleMgr:loadPhysicsPartsConnectInfo()
  end)
  if GetClientInfo():isPC() then
    GetClientInfo():IsCef3CanUse()
    if not GetInst("BrowserReferenceHandle"):HasInitCefBrowser() then
      GetInst("BrowserReferenceHandle"):InitCefBrowser()
    end
  end
  threadpool:work(function()
    MiniLobbyStandReportViewEvent()
  end)
  if not FilterMgr.isAddString then
    threadpool:work(function()
      threadpool:wait(3)
      FilterMgr.AddStringToClient()
      SetRoleInfo()
    end)
  end
  threadpool:work(function()
    ARMotionCapture:Init()
    ARMotionCapture:LoadMotionSeatConfig()
    ARMotionCapture:LoadSelfSeatData()
    ARMotionCapture:SetSeatDataNeedUp(true)
    if not ARMotionCapture:GetSeatOpenState() then
      local curSeatId = ARMotionCapture:GetCurUseSeatID()
      if curSeatId and 0 < curSeatId then
        ARMotionCapture:UseMotionSeat(0)
      end
    elseif IsLobbyShown() then
      getglobal("LobbyFrameUseActionBtn"):Show()
    end
    if GetInst("UIManager"):GetCtrl("ArchiveUseAction", "uiCtrlOpenList") then
      GetInst("UIManager"):GetCtrl("ArchiveUseAction"):Refresh()
    end
  end)
  CheckNeedShowExternalRecommend()
  GetInst("ExternalRecommendMgr"):ClearJumpRoomFrameInfo()
  local apiId = GetClientInfo():getApiId()
  if apiId == 57 then
    local hasBindedKuaishou = AccountManager:isbindopenid("kuaishou")
    if check_apiid_ver_conditions(ns_version.kuaishou_bind) and ns_version.kuaishou_bind.onshow == 1 and not hasBindedKuaishou and not GetInst("UIManager"):GetCtrl("KuaiShouBindMessageBox") then
      GetInst("UIManager"):Open("KuaiShouBindMessageBox")
    end
  end
end

local MessageBoxFrameCtrl = ClassEx("MessageBoxFrameCtrl", ClassList.UIBaseCtrl)

function MessageBoxFrameCtrl:Create(param)
  return ClassList.MessageBoxFrameCtrl.new(param)
end

local tFuncMap = {
  MessageBoxFrameCenterBtn_OnClick = {
    "MessageBoxFrameCenterBtnClick"
  },
  MessageBoxFrameRightBtn_OnClick = {
    "MessageBoxFrameRightBtnClick"
  },
  MessageBoxFrameLeftBtn_OnClick = {
    "MessageBoxFrameLeftBtnClick"
  },
  MessageBoxFrameCloseBtn_OnClick = {
    "MessageBoxFrameCloseBtnClick"
  }
}

function MessageBoxFrameCtrl:Init(param)
  self.onUpdateScheduler = nil
  self.updateIntv = 1
  self.isOnclik = false
  for key, value in pairs(tFuncMap) do
    if self[key] and type(self[key]) == "function" then
      for i = 1, #value do
        local otherFuncName = value[i]
        self[otherFuncName] = self[key]
      end
    end
  end
end

function MessageBoxFrameCtrl:Start()
  self.view:InitView()
end

function MessageBoxFrameCtrl:Refresh()
  self.super.Refresh(self)
  self.onUpdateScheduler = GetInst("MiniUIScheduler"):regGloabel(function(dt)
    local ctrl = GetInst("MessageBoxFrameMgr"):GetCtrl()
    if ctrl then
      ctrl:MessageBoxFrame_OnUpdate()
    end
  end, self.updateIntv, nil, 0, false)
  self.validata = true
end

function MessageBoxFrameCtrl:Reset()
  self.super.Reset(self)
  if self.onUpdateScheduler then
    GetInst("MiniUIScheduler"):unreg(self.onUpdateScheduler)
    self.onUpdateScheduler = nil
  end
  local mgr = GetInst("MessageBoxFrameMgr")
  self.isOnclik = false
  mgr.ClickAnyWhereHide = false
  mgr:SetClientUserData(0, 0)
  mgr:SetClientUserData(1, 0)
  mgr:SetClientUserData(2, 0)
  mgr:SetClientUserDataLL(0, 0)
  if mgr.CameraViewMsgBoxRightBtnNotClicked and mgr.MessageBox_Callback then
    mgr.CameraViewMsgBoxRightBtnNotClicked = nil
    mgr.MessageBox_Callback("right", mgr.MessageBox_CallbackData)
  end
  if self.view.root:GetFrameLevel() ~= 7000 then
    self.view.root:SetFrameLevel(7000)
  end
  self.validata = false
end

function MessageBoxFrameCtrl:FGUIHandleEvent(eventName)
end

function MessageBoxFrameCtrl:MessageBoxFrame_OnUpdate()
  local mgr = GetInst("MessageBoxFrameMgr")
  local t_MessageBoxBtnCD = mgr.t_MessageBoxBtnCD
  local arg1 = self.updateIntv
  if t_MessageBoxBtnCD.left and t_MessageBoxBtnCD.left.text ~= "" then
    t_MessageBoxBtnCD.left.time = math.floor(t_MessageBoxBtnCD.left.time - arg1)
    if t_MessageBoxBtnCD.left.time <= 0 then
      self:MessageBoxFrameLeftBtn_OnClick()
      if not self.validata then
        return
      end
    else
      local text = t_MessageBoxBtnCD.left.text .. "(" .. t_MessageBoxBtnCD.left.time .. ")"
      self.view.widgets.messageBoxFrameLeftBtnName:setText(text)
    end
  end
  if t_MessageBoxBtnCD.center and t_MessageBoxBtnCD.center.text ~= "" then
    t_MessageBoxBtnCD.center.time = math.floor(t_MessageBoxBtnCD.center.time - arg1)
    if 0 >= t_MessageBoxBtnCD.center.time then
      self:MessageBoxFrameCenterBtn_OnClick()
      if not self.validata then
        return
      end
    else
      local text = t_MessageBoxBtnCD.center.text .. "(" .. t_MessageBoxBtnCD.center.time .. ")"
      self.view.widgets.messageBoxFrameCenterBtnName:setText(text)
    end
  end
  if t_MessageBoxBtnCD.right and t_MessageBoxBtnCD.right.text ~= "" then
    t_MessageBoxBtnCD.right.time = math.floor(t_MessageBoxBtnCD.right.time - arg1)
    if 0 >= t_MessageBoxBtnCD.right.time then
      self:MessageBoxFrameRightBtn_OnClick()
      if not self.validata then
        return
      end
    else
      local text = t_MessageBoxBtnCD.right.text .. "(" .. t_MessageBoxBtnCD.right.time .. ")"
      self.view.widgets.messageBoxFrameRightBtnName:setText(text)
    end
  end
end

function MessageBoxFrameCtrl:MessageBoxFrameLeftBtn_OnClick(obj, context)
  if self.isOnclik then
    return
  end
  self.isOnclik = true
  local mgr = GetInst("MessageBoxFrameMgr")
  print("MessageBoxFrameLeftBtn_OnClick", mgr:GetClientString())
  if mgr.MessageBox_Callback ~= nil and mgr:GetClientString() == "" then
    mgr.CameraViewMsgBoxRightBtnNotClicked = nil
    mgr:CloseUI()
    local callback, callback_data = mgr.MessageBox_Callback, mgr.MessageBox_CallbackData
    mgr.MessageBox_Callback, mgr.MessageBox_CallbackData = nil, nil
    if callback then
      callback("left", callback_data)
    end
    return
  elseif mgr:GetClientString() == "\229\136\160\233\153\164\229\156\176\229\155\190" then
    if isEnableNewLobby and isEnableNewLobby() then
      local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
      local worldInfo = AccountManager:findWorldDesc(worldid)
      if worldInfo == nil then
        return
      end
      DeleteMapIndex = n
      DeleteMapFormWid = worldInfo.fromowid
      print("kekeke del map DeleteMapFormWid", DeleteMapFormWid)
      if ArchiveWorldDesc ~= nil and ArchiveWorldDesc.worldid == worldid and IsMapDetailInfoShown() then
        HideMapDetailInfo()
      end
      local owid = worldInfo.worldid
      AccountManager:requestDeleteWorld(owid)
      local inst = GetInst("OverseaGuideMgr")
      if inst and IsGuideMap and IsGuideMap(owid) then
        inst:RemoveGuideMapProgress()
      end
      if DeleteMapFormWid > 0 then
        GetInst("lobbyService"):RemoveLocalMyHistoryMap(DeleteMapFormWid)
      else
        GetInst("lobbyService"):RemoveLocalMyHistoryMap(owid)
      end
      GetInst("UploadMapMgr"):CancelUploadMap(owid)
      local ctrl = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList", "uiCtrlOpenList")
      if ctrl then
        if ctrl:isHistroyList() then
          local callback, callback_data = mgr.MessageBox_Callback, mgr.MessageBox_CallbackData
          mgr.MessageBox_Callback, mgr.MessageBox_CallbackData = nil, nil
          if callback then
            callback("left", callback_data)
          end
        else
          ctrl:RefreshArchiveMapList()
        end
      end
    else
      local n = mgr:GetClientUserData(0)
      if 0 <= n then
        local archiveData = GetOneArchiveData(n)
        if archiveData == nil then
          return
        end
        local worldInfo = AccountManager:getMyWorldList():getWorldDesc(archiveData.index - 1)
        if worldInfo == nil then
          return
        end
        DeleteMapIndex = n
        DeleteMapFormWid = worldInfo.fromowid
        print("kekeke del map DeleteMapFormWid", DeleteMapFormWid)
        local worldId = worldInfo.worldid
        if ArchiveWorldDesc ~= nil and ArchiveWorldDesc.worldid == worldId and IsMapDetailInfoShown() then
          HideMapDetailInfo()
        end
        local isSuccess = AccountManager:requestDeleteWorld(worldId)
        if isSuccess then
          ArchiveWorldDesc = nil
        end
      end
    end
  elseif mgr:GetClientString() == "\229\136\160\233\153\164\230\156\170\228\184\139\232\189\189\229\174\140\230\136\144\229\156\176\229\155\190" then
    if isEnableNewLobby and isEnableNewLobby() then
      local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
      local worldInfo = AccountManager:findWorldDesc(worldid)
      if worldInfo == nil then
        return
      end
      DeleteMapIndex = n
      DeleteMapFormWid = worldInfo.fromowid
      if worldInfo.openpushtype == 4 then
        AccountManager:pauseDownloadWorld(worldid)
      end
      if ArchiveWorldDesc ~= nil and ArchiveWorldDesc.worldid == worldid and IsMapDetailInfoShown() then
        HideMapDetailInfo()
      end
      local owid = worldInfo.worldid
      AccountManager:requestDeleteWorld(owid)
      GetInst("UploadMapMgr"):CancelUploadMap(owid)
      local ctrl = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList", "uiCtrlOpenList")
      if ctrl then
        if ctrl:isHistroyList() then
          local callback, callback_data = mgr.MessageBox_Callback, mgr.MessageBox_CallbackData
          mgr.MessageBox_Callback, mgr.MessageBox_CallbackData = nil, nil
          if callback then
            callback("left", callback_data)
          end
        else
          ctrl:RefreshArchiveMapList()
        end
      end
    else
      local n = mgr:GetClientUserData(0)
      if 0 <= n then
        local archiveData = GetOneArchiveData(n)
        if archiveData == nil then
          return
        end
        local worldInfo = AccountManager:getMyWorldList():getWorldDesc(archiveData.index - 1)
        if worldInfo == nil then
          return
        end
        DeleteMapIndex = n
        DeleteMapFormWid = worldInfo.fromowid
        local worldId = worldInfo.worldid
        if worldInfo.openpushtype == 4 then
          AccountManager:pauseDownloadWorld(worldId)
        end
        if ArchiveWorldDesc ~= nil and ArchiveWorldDesc.worldid == worldId and IsMapDetailInfoShown() then
          HideMapDetailInfo()
        end
        AccountManager:requestDeleteWorld(worldId)
      end
    end
  elseif mgr:GetClientString() == "\229\136\160\233\153\164\229\165\189\229\143\139" then
    local uin = mgr:GetClientUserData(0)
    local player = GetOtherPlayer2Uin(uin, 1)
    table.insert(t_DelAttentionInfo, {Uin = uin, Player = player})
    if BuddyManager:requestBuddyAttentionDel(uin) then
      ShowLoadLoopFrame(true, "file:messagebox -- func:MessageBoxFrameLeftBtn_OnClick")
    end
  elseif mgr:GetClientString() == "\228\184\139\232\189\189\229\173\152\230\161\163\230\187\161" then
    IsNeedReset = true
    ShowLobby()
    getglobal("LobbyFrameArchiveFrame"):Show()
  elseif mgr:GetClientString() == "\231\189\145\231\187\156\230\143\144\231\164\186" then
    local n = mgr:GetClientUserData(0)
    if 0 <= n then
      if isEnableNewLobby() then
        local worldId = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
        ShareMap(n, worldId)
      else
        ShareMap(n, getglobal("ShareArchiveInfoFrame"):GetClientUserData(0))
      end
    end
  elseif mgr:GetClientString() == "\228\184\139\232\189\189\229\156\176\229\155\190\231\189\145\231\187\156\230\143\144\231\164\186" then
    AttentionDownAchive()
  elseif mgr:GetClientString() == "\231\161\174\232\174\164\233\128\128\229\135\186\231\188\150\232\190\145\229\153\168" then
    FrameStack.goBack()
  elseif mgr:GetClientString() == "\230\129\162\229\164\141\228\184\139\232\189\189\229\156\176\229\155\190\231\189\145\231\187\156\230\143\144\231\164\186" then
    local owid = mgr:GetClientUserDataLL(0)
    if 0 < owid then
      AccountManager:continueDownloadWorld(owid)
    end
  elseif mgr:GetClientString() == "\229\143\150\230\182\136\229\136\134\228\186\171" then
    if isEnableNewLobby() then
      local worldId = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
      local worldInfo = AccountManager:findWorldDesc(worldId)
      IsNeedReset = false
      if worldInfo ~= nil and AccountManager:requestOpenOWorld(worldId, 0) then
        ShowGameTips(GetS(515), 3)
        ShareArchive_MapUploadFailed()
      end
    else
      local n = mgr:GetClientUserData(0)
      if 0 <= n then
        local archiveData = GetOneArchiveData(n)
        if archiveData == nil then
          return
        end
        local worldInfo = AccountManager:getMyWorldList():getWorldDesc(archiveData.index - 1)
        IsNeedReset = false
        if worldInfo ~= nil and AccountManager:requestOpenOWorld(worldInfo.worldid, 0) then
          ShowGameTips(GetS(515), 3)
          ShareArchive_MapUploadFailed()
        end
      end
    end
  elseif mgr:GetClientString() == "\230\146\164\233\148\128\229\174\161\230\160\184" then
    if isEnableNewLobby() then
      local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
      local worldInfo = AccountManager:findWorldDesc(worldid)
      if worldInfo ~= nil then
        AccountManager:requestOpenOWorld(worldInfo.worldid, 0, 0, 0, 0, -1, 0, 0, 0, 1)
      end
    else
      local n = mgr:GetClientUserData(0)
      if 0 <= n then
        local archiveData = GetOneArchiveData(n)
        if archiveData == nil then
          return
        end
        local worldInfo = AccountManager:getMyWorldList():getWorldDesc(archiveData.index - 1)
        IsNeedReset = false
        if worldInfo ~= nil then
          AccountManager:requestOpenOWorld(worldInfo.worldid, 0, 0, 0, 0, -1, 0, 0, 0, 1)
        end
      end
    end
  elseif mgr:GetClientString() == "\231\187\167\231\187\173\229\136\134\228\186\171" then
    if isEnableNewLobby() then
      ContunueShare(n)
    else
      local n = mgr:GetClientUserData(0)
      if 0 <= n then
        ContunueShare(n)
      end
    end
  elseif mgr:GetClientString() == "\232\191\155\229\133\165\230\149\153\229\173\166" then
    getglobal("GuideTipsFrame"):Hide()
    SelectRoleFrameSkipNextBtn_OnClick()
    local GoogleAnalytics = _G.GoogleAnalytics
    GoogleAnalytics:CreatePostBuilder():SetAction(GoogleAnalytics.Actions.ENTER_NOVICE_MAP):Post()
    IsFirstEnterNoviceGuide = true
    if GetClientInfo():GetAppId() == 345 or GetClientInfo():GetAppId() == 346 or Android:IsBlockArt() then
      StatisticsTools:appsFlyer("tutorial")
    end
    GameUIGuideStep = 1
    HideIdentityNameAuthFrame()
  elseif mgr:GetClientString() == "\228\184\187\230\156\186\230\150\173\232\191\158" then
  elseif mgr:GetClientString() == "\228\184\187\230\156\186\229\133\179\233\151\173\230\136\191\233\151\180" then
    ExistGameReport("click")
    threadpool:work(function()
      AccountManager:sendToClientKickInfo(2)
      if not PlatformUtility:isPureServer() then
        SafeCallFunc(GetInst("ArchiveLobbyRecordManager").CacheAddRecord, GetInst("ArchiveLobbyRecordManager"))
      end
      threadpool:wait(0.5)
      GoToMainMenu()
      OpenEndGamePlayMateList()
    end)
  elseif mgr:GetClientString() == "\228\184\187\230\156\186\233\128\128\229\135\186\230\184\184\230\136\143" then
    LeaveRoomType = 2
    SendMsgWaitTime = 0.5
    AccountManager:sendToClientKickInfo(2)
    if not PlatformUtility:isPureServer() then
      SafeCallFunc(GetInst("ArchiveLobbyRecordManager").CacheAddRecord, GetInst("ArchiveLobbyRecordManager"))
    end
    UnhideAllUI()
  elseif mgr:GetClientString() == "\230\136\191\233\151\180\232\184\162\228\186\186" then
    local uin = mgr:GetClientUserData(0)
    local kickertype = mgr:GetClientUserData(1)
    local fps = getAverageFps()
    local extra = {
      standby1 = uin,
      cid = tostring(G_GetFromMapid())
    }
    standReportEvent("1003", "KICK_OUT_WARNNING", "ConfirmButton", "click", extra)
    ConfirmKickPlayer(uin, kickertype)
  elseif mgr:GetClientString() == "\230\178\161\231\187\145\229\174\154\229\184\144\229\143\183\229\133\133\229\128\188" then
    NewAccountHelper:IntergateSetAccountLoginFrame({
      setType = NewAccountHelper.PASSWORD_SET
    })
  elseif mgr:GetClientString() == "\229\136\135\230\141\162\229\184\144\229\143\183\229\136\134\228\186\171\228\184\139\232\189\189\229\156\176\229\155\190" then
    if IsStandAloneMode("") then
      mgr:CloseUI()
      MessageBox(4, GetS(15))
      return
    end
    local owid = mgr:GetClientUserDataLL(0)
    local worldInfo
    if 0 < owid then
      worldInfo = AccountManager:findWorldDesc(owid)
    end
    if isEnableNewLobby and isEnableNewLobby() then
      newlobby_DownMyWorld2Net(worldInfo)
    else
      local n = mgr:GetClientUserData(0)
      if 0 <= n then
        DownMyWorld2Net(n, worldInfo)
      end
    end
  elseif mgr:GetClientString() == "\229\136\135\230\141\162\229\184\144\229\143\183\228\186\140\231\186\167\231\161\174\229\174\154" then
    mgr:CloseUI()
    NewLoginSystem_LoginImpl()
  elseif mgr:GetClientString() == "\229\133\133\229\128\188\229\174\162\230\136\183\231\171\175\230\148\182\228\184\141\229\136\176\229\155\158\232\176\131" then
    AccountManager:getAccountData():notifyServerClearCharge()
  elseif mgr:GetClientString() == "\232\191\155\230\136\191\233\151\180\228\189\191\231\148\168\230\181\129\233\135\143" then
    AllRoomManager:EnterRoom(nil, true)
  elseif mgr:GetClientString() == "\231\166\187\229\188\128\229\156\176\229\155\190\230\151\182\232\175\132\229\136\134" then
    if ns_data.IsGameFunctionProhibited("mc", 10583, 10584) then
      isOnclik = false
      return
    end
    getglobal("ArchiveGradeFrame"):Show()
  elseif mgr:GetClientString() == "\229\136\160\233\153\164\230\143\146\228\187\182\233\161\185\231\155\174" then
    if ModsLib_IsShown() then
      GetInst("MiniUIManager"):GetCtrl("ModsLib"):DeleteSlot()
    end
  elseif mgr:GetClientString() == "\229\136\160\233\153\164\233\130\174\228\187\182" then
    local index = mgr:GetClientUserData(0)
    DeleteMail(index)
  elseif mgr:GetClientString() == "ReloadMap" then
    getglobal("SetMenuFrame"):Hide()
    self.view.root:SetFrameLevel(5000)
    Log("SetMenuFrame=Hide")
    if 0 < AccountManager:getMultiPlayer() then
    else
      for i = 1, #t_UIName do
        local frame = getglobal(t_UIName[i])
        frame:Hide()
      end
      HideUI2GoMainMenu()
      ns_ma.ma_play_map_set_enter({
        where = "ReloadMap_single"
      })
      GetClientGameManagerPtr():gotoGame("MainMenuStage", SINGLE_RELOAD)
      ShowLoadingFrame()
    end
  elseif mgr:GetClientString() == "\230\181\183\229\164\150\229\136\135\230\141\162\229\184\144\229\143\183\228\186\140\231\186\167\231\161\174\229\174\154" then
    LoginManager.reportData.clickTime = os.time()
    LoginManager.reportData.loginType = 3
    LoginManager.reportData.accountType = 1
    mgr:CloseUI()
    SdkManager:sdkAccountBinding(2)
    gFacebookLoginStartTime = os.time()
    standReportEvent("10000", "tech_login_page", "", "login_active", {
      standby1 = {
        login_type = 3,
        ping = AccountManager:getSelfPing()
      }
    })
  elseif mgr:GetClientString() == "\229\174\162\230\136\183\231\171\175\229\141\135\231\186\167" then
    local url = GetUrlByApiid(GetClientInfo():getApiId())
    if url and url ~= "" then
      g_jump_ui_switch[99](url)
    end
  elseif mgr:GetClientString() == "\228\184\138\228\188\160\229\156\176\229\155\190\229\136\155\229\187\186\229\164\154\228\186\186\230\136\191\233\151\180" then
    UploadMapOnClick()
  end
  Log("mgr:GetClientString()=" .. mgr:GetClientString())
  if mgr:GetClientString() == "\229\133\133\229\128\188\230\136\144\229\138\159\231\189\145\231\187\156\229\142\159\229\155\160\229\164\177\232\180\165" then
    mgr:CloseUI()
    RequestOneServerCharge()
  elseif mgr:GetClientString() == "\229\133\133\229\128\188\230\156\141\229\138\161\229\153\168\230\148\182\228\184\141\229\136\176\229\155\158\232\176\131" then
    mgr:CloseUI()
    RequestOneServerCharge()
  elseif mgr:GetClientString() == "\229\186\148\231\148\168\229\174\157\230\148\175\228\187\152\230\148\182\228\184\141\229\136\176\229\155\158\232\176\131" then
    mgr:CloseUI()
    RequestOneServerCharge()
  elseif mgr:GetClientString() == "\230\150\176\230\137\139\229\188\149\229\175\188\233\128\128\229\135\186" then
    if CurWorld and CurWorld:getOWID() == NewbieWorldId2 then
      standReportEvent("3801", "NEWPLAYER_MAP_SKIP", "OK", "click")
    else
      standReportEvent("38", "NEWPLAYER_TEACHINGMAP_EXIT", "continue", "click", {
        standby1 = GetGuideComponent()
      })
    end
    mgr:CloseUI()
  elseif mgr:GetClientString() == "\231\171\139\229\141\179\232\174\164\232\175\129" then
    if isQQGamePc() then
      SdkManager:BrowserShowWebpage("http://jkyx.qq.com/web2010/authoriz.htm#")
    elseif GetClientInfo():GetAppId() == 121 then
      SdkManager:BrowserShowWebpage("http://u.4399.com/user/realname")
    elseif GetClientInfo():GetAppId() == 122 then
      SdkManager:BrowserShowWebpage("http://web.7k7k.com/user/index.php")
    elseif GetClientInfo():GetAppId() == 124 then
      SdkManager:BrowserShowWebpage("http://www.feihuo.com/service/fcm")
    elseif GetClientInfo():GetAppId() == 125 then
      SdkManager:BrowserShowWebpage("http://youxi.xunlei.com/fcm/")
    elseif GetClientInfo():GetAppId() == 126 then
      SdkManager:BrowserShowWebpage("http://wan.360.cn/reg_fcm/")
    elseif GetClientInfo():GetAppId() == 129 then
      SdkManager:BrowserShowWebpage("http://u.4399.com/user/realname")
    end
    mgr:CloseUI()
  elseif mgr:GetClientString() == "\229\188\128\230\136\191\233\151\180\228\189\191\231\148\168\230\181\129\233\135\143" then
    mgr:CloseUI()
    if not IsArchiveMapCollaborationMode() then
      if not CheckCreateRoomBackupTips() then
        Log("OpenRoom3")
        OpenRoom()
      end
    else
      Log("OpenRoom3")
      OpenRoom()
    end
  elseif mgr:GetClientString() == "\230\152\175\229\144\166\230\129\162\229\164\141\233\187\152\232\174\164\232\174\190\231\189\174" then
    CurWorld:resetGameRuleOptions(0)
    if GetInst("ShareArchiveInterface") then
      GetInst("ShareArchiveInterface"):socialWDescReset()
    end
    mgr:CloseUI()
    if GetInst("UIManager"):GetCtrl("MapRuleTeamEdit") then
      GetInst("UIManager"):GetCtrl("MapRuleTeamEdit"):CheckSetClick(1)
    end
    GetInst("UIManager"):GetCtrl("BasicSetting"):Refresh()
  elseif mgr:GetClientString() == "\228\191\157\229\173\152\229\175\134\231\160\129\229\136\176\230\156\172\229\156\176" then
    getglobal("ActivateAccountFrame"):Hide()
    GetInst("UIManager"):GetCtrl("ActivateAccount"):CloseBtn_OnClick()
    mgr:CloseUI()
  elseif mgr:GetClientString() == "Avatar\228\191\157\229\173\152" then
    mgr:CloseUI()
  elseif mgr:GetClientString() == "\230\140\135\228\187\164\233\155\134\233\135\141\231\189\174" then
    InstructionSetReset()
    mgr:CloseUI()
  elseif mgr:GetClientString() == "\233\159\179\228\185\144\232\174\190\231\189\174\230\156\137\230\148\185\229\138\168\230\156\170\228\191\157\229\173\152" then
    MusicEditFrameCloseBtn()
    mgr:CloseUI()
  elseif mgr:GetClientString() == "\228\184\128\233\148\174\233\162\134\229\143\150\230\137\128\230\156\137\233\153\132\228\187\182" then
    mgr:CloseUI()
    MailFrameMailOneKeyTakeBtn_OnClickCallback()
  elseif mgr:GetClientString() == "\229\136\160\233\153\164\229\174\154\229\136\182\232\163\133\230\137\174" then
    mgr:CloseUI()
    ConfirmDelAvatarBtnOnClickCallback()
  elseif mgr:GetClientString() == "\230\148\175\230\140\129\228\184\128\228\184\139" then
    mgr:CloseUI()
    ArchiveGradeFrameRewardBtnClicked()
  elseif mgr:GetClientString() == "\231\166\187\229\188\128\231\187\147\231\174\151\231\149\140\233\157\162\230\151\182\232\175\132\229\136\134" then
    if ns_data.IsGameFunctionProhibited("mc", 10583, 10584) then
      isOnclik = false
      return
    end
    getglobal("ArchiveGradeFrame"):Show()
    mgr:CloseUI()
  elseif mgr:GetClientString() == "CloudServerReset" then
    GetInst("UIManager"):GetCtrl("CloudServerLobby"):CloudServerResetCancel()
    mgr:CloseUI()
  elseif mgr:GetClientString() == "\233\135\141\230\150\176\228\184\138\228\188\160" then
    mgr:CloseUI()
    GetInst("UIManager"):GetCtrl("ShopCustomSkinEdit"):MessageBoxCallBack("left")
  elseif mgr:GetClientString() == "\231\161\174\229\174\154\232\166\129\229\136\160\233\153\164\230\173\164\232\180\166\229\143\183\231\154\132\231\153\187\229\189\149\232\174\176\229\189\149" then
    mgr:CloseUI()
    SwitchAccountUI_EnsuredDeletedItemCallBack()
  elseif mgr:GetClientString() == "\229\136\160\233\153\164\229\189\147\229\137\141\231\153\187\229\189\149\231\154\132\232\180\166\229\143\183\228\188\154\233\128\128\229\135\186\230\184\184\230\136\143\239\188\140\231\161\174\229\174\154\232\166\129\229\136\160\233\153\164\229\144\151\239\188\159" then
    mgr:CloseUI()
    SwitchAccountUI_EnsuredDeletedItemCallBack()
  elseif mgr:GetClientString() == "\228\184\138\228\188\160\229\156\176\229\155\190\229\136\155\229\187\186\229\164\154\228\186\186\230\136\191\233\151\180" then
  elseif mgr:GetClientString() == "\229\156\176\229\155\190\233\128\128\229\135\186\230\136\191\233\151\180" then
    mgr:CloseUI()
    standReportEvent("1003", "EXIT_POPUP", "Stay", "click")
  else
    mgr:CloseUI()
  end
end

function MessageBoxFrameCtrl:MessageBoxFrame_OnClick(obj, context)
  local mgr = GetInst("MessageBoxFrameMgr")
  if mgr.ClickAnyWhereHide then
    mgr:CloseUI()
  end
end

function MessageBoxFrameCtrl:MessageBoxFrameRightBtn_OnClick(obj, context)
  local mgr = GetInst("MessageBoxFrameMgr")
  if mgr.MessageBox_Callback ~= nil and mgr:GetClientString() == "" then
    mgr.CameraViewMsgBoxRightBtnNotClicked = nil
    mgr:CloseUI()
    local callback, callback_data = mgr.MessageBox_Callback, mgr.MessageBox_CallbackData
    mgr.MessageBox_Callback, mgr.MessageBox_CallbackData = nil, nil
    if callback then
      callback("right", callback_data)
    end
  elseif mgr:GetClientString() == "\229\133\133\229\128\188\230\136\144\229\138\159\231\189\145\231\187\156\229\142\159\229\155\160\229\164\177\232\180\165" then
    getglobal("ShopRechargeHelpFrame"):Show()
  elseif mgr:GetClientString() == "\229\133\133\229\128\188\230\156\141\229\138\161\229\153\168\230\148\182\228\184\141\229\136\176\229\155\158\232\176\131" then
    getglobal("ShopRechargeHelpFrame"):Show()
  else
    mgr:CloseUI()
  end
  if mgr:GetClientString() == "\229\136\160\233\153\164\229\156\176\229\155\190" then
  elseif mgr:GetClientString() == "\232\191\155\229\133\165\230\149\153\229\173\166" then
    getglobal("GuideTipsFrame"):Hide()
    EnterLobby()
    GuideLobby = 4
  elseif mgr:GetClientString() == "\228\184\187\230\156\186\230\150\173\232\191\158" then
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_LeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 0))
    HideAllFrame(nil, false)
    GetClientGameManagerPtr():gotoGame("MainMenuStage")
  elseif mgr:GetClientString() == "\228\184\187\230\156\186\229\133\179\233\151\173\230\136\191\233\151\180" then
    friendservice.msgBoxExitGame = 1
  elseif mgr:GetClientString() == "\228\184\187\230\156\186\233\128\128\229\135\186\230\184\184\230\136\143" then
  elseif mgr:GetClientString() == "\230\178\161\231\187\145\229\174\154\229\184\144\229\143\183\229\133\133\229\128\188" then
  elseif mgr:GetClientString() == "\229\133\133\229\128\188\229\174\162\230\136\183\231\171\175\230\148\182\228\184\141\229\136\176\229\155\158\232\176\131" then
    AccountManager:getAccountData():notifyServerClearCharge()
    getglobal("ShopRechargeHelpFrame"):Show()
  elseif mgr:GetClientString() == "\231\166\187\229\188\128\229\156\176\229\155\190\230\151\182\232\175\132\229\136\134" then
    ExistGameReport("click")
    GoToMainMenu()
    OpenEndGamePlayMateList()
  elseif mgr:GetClientString() == "\230\150\176\230\137\139\229\188\149\229\175\188\233\128\128\229\135\186" then
    if CurWorld and CurWorld:getOWID() == NewbieWorldId2 then
      standReportEvent("3801", "NEWPLAYER_MAP_SKIP", "Quite", "click")
    else
      standReportEvent("38", "NEWPLAYER_TEACHINGMAP_EXIT", "exit", "click", {
        standby1 = GetGuideComponent()
      })
    end
    if NewbieGuideManager and NewbieGuideManager:IsSwitch() then
      NewbieGuideManager:SetGuideFinishFlag(NewbieGuideManager.GUIDE_FLAG_GO_ALONE, true)
      NewbieGuideManager:SetGuideFlagByPos(NewbieGuideManager.GUIDE_FLAG_GO_ALONE)
    end
    if isEducationalVersion then
      GuideSkip_Edu(0)
    else
      GuideSkip()
      GuideLobby = 3
    end
    SetGuideStep(3)
  elseif mgr:GetClientString() == "\231\171\139\229\141\179\232\174\164\232\175\129" then
    mgr:CloseUI()
  elseif mgr:GetClientString() == "\228\187\147\229\186\147\229\183\178\230\187\161" then
    if getglobal("ShopGiftLotteryGiftFrame") and getglobal("ShopGiftLotteryGiftFrame"):IsShown() then
      GetInst("UIManager"):GetCtrl("ShopGift"):OnShopGiftBuyGiftFrameCloseBtnClicked()
    end
    if GetInst("MiniUIManager"):IsShown("StoreSaleGiftBuyBox") then
      GetInst("MiniUIManager"):CloseUI("StoreSaleGiftBuyBoxAutoGen")
    end
    AccelKey_StoreInventory()
  elseif mgr:GetClientString() == "\228\191\157\229\173\152\229\175\134\231\160\129\229\136\176\230\156\172\229\156\176" then
    SavePassword2File()
    GetInst("UIManager"):GetCtrl("ActivateAccount"):SavePassword2File()
  elseif mgr:GetClientString() == "Avatar\228\191\157\229\173\152" then
    AvatarStoreSaveFrameRightBtn_OnClick()
    mgr:CloseUI()
  elseif mgr:GetClientString() == "\230\148\175\230\140\129\228\184\128\228\184\139" then
    ExistGameReport("click")
    GoToMainMenu()
    SetExitReason(10)
    OpenEndGamePlayMateList()
  elseif mgr:GetClientString() == "\231\166\187\229\188\128\231\187\147\231\174\151\231\149\140\233\157\162\230\151\182\232\175\132\229\136\134" then
    BattleFrameBackMenu_OnClick()
  elseif mgr:GetClientString() == "CloudServerReset" then
    GetInst("UIManager"):GetCtrl("CloudServerLobby"):CloudServerResetConfirm()
    mgr:CloseUI()
  elseif mgr:GetClientString() == "\228\184\187\230\156\186\229\133\179\233\151\173\230\136\191\233\151\180Right" then
    friendservice.msgBoxExitGame = 1
    ExistGameReport("click")
    threadpool:work(function()
      AccountManager:sendToClientKickInfo(2)
      if not PlatformUtility:isPureServer() then
        SafeCallFunc(GetInst("ArchiveLobbyRecordManager").CacheAddRecord, GetInst("ArchiveLobbyRecordManager"))
      end
      threadpool:wait(0.5)
      GetInst("BestPartnerManager"):LeaveGame()
      GoToMainMenu()
      OpenEndGamePlayMateList()
    end)
    GetInst("RecruitDataService"):ResetRecruitId()
  elseif mgr:GetClientString() == "\228\184\138\228\188\160\229\156\176\229\155\190\229\136\155\229\187\186\229\164\154\228\186\186\230\136\191\233\151\180" then
    CancleMapUpload()
  elseif mgr:GetClientString() == "\229\156\176\229\155\190\233\128\128\229\135\186\230\136\191\233\151\180" then
    mgr:CloseUI()
    standReportEvent("1003", "EXIT_POPUP", "Exit", "click")
    MainMenuBtn_OnClick()
  end
end

function MessageBoxFrameCtrl:MessageBoxFrameCenterBtn_OnClick(obj, context)
  local mgr = GetInst("MessageBoxFrameMgr")
  if mgr.MessageBox_Callback ~= nil and mgr:GetClientString() == "" then
    mgr:CloseUI()
    local callback, callback_data = mgr.MessageBox_Callback, mgr.MessageBox_CallbackData
    mgr.MessageBox_Callback, mgr.MessageBox_CallbackData = nil, nil
    if callback then
      callback("center", callback_data)
    end
  elseif mgr:GetClientString() == "" then
    mgr:CloseUI()
  end
  if mgr:GetClientString() == "\229\136\155\229\187\186\229\156\176\229\155\190\228\184\138\233\153\144" then
    mgr:CloseUI()
  elseif mgr:GetClientString() == "\229\136\135\230\141\162\229\184\144\229\143\183\230\156\170\229\136\134\228\186\171\229\156\176\229\155\190" then
    mgr:CloseUI()
  elseif mgr:GetClientString() == "\229\173\152\229\130\168\231\169\186\233\151\180\228\184\141\229\164\159" then
    mgr:CloseUI()
  elseif mgr:GetClientString() == "\229\133\133\229\128\188\230\156\141\229\138\161\229\153\168\233\170\140\232\175\129\229\164\177\232\180\165" then
    mgr:CloseUI()
  elseif mgr:GetClientString() == "\229\133\133\229\128\188MD5\233\170\140\232\175\129\229\164\177\232\180\165" then
    mgr:CloseUI()
  elseif mgr:GetClientString() == "\230\149\176\230\141\174\232\189\172\231\167\187\229\174\140\230\136\144" then
    GameExit()
  elseif mgr:GetClientString() == "\228\184\162\229\164\177\231\170\151\229\143\163\231\132\166\231\130\185" then
    mgr:CloseUI()
    g_IsShowVideMessageBox = false
  end
end

function MessageBoxFrameCtrl:MessageBoxFrameDesc_OnClick(obj, context)
  local mgr = GetInst("MessageBoxFrameMgr")
  if mgr:GetClientString() == "\233\135\141\230\150\176\228\184\138\228\188\160" then
    mgr:CloseUI()
    if GetInst("UIManager"):GetCtrl("ShopCustomSkinEdit") then
      GetInst("UIManager"):GetCtrl("ShopCustomSkinEdit"):MessageBoxCallBack("desc")
    end
  end
end

function MessageBoxFrameCtrl:MessageBoxFrameCloseBtn_OnClick(obj, context)
  local mgr = GetInst("MessageBoxFrameMgr")
  mgr:CloseUI()
end

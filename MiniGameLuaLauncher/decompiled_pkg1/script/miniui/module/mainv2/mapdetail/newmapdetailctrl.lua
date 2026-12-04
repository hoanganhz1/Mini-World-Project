local NewMapDetailCtrl = Class("NewMapDetailCtrl", ClassList.UIBaseCtrl)

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function NewMapDetailCtrl:Create(param)
  return ClassList.NewMapDetailCtrl.new(param)
end

function NewMapDetailCtrl:Init(param)
  self.NewMapCommonControl = GetInst("NewMapCommonControl")
end

function NewMapDetailCtrl:Start()
  DebugMapArchiveLog("NewMapDetailCtrl:Start", self.model.define ~= nil)
  self.model = self.model
  self.view = self.view
  self.rootNode = self.view.root
  local param = self.model:GetIncomingParam()
  self.define = self.model.define
  self.settingConfigTabDataList = {}
  self.view:Start()
  self:AddGameEvent()
  self:StopBaseUpdate()
  self.baseUpdate = GetInst("MiniUIScheduler"):regPrivate(self.view.rootNode, handler(self, self.OnUpdate), 0.03333333333333333, -1, 0, false)
end

function NewMapDetailCtrl:OnShow()
  local eventMgr = GetInst("eventMgr")
end

function NewMapDetailCtrl:OnImgDownLoadSuccess()
  local mapArchiveStatus = GetInst("lobbyDataManager"):GetMapArchiveStatus()
  local uploadedMap_notDownload = self.model:CheckIsMapUndowload(self.refreshData)
  self.view:RefreshMapDetailInfo(self.refreshData, {mapArchiveStatus = mapArchiveStatus, mapNotDownloadFinish = uploadedMap_notDownload})
end

function NewMapDetailCtrl:OnUpdate(dt)
  if self.view.componentList then
    for key, component in pairs(self.view.componentList) do
      if component.OnUpdate then
        component:OnUpdate(dt)
      end
    end
  end
end

function NewMapDetailCtrl:StopBaseUpdate()
  if self.baseUpdate then
    GetInst("MiniUIScheduler"):unreg(self.baseUpdate)
  end
end

function NewMapDetailCtrl:onRemove()
  self:StopBaseUpdate()
end

function NewMapDetailCtrl:RelationDisplayArea(displayArea)
  self.view:RelationDisplayArea(displayArea)
end

function NewMapDetailCtrl:AddGameEvent()
  local viewPage = self.view
  local rootNode = self.rootNode
  SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldChange, context)
    if not tolua.isnull(rootNode) and rootNode:isVisible() then
      local ge = GameEventQue:getCurEvent()
      viewPage:ReFreshUploadAndDownloadProgress(ge.body.worldchange.owid)
    end
  end)
end

function NewMapDetailCtrl:HandleEvent()
  if GetInst("UIEvtHook"):EventHook(arg1, GameEventQue:getCurEvent()) then
    return
  end
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function NewMapDetailCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  if not param then
    return
  end
  local worldid = param.worldid
  local worldInfo = AccountManager:findWorldDesc(worldid)
  local owid = worldid
  MiniLog("Harkey owid: ", owid)
  if worldInfo then
    if worldInfo.realowneruin == worldInfo.owneruin then
      owid = worldInfo.worldid
    else
      owid = worldInfo.fromowid
    end
    MiniWorksMapShare_CurrentWid = owid or 0
    MiniWorksMapShare_CurrentUserUin = worldInfo.realowneruin or 0
  end
  local map
  if mapservice.mapInfoCache and next(mapservice.mapInfoCache) then
    map = mapservice.mapInfoCache[owid]
  end
  local refreshData = {localMapData = worldid, serverMapData = map}
  self.isReqMapInfoEnd = false
  self.model:SetCurRefreshData(refreshData)
  GetInst("lobbyService"):ReqMapDataInfo(owid, function(serveMap, owid)
    if not GetInst("MiniUIManager"):IsShown("NewMapDetail") then
      return
    end
    refreshData = {localMapData = worldid, serverMapData = serveMap}
    local mapArchiveStatus = GetInst("lobbyDataManager"):GetMapArchiveStatus()
    self.refreshData = refreshData
    local uploadedMap_notDownload = self.model:CheckIsMapUndowload(self.refreshData)
    self.view:RefreshMapDetailInfo(refreshData, {mapArchiveStatus = mapArchiveStatus, mapNotDownloadFinish = uploadedMap_notDownload})
    self.model:SetCurArchiveMap(refreshData.serverMapData)
    self.isReqMapInfoEnd = true
    self.model:SetCurRefreshData(refreshData)
  end)
  self.view:SetSettingPanelVisible(false)
  self:SetAllTouchMaskEnable(false)
  if IsNewbieWorld(worldid) then
    self.view:ShowSingleBtn()
  end
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if worldInfo then
    self:ReqGetPlayerProfile(worldInfo.realowneruin)
  end
end

function NewMapDetailCtrl:Reset()
  DebugMapArchiveLog("NewMapDetailCtrl:Reset")
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(EnumGameEvent.MpaArchive_MapImageDownLoadSuccess, self.OnImgDownLoadSuccess, self)
end

function NewMapDetailCtrl:AddListRenderEvent()
  DebugMapArchiveLog("AddListRenderEvent")
end

function NewMapDetailCtrl:Close()
  GetInst("MiniUIManager"):CloseUI("NewMapDetailAutoGen")
end

function NewMapDetailCtrl:SettingBtn_OnClick()
  if self.view:GetSettingPanelIsShow() then
    DebugMapArchiveLog("NewMapDetailCtrl:SettingBtn_OnClick need refresh ctrl list")
    self.settingConfigTabNames = self.model:MakeSettingPanelTypeData()
    self.view:SetControlListNum(#self.settingConfigTabNames)
    self:SetAllTouchMaskEnable(true)
  else
  end
end

function NewMapDetailCtrl:HideSettingPanel()
  self.view:SetSettingPanelVisible(false)
  self:SetAllTouchMaskEnable(false)
end

function NewMapDetailCtrl:IsBreakLawMap(checkwid)
  local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(checkwid)
  if mapIsBreakLaw == 1 then
    ShowGameTips(GetS(10561), 3)
    return true
  elseif mapIsBreakLaw == 2 then
    ShowGameTips(GetS(3632), 3)
    return true
  end
  return false
end

function NewMapDetailCtrl:MultiplayerBtn_OnClick()
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  local worldId = self.model:GetIncomingParam().worldid
  local worldInfo = AccountManager:findWorldDesc(worldId)
  local checkwid = worldInfo.fromowid
  if checkwid == 0 then
    checkwid = worldInfo.worldid
  end
  if self:IsBreakLawMap(checkwid) then
    return
  end
  if ns_data.IsGameFunctionProhibited("r", 10572, 10592) then
    return
  end
  SetEnterMainMenuBy("standalone")
  EnterMainMenuInfo.FromEndGame = true
  EnterMainMenuInfo.LobbyOnline = true
  if worldInfo.openpushtype == 3 and IsNewbieWorld(worldInfo.worldid) == false then
    if worldInfo.open == 0 then
      local text = GetS(159)
      MessageBox(4, text)
      getglobal("MessageBoxFrame"):SetClientString("\229\136\135\230\141\162\229\184\144\229\143\183\230\156\170\229\136\134\228\186\171\229\156\176\229\155\190")
      return
    end
    local text = GetS(160)
    MessageBox(5, text)
    getglobal("MessageBoxFrame"):SetClientString("\229\136\135\230\141\162\229\184\144\229\143\183\229\136\134\228\186\171\228\184\139\232\189\189\229\156\176\229\155\190")
    return
  end
  if worldInfo.openpushtype >= 4 then
    ShowGameTips(GetS(15), 3)
    return
  end
  CurArchiveMap = nil
  SetIsLobbyEnter(true)
  SetCreateRoomEntrace(1)
  if CreateRoomInviteFriendMgr and CreateRoomInviteFriendMgr.SetCurWorldId then
    CreateRoomInviteFriendMgr:SetCurWorldId(checkwid)
  end
  GetInst("NewMapCommonControl"):RecordCurrentFilterForBack()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_comp",
    "miniui/miniworld/common",
    "miniui/miniworld/c_hpm_common",
    "miniui/miniworld/c_hpm_commonicon",
    "miniui/miniworld/c_hpm_common_big0"
  })
  if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
    GetInst("MiniUIManager"):OpenUI("NewCreateRoom", "miniui/miniworld/createRoomNew", "NewCreateRoomNewAutoGen", {
      owid = worldInfo.worldid,
      sceneid = 1303
    })
  else
    GetInst("MiniUIManager"):OpenUI("NewCreateRoom", "miniui/miniworld/createRoom", "NewCreateRoomAutoGen", {
      owid = worldInfo.worldid,
      sceneid = 1303
    })
  end
  if RoomManager.setCreateRoomPathType then
    RoomManager:setCreateRoomPathType(1)
  end
end

function NewMapDetailCtrl:ContinueBtn_OnClick()
  local worldId = self.model:GetIncomingParam().worldid
  local worldInfo = AccountManager:findWorldDesc(worldId)
  local checkwid = worldInfo.fromowid
  if checkwid == 0 then
    checkwid = worldInfo.worldid
  end
  if self:IsBreakLawMap(checkwid) then
    return
  end
  if worldInfo.OpenSvr == 4 or worldInfo.OpenSvr == 14 then
    ShowGameTips(GetS(3632), 3)
    return
  end
  if worldInfo.openpushtype == 3 and IsNewbieWorld(worldInfo.worldid) == false then
    if worldInfo.open == 0 then
      local text = GetS(159)
      if IsStandAloneMode("") then
        text = GetS(15)
      end
      MessageBox(4, text)
      getglobal("MessageBoxFrame"):SetClientString("\229\136\135\230\141\162\229\184\144\229\143\183\230\156\170\229\136\134\228\186\171\229\156\176\229\155\190")
      return
    elseif 0 < worldInfo.open then
      local text = GetS(160)
      MessageBox(5, text)
      getglobal("MessageBoxFrame"):SetClientString("\229\136\135\230\141\162\229\184\144\229\143\183\229\136\134\228\186\171\228\184\139\232\189\189\229\156\176\229\155\190")
      return
    end
  end
  if CheckPassPortInfo(worldInfo) ~= 0 then
    return
  end
  
  local function RequestEnterWorld_callback()
    local cworldId = worldId
    local worldInfo = AccountManager:findWorldDesc(cworldId)
    SetEnterMainMenuBy("standalone")
    EnterMainMenuInfo.FromEndGame = true
    RequestEnterWorld(worldInfo.worldid, false, function(succeed)
      if succeed then
        if worldInfo then
          GetInst("lobbyDataManager"):AddLastEditTime(worldInfo.worldid, os.time())
        end
        EnterWorld_ExtraSet("", 1)
        GetInst("NewMapCommonControl"):RecordCurrentFilterForBack()
        HideLobby()
        ShowLoadingFrame()
        ns_ma.ma_play_map_set_enter({where = "single"})
      end
    end)
  end
  
  RequestEnterWorld_callback()
end

function NewMapDetailCtrl:DownloadBtn_OnClick()
  self.view:ShowProgressBar()
  self.view:SetDownloadProgress(0)
  GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(DOWNBTN_DOWNLOAD, self.model:GetIncomingParam().worldid)
end

function NewMapDetailCtrl:CopyBtn_OnClick()
  local txt_ = ""
  local curArchiveMap = self.model:GetCurRefreshData()
  local wid = curArchiveMap.localMapData
  local localMapInfo = AccountManager:findWorldDesc(wid)
  if localMapInfo and localMapInfo.worldname then
    txt_ = localMapInfo.worldname
  end
  GetClientInfo():clickCopy(txt_)
  ShowGameTipsWithoutFilter(txt_ .. " " .. GetS(739), 3)
end

function NewMapDetailCtrl:HeadBtn_OnClick()
  self.NewMapCommonControl:ShowPlayerCenterByMapInfo(self.model:GetCurRefreshData())
end

function NewMapDetailCtrl:VideoEditBtn_OnClick()
  DebugMapArchiveLog("NewMapDetailCtrl:VideoEditBtn_OnClick")
  self.NewMapCommonControl:IntroduceRecordEditBtn_OnClick(self.model:GetCurRefreshData())
end

function NewMapDetailCtrl:SetParams(itemData)
  self.model:SetIncomingParam(itemData)
end

function NewMapDetailCtrl:DownLoadMapArchive()
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if worldInfo == nil then
    return
  end
  DownLoadWorld(worldInfo, -1)
end

function NewMapDetailCtrl:MapControlListItemRenderer(comp, index, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  index = index + 1
  obj = tolua.cast(obj, "miniui.GButton")
  obj:setCustomData(index)
  local itemData = self.model:MakeSettingPanelContentItemData(self.settingConfigTabNames[index])
  self.view:UpdateMapControlListItem(itemObj, itemData)
  self.settingConfigTabDataList[index] = itemData
end

function NewMapDetailCtrl:MapControlListItemOnClick(obj, context)
  local itemNode = tolua.cast(context:getData(), "miniui.GButton")
  local clickIndex = itemNode:getCustomData()
  DebugMapArchiveLog("MapControlListItemOnClick", clickIndex)
  self:SettingItemBtn_OnClick(self.settingConfigTabDataList[clickIndex])
end

function NewMapDetailCtrl:SettingItemBtn_OnClick(settingConfigTabData)
  local clientId = settingConfigTabData.userData
  if not clientId then
    DebugMapArchiveLog("SettingItemBtn_OnClick settingConfigTabData.userData nil")
    return
  end
  print("===NewMapDetailCtrl:SettingItemBtn_OnClick clientId:===", clientId)
  local reportFlag = self.define.Report.Together
  if clientId == self.define.SettingContentEvent.BACKUP_RECOVER or clientId == self.define.SettingContentEvent.VIDEO_EXPORT then
    self.NewMapCommonControl:ArchiveBackup()
  elseif clientId == self.define.SettingContentEvent.MATERIAL then
    ReqMaterialMods()
    self.NewMapCommonControl:MaterialMapArchive()
  elseif clientId == self.define.SettingContentEvent.DELETE then
    self.NewMapCommonControl:DeleteMapArchive()
  elseif clientId == self.define.SettingContentEvent.EDIT_MODE_START then
    reportFlag = self.define.Report.Mine
    self.NewMapCommonControl:EditModeOpenForArchive()
  elseif clientId == self.define.SettingContentEvent.CANCEL_UPLOAD then
    reportFlag = self.define.Report.Mine
    self.NewMapCommonControl:CancelUpload()
  elseif clientId == self.define.SettingContentEvent.APPEAL then
    reportFlag = self.define.Report.Mine
    local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
    local worldInfo = AccountManager:findWorldDesc(worldid)
    if worldInfo and worldInfo.openpushtype >= 4 then
      ShowGameTips(GetS(15), 3)
      return
    end
    if worldInfo and worldInfo.openpushtype == 3 then
      DownLoadWorld(worldInfo, -1)
      return
    end
    ArchiveInfoFrameAppealBtn_OnClick()
  elseif clientId == self.define.SettingContentEvent.UNREVIEW then
    reportFlag = self.define.Report.Mine
    self.NewMapCommonControl:UnReviewMapArchive()
  elseif clientId == self.define.SettingContentEvent.UNCOLLECT then
    self.NewMapCommonControl:UnCollectMapArchive()
  elseif clientId == self.define.SettingContentEvent.ResourceCenter then
    self.NewMapCommonControl:ResourceCenterEnter()
  elseif clientId == self.define.SettingContentEvent.Template then
    self.NewMapCommonControl:UseTempCreate_OnClick()
  elseif clientId == self.define.SettingContentEvent.UPLOAD then
    self.NewMapCommonControl:UploadBtn_OnClick()
  elseif clientId == self.define.SettingContentEvent.TRANSLATE then
    self.NewMapCommonControl:TranslateBtn_OnClick()
  elseif clientId == self.define.SettingContentEvent.SHARE then
    self.NewMapCommonControl:ShareBtn_OnClick()
  else
    print("=====occurs error clientId:=======", tostring(clientId))
  end
end

function NewMapDetailCtrl:ReqGetPlayerProfile(uin)
  DebugMapArchiveLog("ReqGetPlayerProfile=", uin)
  
  local function onGetPlayerInfo(roleInfo)
    if not GetInst("MiniUIManager"):IsShown("NewMapDetail") then
      return
    end
    if roleInfo then
      DebugMapArchiveLog("\231\148\168\230\136\183\228\191\161\230\129\175 roleInfo=", roleInfo)
      self.view:setHeadIcon(uin, roleInfo.RoleInfo)
    else
      DebugMapArchiveLog("\231\148\168\230\136\183\228\191\161\230\129\175\228\184\186\231\169\186 uin=", uin)
    end
  end
  
  self.model:ReqPlayerProfile(uin, onGetPlayerInfo)
end

function NewMapDetailCtrl:SetAllTouchMaskEnable(enableTouch)
  self.view:SetTouchMaskEnable(enableTouch)
  if GetInst("MiniUIManager"):GetCtrl("MapArchiveList") then
    GetInst("MiniUIManager"):GetCtrl("MapArchiveList"):SetTouchMaskEnable(enableTouch)
  end
end

function NewMapDetailCtrl:ShowProgressBar()
  self.view:ShowProgressBar()
end

function NewMapDetailCtrl:getHeadIcon()
  return self.view:getHeadIcon()
end

function NewMapDetailCtrl:UpdateMapCoverImage()
  local mapArchiveStatus = GetInst("lobbyDataManager"):GetMapArchiveStatus()
  self.view:SetCover(mapArchiveStatus)
end

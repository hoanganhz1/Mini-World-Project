local NewMapCommonControl = Class("NewMapCommonControl")
local instance

function DebugMapArchiveLog(...)
  MiniLog("MapArchive_debug", ...)
end

function DebugMapArchiveToast(text)
  do return end
  ShowGameTips(text)
end

function NewMapCommonControl:GetInst()
  if instance == nil then
    instance = ClassList.NewMapCommonControl.instance()
  end
  return instance
end

function NewMapCommonControl:Init()
end

function NewMapCommonControl:RecordCurrentFilterForBack()
  SetEnterMainMenuBy("standalone")
  if GetInst("MiniUIManager"):IsShown("MapArchiveList") then
    EnterMainMenuInfo.EnterArchiveListFilterBy = GetInst("MiniUIManager"):GetCtrl("MapArchiveList").model:GetMainFilterType()
  end
  DebugMapArchiveLog("RecordCurrentFilterForBack EnterMainMenuBy", EnterMainMenuInfo.EnterArchiveListFilterBy)
end

function NewMapCommonControl:BackupBtn_OnClick()
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  self:ArchiveBackup()
end

function NewMapCommonControl:ArchiveBackup()
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if not worldInfo or worldInfo and worldInfo.openpushtype >= 4 then
    ShowGameTips(GetS(15), 3)
    return
  end
  if worldInfo.worldtype == 9 and GetRecordPkgManager():canRecordVideo() then
    if worldInfo.openpushtype == 3 then
      DownLoadWorld(worldInfo, -1)
      return
    end
    VideoWorldDesc = worldInfo
    getglobal("VideoConversionFrame"):Show()
  else
    if worldInfo.openpushtype == 1 or worldInfo.openpushtype == 2 then
      ShowGameTips(GetS(3697), 3)
      return
    end
    if worldInfo.openpushtype == 3 then
      DownLoadWorld(worldInfo, -1)
      return
    end
    local owid = worldInfo.worldid
    ShowWorldBackupFrame(owid)
  end
end

function NewMapCommonControl:CancelUpload()
  if IsStandAloneMode() then
    return
  end
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if worldInfo and worldInfo.openpushtype >= 4 then
    ShowGameTips(GetS(15), 3)
    return
  end
  if worldInfo.openpushtype == 3 then
    DownLoadWorld(worldInfo, -1)
    return
  end
  MessageBox(5, GetS(776))
  getglobal("MessageBoxFrame"):SetClientString("\229\143\150\230\182\136\229\136\134\228\186\171")
end

function NewMapCommonControl:EditModeOpenForArchive()
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if worldInfo and worldInfo.openpushtype >= 4 then
    ShowGameTips(GetS(15), 3)
    return
  end
  if worldInfo.openpushtype == 3 then
    DownLoadWorld(worldInfo, -1)
    return
  end
  if AccountManager.setForceOpenWorldType then
    AccountManager:setForceOpenWorldType(worldInfo.worldid, 4)
  end
  SetEnterMainMenuBy("standalone")
  EnterMainMenuInfo.FromEndGame = true
  EnterMainMenuInfo.MainFilter = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):CurMainFilterType()
  EnterMainMenuInfo.SubFilter = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):CurSubType()
  EnterMainMenuInfo.EnterWorldId = worldInfo.worldid
  EnterMainMenuInfo.NotRefreshSetting = true
  RequestEnterWorld(worldInfo.worldid, false, function(succeed)
    if succeed then
      EnterWorld_ExtraSet("", 1)
      HideLobby()
      ShowLoadingFrame()
      ns_ma.ma_play_map_set_enter({where = "single"})
      statisticsGameEvent(8006, "%d", worldInfo.worldType)
    end
  end)
end

function NewMapCommonControl:DeleteMapArchive()
  if not CanUseNet() then
    return
  end
  local MessageBoxFrame = getglobal("MessageBoxFrame")
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldInfo = AccountManager:findWorldDesc(worldid)
  
  local function messageCallback(messageRet)
    if messageRet == "left" and GetInst("UIManager"):GetCtrl("lobbyMapArchiveList") and GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):isHistroyList() then
      local function fn(ret)
        if ret == 0 then
          GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):refreshAfterHistoryDelete()
        end
      end
      
      local ccworldInfo = AccountManager:findWorldDesc(worldid)
      if ccworldInfo then
        GetInst("lobbyService"):ReqDeleteHistory(ccworldInfo.fromowid, fn)
      else
        GetInst("lobbyService"):ReqDeleteHistory(worldid, fn)
      end
    end
  end
  
  if not worldInfo then
    IsNeedReset = true
    MessageBox(1, GetS(17), messageCallback)
    MessageBoxFrame:SetClientString("")
    GetInst("lobbyDataManager"):SetDeleteMapArchiveFlag(true)
    local mapflage = "ExtremityTipsFrame_Space" .. "_" .. worldid
    setkv(mapflage, nil)
    return
  end
  local process = AccountManager:checkLoadWorld(worldInfo.worldid)
  local MessageBoxFrame = getglobal("MessageBoxFrame")
  if worldInfo.openpushtype >= 4 then
    IsNeedReset = true
    MessageBox(1, GetS(16), messageCallback)
    MessageBoxFrame:SetClientString("\229\136\160\233\153\164\230\156\170\228\184\139\232\189\189\229\174\140\230\136\144\229\156\176\229\155\190")
  else
    IsNeedReset = true
    MessageBox(1, GetS(17), messageCallback)
    MessageBoxFrame:SetClientString("\229\136\160\233\153\164\229\156\176\229\155\190")
  end
  GetInst("lobbyDataManager"):SetDeleteMapArchiveFlag(true)
  local mapflage = "ExtremityTipsFrame_Space" .. "_" .. worldInfo.worldid
  setkv(mapflage, nil)
end

function NewMapCommonControl:MaterialMapArchive()
  if IsStandAloneMode() then
    return
  end
  AccountManager:setNoviceGuideState("guidematmod", true)
  getglobal("ArchiveInfoFrameEditMaterialBtnGuide"):Hide()
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  MapMaterialFrame_BeginEdit(worldid)
end

function NewMapCommonControl:ResourceCenterEnter()
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if not worldInfo or not worldInfo.worldid then
    return
  end
  if worldInfo.openpushtype >= 4 then
    ShowGameTips(GetS(15), 3)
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
    elseif worldInfo.open > 0 then
      local text = GetS(160)
      MessageBox(5, text)
      getglobal("MessageBoxFrame"):SetClientUserData(0, SelectArchiveIndex)
      getglobal("MessageBoxFrame"):SetClientString("\229\136\135\230\141\162\229\184\144\229\143\183\229\136\134\228\186\171\228\184\139\232\189\189\229\156\176\229\155\190")
      return
    end
  else
    local owid = worldInfo.fromowid
    if owid == 0 then
      owid = worldInfo.worldid
    end
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(owid)
    if mapIsBreakLaw == 2 then
      ShowGameTips(GetS(16158), 3)
      return
    end
    statisticsGameEventNew(1112, 2)
    GetInst("ResourceDataManager"):SetIsFromLobby(ResourceCenterOpenFrom.FromArchive)
    GetInst("ResourceDataManager"):SetSelectMapInfo(worldInfo.worldid, worldInfo.realowneruin)
    GetInst("UIManager"):Open("ResourceCenter", {UpdateView = true})
    getglobal("ArchiveInfoFrame"):Hide()
  end
end

function NewMapCommonControl:UpdateMapArchive()
  if IsStandAloneMode() then
    return
  end
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldDesc = AccountManager:findWorldDesc(worldid)
  if worldDesc == nil then
    return
  end
  local env_ = get_game_env()
  if env_ < 10 and worldDesc.open == 1 and worldDesc.OpenSvr == 9 then
    ShowGameTips(GetS(10655), 3)
    return
  end
  local isChecking = delegate(function()
    local owid = worldDesc.fromowid
    if owid == 0 then
      owid = worldDesc.worldid
    end
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(owid)
    if mapIsBreakLaw == 1 then
      return true
    end
    local mapAppealStatus = MapAppealStatus(owid)
    if mapAppealStatus == 0 then
      return true
    end
    local env_ = get_game_env()
    if env_ < 10 and worldDesc.open == 1 and worldDesc.OpenSvr == 0 then
      return true
    end
    return false
  end)
  if isChecking then
    return
  end
  if ns_data.IsGameFunctionProhibited("m", 10577, 10578) then
    return
  end
  if not ArchiveShareAccountCheck(worldDesc) then
    return
  end
  Translate_ArchiveIndex = archiveIndex
  DebugMapArchiveLog("worlddesclang", worldDesc.worldid)
  if GetChannelConfig():getVersionParamInt("ShareExsitMod", 1) ~= 1 and worldDesc ~= nil and AccountManager:isExistMod(worldDesc.worldid) then
    ShowGameTips(GetS(3809), 3)
    return
  end
  local owid = worldDesc.fromowid
  if owid == 0 then
    owid = worldDesc.worldid
  end
  local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(owid)
  if mapIsBreakLaw == 1 then
    ShowGameTips(GetS(25810), 3)
    return
  elseif mapIsBreakLaw == 2 then
    ShowGameTips(GetS(3634), 3)
    return
  end
  local mapAppealStatus = MapAppealStatus(owid)
  if mapAppealStatus == 2 then
    ShowGameTips(GetS(25814), 3)
    return
  end
  curShareMapInfo.worldid = 0
  curShareMapInfo.multilangname = ""
  curShareMapInfo.multilangdesc = ""
  if worldDesc then
    curShareMapInfo.worldid = worldDesc.worldid
    curShareMapInfo.multilangname = worldDesc.multilangname
    curShareMapInfo.multilangdesc = worldDesc.multilangdesc
    DebugMapArchiveLog("ArchiveUpdate:multilangname = ", curShareMapInfo.multilangname)
    DebugMapArchiveLog("ArchiveUpdate:multilangdesc = ", curShareMapInfo.multilangdesc)
  end
  getglobal("ShareArchiveInfoFrame"):SetClientUserData(1, 2)
  getglobal("ShareArchiveInfoFrame"):Show()
end

function NewMapCommonControl:UnReviewMapArchive()
  DebugMapArchiveLog("====NewMapCommonControl:UnReviewMapArchive====")
  if IsStandAloneMode() then
    return
  end
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldDesc = AccountManager:findWorldDesc(worldid)
  if worldDesc == nil then
    return
  end
  if worldDesc.openpushtype >= 4 then
    ShowGameTips(GetS(15), 3)
    return
  end
  if worldDesc.openpushtype == 3 then
    DownLoadWorld(worldDesc, -1)
    return
  end
  local env_ = get_game_env()
  if env_ < 10 and worldDesc.open == 1 and worldDesc.OpenSvr == 9 then
    ShowGameTips(GetS(10655), 3)
    return
  end
  local isChecking = delegate(function()
    local owid = worldDesc.fromowid
    if owid == 0 then
      owid = worldDesc.worldid
    end
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(owid)
    if mapIsBreakLaw == 1 then
      return true
    end
    local mapAppealStatus = MapAppealStatus(owid)
    if mapAppealStatus == 0 then
      return true
    end
    local env_ = get_game_env()
    if env_ < 10 and worldDesc.open == 1 and worldDesc.OpenSvr == 0 then
      return true
    end
    return false
  end)
  if isChecking then
    DebugMapArchiveLog("=====do uncheck operator=======")
    MessageBox(5, GetS(10654))
    getglobal("MessageBoxFrame"):SetClientString("\230\146\164\233\148\128\229\174\161\230\160\184")
    return
  end
end

function NewMapCommonControl:UnCollectMapArchive()
  DebugMapArchiveLog("====NewMapCommonControl:UnCollectMapArchive====")
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldInfo = AccountManager:findWorldDesc(worldid)
  local owid = worldid
  if worldInfo then
    owid = worldInfo.fromowid
  end
  if IsMapCollected(owid) then
    local maps = mapservice.mapInfoCache
    if not maps or not next(maps) then
      return
    end
    local map = maps[owid]
    if not map then
      return
    end
    ReqRemoveCollectMap(map)
    GetInst("UIManager"):Close(self.define.uiName)
    if GetInst("UIManager"):GetCtrl("MapDetailInfoData", uiCtrlOpenList) then
      GetInst("UIManager"):Close("MapDetailInfoData")
    end
    local lobbyMain = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList", "uiCtrlOpenList")
    if lobbyMain then
      lobbyMain:updateCollectView()
    end
  end
end

function NewMapCommonControl:reFreshUploadAndDownloadProgress(owid)
  self.view:reFreshUploadAndDownloadProgress(owid)
end

function NewMapCommonControl:reFreshUploadBtnStatus(text)
  self.view:reFreshUploadBtnStatus(text)
end

function NewMapCommonControl:UseTempCreate_OnClick()
  DebugMapArchiveLog("NewMapCommonControl:UseTempCreate_OnClick")
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worlddesc = AccountManager:getMyWorldList():findWorldDesc(worldid)
  if worlddesc then
    GetInst("TempMapInterface"):statisticsUseTempBegin(2, worlddesc.gwid, worlddesc.pwid, worlddesc.fromowid)
  end
  GetInst("TempMapInterface"):CheckAndCreateLogic(worldid)
end

function NewMapCommonControl:PicMagnifierBtn_OnClick()
  DebugMapArchiveLog("=====NewMapCommonControl:PicMagnifierBtn_OnClick====")
  if self.data.mapItemInfo.serverMapData then
    ShowMiniWorksMapDetail(self.data.mapItemInfo.serverMapData)
  end
  self:mapDetailStandReportEvent("CheckMap", "click", {
    cid = tostring(self.define.reportWorldID)
  })
end

function NewMapCommonControl:GetAlreadyUploadAmount()
  local amount = 0
  local myUin = AccountManager:getUin()
  local myData = g_HttpMergeData and g_HttpMergeData.search_user_maps and g_HttpMergeData.search_user_maps[myUin] and g_HttpMergeData.search_user_maps[myUin].data
  local map_info_list = myData and myData.map_info_list
  local size = GetTheTableSize(map_info_list)
  DebugMapArchiveLog("NewMapCommonControl:GetAlreadyUploadAmount map_info_list size:", size)
  return size
end

function NewMapCommonControl:UploadBtn_OnClick()
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldDesc = AccountManager:findWorldDesc(worldid)
  if not GetInst("lobbyDataManager"):MapUploadValidCheck(worldDesc) then
    return
  end
  if self:GetAlreadyUploadAmount() >= GetUploadArchiveMaxNum() and GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.Survival) then
    ShowGameTips(GetS(34627), 3)
    return
  end
  if NewShareArchiveFrame then
    local worldId = 0
    if isEnableNewLobby() then
      worldId = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
    else
      local archiveIndex = GetInst("lobbyDataManager"):GetCurSelectedArchiveIndex()
      local archiveData = GetOneArchiveData(archiveIndex)
      if archiveData then
        worldDesc = AccountManager:getMyWorldList():getWorldDesc(archiveData.index - 1)
        worldId = worldDesc and worldDesc.worldid or 0
      end
    end
    local param = {}
    param.shareType = 1
    param.worldId = worldId
    GetInst("UIManager"):Open("ShareArchive", param)
  else
  end
end

function NewMapCommonControl:TranslateBtn_OnClick(...)
  local worldId = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldDesc = AccountManager:findWorldDesc(worldId)
  if not worldDesc then
    DebugMapArchiveLog("============worlddesc is nil ==============")
    return
  end
  local ArchiveWorldDesc = worldDesc
  local WORLD = AccountManager:getWorldSupportLang(ArchiveWorldDesc.worldid)
  if ArchiveWorldDesc then
    for i = 0, 15 do
      local bit = LuaInterface:band(WORLD, math.pow(2, i))
      if i ~= get_game_lang() then
        if bit == math.pow(2, i) then
          getglobal("MultiLangSelectFrameL" .. i + 1 .. "TickIcon"):Show()
        else
          getglobal("MultiLangSelectFrameL" .. i + 1 .. "TickIcon"):Hide()
        end
      end
    end
  end
  local word = 0
  for i = 0, 15 do
    word = word + math.pow(2, i)
  end
  word = word - math.pow(2, 8)
  if ArchiveWorldDesc.translate_supportlang == word then
    getglobal("MultiLangSelectFrameAllBtnTickIcon"):Show()
  else
    getglobal("MultiLangSelectFrameAllBtnTickIcon"):Hide()
  end
  getglobal("MultiLangSelectFrame"):Show()
end

function NewMapCommonControl:ShareBtn_OnClick()
  DebugMapArchiveLog("====NewMapCommonControl:ShareBtn_OnClick====")
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  local MiniWorksMapShare_CurrentUserUin = AccountManager:getUin()
  local MiniWorksMapShare_CurrentWid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  
  local function share()
    Log("MiniWorksMapShare_CurrentUserUin\239\188\154" .. MiniWorksMapShare_CurrentUserUin)
    if AccountManager:getUin() == MiniWorksMapShare_CurrentUserUin then
      SetShareScene("map|1")
    else
      SetShareScene("map|2")
    end
    local worldDesc = AccountManager:findWorldDesc(MiniWorksMapShare_CurrentWid)
    local map = mapservice.mapInfoCache[worldDesc.worldid]
    if map == nil then
      map = mapservice.mapInfoCache[worldDesc.fromowid]
      DebugMapArchiveLog("NewMapCommonControl:ShareBtn_OnClick map = fromowid", worldDesc.fromowid)
    end
    if map == nil then
      DebugMapArchiveLog("NewMapCommonControl:ShareBtn_OnClick cannot find mapInfoCache", worldDesc.worldid)
      return
    end
    local pic_name = map.download_thumb_md5 .. ".png_"
    if type(map.download_thumb_url) == "string" and #map.download_thumb_url >= 10 then
      pic_name = ns_advert.func.trimUrlFile(map.download_thumb_url) .. "_"
    end
    local imgPath = GetClientInfo():getDataDir() .. "data/http/thumbs/" .. pic_name
    local mapName = map.name or ""
    local myNickName = AccountManager:getNickName() or ""
    local title = GetS(50205, myNickName, mapName)
    local content = GetS(50209)
    local params = {
      campaign = ShareScene.MapArchive,
      map_id = map.owid,
      share_uin = AccountManager:getUin() or 0,
      source = "QRcode"
    }
    local url = ShareInterface.getFullShareUrl(ShareScene.MapDesc, title, content, params)
    SetShareData(imgPath, url, title, content)
    t_share_data.longurl = url
    t_share_data.shareScene = ShareScene.MapArchive
    t_share_data.socialParams = params
    
    local function callback(tRet)
      if tRet.success and tRet.data and tRet.data.shortAddress then
        t_share_data.url = tRet.data.shortAddress
      end
      local filename = "/data/http/thumbs/share_map_detail_info.png"
      if QRCode:EncodeStringToPngFile(t_share_data.url, filename, 8, LuaColorRGBA(0, 0, 0, 255), LuaColorRGBA(255, 255, 255, 255)) then
        local qrcodeNode = getglobal("MiniWorkShareFrameRoleInfoQRCode")
        if qrcodeNode then
          qrcodeNode:ReleaseTexture(filename)
          qrcodeNode:SetTexture(filename)
        end
      end
    end
    
    ShareInterface.getShortLink(url, callback)
    local tShareParams = {}
    tShareParams.shareType = t_share_data.ShareType.MAP
    tShareParams.fromowid = MiniWorksMapShare_CurrentWid
    t_share_data:SetMiniShareParameters(tShareParams)
    threadpool:work(function()
      SetMiniWorkShareFrame(map)
    end)
    ShareToDynamic:SetActionParameter(25, map.owid)
  end
  
  local worldDesc = AccountManager:findWorldDesc(MiniWorksMapShare_CurrentWid)
  if worldDesc then
    local mapOwnerUin = AccountManager:findWorldDesc(MiniWorksMapShare_CurrentWid).owneruin
    local selfUin = AccountManager:getUin()
    if mapOwnerUin == selfUin then
      if ShareArchiveInfoFrameCanShare(true, GetS(344)) then
        share()
      end
    else
      share()
    end
  else
    share()
  end
end

function NewMapCommonControl:StartAddupPlayTime(owid)
  DebugMapArchiveLog("StartAddupPlayTime ", owid)
  local totalPlayTime = getkv(G_V2MapArchiveConstants.LOCAL_KV_KEY.TOTAL_PLAY_TIME .. tostring(owid))
  DebugMapArchiveLog("play time add up start, total now = ", totalPlayTime or 0)
  self.playTimeAddUpGap = 3
  self.curPlayWorldid = owid
  GetInst("MiniUIScheduler"):unreg(self.playTimeAddupTimer)
  self.playTimeAddupTimer = GetInst("MiniUIScheduler"):regGloabel(function()
    local lastCheckPointTime = getkv(G_V2MapArchiveConstants.LOCAL_KV_KEY.PLAY_TIME_CHECK_POINT_TIME .. tostring(self.curPlayWorldid))
    DebugMapArchiveLog("checkpoint key = ", G_V2MapArchiveConstants.LOCAL_KV_KEY.PLAY_TIME_CHECK_POINT_TIME .. tostring(self.curPlayWorldid), os.time())
    local nowTime = os.time()
    local timePass = 0
    if lastCheckPointTime then
      timePass = nowTime - lastCheckPointTime
    end
    local totalPlayTime = getkv(G_V2MapArchiveConstants.LOCAL_KV_KEY.TOTAL_PLAY_TIME .. tostring(self.curPlayWorldid))
    totalPlayTime = totalPlayTime or 0
    totalPlayTime = totalPlayTime + timePass
    DebugMapArchiveLog("play time add up, total now = ", totalPlayTime or 0)
    setkv(G_V2MapArchiveConstants.LOCAL_KV_KEY.TOTAL_PLAY_TIME .. tostring(self.curPlayWorldid), totalPlayTime)
    setkv(G_V2MapArchiveConstants.LOCAL_KV_KEY.PLAY_TIME_CHECK_POINT_TIME .. tostring(self.curPlayWorldid), os.time())
  end, self.playTimeAddUpGap, nil, 0, false)
end

function NewMapCommonControl:StopAddupPlayTime()
  DebugMapArchiveLog("StopAddupPlayTime ")
  GetInst("MiniUIScheduler"):unreg(self.playTimeAddupTimer)
end

function NewMapCommonControl:ShowPlayerCenterByMapInfo(mapItemInfo)
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  if mapItemInfo then
    local uin = 0
    local info = mapItemInfo
    local desc = AccountManager:findWorldDesc(info.localMapData)
    if desc then
      uin = desc.realowneruin
    elseif info.serverMapData then
      uin = info.serverMapData.author_uin
    end
    if uin and 0 < uin then
      g_fromDetailInfoPanelHeadIcon = true
      OpenNewPlayerCenter(uin)
      SearchWatchUin = uin
    end
  end
end

function NewMapCommonControl:IntroduceRecordEditBtn_OnClick()
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if not worldInfo then
    return
  end
  if worldInfo.openpushtype >= 4 then
    ShowGameTips(GetS(15), 3)
    return
  end
  if worldInfo.openpushtype == 3 and IsNewbieWorld(worldInfo.worldid) == false then
    if worldInfo.open == 0 then
      local text = GetS(159)
      MessageBox(4, text)
      getglobal("MessageBoxFrame"):SetClientString("\229\136\135\230\141\162\229\184\144\229\143\183\230\156\170\229\136\134\228\186\171\229\156\176\229\155\190")
      return
    elseif worldInfo.open > 0 then
      local text = GetS(160)
      MessageBox(5, text)
      getglobal("MessageBoxFrame"):SetClientString("\229\136\135\230\141\162\229\184\144\229\143\183\229\136\134\228\186\171\228\184\139\232\189\189\229\156\176\229\155\190")
      return
    end
  end
  if worldInfo.realowneruin == AccountManager:getUin() then
    RequestEnterWorld(worldInfo.worldid, false, function(succeed)
      if succeed then
        GetRecordPkgManager():setEdit(true)
        ShowLoadingFrame()
        HideLobby()
      end
    end)
  else
    if IsStandAloneMode() then
      ShowGameTips(GetS(25832), 3)
      return
    end
    ReqSearchMapsByUin(worldInfo.downloaduin)
    HideMiniLobby()
    HideLobby()
    getglobal("MiniWorksFrame"):Show()
    MiniworksGotoLabel(6)
  end
end

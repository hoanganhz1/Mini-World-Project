local MapDetailInfoCtrl = Class("MapDetailInfoCtrl", ClassList.UIBaseCtrl)

function MapDetailInfoCtrl:Create(param)
  return ClassList.MapDetailInfoCtrl.new(param)
end

function MapDetailInfoCtrl:Init(param)
  self.data = {}
  self.define.defaultText = "default"
  self.define.TAB_CLASSIFY = {
    TAB_INVALID = "INVALID",
    TAB_INTRODUCE = "Introduce",
    TAB_DATA = "Data",
    TAB_COMMENT = "Comment"
  }
  self.define.MAX_COMMENT_NUM = 150
  self.define.DelCommentIdx = -1
  self.define.CurCommentTime = 0
  self.define.t_GoodCommentList = {}
  self.define.t_ConnoisseurCommentList = {}
  self.define.t_DeleteCommentHistory = {}
  self.data.mapItemInfo = {}
  self.define.SettingContentEvent = {
    BACKUP_RECOVER = 1,
    MATERIAL = 2,
    DELETE = 3,
    EDIT_MODE_START = 4,
    APPEAL = 5,
    UNREVIEW = 6,
    CANCEL_UPLOAD = 7,
    VIDEO_EXPORT = 8,
    UNCOLLECT = 9,
    ResourceCenter = 10,
    Template = 11,
    ClOUD_ARCHIVE_DELETE = 12,
    ChangeSceneEditor = 13
  }
  self.define.Report = {
    sID = 4,
    MapDetail = {
      MyCId = "MINI_MAPINFO_UPLOAD_DETAIL",
      OtherCId = "MINI_MAPINFO_NODOWMLOAD_DETAIL"
    },
    SetBtnList = {
      [self.define.SettingContentEvent.BACKUP_RECOVER] = "Backup",
      [self.define.SettingContentEvent.MATERIAL] = "Material",
      [self.define.SettingContentEvent.DELETE] = "Delete",
      [self.define.SettingContentEvent.EDIT_MODE_START] = "Edited",
      [self.define.SettingContentEvent.CANCEL_UPLOAD] = "Cancled",
      [self.define.SettingContentEvent.ClOUD_ARCHIVE_DELETE] = "Cloud_Archive_Delete",
      [self.define.SettingContentEvent.APPEAL] = "Appeal",
      [self.define.SettingContentEvent.UNREVIEW] = "CancelAudit",
      [self.define.SettingContentEvent.VIDEO_EXPORT] = "RadioExport",
      [self.define.SettingContentEvent.Template] = "Template"
    },
    Flag = {
      Mine = 1,
      Other = 2,
      Together = 3
    }
  }
  self.define.reportWorldID = nil
  self.define.isMyselfMap = true
  self.define.lastReportWorldID = nil
  self.enableEscapeClose = true
end

function MapDetailInfoCtrl:RegisterEvents()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.CloudArchive_Download, self.OnCloudArchive_Download, self)
end

function MapDetailInfoCtrl:UnRegisterEvents()
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(EnumGameEvent.CloudArchive_Download, self.OnCloudArchive_Download, self)
end

function MapDetailInfoCtrl:Start()
  self.view:InitHideAllBottomOperatorBtn()
  self:Refresh()
end

function MapDetailInfoCtrl:Refresh(onOpen)
  if onOpen then
    self:RegisterEvents()
  end
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  print("GetCurSelectedArchiveData id is", worldid)
  local cleanWroldInfo = GetCleanedMapDataByWorldId(worldid)
  local oldWorldid = worldid
  if cleanWroldInfo and cleanWroldInfo.fromowid and tonumber(cleanWroldInfo.fromowid) ~= tonumber(worldid) then
    worldid = cleanWroldInfo.fromowid
  end
  local worldInfo = AccountManager:findWorldDesc(worldid)
  local owid = worldid
  if worldInfo then
    if worldInfo.realowneruin == worldInfo.owneruin and worldInfo.realowneruin ~= nil then
      owid = worldInfo.worldid
    else
      owid = worldInfo.fromowid
    end
    MiniWorksMapShare_CurrentWid = owid or 0
    MiniWorksMapShare_CurrentUserUin = worldInfo.realowneruin or 0
  end
  print("owid is", owid)
  if cleanWroldInfo then
    print("cleanWroldInfo.worldid", cleanWroldInfo.worldid)
  end
  local map
  if mapservice.mapInfoCache and next(mapservice.mapInfoCache) then
    map = mapservice.mapInfoCache[tonumber(owid)]
    print("mapservice.mapInfoCache get map is ", map)
  end
  print("mapserv")
  self.model:SetCurMapId(owid)
  local refreshData = {localMapData = worldid, serverMapData = map}
  self.isReqMapInfoEnd = false
  self.isOtherOneCloudArchive = false
  if IsStandAloneMode() then
    self.view:RefreshMapDetailInfo(refreshData)
    self.model:SetCurArchiveMap(refreshData.serverMapData)
    if GetInst("UIManager"):GetCtrl("MapDetailInfoData", uiCtrlOpenList) then
      GetInst("UIManager"):Close("MapDetailInfoData")
    end
    self.isReqMapInfoEnd = true
    self:MaskBkg_OnClick()
  else
    print("MapDetailInfoCtrl reqMap DateInfo", owid)
    GetInst("lobbyService"):ReqMapDataInfo(owid, function(serveMap, owid)
      refreshData = {
        localMapData = worldid,
        serverMapData = serveMap,
        cloudArchiveData = GetInst("lobbyDataManager"):GetCurSelectedCloudArchiveData()
      }
      self.data.mapItemInfo = refreshData
      self.view:RefreshMapDetailInfo(refreshData)
      self:updataCloudarchiveDownloadButtonString()
      if GetInst("CloudArchiveService"):CheckIsCloudArchiveEnable() and refreshData.cloudArchiveData then
        self.view:HideDetailBtn()
        self.view:ReqLoadCloudArchiveInfoToRefresh(refreshData.cloudArchiveData.owner_uin, refreshData.cloudArchiveData._k_, refreshData)
        self.view:SetSettingBtnVisiable(false)
        self.isOtherOneCloudArchive = true
      end
      local filterType = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList").model:GetMainFilterType()
      if filterType ~= "ALL" and filterType ~= "HISTORY" and filterType ~= "MY_ALL" and filterType ~= "MY_HISTORY" then
        self.view:HideCloudArchiveBtn()
      end
      local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
      local myCloud, archiveData = GetInst("CloudArchiveService"):IsMyCloudArchive(worldid)
      if myCloud then
        refreshData.serverMapData.room_name = archiveData.room_name
      end
      self.model:SetCurArchiveMap(refreshData.serverMapData)
      self:refreshCloudArchiveButtonStatusByDownloadProgress()
      if GetInst("UIManager"):GetCtrl("MapDetailInfoData", uiCtrlOpenList) then
        GetInst("UIManager"):Close("MapDetailInfoData")
      end
      self.isReqMapInfoEnd = true
    end, true)
  end
  local like_count = FindLikeCount(owid)
  self.view:InitLikeBtnState(map, like_count)
  MiniWorksMapShare_CurrentMap = map
  self.data.mapItemInfo = refreshData
  self.view:UpdateShowTabBtn()
  self.define.reportWorldID = owid
  if IsGuideMap(owid) then
    self.define.reportWorldID = GetOverseaGuideMapId()
  end
  if worldInfo then
    self.define.isMyselfMap = worldInfo.realowneruin == AccountManager:getUin()
  elseif map then
    self.define.isMyselfMap = AccountManager:getUin() == map.author_uin
  end
  local isDownload = "0"
  if worldInfo then
    isDownload = "1"
  else
    local state = map and GetMapDownloadBtnState(map) or nil
    if state then
      local status = state.isWaiting and 5 or state.buttontype
      if state and status ~= DOWNBTN_DOWNLOAD and status ~= DOWNBTN_CONTINUE_DOWNLOAD and status ~= DOWNBTN_PAUSE_DOWNLOAD then
        isDownload = "1"
      end
    end
  end
  if self.define.lastReportWorldID ~= self.define.reportWorldID then
    print("report view for ", self.define.reportWorldID)
    self:ReportOtherMapData("MINI_MAPINFO_NODOWMLOAD_TOP", "-", "view", {
      cid = tostring(self.define.reportWorldID),
      standby1 = isDownload
    })
    self:ReportOtherMapData("MINI_MAPINFO_NODOWMLOAD_TOP", "MapDetail", "view", {
      cid = tostring(self.define.reportWorldID)
    })
    self:ReportOtherMapData("MINI_MAPINFO_NODOWMLOAD_TOP", "MapReview", "view", {
      cid = tostring(self.define.reportWorldID)
    })
    self:ReportOtherMapData("MINI_MAPINFO_NODOWMLOAD_TOP", "Close", "view", {
      cid = tostring(self.define.reportWorldID)
    })
    self:RefreshMyDetailSendReport()
    self.define.lastReportWorldID = self.define.reportWorldID
  end
  local filterType = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList").model:GetMainFilterType()
  self.viewCardID = ""
  if filterType == "MY_ALL" then
    self.viewCardID = "MINI_MAPINFO_UPLOAD_DETAIL"
  else
    self.viewCardID = "MINI_MAPINFO_NODOWMLOAD_DETAIL"
  end
end

function MapDetailInfoCtrl:Reset()
  g_fromDetailInfoPanelHeadIcon = false
  self.view:CloseSettingOperatingUI()
  self.view:HideSettingOperatingUI()
  if GetInst("UIManager"):GetCtrl("MapDetailInfoData", uiCtrlOpenList) then
    GetInst("UIManager"):Close("MapDetailInfoData")
  end
  self:UnRegisterEvents()
end

function MapDetailInfoCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function MapDetailInfoCtrl:IntroduceBtn_OnClick(isnotClick)
  self:CopyMapNameBtn_OnClick()
end

function MapDetailInfoCtrl:DataBtn_OnClick()
  self.view:SwitchToTab(self.define.TAB_CLASSIFY.TAB_DATA)
  self.model:SetCurTapType(self.define.TAB_CLASSIFY.TAB_DATA)
  
  local function RespMapDataInfo(map, worldid)
    if map then
      GetInst("UIManager"):Open("MapDetailInfoData", map)
    end
  end
  
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldInfo = AccountManager:findWorldDesc(worldid)
  local owid = 0
  if worldInfo.realowneruin == worldInfo.owneruin then
    owid = worldInfo.worldid
  else
    owid = worldInfo.fromowid
  end
  GetInst("lobbyService"):ReqMapDataInfo(owid, RespMapDataInfo)
  self:StandReportMyMapViewEvent()
  self:mapDetailStandReportEvent("Statics", "click", {
    cid = tostring(self.define.reportWorldID)
  }, self.define.Report.Mine)
end

function MapDetailInfoCtrl:BackupBtn_OnClick()
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  self:ArchiveBackup()
end

function MapDetailInfoCtrl:OwCommentBoxMore_OnClick()
  self:RequestMoreComment()
end

function MapDetailInfoCtrl:OwCommentBox_OnMovieFinished()
  self:RequestMoreComment()
end

function MapDetailInfoCtrl:RequestMoreComment()
  if not getglobal("OwCommentBoxMore"):IsShown() then
    Log("RequestMoreComment 111")
    return
  end
  if getglobal("LoadLoopFrame"):IsShown() then
    Log("LoadLoopFrame IsShown 222")
    return
  end
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldDesc = AccountManager:findWorldDesc(worldid)
  if not worldDesc then
    return
  end
  local owid = 0
  if worldDesc.realowneruin == worldDesc.owneruin then
    owid = ArchiveWorldDesc.worldid
  else
    owid = ArchiveWorldDesc.fromowid
  end
  Log("LoadLoopFrame 333")
  RequestOwCommentList(owid)
end

function MapDetailInfoCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
  self:ReportWithMapId("MINI_MAPINFO_UPLOAD_TOP", "Close", "click")
  self:mapDetailStandReportEvent("Close", "click", {
    cid = tostring(self.define.reportWorldID)
  }, self.define.Report.Other)
  if self.model:GetCurTapType() == self.define.TAB_CLASSIFY.TAB_COMMENT then
    self:ReportOtherMapData("MINI_MAPINFO_NODOWMLOAD_REVIEW", "Close", "click", {
      cid = tostring(self.define.reportWorldID)
    })
  else
    if self.model:GetCurTapType() == self.define.TAB_CLASSIFY.TAB_INTRODUCE then
    else
    end
  end
end

function MapDetailInfoCtrl:CommentTemplateName_OnClick()
  self:ReportWithMapId("MINI_MAPINFO_UPLOAD_REVIEW", "CommentPoster", "click")
  self:ReportOtherMapData("MINI_MAPINFO_NODOWMLOAD_TOP", "CommentPoster", "click", {
    cid = tostring(self.define.reportWorldID)
  })
  if AccountManager:isFreeze() then
    ShowGameTips(GetS(762), 3)
    return
  end
  local uin = this:GetParentFrame():GetClientUserData(0)
  if uin == AccountManager:getUin() then
    ShowGameTips(GetS(775), 3)
    return
  end
  if BuddyManager:requestBuddyWatch(uin) then
    SearchWatchUin = uin
    HideMapDetailInfo()
  end
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
end

function MapDetailInfoCtrl:LikeBtn_OnClick()
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  local CurArchiveMap = self.model:GetCurArchiveMap()
  local isLike = 1
  if CurArchiveMap then
    if not self.model:GetLike() then
      if not self.model:GetDislike() then
        ReqAddLikeMap(CurArchiveMap)
      else
        ReqAddLikeMap(CurArchiveMap)
      end
    else
      ReqCancelLikeMap(CurArchiveMap)
      isLike = 2
    end
  else
    print("xqluo.MapDetailInfo.LikeBtn.CurArchiveMap = nil")
  end
  self:mapDetailStandReportEvent("Like", "click", {
    cid = tostring(self.define.reportWorldID),
    standby2 = isLike
  }, self.define.Report.Other)
end

function MapDetailInfoCtrl:DislikeBtn_OnClick()
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  local CurArchiveMap = self.model:GetCurArchiveMap()
  local isDislike = 1
  if CurArchiveMap then
    if not self.model:GetDislike() then
      if not self.model:GetLike() then
        ReqAddDislikeMap(CurArchiveMap)
      else
        ReqAddDislikeMap(CurArchiveMap)
      end
    else
      ReqCancelDislikeMap(CurArchiveMap)
      isDislike = 2
    end
  else
    print("xqluo.MapDetailInfo.DislikeBtn.CurArchiveMap = nil")
  end
  self:mapDetailStandReportEvent("Dislike", "click", {
    cid = tostring(self.define.reportWorldID),
    standby2 = isDislike
  }, self.define.Report.Other)
end

function MapDetailInfoCtrl:CommentBtn_OnClick()
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  self:mapDetailStandReportEvent("Comments", "click", {
    cid = tostring(self.define.reportWorldID)
  })
  if self.data.mapItemInfo.serverMapData then
    ShowMiniWorksMapDetail(self.data.mapItemInfo.serverMapData, nil, nil, {
      from = "comment",
      commentParam = {scrollTop = true}
    })
  end
end

function MapDetailInfoCtrl:UpdateArchiveInfoLickBtnState(isLick, isDislike, like_count, dislike_count)
  if isLick and not isDislike then
    if self.model:GetLike() then
      self.view:UpdateLickBtnState(false, isDislike, like_count, dislike_count)
      self.model:SetLike(false)
    else
      self.view:UpdateLickBtnState(true, isDislike, like_count, dislike_count)
      self.model:SetLike(true)
    end
  elseif not isLick and isDislike then
    if self.model:GetDislike() then
      self.view:UpdateLickBtnState(isLick, false, like_count, dislike_count)
      self.model:SetDislike(false)
    else
      self.view:UpdateLickBtnState(isLick, true, like_count, dislike_count)
      self.model:SetDislike(true)
    end
  end
end

function MapDetailInfoCtrl:AddLikeMap(like_count, dislike_count)
  self.view:AddLikeMap(like_count, dislike_count)
  self.model:SetLike(true)
  if self.model:GetDislike() then
    self.view:CancelDislikeMap(like_count, dislike_count)
    self.model:SetDislike(false)
  end
end

function MapDetailInfoCtrl:CancelLikeMap(like_count, dislike_count)
  self.view:CancelLikeMap(like_count, dislike_count)
  self.model:SetLike(false)
end

function MapDetailInfoCtrl:AddDislikeMap(like_count, dislike_count)
  self.view:AddDislikeMap(like_count, dislike_count)
  self.model:SetDislike(true)
  if self.model:GetLike() then
    self.view:CancelLikeMap(like_count, dislike_count)
    self.model:SetLike(false)
  end
end

function MapDetailInfoCtrl:CancelDislikeMap(like_count, dislike_count)
  self.view:CancelDislikeMap(like_count, dislike_count)
  self.model:SetDislike(false)
end

function MapDetailInfoCtrl:UpdataShareCountMap(share_count)
  self.view:UpdataShareCountMap(share_count)
end

function MapDetailInfoCtrl:InitArchiveInfoLikeBtnIconState(isLick, isDislike)
  self.view:InitArchiveInfoLikeBtnIconState(isLick, isDislike)
  self.model:SetLike(isLick)
  self.model:SetDislike(isDislike)
end

function MapDetailInfoCtrl:UpdateLikeState(isLick, isDislike)
  self.model:SetLike(isLick)
  self.model:SetDislike(isDislike)
end

function MapDetailInfoCtrl:LikeBtnClicked()
  if getglobal("MapDetailInfo"):IsShown() then
    if not self.model:GetLike() then
      if not self.model:GetDislike() then
        ReqAddLikeMap(CurArchiveMap)
      else
        ReqAddLikeMap(CurArchiveMap)
      end
    else
      ReqCancelLikeMap(CurArchiveMap)
    end
  end
end

function MapDetailInfoCtrl:DislikeBtnClicked()
  local CurArchiveMap = self.model:GetCurArchiveMap()
  local cid = CurArchiveMap and CurArchiveMap.owid and tostring(CurArchiveMap.owid) or 0
  if (getglobal("MiniWorksFrame"):IsShown() or getglobal("ArchiveInfoFrameEx"):IsShown()) and CurArchiveMap then
    if not self.model:GetDislike() then
      if not self.model:GetLike() then
        ReqAddDislikeMap(CurArchiveMap)
      else
        ReqAddDislikeMap(CurArchiveMap)
      end
    else
      ReqCancelDislikeMap(CurArchiveMap)
    end
  end
end

function MapDetailInfoCtrl:ShareBtn_OnClick()
  print("====MapDetailInfoCtrl:ShareBtn_OnClick====")
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  self:mapDetailStandReportEvent("MapShare", "click", {
    cid = tostring(self.define.reportWorldID)
  })
  
  local function share()
    Log("MiniWorksMapShare_CurrentUserUin\239\188\154" .. MiniWorksMapShare_CurrentUserUin)
    if AccountManager:getUin() == MiniWorksMapShare_CurrentUserUin then
      SetShareScene("map|1")
    else
      SetShareScene("map|2")
    end
    local worldDesc = AccountManager:findWorldDesc(MiniWorksMapShare_CurrentWid)
    if not MiniWorksMapShare_CurrentMap then
      MiniWorksMapShare_CurrentMap = mapservice.mapInfoCache[worldDesc.worldid]
    end
    local map = MiniWorksMapShare_CurrentMap
    if map == nil then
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
    SetMiniWorkShareFrame(map)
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

function MapDetailInfoCtrl:PluginBtn_OnClick()
  print("====MapDetailInfoCtrl:PluginBtn_OnClick====")
  local owid
  if self.data.mapItemInfo.localMapData and AccountManager:findWorldDesc(self.data.mapItemInfo.localMapData) then
    owid = self.data.mapItemInfo.localMapData
  elseif CurWorld and CurWorld.getOWID then
    owid = CurWorld:getOWID()
  end
  if owid then
    Log("EditMod " .. owid)
    self:mapDetailStandReportEvent("Plugin", "click", {cid = owid})
    if ModEditorMgr:ensureMapHasDefualtMod(owid) and (ClientCurGame and ClientCurGame:isInGame() or ModMgr:loadWorldMods(owid)) then
      Log("loadWorldMods ok")
      ClearSelectedMods()
      for i = 1, ModMgr:getMapModCount() do
        local moddesc = ModMgr:getMapModDescByIndex(i - 1)
        table.insert(MapLoadedMods, moddesc.uuid)
      end
      local uuid = ModMgr:getMapDefaultModUUID()
      Log("uuid = " .. uuid)
      local args = {
        editmode = 4,
        uuid = uuid,
        isMapMod = true,
        owid = owid
      }
      args.isnew = true
      args.enterType = 2
      args.userdata = owid
      args.callback = OnEditModFinish
      ModsLib_Open(args)
    end
  end
end

function MapDetailInfoCtrl:MapUploadValidCheck(worldDesc)
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return false
  end
  print("====MapDetailInfoCtrl:UploadBtn_OnClick====")
  local standby1 = 0
  local text = self.view:GetChild("Text", this)
  if text and text:GetText() == GetS(30005) then
    standby1 = 1
  end
  self:mapDetailStandReportEvent("Upload", "click", {
    cid = tostring(self.define.reportWorldID),
    standby1 = standby1
  }, self.define.Report.Mine)
  local archiveIndex = GetInst("lobbyDataManager"):GetCurSelectedArchiveIndex()
  if not archiveIndex then
    return false
  end
  if not worldDesc then
    return false
  end
  local env_ = get_game_env()
  if env_ < 10 and worldDesc.open == 1 and worldDesc.OpenSvr == 9 then
    ShowGameTips(GetS(10655), 3)
    return false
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
    print("=====do uncheck operator=======")
    MessageBox(5, GetS(10654))
    getglobal("MessageBoxFrame"):SetClientString("\230\146\164\233\148\128\229\174\161\230\160\184")
    return false
  end
  if ns_data.IsGameFunctionProhibited("m", 10577, 10578) then
    return false
  end
  Translate_ArchiveIndex = archiveIndex
  print("worlddesclang", worldDesc.worldid)
  if GetChannelConfig():getVersionParamInt("ShareExsitMod", 1) ~= 1 and worldDesc ~= nil and AccountManager:isExistMod(worldDesc.worldid) then
    ShowGameTips(GetS(3809), 3)
    return false
  end
  local owid = worldDesc.fromowid
  if owid == 0 then
    owid = worldDesc.worldid
  end
  local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(owid)
  if mapIsBreakLaw == 1 then
    ShowGameTips(GetS(25810), 3)
    return false
  elseif mapIsBreakLaw == 2 then
    ShowGameTips(GetS(3634), 3)
    return false
  end
  local mapAppealStatus = MapAppealStatus(owid)
  if mapAppealStatus == 2 then
    ShowGameTips(GetS(25814), 3)
    return false
  end
  return true
end

function MapDetailInfoCtrl:UploadBtn_OnClick()
  local worldDesc = AccountManager:findWorldDesc(self.data.mapItemInfo.localMapData)
  if not self:MapUploadValidCheck(worldDesc) then
    return
  end
  curShareMapInfo.worldid = 0
  curShareMapInfo.multilangname = ""
  curShareMapInfo.multilangdesc = ""
  if worldDesc then
    curShareMapInfo.worldid = worldDesc.worldid
    curShareMapInfo.multilangname = worldDesc.multilangname
    curShareMapInfo.multilangdesc = worldDesc.multilangdesc
  end
  if NewShareArchiveFrame then
    local worldId = 0
    if isEnableNewLobby() then
      worldId = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
    else
      local archiveData = GetOneArchiveData(archiveIndex)
      if archiveData then
        worldDesc = AccountManager:getMyWorldList():getWorldDesc(archiveData.index - 1)
        worldId = worldDesc and worldDesc.worldid or 0
      end
    end
    local param = {}
    param.shareType = 1
    param.worldId = worldId
    gCurrentSelectWorldId = worldId
    GetInst("UIManager"):Open("ShareArchive", param)
  else
    getglobal("ShareArchiveInfoFrame"):SetClientUserData(1, 2)
    getglobal("ShareArchiveInfoFrame"):Show()
  end
end

function MapDetailInfoCtrl:UseTempCreate_OnClick()
  print("MapDetailInfoCtrl:UseTempCreate_OnClick")
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worlddesc = AccountManager:getMyWorldList():findWorldDesc(worldid)
  if worlddesc then
    GetInst("TempMapInterface"):statisticsUseTempBegin(2, worlddesc.gwid, worlddesc.pwid, worlddesc.fromowid)
  end
  GetInst("TempMapInterface"):CheckAndCreateLogic(worldid)
end

function MapDetailInfoCtrl:PicMagnifierBtn_OnClick()
  print("=====MapDetailInfoCtrl:PicMagnifierBtn_OnClick====")
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  if self.isOtherOneCloudArchive or GetInst("CloudArchiveService"):IsMyCloudArchive(self.define.reportWorldID) then
    return
  end
  if self.data.mapItemInfo.serverMapData then
    ShowMiniWorksMapDetail(self.data.mapItemInfo.serverMapData)
    print("####Ping####: ShowMiniWorksMapDetail open MapDetail:", self.data.mapItemInfo.serverMapData.owid or 0)
  end
  self:mapDetailStandReportEvent("CheckMap", "click", {
    cid = tostring(self.define.reportWorldID)
  })
end

function MapDetailInfoCtrl:IntroduceSettingsBtn_OnClick()
  if not self.isReqMapInfoEnd and not IsStandAloneMode() then
    return
  end
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if IsStandAloneMode() then
    if worldInfo.iCloudArchive == 1 then
      ShowGameTips(GetS(25832))
      return
    end
    self.view:RefreshStandModeSetting()
  end
  local isDownloading = GetInst("CloudArchiveService"):CheckThisArchiveDownloading(worldid)
  if isDownloading then
    ShowGameTips(GetS(55529))
    return
  end
  self.view:RefreshSettingOperatingUI()
  self:mapDetailStandReportEvent("Setup", "click", {
    cid = tostring(self.define.reportWorldID)
  })
  self:CheckSettingBtnRefReport()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("MapDetailInfoCtrlSetting", {
      enableEscapeClose = true,
      onAccelKey_Escape = function()
        self:MaskBkg_OnClick()
        self.view:CloseSettingOperatingUI()
      end
    }, true, true)
  end
end

function MapDetailInfoCtrl:IntroduceStarGameBtn_OnClick(from)
  local text = getglobal("MapDetailInfoContentPanelIntroduceStarGameBtnName")
  local standby1Report
  if text then
    local str = text:GetText()
    local curTab = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):GetCurTab()
    if str == GetS(3767) then
      local owid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
      local worldInfo = AccountManager:findWorldDesc(owid)
      local num = {
        0,
        1,
        1
      }
      num[1] = isMapOwner(worldInfo)
      num[3] = getMapWorldType(worldInfo)
      standby1Report = table.concat(num, "")
      self:mapDetailStandReportEvent("SinglePlayer", "click", {
        cid = tostring(self.define.reportWorldID),
        standby1 = standby1Report,
        standby3 = curTab
      })
    elseif str == GetS(888) then
      isStartDownload = true
      self:mapDetailStandReportEvent("MapDownload", "click", {
        cid = tostring(self.define.reportWorldID),
        standby3 = curTab
      }, self.define.Report.Other)
    elseif str == GetS(55263) then
      GetInst("OverseaGuideMgr"):SetReportType(0)
      self:mapDetailStandReportEvent("Continue", "click", {
        cid = tostring(self.define.reportWorldID)
      }, self.define.Report.Other)
    end
  end
  local lobbyMapArchiveCtrl = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList")
  if lobbyMapArchiveCtrl and lobbyMapArchiveCtrl:IsPopularUIShow() then
    lobbyMapArchiveCtrl:ShowDownloadRedPoint()
    lobbyMapArchiveCtrl:HideNotDownloadIcon()
  end
  local userData = this:GetClientUserData(0)
  if userData == 2 then
    self:DownLoadMapArchive()
  elseif userData == 3 then
    local function checkUI()
      local owid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
      
      ReqMapInfo({owid}, function(maps)
        if maps and 0 < #maps then
          local map = maps[1]
          if HandleGmMapCommands(map) then
            return
          end
          local num = 0
          local archiveNum = 0
          local uin = AccountManager:getUin()
          if map.author_uin == uin then
            archiveNum = GetCreateArchiveNum()
            num = CreateArchiveMaxNum()
          else
            archiveNum = GetDownArchiveNum()
            num = DownArchiveMaxNum()
          end
          local btnstate = GetMapDownloadBtnState(map)
          if archiveNum >= num and btnstate.buttontype == DOWNBTN_DOWNLOAD then
            if map.author_uin == uin and CanShowNotEnoughArchiveWithOperate(function()
              checkUI(parentFrame)
            end) then
              return
            end
            MessageBox(4, GetS(10))
            return
          end
          DownloadMap(map)
          local curTab = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):GetCurTab()
          self:mapDetailStandReportEvent("MapDownload", "map_download", {
            cid = tostring(self.define.reportWorldID),
            standby3 = curTab
          }, self.define.Report.Other)
        else
          ShowGameTips(GetS(515), 3)
        end
      end, nil, nil, false, false, true)
    end
    
    checkUI()
  else
    if CreateMapGuideStep == 4 then
      CreateMapGuideStep = CreateMapGuideStep + 1
    end
    UIActorBodyManager:releaseAvatarIcon()
    TamedAnimal_RequestReview = -1
    if AccountManager:getMyWorldList():getNumWorld() == 0 then
      local ctrl = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList", "uiCtrlOpenList")
      if ctrl then
        ctrl:CreateWorldBtnClicked()
      end
      return
    end
    local worldId = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
    if worldId == 0 then
      ShowGameTips(GetS(13), 3)
      return
    end
    if worldId == ShareingMapIndex and GetClientInfo():isSharingOWorld() then
      ShowGameTips(GetS(14), 3)
      return
    end
    local worldInfo = AccountManager:findWorldDesc(worldId)
    if 4 <= worldInfo.openpushtype then
      ShowGameTips(GetS(15), 3)
      return
    end
    local checkwid = worldInfo.fromowid
    if checkwid == 0 then
      checkwid = worldInfo.worldid
    end
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(checkwid)
    if mapIsBreakLaw == 1 then
      ShowGameTips(GetS(10561), 3)
      return
    elseif mapIsBreakLaw == 2 then
      ShowGameTips(GetS(3632), 3)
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
      local lobbyCtrl = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList")
      EnterMainMenuInfo.EnterWorldId = lobbyCtrl:GetCurSelectId(worldInfo)
      EnterMainMenuInfo.MainFilter = lobbyCtrl:CurMainFilterType()
      EnterMainMenuInfo.SubFilter = lobbyCtrl:CurSubType()
      if from == "material" then
        EnterMainMenuInfo.NotRefreshSetting = true
        EnterMainMenuInfo.MaterialOpen = true
      end
      local card_id = EnterMainMenuInfo.MainFilter
      InsertStandReportGameOpenParamArg({
        standby1 = standby1Report,
        sceneid = self.define.Report.sID,
        cardid = card_id,
        compid = "SinglePlayer"
      })
      GetInst("ReportGameDataManager"):NewGameLoadParam(self.define.Report.sID, card_id, "SinglePlayer")
      if setReportParamsCache then
        setReportParamsCache(self.define.Report.sID, card_id, "SinglePlayer", g_stat_game_src.archive_save_to_single)
      end
      RequestEnterWorld(worldInfo.worldid, false, function(succeed)
        if succeed then
          if worldInfo then
            GetInst("lobbyDataManager"):AddLastEditTime(worldInfo.worldid, os.time())
          end
          EnterWorld_ExtraSet("", 1)
          HideLobby()
          ShowLoadingFrame()
          ns_ma.ma_play_map_set_enter({where = "single"})
          if 1 < worldInfo.realowneruin and worldInfo.owneruin ~= worldInfo.realowneruin then
            statisticsGameEvent(8007, "%d", worldInfo.worldType)
            statisticsGameEvent(8008, "%d", worldInfo.gameLabel)
            if AccountManager:findWorldDesc(worldInfo.worldid) and worldInfo.translate_supportlang > math.pow(2, worldInfo.translate_sourcelang) then
              statisticsGameEvent(62002, "%s", tostring(worldInfo.translate_currentlang), "%s", tostring(worldInfo.worldid), "%s", tostring(worldInfo.fromowid))
            end
          else
            statisticsGameEvent(8006, "%d", worldInfo.worldType)
          end
        end
      end)
    end
    
    if ns_LongTimeShareMap.warning(worldInfo.worldid) then
      Log("self map LongTimeShareMap need warning ")
      local SelectArchiveIndex = GetInst("lobbyDataManager"):GetCurSelectedArchiveIndex()
      MessageBox(21, GetS(9139), function(btn)
        if btn == "left" then
          Log("press left")
          RequestEnterWorld_callback()
        else
          Log("press right")
          local archiveData = GetOneArchiveData(SelectArchiveIndex)
          if archiveData == nil then
            return
          end
          local worldDesc = AccountManager:getMyWorldList():getWorldDesc(archiveData.index - 1)
          if GetChannelConfig():getVersionParamInt("ShareExsitMod", 1) ~= 1 and worldDesc ~= nil and AccountManager:isExistMod(worldDesc.worldid) then
            ShowGameTips(GetS(3809), 3)
            return
          end
          getglobal("ShareArchiveInfoFrame"):SetClientUserData(0, SelectArchiveIndex)
          getglobal("ShareArchiveInfoFrame"):SetClientUserData(1, 2)
          getglobal("ShareArchiveInfoFrame"):Show()
        end
      end)
    else
      RequestEnterWorld_callback()
    end
  end
end

function MapDetailInfoCtrl:IntroduceStarOnlineBtn_OnClick()
  print("===MapDetailInfoCtrl:IntroduceStarOnlineBtn_OnClick===")
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  local worldId = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldDesc = AccountManager:findWorldDesc(worldId)
  if worldDesc and worldDesc.openpushtype == 0 then
    local owid = worldId
    if worldDesc.realowneruin == worldDesc.owneruin then
      owid = worldDesc.worldid
    else
      owid = worldDesc.fromowid
    end
    local open = 1
    if mapservice.mapInfoCache and next(mapservice.mapInfoCache) then
      local map = mapservice.mapInfoCache[owid]
      open = map and map.open
    end
    if open ~= 1 and not GetInst("UploadMapMgr"):CheckIsMyMap(worldId) then
      local text = GetS(515)
      ShowGameTips(GetS(515), 3)
      return
    end
  end
  local curTab = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):GetCurTab()
  if IsArchiveMapCollaborationMode() then
    self:mapDetailStandReportEvent("FriendsPlay", "click", {
      cid = tostring(self.define.reportWorldID)
    })
  else
    self:mapDetailStandReportEvent("MultiplePlayer", "click", {
      cid = tostring(self.define.reportWorldID),
      standby3 = curTab
    })
  end
  if IsArchiveMapCollaborationMode() then
    if CollaborationModeIllegalReportTime and AccountManager:getSvrTime() < CollaborationModeIllegalReportTime then
      ShowGameTipsWithoutFilter(GetS(25824, os.date("%Y-%m-%d %H:%M", CollaborationModeIllegalReportTime)), 3)
      return
    end
    if ns_data.IsGameFunctionProhibited("cr", 25824, 25824) then
      return
    end
    if worldDesc == nil then
      return
    end
    if worldDesc.openpushtype == 3 and IsNewbieWorld(worldId) == false then
      if worldDesc.open == 0 then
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
    if worldDesc.openpushtype >= 4 then
      ShowGameTips(GetS(15), 3)
      return
    end
    if getglobal("PlayerExhibitionCenter"):IsShown() then
      PEC_SetJumpToFrameName("RoomFrame")
    end
    FastOnlineWID = gCreateRoomWorldID
    SetEnterMainMenuBy("standalone")
    EnterMainMenuInfo.FromEndGame = true
    local lobbyCtrl = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList")
    EnterMainMenuInfo.MainFilter = lobbyCtrl:CurMainFilterType()
    EnterMainMenuInfo.SubFilter = lobbyCtrl:CurSubType()
    EnterMainMenuInfo.EnterWorldId = lobbyCtrl:GetCurSelectId(worldDesc)
    
    local function callback(flag, data)
      if flag == "right" then
        standReportEvent(self.define.Report.sID, "MINI_MAPINFO_FRIENDSPLAY_1", "ConfirmButton", "click", {
          cid = tostring(self.define.reportWorldID)
        })
        if getglobal("LoadLoopFrame"):IsShown() then
          return
        end
        if AccountManager:loginRoomServer(false) then
          ShowLoadLoopFrame(true, "file:MapDetailInfoCtrl -- func:IntroduceStarOnlineBtn_OnClick")
          IsLanRoom = false
          IsCreatingColloborationModeRoom = true
          OpenRoom()
        else
        end
      elseif flag == "left" then
        standReportEvent(self.define.Report.sID, "MINI_MAPINFO_FRIENDSPLAY_1", "Cancel", "click", {
          cid = tostring(self.define.reportWorldID)
        })
      end
    end
    
    MessageBox(31, GetS(25821), callback, nil)
    standReportEvent(self.define.Report.sID, "MINI_MAPINFO_FRIENDSPLAY_1", "-", "view", {
      cid = tostring(self.define.reportWorldID)
    })
    standReportEvent(self.define.Report.sID, "MINI_MAPINFO_FRIENDSPLAY_1", "ConfirmButton", "view", {
      cid = tostring(self.define.reportWorldID)
    })
    standReportEvent(self.define.Report.sID, "MINI_MAPINFO_FRIENDSPLAY_1", "Cancel", "view", {
      cid = tostring(self.define.reportWorldID)
    })
  else
    if ns_data.IsGameFunctionProhibited("r", 10572, 10592) then
      return
    end
    local worlddesc = worldDesc
    SetEnterMainMenuBy("standalone")
    EnterMainMenuInfo.FromEndGame = true
    EnterMainMenuInfo.LobbyOnline = true
    local lobbyCtrl = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList")
    EnterMainMenuInfo.MainFilter = lobbyCtrl:CurMainFilterType()
    EnterMainMenuInfo.SubFilter = lobbyCtrl:CurSubType()
    EnterMainMenuInfo.EnterWorldId = lobbyCtrl:GetCurSelectId(worlddesc)
    if not worlddesc then
      print("============worlddesc is nil ==============")
      local data = mapservice.mapInfoCache[worldId]
      local gameLabel
      if data then
        gameLabel = data.label or 0
        if gameLabel == 0 then
          gameLabel = GetLabel2Owtype(data.worldtype)
        end
      end
      if IsCreateCloudRoom(gameLabel) then
        self:OpenCreateRoom(worldId, data)
      end
      return
    end
    local verifyId = worlddesc.fromowid
    if not verifyId or verifyId == 0 then
      verifyId = worlddesc.worldid
    end
    if worlddesc.openpushtype == 3 and IsNewbieWorld(worlddesc.worldid) == false then
      if worlddesc.open == 0 then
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
    if worlddesc.openpushtype >= 4 then
      ShowGameTips(GetS(15), 3)
      return
    end
    local isDown = IsDownloadMap(worlddesc)
    if setReportParamsCache then
      setReportParamsCache(self.define.Report.sID, EnterMainMenuInfo.MainFilter, "MultiplePlayer", g_stat_game_src.archive_save_to_single)
    end
    CurArchiveMap = nil
    SetIsLobbyEnter(true)
    local tempOwid
    if 0 < worlddesc.fromowid then
      tempOwid = worlddesc.fromowid
    else
      tempOwid = worlddesc.worldid
    end
    self:OpenCreateRoom(tempOwid)
  end
end

function MapDetailInfoCtrl:SettingItemBtn_OnClick()
  local clientId = this:GetClientUserData(0)
  if IsStandAloneMode() and clientId ~= self.define.SettingContentEvent.DELETE then
    ShowGameTips(GetS(25832), 3)
    return
  end
  self.view:RefreshSelectedStatusForSettingCell(this)
  print("===MapDetailInfoCtrl:SettingItemBtn_OnClick clientId:===", clientId)
  local reportFlag = self.define.Report.Together
  if clientId == self.define.SettingContentEvent.BACKUP_RECOVER or clientId == self.define.SettingContentEvent.VIDEO_EXPORT then
    self:ArchiveBackup()
  elseif clientId == self.define.SettingContentEvent.MATERIAL then
    self:MaterialMapArchive()
  elseif clientId == self.define.SettingContentEvent.DELETE then
    self:DeleteMapArchive()
  elseif clientId == self.define.SettingContentEvent.EDIT_MODE_START then
    reportFlag = self.define.Report.Mine
    self:EditModeOpenForArchive()
  elseif clientId == self.define.SettingContentEvent.CANCEL_UPLOAD then
    reportFlag = self.define.Report.Mine
    self:CancelUpload()
  elseif clientId == self.define.SettingContentEvent.ClOUD_ARCHIVE_DELETE then
    reportFlag = self.define.Report.Mine
    self:DeleteCloudArchive()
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
    self:UnReviewMapArchive()
  elseif clientId == self.define.SettingContentEvent.UNCOLLECT then
    self:UnCollectMapArchive()
  elseif clientId == self.define.SettingContentEvent.ResourceCenter then
    self:ResourceCenterEnter()
  elseif clientId == self.define.SettingContentEvent.Template then
    self:UseTempCreate_OnClick()
  elseif clientId == self.define.SettingContentEvent.ChangeSceneEditor then
    local messageBoxFrameMgr = GetInst("MessageBoxFrameMgr")
    local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
    
    local function messageCallback(messageRet)
      if messageRet == "left" then
        local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
        if worldid then
          if HasTodayBackupInfo(worldid) then
            AccountManager:ChangeWorldToEditorSceneWorld(worldid)
            GetInst("Triggers2BlocksMgr"):Convert(worldid)
            ShowGameTips(GetS(300369))
            GetInst("UGCCommon"):UGCStandReportEvent("1501", "MINI_ADVANCEDMODE_SWITCH", "SwitchSuccess", "view")
          else
            ShowGameTips(GetS(300383))
            GetInst("UGCCommon"):UGCStandReportEvent("1501", "MINI_ADVANCEDMODE_SWITCH", "Switchfail", "view")
          end
        end
      end
    end
    
    MessageBox(77, GetS(300364), messageCallback)
    GetInst("UGCCommon"):UGCStandReportEvent("1501", "MINI_ADVANCEDMODE_SWITCH", "", "view")
  else
    print("=====occurs error clientId:=======", tostring(clientId))
  end
  if self.define.Report.SetBtnList[clientId] then
    self:mapDetailStandReportEvent(self.define.Report.SetBtnList[clientId], "click", {
      cid = tostring(self.define.reportWorldID)
    }, reportFlag)
  end
  self.view:ClearSelectedStatusForSettingCell()
end

function MapDetailInfoCtrl:ArchiveBackup()
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if not worldInfo or worldInfo and worldInfo.openpushtype >= 4 then
    ShowGameTips(GetS(15), 3)
    return
  end
  local isMy, data = GetInst("CloudArchiveService"):IsMyCloudArchive(worldid)
  if isMy then
    ShowWorldBackupFrame(worldid)
  elseif worldInfo.worldtype == 9 and GetRecordPkgManager():canRecordVideo() then
    if worldInfo.openpushtype == 3 then
      DownLoadWorld(worldInfo, -1)
      return
    end
    VideoWorldDesc = worldInfo
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_common"
    })
    if GetInst("MiniUIManager"):GetCtrl("VideoConversionFrame") then
      local ctrl = GetInst("MiniUIManager"):GetCtrl("VideoConversionFrame")
      ctrl:OnShow(worldInfo)
    else
      GetInst("MiniUIManager"):OpenUI("VideoConversionFrame", "miniui/miniworld/ugc_replayTheaterFrame", "VideoConversionFrameAutoGen")
      local ctrl = GetInst("MiniUIManager"):GetCtrl("VideoConversionFrame")
      ctrl:OnShow(worldInfo)
    end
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

function MapDetailInfoCtrl:CancelUpload()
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

function MapDetailInfoCtrl:EditModeOpenForArchive()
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

function MapDetailInfoCtrl:DoDeleteCurMapArchive(callback)
  if GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):isHistroyList() then
    local ccworldInfo = AccountManager:findWorldDesc(worldid)
    if ccworldInfo then
      GetInst("lobbyService"):ReqDeleteHistory(ccworldInfo.fromowid, callback)
    else
      GetInst("lobbyService"):ReqDeleteHistory(worldid, callback)
    end
  end
end

function MapDetailInfoCtrl:DeleteMapArchive()
  if not CanUseNet() then
    return
  end
  local MessageBoxFrame = getglobal("MessageBoxFrame")
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldInfo = AccountManager:findWorldDesc(worldid)
  
  local function messageCallback(messageRet)
    if messageRet == "left" then
      self:DoDeleteCurMapArchive(function(ret)
        if ret == 0 then
          GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):refreshAfterHistoryDelete()
        end
      end)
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

function MapDetailInfoCtrl:MaterialMapArchive()
  if IsStandAloneMode() then
    return
  end
  AccountManager:setNoviceGuideState("guidematmod", true)
  getglobal("ArchiveInfoFrameEditMaterialBtnGuide"):Hide()
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  MapMaterialFrame_BeginEdit(worldid)
end

function MapDetailInfoCtrl:ResourceCenterEnter()
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if not worldInfo or worldInfo and worldInfo.openpushtype >= 4 then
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

function MapDetailInfoCtrl:UpdateMapArchive()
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
  print("worlddesclang", worldDesc.worldid)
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
    print("ArchiveUpdate:multilangname = ", curShareMapInfo.multilangname)
    print("ArchiveUpdate:multilangdesc = ", curShareMapInfo.multilangdesc)
  end
  getglobal("ShareArchiveInfoFrame"):SetClientUserData(1, 2)
  getglobal("ShareArchiveInfoFrame"):Show()
end

function MapDetailInfoCtrl:UnReviewMapArchive()
  print("====MapDetailInfoCtrl:UnReviewMapArchive====")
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
    print("=====do uncheck operator=======")
    MessageBox(5, GetS(10654))
    getglobal("MessageBoxFrame"):SetClientString("\230\146\164\233\148\128\229\174\161\230\160\184")
    return
  end
end

function MapDetailInfoCtrl:UnCollectMapArchive()
  print("====MapDetailInfoCtrl:UnCollectMapArchive====")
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

function MapDetailInfoCtrl:reFreshUploadAndDownloadProgress(owid)
  self.view:reFreshUploadAndDownloadProgress(owid)
end

function MapDetailInfoCtrl:reFreshUploadBtnStatus(text)
  self.view:reFreshUploadBtnStatus(text)
end

function MapDetailInfoCtrl:DownLoadMapArchive()
  local MessageBoxFrame = getglobal("MessageBoxFrame")
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if worldInfo == nil then
    return
  end
  DownLoadWorld(worldInfo, -1)
end

function MapDetailInfoCtrl:MaskBkg_OnClick()
  print("===MapDetailInfoCtrl:MaskBkg_OnClick===")
  self.view:CloseSettingOperatingUI()
end

function MapDetailInfoCtrl:StatusTextBtn_Click()
  print("=====MapDetailInfoCtrl:StatusTextBtn_Click=====")
  if self.view.BackUpInstructionUI:IsShown() then
    self.view.BackUpInstructionUI:Hide()
    self.view.SettingMaskBkg:Hide()
  else
    self.view.BackUpInstructionUI:Show()
    self.view.SettingMaskBkg:Show()
  end
  local mapArchiveStatus = GetInst("lobbyDataManager"):GetMapArchiveStatus()
  self:mapDetailStandReportEvent("MapStatus", "click", {
    cid = tostring(self.define.reportWorldID),
    standby1 = mapArchiveStatus and mapArchiveStatus.enum
  })
end

function MapDetailInfoCtrl:IntroducePauseDownLoadBtn_OnClick()
  print("======MapDetailInfoCtrl:IntroducePauseDownLoadBtn_OnClick======")
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldInfo = AccountManager:findWorldDesc(worldid)
  local clientId = this:GetClientUserData(0)
  if worldInfo == nil and clientId == 1 then
    local maps = mapservice.mapInfoCache
    local map = maps[owid]
    if not map then
      return
    end
    StopDownloadMap(map)
  else
    AccountManager:pauseDownloadWorld(worldid)
    IsNeedReset = false
    self.view.ResumDownLoadBtn:Show()
    self.view.StartGameBtn:Hide()
  end
  local curTab = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):GetCurTab()
  self:mapDetailStandReportEvent("MapDownload", "map_pause", {
    cid = tostring(self.define.reportWorldID),
    standby3 = curTab
  }, self.define.Report.Other)
end

function MapDetailInfoCtrl:IntroduceResumDownLoadBtn_OnClick()
  print("======MapDetailInfoCtrl:IntroduceResumDownLoadBtn_OnClick======")
  self:DownLoadMapArchive()
  local curTab = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):GetCurTab()
  self:mapDetailStandReportEvent("MapDownload", "map_continue", {
    cid = tostring(self.define.reportWorldID),
    standby3 = curTab
  }, self.define.Report.Other)
end

function MapDetailInfoCtrl:CommentHeadBtn_OnClick()
  local uin = this:GetParentFrame():GetClientUserData(0)
  OpenNewPlayerCenter(uin)
end

function MapDetailInfoCtrl:HeadBtn_OnClick()
  print("=====MapDetailInfoCtrl:HeadBtn_OnClick=====")
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  if self.data.mapItemInfo then
    local uin = 0
    local info = self.data.mapItemInfo
    local desc = AccountManager:findWorldDesc(info.localMapData)
    if desc then
      uin = desc.realowneruin
    elseif info.serverMapData then
      uin = info.serverMapData.author_uin
    else
      local roomData = GetInst("CloudArchiveService"):GetOtherPlayerArchiveDataByWid(info.localMapData, nil, true)
      if roomData then
        uin = getRoomUinAndRoomID(roomData._k_)
      end
    end
    if uin and 0 < uin then
      g_fromDetailInfoPanelHeadIcon = true
      OpenNewPlayerCenter(uin)
      SearchWatchUin = uin
    end
  end
  self:mapDetailStandReportEvent("PersonInformation", "click", {
    cid = tostring(self.define.reportWorldID)
  })
end

function MapDetailInfoCtrl:IntroduceRecordEditBtn_OnClick()
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  self:mapDetailStandReportEvent("EditVideo", "click", {
    cid = tostring(self.define.reportWorldID)
  })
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

function MapDetailInfoCtrl:IntroduceRecordPlayBtn_OnClick()
  self:PlayVideo()
  self:mapDetailStandReportEvent("PlayVideo", "click", {
    cid = tostring(self.define.reportWorldID)
  })
end

function MapDetailInfoCtrl:PlayVideo()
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
      getglobal("MessageBoxFrame"):SetClientUserData(0, SelectArchiveIndex)
      getglobal("MessageBoxFrame"):SetClientString("\229\136\135\230\141\162\229\184\144\229\143\183\229\136\134\228\186\171\228\184\139\232\189\189\229\156\176\229\155\190")
      return
    end
  end
  RequestEnterWorld(worldInfo.worldid, false, function(succeed)
    if succeed then
      GetRecordPkgManager():setEdit(false)
      ShowLoadingFrame()
      HideLobby()
    end
  end)
end

function MapDetailInfoCtrl:CommentPrizeBtn_OnClick()
  MiniWorksCommentPrizeBtn_OnClick()
  self:ReportWithMapId("MINI_MAPINFO_UPLOAD_REVIEW", "Like", "click")
  self:ReportOtherMapData("MINI_MAPINFO_NODOWMLOAD_REVIEW", "Like", "click", {
    cid = tostring(self.define.reportWorldID)
  })
end

function MapDetailInfoCtrl:CommentTreadBtn_OnClick()
  MiniWorksCommentTreadBtn_OnClick()
  self:ReportWithMapId("MINI_MAPINFO_UPLOAD_REVIEW", "Dislike", "click")
  self:ReportOtherMapData("MINI_MAPINFO_NODOWMLOAD_REVIEW", "Dislike", "click", {
    cid = tostring(self.define.reportWorldID)
  })
end

function MapDetailInfoCtrl:CommentTemplate_OnClick()
  if getglobal("MiniWorksMapCommentBoxCommentFunc"):IsShown() then
    getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
    return
  end
  MNGF_CommentTemplate_OnClick()
  self:ReportWithMapId("MINI_MAPINFO_UPLOAD_REVIEW", "Report", "view")
  self:ReportWithMapId("MINI_MAPINFO_UPLOAD_REVIEW", "Copy", "view")
  self:ReportOtherMapData("MINI_MAPINFO_NODOWMLOAD_REVIEW", "Report", "view", {
    cid = tostring(self.define.reportWorldID)
  })
  self:ReportOtherMapData("MINI_MAPINFO_NODOWMLOAD_REVIEW", "Copy", "view", {
    cid = tostring(self.define.reportWorldID)
  })
end

function MapDetailInfoCtrl:UpdateTabContent(...)
  self.view:UpdateTabContent(...)
  self:RefreshMyDetailSendReport()
end

function MapDetailInfoCtrl:viewIsShown(uiName)
  local ui = getglobal(uiName)
  if ui and ui:IsShown() then
    return true
  end
  return false
end

function MapDetailInfoCtrl:RefreshMyDetailSendReport(refreshData)
  local curTabType = self.model:GetCurTapType()
  if curTabType ~= self.define.TAB_CLASSIFY.TAB_INTRODUCE then
  end
  local lobbyDataManager = GetInst("lobbyDataManager")
  local refreshData = self.data.mapItemInfo
  local serverMapInfo = refreshData.serverMapData
  local worldid = tostring(self.define.reportWorldID)
  local mapInfoId = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldInfo = AccountManager:findWorldDesc(mapInfoId)
  if IsGuideMap(worldid) then
    worldid = tostring(GetOverseaGuideMapId())
  end
  if self.define.isMyselfMap and worldInfo then
    local ban = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList").model:IsAbnormalMap(worldInfo)
    if not ban and worldInfo.open ~= 2 then
      self:mapDetailStandReportEvent("-", "view", {cid = worldid, standby1 = 1})
    else
      self:mapDetailStandReportEvent("-", "view", {cid = worldid, standby1 = 0})
    end
  else
    self:mapDetailStandReportEvent("-", "view", {cid = worldid})
  end
  self:mapDetailStandReportEvent("PersonInformation", "view", {cid = worldid})
  if self:viewIsShown("MapDetailInfoContentPanelIntroduceStatusText2") then
    local mapArchiveStatus = GetInst("lobbyDataManager"):GetMapArchiveStatus()
    self:mapDetailStandReportEvent("MapStatus", "view", {
      cid = worldid,
      standby1 = mapArchiveStatus and mapArchiveStatus.enum
    })
  end
  if self:viewIsShown("MapDetailInfoContentPanelIntroducePicMagnifier") then
    self:mapDetailStandReportEvent("CheckMap", "view", {cid = worldid})
  end
  if self:viewIsShown("MapDetailInfoContentPanelIntroducePluginBtn") then
    self:mapDetailStandReportEvent("Plugin", "view", {cid = worldid})
  end
  if self:viewIsShown("MapDetailInfoContentPanelIntroduceShareBtn") then
    self:mapDetailStandReportEvent("MapShare", "view", {cid = worldid})
  end
  self:mapDetailStandReportEvent("Setup", "view", {cid = worldid})
  if self:viewIsShown("MapDetailInfoContentPanelIntroduceUploadBtn") then
    local standby1 = 0
    local text = getglobal("MapDetailInfoContentPanelIntroduceUploadBtnText")
    if text and text:GetText() == GetS(30005) then
      standby1 = 1
    end
    self:mapDetailStandReportEvent("Upload", "view", {cid = worldid, standby1 = standby1}, self.define.Report.Mine)
  end
  if self:viewIsShown("MapDetailInfoContentPanelIntroduceCommentBtn") then
    self:mapDetailStandReportEvent("Comments", "view", {cid = worldid})
  end
  if self.viewIsShown("MapDetailInfoContentPanelIntroduceShareBtn") then
    self:mapDetailStandReportEvent("Share", "view", {cid = worldid})
  end
  if self.viewIsShown("MapDetailInfoContentPanelIntroduceLikeBtn") then
    self:mapDetailStandReportEvent("Like", "view", {cid = worldid})
  end
  if self.viewIsShown("MapDetailInfoContentPanelIntroduceDislikeBtn") then
    self:mapDetailStandReportEvent("Dislike", "view", {cid = worldid})
  end
  if self.viewIsShown("MapDetailInfoContentPanelIntroduceSelectLangBtn") then
    self:mapDetailStandReportEvent("Language", "view", {cid = worldid})
  end
  local curTab = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):GetCurTab()
  if self:viewIsShown("MapDetailInfoContentPanelIntroduceStarGameBtn") then
    local text = getglobal("MapDetailInfoContentPanelIntroduceStarGameBtnName")
    if text then
      local str = text:GetText()
      if str == GetS(3767) then
        local num = {
          0,
          1,
          1
        }
        if worldInfo and worldInfo.realowneruin == AccountManager:getUin() then
          num[1] = 1
        else
          num[1] = 2
        end
        if worldInfo then
          num[3] = worldInfo.worldtype or worldInfo.gameLabel or 0
        else
          local data = mapservice.mapInfoCache[mapInfoId]
          if data then
            num[3] = data.worldtype or data.label or 0
          end
        end
        self:mapDetailStandReportEvent("SinglePlayer", "view", {
          cid = worldid,
          standby1 = table.concat(num, ""),
          standby3 = curTab
        })
      elseif str == GetS(888) then
        self:mapDetailStandReportEvent("MapDownload", "view", {cid = worldid, standby3 = curTab}, self.define.Report.Other)
      end
    end
  end
  if IsArchiveMapCollaborationMode() then
    self:mapDetailStandReportEvent("FriendsPlay", "view", {cid = worldid}, self.define.Report.Mine)
  else
    self:mapDetailStandReportEvent("MultiplePlayer", "view", {cid = worldid, standby3 = curTab})
  end
  if self:viewIsShown("MapDetailInfoContentPanelIntroduceEditVideoBtn") then
    local text = getglobal("MapDetailInfoContentPanelIntroduceEditVideoBtnName")
    if text and text:GetText() == GetS(7517) then
      self:mapDetailStandReportEvent("EditVideo", "view", {cid = worldid})
    end
  end
  if self:viewIsShown("MapDetailInfoContentPanelIntroducePlayVideoBtn") then
    local text = getglobal("MapDetailInfoContentPanelIntroducePlayVideoBtnName")
    if text and text:GetText() == GetS(7518) then
      self:mapDetailStandReportEvent("PlayVideo", "view", {cid = worldid})
    end
  end
end

function MapDetailInfoCtrl:CheckSettingBtnRefReport()
  local settingUiIsShow = self:viewIsShown("MapDetailInfoContentPanelIntroduceSettingOperatingUI")
  if settingUiIsShow then
    local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
    local SettingOperatingUIContent = getglobal("MapDetailInfoContentPanelIntroduceSettingOperatingUIContent")
    for index = 1, 6 do
      local ItemUI = self.view:GetChild("Item" .. index, SettingOperatingUIContent)
      local clientId = ItemUI:GetClientUserData(0)
      if ItemUI and ItemUI:IsShown() and self.define.Report.SetBtnList[clientId] then
        self:mapDetailStandReportEvent(self.define.Report.SetBtnList[clientId], "view", {cid = worldid})
      end
    end
  end
end

function MapDetailInfoCtrl:mapDetailStandReportEvent(oid, event, extra, reportFlag)
  if GetClientInfo():GetAppId() == 999 then
    local extraStr = extra
    if type(extra) == "table" then
      extraStr = TableToStr(extra)
    end
    print("my_print:report:", oid, event, extraStr, reportFlag)
  end
  reportFlag = reportFlag or self.define.Report.Flag.Together
  if self.define.isMyselfMap then
    if reportFlag == self.define.Report.Flag.Mine or reportFlag == self.define.Report.Flag.Together then
      standReportEvent(self.define.Report.sID, self.define.Report.MapDetail.MyCId, oid, event, extra)
    end
  elseif reportFlag == self.define.Report.Flag.Other or reportFlag == self.define.Report.Flag.Together then
    standReportEvent(self.define.Report.sID, self.define.Report.MapDetail.OtherCId, oid, event, extra)
  end
end

function MapDetailInfoCtrl:ReportOtherMapData(cid, oid, event, extra)
  if not self.define.isMyselfMap then
    standReportEvent(self.define.Report.sID, cid, oid, event, extra)
  end
end

local ReportEventTbl = {
  common = {
    MapData = "MapDetailInfoContentPanelDataBtn",
    MapReview = "MapDetailInfoContentPanelCommentBtn",
    Close = "MapDetailInfoContentPanelCloseBtn"
  }
}

function MapDetailInfoCtrl:StandReportMyMapViewEvent(t_CommentList)
  if not self:isMyselfMap() then
    return
  end
  for reportKey, viewName in pairs(ReportEventTbl.common) do
    if IsUIFrameShown(viewName) then
      self:ReportWithMapId("MINI_MAPINFO_UPLOAD_TOP", reportKey, "view")
    end
  end
  if self.model:GetCurTapType() == self.define.TAB_CLASSIFY.TAB_DATA then
    self:ReportWithMapId("MINI_MAPINFO_UPLOAD_DATA", "-", "view")
  elseif self.model:GetCurTapType() == self.define.TAB_CLASSIFY.TAB_COMMENT then
    self:ReportWithMapId("MINI_MAPINFO_UPLOAD_REVIEW", "-", "view")
    if t_CommentList and 0 < #t_CommentList then
      self:ReportWithMapId("MINI_MAPINFO_UPLOAD_REVIEW", "CommentPoster", "view")
      self:ReportWithMapId("MINI_MAPINFO_UPLOAD_REVIEW", "Like", "view")
      self:ReportWithMapId("MINI_MAPINFO_UPLOAD_REVIEW", "Dislike", "view")
    end
  else
    self:ReportWithMapId("MINI_MAPINFO_UPLOAD_TOP", "MapDetail", "view")
  end
end

function MapDetailInfoCtrl:ReportWithMapId(cID, oID, event)
  if self:isMyselfMap() then
    standReportEvent(4, cID, oID, event, {
      cid = self.model:GetCurMapId()
    })
  end
end

function MapDetailInfoCtrl:isMyselfMap()
  return self.define.isMyselfMap
end

function MapDetailInfoCtrl:CopyMapNameBtn_OnClick()
  local txt_ = ""
  local curArchiveMap = self.model:GetCurArchiveMap()
  if curArchiveMap and (curArchiveMap.room_name or curArchiveMap.name) then
    txt_ = curArchiveMap.room_name and curArchiveMap.room_name or curArchiveMap.name
  end
  GetClientInfo():clickCopy(txt_)
  ShowGameTipsWithoutFilter(txt_ .. " " .. GetS(739), 3)
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "PlayerCenterCopyUinBtn")
end

function MapDetailInfoCtrl:RefreshCommentCount(count)
  self.view:RefreshCommentCount(count)
end

function MapDetailInfoCtrl:HideCommentBtn()
  self.view:ShowCommentBtn(false)
end

function MapDetailInfoCtrl:ReqCommentInfo(owid)
  self.view:ReqCommentInfo(owid)
end

function MapDetailInfoCtrl:RefreshMapPic(thumbnail)
  self.view:RefreshMapPic(thumbnail)
end

function IsCreateCloudRoom(gameLabel)
  if GetCreateCloudRoomABTest() and IsCreateCloudRoomLabel(gameLabel) then
    return true
  end
  return false
end

function IsCreateCloudRoomLabel(gameLabel)
  if not gameLabel then
    return false
  end
  local labelList = ns_version.createCloudRoomLabel
  labelList = labelList or {
    4,
    6,
    7,
    8
  }
  for i = 1, #labelList do
    if labelList[i] == gameLabel then
      return true
    end
  end
  return false
end

function MapDetailInfoCtrl:OpenCreateRoom(tempOwid, tempMapInfo)
  SetCreateRoomEntrace(1)
  if GetIsOpeningRoom() then
    SetIsOpeningRoom(false)
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_comp",
    "miniui/miniworld/common"
  })
  GetInst("MiniUIManager"):OpenUI("NewCreateRoom", "miniui/miniworld/createRoom", "NewCreateRoomAutoGen", {
    owid = tempOwid,
    sceneid = 1303,
    mapInfo = tempMapInfo
  })
  if RoomManager.setCreateRoomPathType then
    RoomManager:setCreateRoomPathType(1)
  end
end

function MapDetailInfoCtrl:TranslateBtn_OnClick(...)
  self:mapDetailStandReportEvent("Translate", "click", {
    cid = tostring(self.define.reportWorldID)
  })
  local worldId = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local worldDesc = AccountManager:findWorldDesc(worldId)
  if not worldDesc then
    print("============worlddesc is nil ==============")
    return
  end
  ArchiveWorldDesc = worldDesc
  ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
  if ArchiveWorldDesc then
    local WORLD = AccountManager:getWorldSupportLang(ArchiveWorldDesc.worldid)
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

function MapDetailInfoCtrl:SelectLangBtn_OnClick()
  getglobal("SelectMapLangFrame"):Show()
  self:mapDetailStandReportEvent("Language", "click", {
    cid = tostring(self.define.reportWorldID)
  })
end

local isStartDownload = false

function GetIsStartDownload()
  return isStartDownload
end

function SetIsStartDownload(isDownload)
  isStartDownload = isDownload
end

function MapDetailInfoCtrl:CloudArchiveUpload_OnClick()
  DebugCloudArchiveLog("CloudArchiveUpload_OnClick")
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832))
    return
  end
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  DebugCloudArchiveLog("CloudArchiveUpload_OnClick GetCurSelectedArchiveData =", worldid)
  local isMine = GetInst("CloudArchiveService"):GetMyCloudArchiveInfo(worldid)
  local copyIsUploading, copyid = GetInst("CloudArchiveService"):CheckThisMapHasUploadingCopy(worldid)
  local mapStatus
  local copyUploadInProcess = GetInst("CloudArchiveService"):IsMapInUploadProcess(copyid)
  DebugCloudArchiveLog("CloudArchiveUpload_OnClick GetUploadStatus", copyid, copyIsUploading, copyUploadInProcess)
  if copyIsUploading then
    if copyUploadInProcess then
      AccountManager:requestAbortOpenWorld(copyid)
      GetInst("CloudArchiveService"):RemoveUploadArchiveRecord(copyid)
      ShowGameTips(GetS(55258))
      self.view:refreshCloudArchiveUploadAndDownloadProgress(worldid)
      GetInst("CloudArchiveService"):DeleteLocalArchive(copyid)
      DebugCloudArchiveLog("CloudArchiveUpload_OnClick did CancelUpload copy Map and refresh progress view", worldid)
    else
      local deleteStartOK = GetInst("CloudArchiveService"):DeleteMyCloudArchive(copyid, function()
        local viewCtrl = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList")
        if viewCtrl and viewCtrl.view.root:IsShown() then
          viewCtrl:refreshAfterHistoryDelete()
        end
        GetInst("CloudArchiveService"):RemoveUploadArchiveRecord(copyid)
      end)
      if not deleteStartOK then
        DebugCloudArchiveLog("\228\186\145\229\173\152\230\161\163\230\136\191\233\151\180\229\136\155\229\187\186\229\141\161\228\189\143,\228\184\187\229\138\168\229\188\128\229\167\139\229\155\158\230\187\154\230\147\141\228\189\156")
        if AccountManager:requestOpenOWorld(copyid, 0) then
          ShowGameTips(GetS(515), 3)
          ShareArchive_MapUploadFailed()
          DebugCloudArchiveLog("\228\186\145\229\173\152\230\161\163\230\136\191\233\151\180\229\136\155\229\187\186\229\164\177\232\180\165,\229\136\160\233\153\164\229\156\176\229\155\190\230\156\141\229\156\176\229\155\190\230\136\144\229\138\159")
        end
        GetInst("CloudArchiveService"):DeleteLocalArchive(copyid, function()
          DebugCloudArchiveLog("\228\186\145\229\173\152\230\161\163\230\136\191\233\151\180\229\136\155\229\187\186\229\164\177\232\180\165,\229\136\160\233\153\164\230\156\172\229\156\176\230\149\176\230\141\174\229\174\140\230\136\144")
        end)
        GetInst("CloudArchiveService"):RemoveUploadArchiveRecord(copyid)
      end
    end
  else
    if isMine then
    else
      local isOverflow = self:CheckMapAmountIsOverflow()
      if isOverflow then
        return
      end
      standReportEvent("4", "MINI_MAPINFO_UPLOAD_DETAIL", "CloudArchive", "click", {cid = worldid})
    end
    local worldInfo = AccountManager:findWorldDesc(worldid)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common_comp",
      "miniui/miniworld/common"
    })
    UIPackage:addPackage("miniui/miniworld/common_universe")
    GetInst("MiniUIManager"):OpenUI("CreateCloudArchive", "miniui/miniworld/CloudArchive", "CreateCloudArchiveV2AutoGen", {worldBaseInfo = worldInfo})
  end
end

function MapDetailInfoCtrl:StarCloudArchiveGameBtn_OnClick(from)
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832))
    return
  end
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  DebugCloudArchiveLog("StarCloudArchiveGameBtn_OnClick", worldid)
  local isDownloading = GetInst("CloudArchiveService"):CheckThisArchiveDownloading(worldid)
  if isDownloading then
    ShowGameTips(GetS(55529))
    return
  end
  local isMy, data, roomIndex = GetInst("CloudArchiveService"):IsMyCloudArchive(worldid)
  DebugCloudArchiveLog("check IsMyCloudArchive", isMy, data)
  InsertStandReportGameJoinParamArg({
    sceneid = 4,
    cardid = self.viewCardID,
    compid = "CloudPlay"
  })
  if setReportParamsCache then
    local lobbyCtrl = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList")
    setReportParamsCache(self.define.Report.sID, lobbyCtrl:CurMainFilterType(), "CloudPlay")
  end
  if isMy then
    local status = GetInst("CloudArchiveService"):GetArchiveStatus(worldid)
    status = tonumber(status)
    if status == 1 then
      standReportEvent("4", self.viewCardID, "CloudPlay", "click", {cid = worldid})
      SetEnterMainMenuBy("standalone")
      EnterMainMenuInfo.EnterArchiveListFilterBy = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList").model:GetMainFilterType()
      GetInst("CloudArchiveService"):EnterCloudArchiveGame(data, roomIndex)
    else
      self:CloudArchiveActivedBtn_OnClick()
    end
  else
    local archiveData = GetInst("lobbyDataManager"):GetCurSelectedCloudArchiveData()
    if archiveData and archiveData._k_ then
      local fullData = GetInst("CloudArchiveService"):GetOtherPlayerArchiveData(archiveData._k_, archiveData.owner_uin, true)
      if fullData then
        SetEnterMainMenuBy("standalone")
        EnterMainMenuInfo.EnterArchiveListFilterBy = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList").model:GetMainFilterType()
        GetInst("CloudArchiveService"):EnterCloudArchiveGame(fullData, 0)
      else
        DebugCloudArchiveLog("\230\156\170\230\137\190\229\136\176\229\136\171\228\186\186\231\154\132\228\186\145\229\173\152\230\161\163", archiveData._k_)
      end
    end
  end
end

function MapDetailInfoCtrl:CloudArchiveSettingBtn_OnClick(from)
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832))
    return
  end
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  DebugCloudArchiveLog("CloudArchiveSettingBtn_OnClick", worldid)
  local isDownloading = GetInst("CloudArchiveService"):CheckThisArchiveDownloading(worldid)
  if isDownloading then
    ShowGameTips(GetS(55529))
    return
  end
  standReportEvent("4", self.viewCardID, "CloudSetting", "click", {cid = worldid})
  local worldInfo = AccountManager:findWorldDesc(worldid)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_comp",
    "miniui/miniworld/common"
  })
  UIPackage:addPackage("miniui/miniworld/common_universe")
  GetInst("MiniUIManager"):OpenUI("CreateCloudArchive", "miniui/miniworld/CloudArchive", "CreateCloudArchiveV2AutoGen", {
    worldBaseInfo = worldInfo,
    worldid = worldInfo.worldid
  })
end

function MapDetailInfoCtrl:CloudArchiveActivedBtn_OnClick(from)
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832))
    return
  end
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  DebugCloudArchiveLog("CloudArchiveActivedBtn_OnClick", worldid)
  local myCloud = GetInst("CloudArchiveService"):IsMyCloudArchive(worldid)
  if not myCloud then
    DebugCloudArchiveLog("CloudArchiveActivedBtn_OnClick error!!! is not my cloudarchive", worldid)
    return
  end
  local status = GetInst("CloudArchiveService"):GetArchiveStatus(worldid)
  status = tonumber(status)
  local activeCompID = status == 1 and "CloudUnactive" or "CloudActive"
  standReportEvent("4", self.viewCardID, activeCompID, "click", {cid = worldid})
  
  local function finishCallback(code)
    if code == ErrorCode.OK then
      GetInst("CloudArchiveService"):GetMyCloudArchiveList(function(params)
        self.view:UpdateCloudArchiveActivedBtn(worldid)
        self:UpdateCloudArchiveDownloadBtn(worldid)
        self.view:DynamicFreshBottomOperatorBtnPosition()
        GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):RefreshArchiveMapList()
      end, true)
    else
    end
  end
  
  if status == 1 then
    GetInst("CloudArchiveService"):GetMyCloudArchiveList(function()
      local info = GetInst("CloudArchiveService"):GetMyCloudArchiveInfo(worldid)
      DebugCloudArchiveLog("CloudArchiveActivedBtn_OnClick GetMyCloudArchiveInfo", worldid, info)
      local curPlayerCount = info.player_count or 0
      if 0 < curPlayerCount then
        MessageBox(28, GetS(55186), function(btn)
          if btn == "left" then
            GetInst("CloudArchiveService"):ModifyArchiveActivedStatus(worldid, false, finishCallback)
          elseif btn == "right" then
          end
        end)
      else
        GetInst("CloudArchiveService"):ModifyArchiveActivedStatus(worldid, false, finishCallback)
      end
    end, true)
  else
    local activevalue = GetInst("CloudArchiveService"):GetMaxActiveNum()
    if activevalue <= GetInst("CloudArchiveService"):ActivedAmountToTotal() then
      UIPackage:addPackage("miniui/miniworld/common_universe")
      UIPackage:addPackage("miniui/miniworld/guideu1")
      GetInst("MiniUIManager"):OpenUI("UnactiveCloudArchive", "miniui/miniworld/CloudArchive", "UnactiveCloudArchiveAutoGen", {
        unactivefinishCallback = function()
          GetInst("CloudArchiveService"):ModifyArchiveActivedStatus(worldid, true, finishCallback)
        end
      })
    else
      GetInst("CloudArchiveService"):ModifyArchiveActivedStatus(worldid, true, finishCallback)
    end
  end
end

function MapDetailInfoCtrl:UpdateCloudArchiveDownloadBtn(worldid)
  local isShow = false
  local activeStatus = GetInst("CloudArchiveService"):GetArchiveStatus(worldid)
  activeStatus = tonumber(activeStatus)
  if activeStatus == 0 then
    isShow = true
  end
  self.view:ShowCloudArchiveDownloadBtn(isShow)
end

function MapDetailInfoCtrl:DeleteCloudArchive()
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832))
    return
  end
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local myCloud = GetInst("CloudArchiveService"):IsMyCloudArchive(worldid)
  local tipsStr = GetS(55178)
  MessageBox(5, tipsStr, function(btn)
    if btn == "left" then
      GetInst("CloudArchiveService"):DeleteMyCloudArchive(worldid, function()
        local viewCtrl = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList")
        if viewCtrl and viewCtrl.view.root:IsShown() then
          viewCtrl:refreshAfterHistoryDelete()
        end
        GetInst("UIManager"):Close("MapDetailInfo")
      end)
    elseif btn == "right" then
    end
  end)
end

function MapDetailInfoCtrl:CloudArchiveDownload_OnClick()
  DebugCloudArchiveLog("MapDetailInfoCtrl:CloudArchiveDownload_OnClick start")
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local isDownloading = GetInst("CloudArchiveService"):CheckThisArchiveDownloading(worldid)
  local downloadStatus = GetInst("CloudArchiveService"):GetArchiveDownloadStatus(worldid)
  if isDownloading then
    if downloadStatus == Enum_CloudArchive.DownloadStatus.Downloading then
      self:updataCloudarchiveDownloadButtonString()
      local worldInfo = AccountManager:findWorldDesc(worldid)
      if worldInfo then
        if worldInfo.openpushtype == OPENPUSH_DOWNLOADING or worldInfo.openpushtype == OPENPUSH_EMPTYWORLD then
          AccountManager:pauseDownloadWorld(worldid)
          self.view:updataCloudarchiveDownloadButtonText(GetS(1000505))
          self.view:updataCloudarchiveDownloadButtonBg(false)
          local schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function(dt)
            self.view:updataCloudarchiveDownloadButtonText(GetS(1000505))
          end, 0, 0, 0.1, false)
        elseif worldInfo.openpushtype == OPENPUSH_DOWNLOAD_PAUSED then
          self:DownLoadMapArchive()
          self.view:updataCloudarchiveDownloadButtonBg(true)
        else
          DebugCloudArchiveLog("MapDetailInfoCtrl:CloudArchiveDownload_OnClick other openpushtype:", worldInfo.openpushtype)
        end
      end
    elseif downloadStatus == Enum_CloudArchive.DownloadStatus.ReqBackup then
      ShowGameTips(GetS(12602))
    else
      DebugCloudArchiveLog("MapDetailInfoCtrl:CloudArchiveDownload_OnClick downloadStatus:", downloadStatus)
    end
  else
    standReportEvent("4", "CLOUD_SAVE", "DownloadButton", "click", {cid = worldid, button_state = 1})
    if GetCreateArchiveNum() >= CreateArchiveMaxNum() then
      if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.Survival) then
        ShowGameTips(GetS(32021), 3)
        return
      else
        if CanShowNotEnoughArchiveWithOperate(function()
          newlobby_LobbyFrameCreateNewWorldBtn_OnClick(noNeedHideLobby)
        end) then
          return
        end
        local text = GetS(10)
        MessageBox(4, text)
        getglobal("MessageBoxFrame"):SetClientString("\229\136\155\229\187\186\229\156\176\229\155\190\228\184\138\233\153\144")
        return
      end
    end
    GetInst("CloudArchiveService"):DownloadArchive(worldid)
  end
end

function MapDetailInfoCtrl:refreshCloudArchiveUploadAndDownloadProgress()
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  self.view:refreshCloudArchiveUploadAndDownloadProgress(worldid)
end

function MapDetailInfoCtrl:OnCloudArchive_Download(eventName, msg)
  DebugCloudArchiveLog("MapDetailInfoCtrl:OnCloudArchive_Download", eventName, table.tostring(msg))
  self:refreshCloudArchiveButtonStatusByDownloadProgress()
  self.view:refreshCloudArchiveDownloadAndDownloadProgress(msg.worldid, msg.percent, msg.download_Status)
end

function MapDetailInfoCtrl:updataCloudarchiveDownloadButtonString()
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local isDownloading = GetInst("CloudArchiveService"):CheckThisArchiveDownloading(worldid)
  local btnText = GetS(3123)
  if not isDownloading then
    btnText = GetS(3123)
  else
    local worldInfo = AccountManager:findWorldDesc(worldid)
    if worldInfo ~= nil then
      local download_Status, percent = GetInst("CloudArchiveService"):GetArchiveDownloadStatus(worldid)
      if download_Status == Enum_CloudArchive.DownloadStatus.Downloading then
        if worldInfo.openpushtype == OPENPUSH_DOWNLOADING then
          btnText = GetS(1000504)
        elseif worldInfo.openpushtype == OPENPUSH_UPLOAD_PAUSED then
          btnText = GetS(1000505)
        end
      else
        btnText = GetS(3123)
      end
    end
  end
  self.view:updataCloudarchiveDownloadButtonText(btnText)
end

function MapDetailInfoCtrl:refreshCloudArchiveButtonStatusByDownloadProgress()
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  local isDownloading = GetInst("CloudArchiveService"):CheckThisArchiveDownloading(worldid)
  local setGray = isDownloading
  self.view:setCloudArchiveButtonGray(isDownloading)
end

function MapDetailInfoCtrl:CheckMapAmountIsOverflow()
  local num = 0
  local archiveNum = 0
  local uin = AccountManager:getUin()
  archiveNum = GetCreateArchiveNum()
  num = CreateArchiveMaxNum()
  if archiveNum >= num then
    if CanShowNotEnoughArchiveWithOperate(function()
      checkUI(parentFrame)
    end) then
      return true
    end
    MessageBox(4, GetS(10))
    return true
  end
  return false
end

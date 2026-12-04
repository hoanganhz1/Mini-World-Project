local ArchiveInfoDetailCtrl = Class("ArchiveInfoDetailCtrl", ClassList.UIBaseCtrl)

function ArchiveInfoDetailCtrl:Create(param)
  return ClassList.ArchiveInfoDetailCtrl.new(param)
end

function ArchiveInfoDetailCtrl:Init(param)
  self.super:Init(param)
  self.define.RankType = {
    day_rank = 1,
    week_rank = 2,
    rank_all = 3
  }
  self.define.soundPath = "sounds/skin/%s.ogg"
  self.define.ShowSkinSetting = {actorAnim = 100108, actorEffect = 1038}
  self.define.ValueType = {
    gold = 1,
    num = 2,
    time = 3
  }
  self.start_pos = {x = 0, y = 0}
  self.yawAngle = 0
  self.select_rank_type = self.define.RankType.day_rank
  self.define.mapDetailType = {template = 0, miniGame = 1}
end

function ArchiveInfoDetailCtrl:Start()
  self.super:Start()
end

function ArchiveInfoDetailCtrl:Refresh()
  self.super:Refresh()
  self.view:InitView(self:CheckIsCloudSupport(), self:GetMapDetailType())
  self:RegisterSandBoxEvent()
  self:initData()
  self:InitUi()
  self:AddMapContentPage()
  self:reportEvent("MAP_DETAIL_CONTAINER", "-", "view")
  self:reportEvent("MAP_DETAIL_CONTAINER", "DetailTab", "view")
  self:reportEvent("MAP_DETAIL_CONTAINER", "RoomTab", "view")
  self:reportEvent("MAP_DETAIL_CONTAINER", "RankingTab", "view")
  self:reportEvent("MINI_MAP_DETAIL_1", "JoinGameButton", "view")
  self:reportEvent("MINI_MAP_DETAIL_1", "SinglePlayerButton", "view")
  self:reportEvent("MINI_MAP_DETAIL_1", "More", "view")
  self:reportEvent("MINI_MAP_DETAIL_1", "PersonInformation", "view")
  self:reportEvent("MINI_MAP_DETAIL_1", "Subscribe", "view")
  self:reportEvent("MINI_MAP_DETAIL_1", "MapCollect", "view")
  self:reportEvent("MINI_MAP_DETAIL_1", "MapLike", "view")
  self:reportEvent("MINI_MAP_DETAIL_1", "Like", "view")
  self:reportEvent("MINI_MAP_DETAIL_1", "Dislike", "view")
  local curArchiveMap = self.model:GetCurArchiveMap()
  local curOwid = curArchiveMap.owid
  
  local function callback(ret, userdata)
    MiniLog("lwtaoP GetMapActDataCount", JSON:encode(ret))
    if GetInst("MiniUIManager"):IsHidden("ArchiveInfoDetail") then
      return
    end
    if ret.like and ret.dislike then
      self.view:SetMapLikeCount(ret.like, ret.dislike)
    end
    if ret.share then
      self.view:SetMapShareInfo(ret.share)
    end
  end
  
  MiniLog("lwtaoP GetMapActDataCount = curOwid", curOwid)
  GetMapActDataCount(curOwid, callback, {owid = curOwid})
  self:RefreshRankBtn()
  local jump_id = self.model:GetJumpId()
  if jump_id and jump_id == 3 then
    self.view.widgets.tabCtrl:setSelectedIndex(2)
    self:RankBtnClick()
  end
end

function ArchiveInfoDetailCtrl:Reset()
  MiniLog("lwtaoP ArchiveInfoDetailCtrl:Reset()")
  self.super:Reset()
  self:UnRegisterSandBoxEvent()
  GetInst("MiniUIManager"):CloseUI("MapCommentMainPageNewAutoGen")
  self.view:detachAvatarView()
  self.view:Reset()
end

function ArchiveInfoDetailCtrl:RegisterSandBoxEvent()
  self:UnRegisterSandBoxEvent()
  self.event_likeState = self:RegisterSingleSandBoxEvent("INIT_LIKESTATE", function(param)
    self:SetLikeButtonStatus(param.like, param.dislike)
  end)
  self.event_addLike = self:RegisterSingleSandBoxEvent("ADD_LIKE", function(param)
    self.view:SetMapLikeCount(param.like_count, param.dislike_count)
    self:SetLikeButtonStatus(true, false)
  end)
  self.event_cancelLike = self:RegisterSingleSandBoxEvent("CANCEL_LIKE", function(param)
    self.view:SetMapLikeCount(param.like_count, param.dislike_count)
    self:SetLikeButtonStatus(false)
  end)
  self.event_addDisLike = self:RegisterSingleSandBoxEvent("ADD_DISLIKE", function(param)
    self.view:SetMapLikeCount(param.like_count, param.dislike_count)
    self:SetLikeButtonStatus(false, true)
  end)
  self.event_cancelDisLike = self:RegisterSingleSandBoxEvent("CANCEL_DISLIKE", function(param)
    self.view:SetMapLikeCount(param.like_count, param.dislike_count)
    self:SetLikeButtonStatus(nil, false)
  end)
  self.event_share = self:RegisterSingleSandBoxEvent("UPDATE_SHARECOUNT", function(param)
    local curArchiveMap = self.model:GetCurArchiveMap()
    if curArchiveMap and curArchiveMap.owid == param.map_id then
      self.view:SetMapShareInfo(param.share_count)
    end
  end)
  self.event_follow = self:RegisterSingleSandBoxEvent("UPDATE_FOLLOW", function(param)
    if self.view and not tolua.isnull(self.view.root) then
      local archiveWorldDesc = self.model:GetArchiveWorldDesc()
      if archiveWorldDesc then
        local shortUin = getShortUin(archiveWorldDesc.realowneruin)
        if shortUin ~= GetMyUin() and shortUin == getShortUin(tonumber(param.uinStr)) then
          self.model:SetbCanFollow(not param.isFollow)
          self.view:SetFollowButtonState(self.model:GetbCanFollow())
        end
      end
    end
  end)
  SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldChange, context)
    if self.view.root and not tolua.isnull(self.view.root) and self.view.root:isVisible() then
      local ge = GameEventQue:getCurEvent()
      local owid = ge.body.worldchange.fromowid
      local ctrl = GetInst("MiniUIManager"):GetCtrl("ArchiveInfoDetail")
      local curArchiveMap = ctrl.model:GetCurArchiveMap()
      local isCloudServer = ctrl:CheckIsCloudSupport()
      if not isCloudServer and curArchiveMap and owid and owid == curArchiveMap.owid then
        local state = GetMapDownloadBtnState(curArchiveMap)
        ctrl:SetDownloadProgress(state)
      end
    end
  end)
end

function ArchiveInfoDetailCtrl:RegisterSingleSandBoxEvent(name, call)
  SandboxLua.eventDispatcher:CreateEvent(nil, name)
  local handler = SandboxLua.eventDispatcher:SubscribeEvent(nil, name, function(context)
    local param = context:GetParamData()
    if call then
      call(param)
    end
  end)
  return handler
end

function ArchiveInfoDetailCtrl:UnRegisterSandBoxEvent()
  local regEvents = {
    {
      eName = "INIT_LIKESTATE",
      eHandler = "event_likeState"
    },
    {
      eName = "ADD_LIKE",
      eHandler = "event_addLike"
    },
    {
      eName = "CANCEL_LIKE",
      eHandler = "event_cancelLike"
    },
    {
      eName = "ADD_DISLIKE",
      eHandler = "event_addDisLike"
    },
    {
      eName = "CANCEL_DISLIKE",
      eHandler = "event_cancelDisLike"
    },
    {
      eName = "UPDATE_COLLECT",
      eHandler = "event_collect"
    },
    {
      eName = "UPDATE_SHARECOUNT",
      eHandler = "event_share"
    },
    {
      eName = "UPDATE_FOLLOW",
      eHandler = "event_follow"
    }
  }
  for i, v in ipairs(regEvents) do
    if self[v.eHandler] then
      SandboxLua.eventDispatcher:UnsubscribeEvent(nil, v.eName, self[v.eHandler])
    end
  end
end

function ArchiveInfoDetailCtrl:initData()
  self.model:SetDownAutoJumpCreate(false)
  self.model:SetRoomList()
end

function ArchiveInfoDetailCtrl:InitUi()
  local curArchiveMap = self.model:GetCurArchiveMap()
  local archiveWorldDesc = self.model:GetArchiveWorldDesc()
  local MiniWorksMapShare_CurrentWid, MiniWorksMapShare_CurrentUserUin
  if not archiveWorldDesc and isEnableNewLobby and isEnableNewLobby() then
    local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
    MiniWorksMapShare_CurrentWid = worldid or 0
    local worldDesc = AccountManager:findWorldDesc(MiniWorksMapShare_CurrentWid)
    MiniWorksMapShare_CurrentUserUin = worldDesc.realowneruin or 0
  else
    MiniWorksMapShare_CurrentWid = archiveWorldDesc.worldid or 0
    MiniWorksMapShare_CurrentUserUin = archiveWorldDesc.realowneruin or 0
  end
  SetMiniWorksInfo("MiniWorksMapShare_CurrentWid", MiniWorksMapShare_CurrentWid)
  SetMiniWorksInfo("MiniWorksMapShare_CurrentUserUin", MiniWorksMapShare_CurrentUserUin)
  self.view:SetMapName(curArchiveMap and curArchiveMap.name or "")
  self:SetAuthor(archiveWorldDesc)
  self:SetType(archiveWorldDesc)
  self:SetUpGradeTime(curArchiveMap)
  self:SetLikeCount(curArchiveMap)
  self:SetShareInfo(curArchiveMap)
  self:SetTagsInfo(curArchiveMap)
  self:SetTopTagsInfo(curArchiveMap, archiveWorldDesc)
  local mapDetailType = self:GetMapDetailType()
  if mapDetailType == self.define.mapDetailType.miniGame then
    self:SetPlayedCount(curArchiveMap)
    self:SetPlayingCount(curArchiveMap)
  else
    self:SetTemplateTime(curArchiveMap)
    self:SetDownloadCount(curArchiveMap)
    self:UpdateDownloadRef(curArchiveMap)
  end
  self:UpdateDetailViewOpBtnStatue()
end

function ArchiveInfoDetailCtrl:BtnFollowClick(obj, context)
  self:reportEvent("MINI_MAP_DETAIL_1", "Subscribe", "click")
  local archiveWorldDesc = self.model:GetArchiveWorldDesc()
  ArchiveWorldDescWorldId = archiveWorldDesc.worldid
  local uin = getShortUin(archiveWorldDesc.realowneruin)
  local bCanFollow = self.model:GetbCanFollow()
  local index = bCanFollow and 1 or 2
  TakeOrCancleSubscribeCommonHandle(index, uin)
end

function ArchiveInfoDetailCtrl:LikeBtnClick(obj, context)
  local curArchiveMap = self.model:GetCurArchiveMap()
  if curArchiveMap then
    local bLike, bDislike = self.model:GetLikeAndDislike()
    local cid = curArchiveMap and curArchiveMap.owid and tostring(curArchiveMap.owid) or 0
    local extend = {cid = cid, standby1 = 1}
    if not bLike then
      ReqAddLikeMap(curArchiveMap)
      extend.standby1 = 1
    else
      ReqCancelLikeMap(curArchiveMap)
      extend.standby1 = 2
    end
    self:reportEvent("MINI_MAP_DETAIL_1", "Like", "click", extend)
  end
end

function ArchiveInfoDetailCtrl:DislikeBtnClick(obj, context)
  local curArchiveMap = self.model:GetCurArchiveMap()
  if curArchiveMap then
    local bLike, bDislike = self.model:GetLikeAndDislike()
    local cid = curArchiveMap and curArchiveMap.owid and tostring(curArchiveMap.owid) or 0
    local extend = {cid = cid, standby1 = 1}
    if not bDislike then
      ReqAddDislikeMap(curArchiveMap)
      extend.standby1 = 1
    else
      ReqCancelDislikeMap(curArchiveMap)
      extend.standby1 = 2
    end
    self:reportEvent("MINI_MAP_DETAIL_1", "Dislike", "click", extend)
  end
end

function ArchiveInfoDetailCtrl:DetailViewInteractRm2_ewardBtnClick(obj, context)
  local archiveWorldDesc = self.model:GetArchiveWorldDesc()
  ArchiveWorldDescWorldId = archiveWorldDesc.worldid
  local miniWorksMapShare_CurrentWid = GetMiniWorksInfo("MiniWorksMapShare_CurrentWid")
  local miniWorksMapShare_CurrentUserUin = GetMiniWorksInfo("MiniWorksMapShare_CurrentUserUin")
  local state = MapRewardClass:GetRewardState(archiveWorldDesc.worldid)
  if state == 0 then
    MapRewardClass:SetMapsReward(miniWorksMapShare_CurrentWid, miniWorksMapShare_CurrentUserUin, archiveWorldDesc.realNickName, archiveWorldDesc.ownerIconFrame)
    ArchiveGradeFrameRewardBtnClicked()
    local curArchiveMap = self.model:GetCurArchiveMap()
    local cid = curArchiveMap and curArchiveMap.owid and tostring(curArchiveMap.owid) or 0
    self:reportEvent("MINI_MAP_DETAIL_1", "MapLike", "click", {cid = cid})
  elseif state == 1 then
    ShowGameTips(GetS(21784))
  end
end

function ArchiveInfoDetailCtrl:ShareBtnClick(obj, context)
  local miniWorksMapShare_CurrentWid = GetMiniWorksInfo("MiniWorksMapShare_CurrentWid")
  local miniWorksMapShare_CurrentUserUin = GetMiniWorksInfo("MiniWorksMapShare_CurrentUserUin")
  local miniWorksMapShare_CurrentMap = GetMiniWorksInfo("MiniWorksMapShare_CurrentMap")
  local worldDesc = AccountManager:findWorldDesc(miniWorksMapShare_CurrentWid)
  
  local function shareFunction()
    if AccountManager:getUin() == miniWorksMapShare_CurrentUserUin then
      SetShareScene("map|1")
    else
      SetShareScene("map|2")
    end
    local map = miniWorksMapShare_CurrentMap
    local pic_name = map.download_thumb_md5 .. ".png_"
    if type(map.download_thumb_url) == "string" and #map.download_thumb_url >= 10 then
      pic_name = ns_advert.func.trimUrlFile(map.download_thumb_url) .. "_"
    end
    local imgPath = GetClientInfo():getDataDir() .. "data/http/thumbs/" .. pic_name
    local url = "http://www.miniworldgame.com/openMiniWorld.html?type=m&i=" .. tostring(map.owid)
    local title = ""
    local connoisseurCount = tonumber(map.push_up3)
    local content = ""
    if 0 < connoisseurCount then
      content = GetS(1501, map.name, map.download_count, map.push_up3)
    else
      content = GetS(1500, map.name, map.download_count)
    end
    connoisseurCount = nil
    SetShareData(imgPath, url, title, content)
    local tShareParams = {}
    tShareParams.shareType = t_share_data.ShareType.MAP
    tShareParams.fromowid = miniWorksMapShare_CurrentWid
    t_share_data:SetMiniShareParameters(tShareParams)
    local param = {}
    param.BackIco = ""
    param.map = map
    param.mapid = map.name
    param.author = map.author_name
    param.authorid = getShortUin(map.author_uin)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/c_miniwork",
      "miniui/miniworld/c_minilobby"
    })
    GetInst("MiniUIManager"):OpenUI("MapDescShare", "miniui/miniworld/share", "MapDescShareAutoGen", param)
    ShareToDynamic:SetActionParameter(25, map.owid)
  end
  
  if worldDesc then
    local mapOwnerUin = worldDesc.owneruin
    if mapOwnerUin == AccountManager:getUin() then
      if ShareArchiveInfoFrameCanShare(true, GetS(344)) then
        shareFunction()
      end
    else
      shareFunction()
    end
  else
    shareFunction()
  end
end

function ArchiveInfoDetailCtrl:ShareSuccess()
  local curArchiveMap = self.model:GetCurArchiveMap()
  if curArchiveMap then
    ReqShareCountMap(curArchiveMap)
  end
end

function ArchiveInfoDetailCtrl:SelfPlayBtnClick(obj, context)
  do return end
  local curArchiveMap = self.model:GetCurArchiveMap()
  if not curArchiveMap then
    return
  end
  local AppendReportInfo = self.model:GetIncomingParam().AppendReportInfo
  self:reportEvent("MINI_MAP_DETAIL_1", "SinglePlayerButton", "click", {
    cid = curArchiveMap.owid
  })
  InsertStandReportGameJoinParamArg({
    sceneid = "48",
    cardid = "MINI_MAP_DETAIL_1",
    compid = "SinglePlayerButton",
    ctype = "1",
    trace_id = self.model:GetReportAptTraceid(),
    alg_inter = self:GetAppendDataByName("alg_inter"),
    requestid = self:GetRequestID(),
    slot = AppendReportInfo and AppendReportInfo.slot or nil
  })
  GetInst("ReportGameDataManager"):NewGameJoinParam("48", "MINI_MAP_DETAIL_1", "SinglePlayerButton", self.model:GetReportAptTraceid(), self:GetAppendDataByName("alg_inter"), self:GetRequestID())
  if AppendReportInfo and AppendReportInfo.slot then
    GetInst("ReportGameDataManager"):SetJoinSlot(AppendReportInfo.slot)
  end
  HeadFrameCtrl:SaveFrameIdByUin(curArchiveMap.author_uin, curArchiveMap.author_frame_id)
  local isCloudServer = self:CheckIsCloudSupport()
  if isCloudServer then
    threadpool:work(function()
      local spData = {outtime = 15, forceQuickUpCSRoom = true}
      local result, tips = GetInst("RoomService"):ReqCreatePersonalQuickupCSRoom(curArchiveMap.owid, spData)
      if not result and tips then
        ShowGameTipsWithoutFilter(tips)
      end
    end)
    return
  end
  local state = GetMapDownloadBtnState(curArchiveMap)
  if state.buttontype == DOWNBTN_DOWNLOAD or state.buttontype == DOWNBTN_CONTINUE_DOWNLOAD then
    self.model:SetDownAutoJumpCreate(true)
  end
  
  local function cb()
    local cid = curArchiveMap and curArchiveMap.owid and tostring(curArchiveMap.owid) or "0"
    GetInst("RoomService"):AsynReqMapPlayerCount({cid})
    local appendTraceID = self.model:GetReportAptTraceid()
    local compId = self.model:GetRptCreatOID()
    local hundredNum, tenNum, singleNum = 0, 1, 0
    hundredNum = curArchiveMap and curArchiveMap.author_uin == AccountManager:getUin() and 1 or 2
    if curArchiveMap then
      singleNum = curArchiveMap.worldtype or curArchiveMap.label or 0
    end
    local standby1 = hundredNum * 100 + tenNum * 10 + singleNum
    local verify = BreakLawMapControl:VerifyMapID(curArchiveMap.owid)
    if verify == 1 then
      ShowGameTips(GetS(10561), 3)
      return
    elseif verify == 2 then
      ShowGameTips(GetS(3632), 3)
      return
    end
    if GetInst("mainDataMgr"):AB_singleP2P() then
      GetInst("lobbyInterface"):CreateP2PSingleRoom(curArchiveMap.owid, nil, {
        sid = "48",
        cid = "MINI_MAP_DETAIL_1",
        oid = compId,
        trace_id = appendTraceID,
        alg_inter = self:GetAppendDataByName("alg_inter")
      })
    else
      standReportGameOpenParam = {
        cid = tostring(cid),
        standby1 = tostring(standby1),
        sceneid = "48",
        cardid = "MINI_MAP_DETAIL_1",
        compid = "SinglePlayerButton",
        trace_id = appendTraceID,
        alg_inter = self:GetAppendDataByName("alg_inter"),
        slot = AppendReportInfo and AppendReportInfo.slot or nil
      }
      GetInst("ReportGameDataManager"):NewGameLoadParam("48", "MINI_MAP_DETAIL_1", "SinglePlayerButton", appendTraceID, self:GetAppendDataByName("alg_inter"))
      GetInst("ReportGameDataManager"):SetGameMapOwn(hundredNum)
      GetInst("ReportGameDataManager"):SetGameNetType(GetInst("ReportGameDataManager"):GetGameNetTypeDefine().singleMode)
      GetInst("ReportGameDataManager"):SetGameMapMode(singleNum)
      if AppendReportInfo and AppendReportInfo.slot then
        GetInst("ReportGameDataManager"):SetJoinSlot(AppendReportInfo.slot)
      end
      if EnterDownloadedMap(curArchiveMap) then
        EnterGameFromShopSkinDisplay()
        GetInst("UIManager"):Close("CloudServerLobby")
        GetInst("UIManager"):Close("ComeBackEntrance")
        GetInst("UIManager"):Close("ArchiveInfoFrameEx")
        pcall(function()
          local worldListRecentlyOpened = AccountManager:getMyRecentlyOpenedWorldList()
          if worldListRecentlyOpened then
            worldListRecentlyOpened:saveRecentlyPlayedMap(curArchiveMap.owid, 0, curArchiveMap.download_thumb_url, "", curArchiveMap.name, CREAT_ROOM)
          end
        end)
        CloseRoomFrame()
        UIFrameMgr:hideAllFrame()
        ShowLoadingFrame()
        local cInterface = GetInst("CreationCenterInterface")
        if cInterface and cInterface.EnterGameCloseCreationCenterFrames then
          cInterface:EnterGameCloseCreationCenterFrames()
        end
      end
    end
  end
  
  self:DownloadMap(cb, nil, "SinglePlayerButton")
end

function ArchiveInfoDetailCtrl:LinkOnlineBtnClick(obj, context)
  local teamupSer = GetInst("TeamupService")
  if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
    ShowGameTips(GetS(26045))
    return
  end
  local curArchiveMap = self.model:GetCurArchiveMap()
  if not curArchiveMap then
    return
  end
  local AppendReportInfo = self.model:GetIncomingParam().AppendReportInfo
  self:reportEvent("MINI_MAP_DETAIL_1", "JoinGameButton", "click", {
    cid = curArchiveMap.owid
  })
  InsertStandReportGameJoinParamArg({
    sceneid = "48",
    cardid = "MINI_MAP_DETAIL_1",
    compid = "JoinGameButton",
    ctype = "1",
    trace_id = self.model:GetReportAptTraceid(),
    alg_inter = self:GetAppendDataByName("alg_inter"),
    requestid = self:GetRequestID(),
    slot = AppendReportInfo and AppendReportInfo.slot or nil
  })
  GetInst("ReportGameDataManager"):NewGameJoinParam("48", "MINI_MAP_DETAIL_1", "JoinGameButton", self.model:GetReportAptTraceid(), self:GetAppendDataByName("alg_inter"), self:GetRequestID())
  if AppendReportInfo and AppendReportInfo.slot then
    GetInst("ReportGameDataManager"):SetJoinSlot(AppendReportInfo.slot)
  end
  local isCloudServer = self:CheckIsCloudSupport()
  if isCloudServer then
    RoomFrame_SetQuickMatchReportInfo("48", "MINI_MAP_DETAIL_1", "JoinGameButton", 0, self.model:GetReportAptTraceid(), self:GetAppendDataByName("alg_inter"), self:GetRequestID())
    GetInst("GameHallToolInterface"):CommonMapJoinClickCall(curArchiveMap.owid, AppendReportInfo)
  else
    local archiveWorldDesc = self.model:GetArchiveWorldDesc()
    ArchiveWorldDescWorldId = archiveWorldDesc.worldid
    RoomFrame_SetQuickMatchReportInfo("48", "MINI_MAP_DETAIL_1", "JoinGameButton", 0, self.model:GetReportAptTraceid(), self:GetAppendDataByName("alg_inter"), self:GetRequestID())
    ArchiveInfoFrameTopFasterEnterOWBtn_OnClick(true, curArchiveMap.owid)
  end
end

function ArchiveInfoDetailCtrl:QuickJoinBtnClick(obj, context)
  local teamupSer = GetInst("TeamupService")
  if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
    ShowGameTips(GetS(26045))
    return
  end
  local curArchiveMap = self.model:GetCurArchiveMap()
  local AppendReportInfo = self.model:GetIncomingParam().AppendReportInfo
  self:reportEvent("MINI_MAP_ROOM_LIST", "QuickJoin", "click", {
    cid = curArchiveMap.owid
  })
  InsertStandReportGameJoinParamArg({
    sceneid = "48",
    cardid = "MINI_MAP_ROOM_LIST",
    compid = "QuickJoin",
    ctype = "1",
    trace_id = self.model:GetReportAptTraceid(),
    alg_inter = self:GetAppendDataByName("alg_inter"),
    requestid = self:GetRequestID(),
    slot = AppendReportInfo and AppendReportInfo.slot or nil
  })
  GetInst("ReportGameDataManager"):NewGameJoinParam("48", "MINI_MAP_ROOM_LIST", "QuickJoin", self.model:GetReportAptTraceid(), self:GetAppendDataByName("alg_inter"), self:GetRequestID())
  if AppendReportInfo and AppendReportInfo.slot then
    GetInst("ReportGameDataManager"):SetJoinSlot(AppendReportInfo.slot)
  end
  ShowLoadLoopFrame(false)
  RoomFrame_SetQuickMatchReportInfo("48", "MINI_MAP_ROOM_LIST", "QuickJoin", 0, self.model:GetReportAptTraceid(), self:GetAppendDataByName("alg_inter"), self:GetRequestID())
  if self:CheckIsCloudSupport() then
    GetInst("GameHallToolInterface"):CommonMapJoinClickCall(curArchiveMap.owid, AppendReportInfo)
  else
    local list = self.model:GetRoomDescList()
    if not list or not next(list) then
      ShowGameTipsWithoutFilter(GetS(26099))
      return
    end
    MiniLog("lwtaoP QuickJoinBtnClick", TableToStr(list))
    ArchiveInfoFrameTopFasterEnterOWBtn_OnClickNew(curArchiveMap.owid, list)
  end
end

function ArchiveInfoDetailCtrl:SelfPlayBtn2Click(obj, context)
  local curArchiveMap = self.model:GetCurArchiveMap()
  if not curArchiveMap then
    return
  end
  local AppendReportInfo = self.model:GetIncomingParam().AppendReportInfo
  local cid = curArchiveMap and curArchiveMap.owid and tostring(curArchiveMap.owid) or "0"
  GetInst("RoomService"):AsynReqMapPlayerCount({cid})
  local appendTraceID = self.model:GetReportAptTraceid()
  local compId = self.model:GetRptCreatOID()
  local hundredNum, tenNum, singleNum = 0, 1, 0
  hundredNum = curArchiveMap and curArchiveMap.author_uin == AccountManager:getUin() and 1 or 2
  if curArchiveMap then
    singleNum = curArchiveMap.worldtype or curArchiveMap.label or 0
  end
  local standby1 = hundredNum * 100 + tenNum * 10 + singleNum
  local verify = BreakLawMapControl:VerifyMapID(curArchiveMap.owid)
  if verify == 1 then
    ShowGameTips(GetS(10561), 3)
    return
  elseif verify == 2 then
    ShowGameTips(GetS(3632), 3)
    return
  end
  standReportGameOpenParam = {
    cid = tostring(cid),
    standby1 = tostring(standby1),
    sceneid = "48",
    cardid = "MINI_MAP_DETAIL_1",
    compid = "SinglePlayerButton",
    trace_id = appendTraceID,
    alg_inter = self:GetAppendDataByName("alg_inter"),
    slot = AppendReportInfo and AppendReportInfo.slot or nil
  }
  GetInst("ReportGameDataManager"):NewGameLoadParam("48", "MINI_MAP_DETAIL_1", "SinglePlayerButton", appendTraceID, self:GetAppendDataByName("alg_inter"))
  GetInst("ReportGameDataManager"):SetGameMapOwn(hundredNum)
  GetInst("ReportGameDataManager"):SetGameNetType(GetInst("ReportGameDataManager"):GetGameNetTypeDefine().singleMode)
  GetInst("ReportGameDataManager"):SetGameMapMode(singleNum)
  if AppendReportInfo and AppendReportInfo.slot then
    GetInst("ReportGameDataManager"):SetJoinSlot(AppendReportInfo.slot)
  end
  if EnterDownloadedMap(curArchiveMap) then
    EnterGameFromShopSkinDisplay()
    GetInst("UIManager"):Close("CloudServerLobby")
    GetInst("UIManager"):Close("ComeBackEntrance")
    GetInst("UIManager"):Close("ArchiveInfoFrameEx")
    pcall(function()
      local worldListRecentlyOpened = AccountManager:getMyRecentlyOpenedWorldList()
      if worldListRecentlyOpened then
        worldListRecentlyOpened:saveRecentlyPlayedMap(curArchiveMap.owid, 0, curArchiveMap.download_thumb_url, "", curArchiveMap.name, CREAT_ROOM)
      end
    end)
    CloseRoomFrame()
    UIFrameMgr:hideAllFrame()
    ShowLoadingFrame()
    local cInterface = GetInst("CreationCenterInterface")
    if cInterface and cInterface.EnterGameCloseCreationCenterFrames then
      cInterface:EnterGameCloseCreationCenterFrames()
    end
  end
end

function ArchiveInfoDetailCtrl:DownloadBtn2Click(obj, context)
  local function cb()
    self:UpdateDetailViewOpBtnStatue()
  end
  
  self:DownloadMap(cb, nil, "Download")
end

function ArchiveInfoDetailCtrl:CreateRoomBtnClick(obj, context)
  local curArchiveMap = self.model:GetCurArchiveMap()
  self:reportEvent("MINI_MAP_ROOM_LIST", "CreatRoom", "click", {
    cid = curArchiveMap.owid
  })
  self.model:SetDownAutoJumpCreate(false)
  GetInst("RoomService"):AsynReqMapPlayerCount({
    curArchiveMap.owid
  })
  local AppendReportInfo = self.model:GetIncomingParam().AppendReportInfo
  standReportGameOpenParam = {
    sceneid = "48",
    cardid = "MINI_MAP_ROOM_LIST",
    compid = "CreatRoom",
    ctype = "1",
    trace_id = self.model:GetReportAptTraceid(),
    requestid = self:GetRequestID(),
    slot = AppendReportInfo and AppendReportInfo.slot or nil
  }
  local mapOwn
  local gameNetType = GetInst("ReportGameDataManager"):GetGameNetTypeDefine().singleMode
  local gameMapMode = curArchiveMap.worldtype
  if curArchiveMap.author_uin == AccountManager:getUin() then
    mapOwn = GetInst("ReportGameDataManager"):GetGameMapOwnDefine().myMap
  else
    mapOwn = GetInst("ReportGameDataManager"):GetGameMapOwnDefine().otherMap
  end
  GetInst("ReportGameDataManager"):NewGameLoadParam("48", "MINI_MAP_ROOM_LIST", "CreatRoom", self.model:GetReportAptTraceid(), nil, nil, self:GetRequestID())
  GetInst("ReportGameDataManager"):SetGameMapOwn(mapOwn)
  GetInst("ReportGameDataManager"):SetGameNetType(gameNetType)
  GetInst("ReportGameDataManager"):SetGameMapMode(gameMapMode)
  if AppendReportInfo and AppendReportInfo.slot then
    GetInst("ReportGameDataManager"):SetJoinSlot(AppendReportInfo.slot)
  end
  
  local function cb()
    local curArchiveMap = self.model:GetCurArchiveMap()
    if isEnableNewCreatRoom and isEnableNewCreatRoom() then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common_comp",
        "miniui/miniworld/common"
      })
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/c_hpm_common",
        "miniui/miniworld/c_hpm_common_big0"
      })
      if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
        GetInst("MiniUIManager"):OpenUI("NewCreateRoom", "miniui/miniworld/createRoomNew", "NewCreateRoomNewAutoGen", {
          owid = curArchiveMap.owid,
          appendReportInfo = self.model:GetIncomingParam().AppendReportInfo
        })
      else
        GetInst("MiniUIManager"):OpenUI("NewCreateRoom", "miniui/miniworld/createRoom", "NewCreateRoomAutoGen", {
          owid = curArchiveMap.owid,
          appendReportInfo = self.model:GetIncomingParam().AppendReportInfo
        })
      end
    else
      FastOpenOnLine(tonumber(curArchiveMap.owid), false, true, true)
    end
  end
  
  self:DownloadMap(cb, nil, "CreatRoom")
end

function ArchiveInfoDetailCtrl:ReturnBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("ArchiveInfoDetailAutoGen")
  GetInst("MiniUIGuideMgr"):U1CheckGuide({
    SceneId = EGuideScene.MultiLobby
  })
end

function ArchiveInfoDetailCtrl:DetailBtnClick(obj, context)
  self:reportEvent("MAP_DETAIL_CONTAINER", "DetailTab", "click")
  self:reportEvent("MAP_DETAIL_CONTAINER", "-", "view")
  self:reportEvent("MINI_MAP_DETAIL_1", "JoinGameButton", "view")
  self:reportEvent("MINI_MAP_DETAIL_1", "SinglePlayerButton", "view")
  local ctrl = GetInst("MiniUIManager"):GetCtrl("MapCommentMainPageNew")
  if not ctrl then
    return
  end
  ctrl:SetNodeVisible(true)
end

function ArchiveInfoDetailCtrl:RoomBtnClick(obj, context)
  self:reportEvent("MAP_DETAIL_CONTAINER", "RoomTab", "click")
  self:reportEvent("MINI_MAP_ROOM_LIST", "-", "view")
  self:reportEvent("MINI_MAP_ROOM_LIST", "CreatRoom", "view")
  self:reportEvent("MINI_MAP_ROOM_LIST", "QuickJoin", "view")
  self:reportEvent("MINI_MAP_ROOM_LIST", "Refresh", "view")
  self.model:SetRoomList()
  self:ReqRoomList()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("MapCommentMainPageNew")
  if not ctrl then
    return
  end
  ctrl:SetNodeVisible(false)
end

function ArchiveInfoDetailCtrl:ExpandTouch(obj, context)
  self:SetCommentBtn()
  self.view:MapExpandTouch()
  self:reportEvent("MINI_MAP_DETAIL_1", "More", "click")
end

function ArchiveInfoDetailCtrl:SetCommentBtn()
  local archiveWorldDesc = self.model:GetArchiveWorldDesc()
  local param = {}
  if archiveWorldDesc then
    param.comOper = AccountManager:getUin() == archiveWorldDesc.realowneruin
    local cStatus = GetInst("CommentSystemServiceNew"):GetCommentStatus(archiveWorldDesc.worldid)
    if cStatus == 2 or cStatus == 4 then
      param.comOpenStat = false
    else
      param.comOpenStat = true
    end
  end
  self.view:SetMapCommentBtn(param)
end

function ArchiveInfoDetailCtrl:ReportBtnClick(obj, context)
  local ArchiveWorldDesc = self.model:GetArchiveWorldDesc()
  ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
  local cid = ArchiveWorldDesc and ArchiveWorldDesc.fromowid and tostring(ArchiveWorldDesc.fromowid) or "0"
  if ArchiveWorldDesc == nil then
    return
  end
  local uin = ArchiveWorldDesc.realowneruin
  local nickname = ArchiveWorldDesc.realNickName
  local wid = ArchiveWorldDesc.fromowid
  local shieldList = getkv("MapShield") or {}
  local shieldInfo = {}
  shieldInfo.type = type
  shieldInfo.value = wid
  shieldInfo.reason = GetS(55046)
  table.insert(shieldList, 1, shieldInfo)
  setkv("MapShield", shieldList)
  InformControl:AddInformInfo(101, uin, nickname, wid, GetS(10517) .. "#c1ec832" .. GetS(10556)):Enqueue()
end

function ArchiveInfoDetailCtrl:OpenCommentBtnClick(obj, context)
  local archiveWorldDesc = self.model:GetArchiveWorldDesc()
  if archiveWorldDesc then
    GetInst("CommentSystemServiceNew"):ReqOpenComment(archiveWorldDesc.worldid, archiveWorldDesc.realowneruin, archiveWorldDesc.worldname, function(cbData)
      if cbData and cbData.ret == 0 then
        local ctrl = GetInst("MiniUIManager"):GetCtrl("ArchiveInfoDetail")
        if ctrl then
          ctrl:SetCommentBtn()
        end
        local ctrl2 = GetInst("MiniUIManager"):GetCtrl("MapCommentNew")
        if ctrl2 then
          ctrl2:Refresh()
        end
      end
    end)
  end
end

function ArchiveInfoDetailCtrl:CloseCommentBtnClick(obj, context)
  local archiveWorldDesc = self.model:GetArchiveWorldDesc()
  
  local function cancelBtnCb()
    GetInst("MINIUIMessageBox"):HideMessageBox()
  end
  
  local function closeBtnCb()
    if archiveWorldDesc then
      GetInst("CommentSystemServiceNew"):ReqCloseComment(archiveWorldDesc.worldid, archiveWorldDesc.realowneruin, archiveWorldDesc.worldname, function(cbData)
        if cbData and cbData.ret == 0 then
          local ctrl = GetInst("MiniUIManager"):GetCtrl("ArchiveInfoDetail")
          if ctrl then
            ctrl:SetCommentBtn()
          end
          local ctrl2 = GetInst("MiniUIManager"):GetCtrl("MapCommentNew")
          if ctrl2 then
            ctrl2:ShowStateUI(2)
          end
        end
      end)
    end
    GetInst("MINIUIMessageBox"):HideMessageBox()
  end
  
  local content = GetS(29004)
  GetInst("MINIUIMessageBox"):ShowMessageBox(2, "", content, {
    GetS(29005),
    GetS(35517)
  }, self, {closeBtnCb, cancelBtnCb})
end

function ArchiveInfoDetailCtrl:SetDownloadProgress(state)
  self:UpdateDetailViewOpBtnStatue()
  if self:CheckIsCloudSupport() then
    return
  end
  local progress = state.progress
  if state.buttontype == DOWNBTN_DOWNLOAD then
    self.view:SetButtonSelfPlayTitle(0, self.model:GetSinglePlayButtonUpdateStatus())
    self.view:SetRoomListButtonSelfPlayTitle(0)
  elseif state.buttontype == DOWNBTN_CONTINUE_DOWNLOAD then
    progress = math.max(progress, 1)
    self.view:SetButtonSelfPlayTitle(2, self.model:GetSinglePlayButtonUpdateStatus())
    self.view:SetRoomListButtonSelfPlayTitle(2)
  elseif state.buttontype == DOWNBTN_PAUSE_DOWNLOAD then
    progress = math.max(progress, 1)
    self.view:SetButtonSelfPlayTitle(1, self.model:GetSinglePlayButtonUpdateStatus())
    self.view:SetRoomListButtonSelfPlayTitle(1)
  elseif state.buttontype == DOWNBTN_ENTERWORLD then
    self.view:SetButtonSelfPlayTitle(0, self.model:GetSinglePlayButtonUpdateStatus())
    self.view:SetRoomListButtonSelfPlayTitle(0)
    if self.model:GetDownAutoJumpCreate() then
      self.model:SetDownAutoJumpCreate(false)
      local curArchiveMap = self.model:GetCurArchiveMap()
      if curArchiveMap then
        local cacheOwid = curArchiveMap.owid
        
        local function delayFunc()
          threadpool:wait(0.01)
          local nowMap = self.model:GetCurArchiveMap()
          if nowMap and nowMap.owid == cacheOwid then
            self:SelfPlayBtnClick()
          end
        end
        
        threadpool:work(delayFunc)
      end
    end
  end
  self.view:SetMapDownloadProgress(progress)
end

function ArchiveInfoDetailCtrl:AddMapContentPage()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("MapCommentMainPageNew")
  if ctrl then
    return
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_comp",
    "miniui/miniworld/common",
    "miniui/miniworld/c_miniwork",
    "miniui/miniworld/c_shop"
  })
  local incomingParam = self.model:GetIncomingParam()
  GetInst("MiniUIManager"):OpenUI("mapCommentMainPageSame", "miniui/miniworld/commentSystemNew", "MapCommentMainPageNewAutoGen", {
    ArchiveWorldDesc = incomingParam.ArchiveWorldDesc,
    CurArchiveMap = incomingParam.CurArchiveMap,
    param = incomingParam.CommentParam,
    aligment = 1
  })
  ctrl = GetInst("MiniUIManager"):GetCtrl("MapCommentMainPageNew")
  local mainRoot = ctrl.view.root
  local spaceRoot = self.view.widgets.commentSpace
  if spaceRoot:getChildIndex(mainRoot) < 0 then
    mainRoot:relations():clearAll()
    spaceRoot:addChild(mainRoot)
    mainRoot:setHeight(spaceRoot:getHeight())
    mainRoot:setPosition(0, 0)
    mainRoot:addRelation(spaceRoot, Size_RelationType)
  end
end

function ArchiveInfoDetailCtrl:SetAuthor(archiveWorldDesc)
  self.view:SetMapAuthor(archiveWorldDesc)
  local shortUin = getShortUin(archiveWorldDesc.realowneruin)
  if shortUin ~= GetMyUin() then
    local uin = archiveWorldDesc.realowneruin or 0
    local bCanFollow = CanFollowPlayer(uin)
    self.model:SetbCanFollow(bCanFollow)
    self.view:SetFollowButtonState(bCanFollow)
  else
    self.model:SetbCanFollow(false)
    self.view:SetFollowButtonState(false, true)
  end
end

function ArchiveInfoDetailCtrl:SetTemplateTime(curArchiveMap)
  self.view:SetTemplateTime(curArchiveMap and curArchiveMap.makelong or 0)
end

function ArchiveInfoDetailCtrl:SetDownloadCount(curArchiveMap)
  self.view:SetDownloadCount(curArchiveMap and curArchiveMap.total_download_count or 0)
end

function ArchiveInfoDetailCtrl:SetPlayedCount(curArchiveMap)
  if curArchiveMap and curArchiveMap.owid and GetInst("InspireDataService"):GetInspireIsOpen() then
    local function callback(data)
      local play_count = curArchiveMap.play_count or 0
      
      if data then
        play_count = play_count + data.play_count
      end
      local ctrl = GetInst("MiniUIManager"):GetCtrl("ArchiveInfoDetail")
      if ctrl then
        ctrl.view:SetMapPlayedCount(play_count)
      end
    end
    
    local userData = {
      isPureInspire = true,
      mapId = curArchiveMap.owid,
      staticType = 0
    }
    GetInst("InspireDataService"):GetInspireData(callback, userData)
  else
    self.view:SetMapPlayedCount(curArchiveMap and curArchiveMap.play_count or 0)
  end
end

function ArchiveInfoDetailCtrl:SetPlayingCount(curArchiveMap)
  if curArchiveMap and curArchiveMap.owid then
    local playingNum = GetInst("RoomService"):GetMapPlayerNum(curArchiveMap.owid, true)
    if curArchiveMap.casual == 1 then
      playingNum = GetInst("RoomService"):GetLittleGameMapPlayerNum(curArchiveMap.owid, true)
    end
    self.view:SetMapPlayingCount(playingNum)
    threadpool:work(function()
      GetInst("RoomService"):ReqMapPlayerCount({
        curArchiveMap.owid
      }, spData)
      local playingNum = GetInst("RoomService"):GetMapPlayerNum(curArchiveMap.owid, false)
      if curArchiveMap.casual == 1 then
        playingNum = GetInst("RoomService"):GetLittleGameMapPlayerNum(curArchiveMap.owid, true)
      end
      local ctrl = GetInst("MiniUIManager"):GetCtrl("ArchiveInfoDetail")
      if 0 < playingNum and ctrl then
        ctrl.view:SetMapPlayingCount(playingNum)
      end
    end)
  else
    self.view:SetMapPlayingCount(0)
  end
end

function ArchiveInfoDetailCtrl:SetType(archiveWorldDesc)
  local gameLabel = archiveWorldDesc.gameLabel
  local worldtype = archiveWorldDesc.worldtype
  if gameLabel == 0 then
    gameLabel = GetLabel2Owtype(worldtype)
  end
  self.view:SetMapType(gameLabel)
end

function ArchiveInfoDetailCtrl:SetUpGradeTime(curArchiveMap)
  local last_upload_time = curArchiveMap.last_upload_time
  local share_version = curArchiveMap.share_version
  local showTime = last_upload_time or 0
  showTime = 0 < showTime and showTime or share_version or 0
  self.view:SetMapUpGradeTime(showTime)
end

function ArchiveInfoDetailCtrl:SetDownload(curArchiveMap)
  if not curArchiveMap then
    return
  end
  local state = GetMapDownloadBtnState(curArchiveMap)
  self:SetDownloadProgress(state)
  local isCloudServer = self:CheckIsCloudSupport()
  local param = {
    mapSize = tonumber(string.format("%0.2f", curArchiveMap.size / 1024 / 1024)),
    type = state.buttontype,
    isUpdateType = false,
    progress = state.progress,
    downloadCount = curArchiveMap.download_count,
    downloadType = nil,
    isCloudServer = isCloudServer
  }
  local worldInfo = AccountManager:findWorldDesc(curArchiveMap.owid)
  if worldInfo then
    param.downloadType = worldInfo.openpushtype
  end
  if param.type == DOWNBTN_DOWNLOAD then
    local archiveWorldDesc = self.model:GetArchiveWorldDesc()
    local fromowid = archiveWorldDesc.fromowid
    local isUpdate = self.model:CheckMapIsUpdate(fromowid, curArchiveMap.share_version)
    param.isUpdateType = isUpdate
  end
end

function ArchiveInfoDetailCtrl:SetLikeCount(curArchiveMap)
  local like_count, dislike_count = 0, 0
  self.view:SetMapLikeCount(like_count, dislike_count)
  if not curArchiveMap then
    return
  end
  like_count, dislike_count = FindLikeCount(curArchiveMap.owid)
  like_count = like_count or curArchiveMap.like or 0
  dislike_count = dislike_count or curArchiveMap.dislike or 0
  like_count = like_count < 0 and 0 or like_count
  dislike_count = dislike_count < 0 and 0 or dislike_count
  self.view:SetMapLikeCount(like_count, dislike_count)
  ReqMapLikeState(curArchiveMap)
end

function ArchiveInfoDetailCtrl:SetShareInfo(curArchiveMap)
  local share_count = FindShareCount(curArchiveMap.owid)
  share_count = share_count or curArchiveMap.share or 0
  self.view:SetMapShareInfo(share_count)
end

function ArchiveInfoDetailCtrl:SetLikeButtonStatus(bLike, bDislike)
  self.model:SetLikeAndDislike(bLike, bDislike)
  local bLocalLike, bLocalDislike = self.model:GetLikeAndDislike()
  self.view:SetMapLikeButtonStatus(bLocalLike, bLocalDislike)
end

function ArchiveInfoDetailCtrl:SetTagsInfo(curArchiveMap)
  self.view:SetMapTags(0)
  if GetInst("ShareArchiveInterface"):IsMapTagOpened() then
    local cid = curArchiveMap.owid
    GetInst("MapBindTagsInterface"):ReqContentByTagIds(curArchiveMap.tags, nil, function(ret)
      if ret and ret.code == 0 then
        MiniLog("lwtao ReqContentByTagIds", JSON:encode(ret))
        local ctrl = GetInst("MiniUIManager"):GetCtrl("ArchiveInfoDetail")
        if ctrl then
          ctrl.model:SetMapTagsCache(ret.data, cid)
          local taglist = ctrl.model:GetMapTagsCache()
          ctrl.view:SetMapTags(#taglist)
        end
      end
    end)
  end
end

function ArchiveInfoDetailCtrl:TagListClickItem(obj, context)
end

function ArchiveInfoDetailCtrl:TagListItemRenderer(comp, idx, obj)
  local itemData = self.model:GetMapTagsCacheByIndex(idx + 1)
  ShowGameTipsWithoutFilter("lwtaoP TagListItemRenderer")
  MiniLog("lwtaoP TagListItemRenderer", JSON:encode(itemData))
  if not itemData then
    return
  end
  self:RigisterTagClickEvent(idx, obj, itemData)
  self.view:OnMapTagListItemRender(idx, obj, itemData)
  local curArchiveMap = self.model:GetCurArchiveMap()
  local owid = curArchiveMap and curArchiveMap.owid or 0
  local interface = GetInst("MapBindTagsInterface")
  self:reportEvent("MINI_MAP_DETAIL_1", "Tag", "click", {
    slot = idx + 1,
    cid = owid,
    standby1 = itemData.content,
    standby2 = interface:GetTagRptBy2(itemData)
  })
end

function ArchiveInfoDetailCtrl:RigisterTagClickEvent(idx, sender, itemData)
  self:RigisterVirtualCellClickEvent(sender, function(obj, context)
    local curArchiveMap = self.model:GetCurArchiveMap()
    local owid = curArchiveMap and curArchiveMap.owid or 0
    local interface = GetInst("MapBindTagsInterface")
    local isOfficial = interface:IsOfficial(itemData)
    local isActivity = interface:IsActivity(itemData)
    self:reportEvent("MINI_MAP_DETAIL_1", "Tag", "click", {
      slot = idx + 1,
      cid = owid,
      standby1 = itemData.content,
      standby2 = interface:GetTagRptBy2(itemData)
    })
    
    local function closeBack()
      if owid and 0 < owid then
        ShowMiniWorksMapDetailByMapID(owid)
      end
    end
    
    if isOfficial or isActivity then
      local closebase = GetInst("MapBindTagsInterface"):AsyncOpenTagMapsUI(itemData, function()
        GetInst("MiniUIManager"):CloseUI("ArchiveInfoDetailAutoGen")
      end, closeBack)
      if closebase then
        GetInst("MiniUIManager"):CloseUI("ArchiveInfoDetailAutoGen")
      end
    elseif 0 < #itemData.content then
      local param = {
        autoSearchKey = itemData.content,
        closeBack = closeBack
      }
      if GetInst("NSearchPlatformService"):ShowSearchPlatform(param) then
        GetInst("MiniUIManager"):CloseUI("ArchiveInfoDetailAutoGen")
        GetInst("MiniUIManager"):CloseUI("TagMapsAutoGen")
      end
    end
  end)
end

function ArchiveInfoDetailCtrl:RefreshRoom(obj, context)
  self:reportEvent("MINI_MAP_ROOM_LIST", "Refresh", "click")
  self:ReqRoomList()
end

function ArchiveInfoDetailCtrl:ReqRoomList()
  self.model:ReqRoomList(function(reqOwid)
    local ctrl = GetInst("MiniUIManager"):GetCtrl("ArchiveInfoDetail")
    if ctrl and reqOwid == ctrl.model:GetOwid() then
      ctrl:SetRoomsList()
    end
  end)
end

function ArchiveInfoDetailCtrl:SetRoomsList()
  local list = self.model:GetRoomList()
  self.view:SetMapRooms(#list)
end

function ArchiveInfoDetailCtrl:RoomListClickItem(obj, context)
end

function ArchiveInfoDetailCtrl:RoomListItemRenderer(comp, idx, obj)
  local itemdata = self.model:GetIndexRoomItem(idx + 1)
  if not itemdata then
    return
  end
  local curArchiveMap = self.model:GetCurArchiveMap()
  self:reportEvent("MINI_MAP_ROOM_LIST", "RoomCard", "view", {
    cid = curArchiveMap.owid,
    slot = idx + 1
  })
  self:RigisterItemClickEvent(idx, obj, itemdata)
  self.view:RoomItemRenderer(idx, obj, itemdata)
end

function ArchiveInfoDetailCtrl:RigisterItemClickEvent(idx, sender, data)
  self:RigisterVirtualCellClickEvent(sender, function(obj, context)
    if data then
      local teamupSer = GetInst("TeamupService")
      if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
        ShowGameTips(GetS(26045))
        return
      end
      local curArchiveMap = self.model:GetCurArchiveMap()
      local AppendReportInfo = self.model:GetIncomingParam().AppendReportInfo
      self:reportEvent("MINI_MAP_ROOM_LIST", "RoomCard", "click", {
        cid = curArchiveMap.owid,
        slot = idx + 1
      })
      InsertStandReportGameJoinParamArg({
        sceneid = "48",
        cardid = "MINI_MAP_ROOM_LIST",
        compid = "RoomCard",
        ctype = "1",
        slot = tostring(idx + 1),
        trace_id = self.model:GetReportAptTraceid(),
        alg_inter = self:GetAppendDataByName("alg_inter"),
        requestid = self:GetRequestID(),
        slot = AppendReportInfo and AppendReportInfo.slot or nil
      })
      GetInst("ReportGameDataManager"):NewGameJoinParam("48", "MINI_MAP_ROOM_LIST", "RoomCard", self.model:GetReportAptTraceid(), self:GetAppendDataByName("alg_inter"), self:GetRequestID())
      GetInst("ReportGameDataManager"):SetJoinSlot(tostring(idx + 1))
      if AppendReportInfo and AppendReportInfo.slot then
        GetInst("ReportGameDataManager"):SetJoinSlot(AppendReportInfo.slot)
      end
      threadpool:work(function()
        if data.isCaptain then
          GetInst("GameHallToolInterface"):CommonMapJoinClickCall(curArchiveMap.owid)
        else
          GetInst("GameHallToolInterface"):CommonRoomJoinClickCall(data.roomID, {
            slot = tostring(idx + 1)
          })
        end
      end)
    end
  end)
end

function ArchiveInfoDetailCtrl:RigisterVirtualCellClickEvent(sender, call)
  if sender then
    local cData = sender:getCustomData() or {}
    if cData.eventKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(sender, cData.eventKey)
      sender:setCustomData({})
    end
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(sender, UIEventType_Click, function(obj, context)
      if call then
        call(obj, context)
      end
    end)
    sender:setCustomData({eventKey = key})
  end
end

function ArchiveInfoDetailCtrl:DownloadMap(downFinishCall, isClick, compID)
  if isClick then
    self.model:SetSinglePlayButtonUpdateStatus(true)
  else
    self.model:SetSinglePlayButtonUpdateStatus(false)
  end
  local curArchiveMap = self.model:GetCurArchiveMap()
  local state = GetMapDownloadBtnState(curArchiveMap)
  if state.buttontype == DOWNBTN_ENTERWORLD then
    if downFinishCall then
      downFinishCall()
    end
    return
  end
  local curArchiveMapOptions = copy_table(self.model:GetCurArchiveMapOptions()) or {}
  if state.progress > 0 and compID then
    self:reportEvent("MINI_MAP_DETAIL_1", compID, "map_continue", {ctype = 1})
  else
    self:reportEvent("MINI_MAP_DETAIL_1", compID, "map_download", {ctype = 1})
  end
  if state.buttontype == DOWNBTN_DOWNLOAD or state.buttontype == DOWNBTN_CONTINUE_DOWNLOAD then
    local verify = BreakLawMapControl:VerifyMapID(curArchiveMap.owid)
    if verify == 1 then
      ShowGameTips(GetS(10559), 3)
      return
    elseif verify == 2 then
      ShowGameTips(GetS(3632), 3)
      return
    end
    local download_fail = false
    if not DownloadMap(curArchiveMap, curArchiveMapOptions) then
      download_fail = true
    end
  elseif state.buttontype == DOWNBTN_PAUSE_DOWNLOAD then
    StopDownloadMap(curArchiveMap)
  end
  self:UpdateDownloadRef(curArchiveMap)
end

function ArchiveInfoDetailCtrl:MapTagsListRender(comp, idx, obj)
  local list = self.model:GetMapTags()
  local item = list[idx + 1]
  if not item then
    return
  end
  self.view:MapTagsListRender(idx, obj, item)
end

function ArchiveInfoDetailCtrl:SetTopTagsInfo(curArchiveMap, archiveWorldDesc)
  self.view:SetTopTagsInfo({})
  local display_rank = curArchiveMap.display_rank or 0
  if display_rank == 2 then
    self.model:SetMapTags({
      idx = 1,
      text = GetS(3843)
    })
  end
  if curArchiveMap.push_up3 and 0 < curArchiveMap.push_up3 then
    self.model:SetMapTags({
      idx = 3,
      text = "<img src='ui://wxmku8b8efqjbo'>" .. string.format("%s", GetS(1336, curArchiveMap.push_up3))
    })
  end
  MiniLog("lwtaoP curArchiveMap.casual = ", curArchiveMap.casual)
  if curArchiveMap and curArchiveMap.casual == 1 then
    self.model:SetMapTags({
      idx = 4,
      text = "<img src='ui://c_hpm_commonicon/laber_game'>" .. string.format("%s", GetS(21868))
    })
  else
    self.model:SetMapTags({
      idx = 4,
      text = "<img src='ui://c_hpm_commonicon/laber_mould'>" .. string.format("%s", GetS(25217))
    })
  end
  self.view:SetTopTagsInfo(self.model:GetMapTags())
end

function ArchiveInfoDetailCtrl:reportEvent(view, copm, event, extend)
  extend = extend or {}
  extend.trace_id = self.model:GetReportAptTraceid()
  extend.alg_inter = self:GetAppendDataByName("alg_inter")
  if not extend.cid then
    local curArchiveMap = self.model:GetCurArchiveMap()
    if curArchiveMap then
      local bLike, bDislike = self.model:GetLikeAndDislike()
      extend.cid = curArchiveMap and curArchiveMap.owid and tostring(curArchiveMap.owid) or 0
    end
  end
  local sceneId = "6603"
  if self:CheckIsCloudSupport() then
    sceneId = "6602"
  end
  standReportEvent(sceneId, view, copm, event, extend)
end

function ArchiveInfoDetailCtrl:HeadFrameBtnClick(obj, context)
  threadpool:work(function()
    self:reportEvent("MINI_MAP_DETAIL_1", "PersonInformation", "click")
    if getglobal("ShopSkinDisplay"):IsShown() then
      GetInst("UIManager"):GetCtrl("ShopSkinDisplay"):CloseBtnClicked()
      if IsUIFrameShown("ArchiveInfoFrameEx") then
        GetInst("UIManager"):Close("ArchiveInfoFrameEx")
      end
    end
    if getglobal("Shop"):IsShown() then
      GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
    end
    local archiveWorldDesc = self.model:GetArchiveWorldDesc()
    NewArchiveInfoFrameIntroduceLinkName_OnClick(archiveWorldDesc, true)
  end)
end

function ArchiveInfoDetailCtrl:GetAppendDataByName(name)
  local data
  if self.model:GetIncomingParam() then
    local appendReportInfo = self.model:GetIncomingParam().AppendReportInfo
    if "table" == type(appendReportInfo) then
      data = appendReportInfo[name]
    end
  end
  return data
end

function ArchiveInfoDetailCtrl:GetRequestID()
  local requestID
  if self.model:GetIncomingParam() then
    local appendReportInfo = self.model:GetIncomingParam().AppendReportInfo
    if "table" == type(appendReportInfo) then
      requestID = appendReportInfo.rptRequestID
    end
  end
  return requestID
end

function ArchiveInfoDetailCtrl:CheckIsCloudSupport()
  local curArchiveMap = self.model:GetCurArchiveMap()
  if curArchiveMap then
    return curArchiveMap.casual == self.define.mapDetailType.miniGame
  end
  return false
end

function ArchiveInfoDetailCtrl:GetMapDetailType()
  local curArchiveMap = self.model:GetCurArchiveMap()
  if curArchiveMap and curArchiveMap.casual == 1 then
    return self.define.mapDetailType.miniGame
  end
  return self.define.mapDetailType.template
end

function ArchiveInfoDetailCtrl:UpdateDetailViewOpBtnStatue()
  local mapDetailType = self:GetMapDetailType()
  local mapExit = false
  if mapDetailType ~= self.define.mapDetailType.miniGame then
    local archiveWorldDesc = self.model:GetArchiveWorldDesc()
    if archiveWorldDesc and archiveWorldDesc.worldid then
      local worldDesc = AccountManager:findWorldDesc(archiveWorldDesc.worldid)
      if worldDesc and worldDesc.openpushtype < 3 then
        mapExit = true
      end
    end
  end
  self.view:UpdateDetailViewOpBtnStatue(mapDetailType, mapExit)
end

function ArchiveInfoDetailCtrl:UpdateDownloadRef(curArchiveMap)
  if not curArchiveMap then
    return
  end
  local state = GetMapDownloadBtnState(curArchiveMap)
  self:SetDownloadProgress(state)
  local mapSize
  if curArchiveMap.size then
    mapSize = tonumber(string.format("%0.2f", curArchiveMap.size / 1024 / 1024))
  end
  self.view:SetMapSize(mapSize)
end

function ArchiveInfoDetailCtrl:RefreshRankBtn()
  self.view.widgets.rankBtn:setVisible(false)
end

function ArchiveInfoDetailCtrl:OnRankJump(obj, context)
  local rank_cfg = self.model:GetRankCfg()
  if rank_cfg and rank_cfg.rank then
    local jump_url = rank_cfg.rank.rank_jump.string_jump_url or ""
    open_http_link(jump_url)
  end
end

function ArchiveInfoDetailCtrl:OnBeginGame(obj, context)
  local teamupSer = GetInst("TeamupService")
  if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
    ShowGameTips(GetS(26045))
    return
  end
  local curArchiveMap = self.model:GetCurArchiveMap()
  if not curArchiveMap then
    return
  end
  local AppendReportInfo = self.model:GetIncomingParam().AppendReportInfo
  local views = {
    "DAY_BOARD",
    "WEEK_BOARD",
    "ALL_BOARD"
  }
  self:reportEvent(views[self.select_rank_type], "GameStartButton", "click")
  InsertStandReportGameJoinParamArg({
    sceneid = "48",
    cardid = views[self.select_rank_type],
    compid = "GameStartButton",
    ctype = "1",
    trace_id = self.model:GetReportAptTraceid(),
    alg_inter = self:GetAppendDataByName("alg_inter"),
    requestid = self:GetRequestID(),
    slot = AppendReportInfo and AppendReportInfo.slot or nil
  })
  GetInst("ReportGameDataManager"):NewGameJoinParam("48", views[self.select_rank_type], "GameStartButton", self.model:GetReportAptTraceid(), self:GetAppendDataByName("alg_inter"), self:GetRequestID())
  if AppendReportInfo and AppendReportInfo.slot then
    GetInst("ReportGameDataManager"):SetJoinSlot(AppendReportInfo.slot)
  end
  local isCloudServer = self:CheckIsCloudSupport()
  if isCloudServer then
    RoomFrame_SetQuickMatchReportInfo("48", views[self.select_rank_type], "GameStartButton", 0, self.model:GetReportAptTraceid(), self:GetAppendDataByName("alg_inter"), self:GetRequestID())
    ArchiveInfoFrameTopFasterEnterOWBtn_OnClick(true, curArchiveMap.owid)
  else
    local archiveWorldDesc = self.model:GetArchiveWorldDesc()
    ArchiveWorldDescWorldId = archiveWorldDesc.worldid
    RoomFrame_SetQuickMatchReportInfo("48", views[self.select_rank_type], "GameStartButton", 0, self.model:GetReportAptTraceid(), self:GetAppendDataByName("alg_inter"), self:GetRequestID())
    ArchiveInfoFrameTopFasterEnterOWBtn_OnClick(true, curArchiveMap.owid)
  end
end

function ArchiveInfoDetailCtrl:RankBtnClick(obj, context)
  self:reportEvent("MAP_DETAIL_CONTAINER", "RankingTab", "click")
  self:reportEvent("RANKING_BOARD", "-", "view")
  self:reportEvent("RANKING_BOARD", "DayBoardTab", "view")
  self:reportEvent("RANKING_BOARD", "WeekBoardTab", "view")
  self:reportEvent("RANKING_BOARD", "AllBoardTab", "view")
  self:ReqRankList(self.define.RankType.day_rank)
end

function ArchiveInfoDetailCtrl:OnRankListChanged(obj, context)
  local index = self.view.widgets.rankController:getSelectedIndex()
  local copms = {
    "DayBoardTab",
    "WeekBoardTab",
    "AllBoardTab"
  }
  self:reportEvent("RANKING_BOARD", copms[index + 1], "click")
  self:ReqRankList(index + 1)
end

function ArchiveInfoDetailCtrl:ReqRankList(rank_type)
  rank_type = rank_type or self.define.RankType.day_rank
  local rank_type_list = {
    "day_rank",
    "week_rank",
    "rank_all"
  }
  local action = rank_type_list[rank_type] or "day_rank"
  self.model:ReqRankList(action, function(reqOwid)
    local ctrl = GetInst("MiniUIManager"):GetCtrl("ArchiveInfoDetail")
    if ctrl and reqOwid == ctrl.model:GetOwid() then
      ctrl:SetRankList()
      self.select_rank_type = rank_type
      local views = {
        "DAY_BOARD",
        "WEEK_BOARD",
        "ALL_BOARD"
      }
      self:reportEvent(views[rank_type], "-", "view")
    end
  end)
end

function ArchiveInfoDetailCtrl:SetRankList()
  local rank = self.model:GetRankList()
  local count = #rank
  if 0 < count and count < 3 then
    count = 3
  end
  self.view:SetMapRank(count)
  self:OnRankSelf()
  self.view:detachAvatarView()
  self:OnRankSelect(0)
end

function ArchiveInfoDetailCtrl:OnRankSelf()
  local mine = self.model:GetRankMine()
  local creator_data = self.model:GetCreatorMapData()
  self.view:OnRankSelf(mine, creator_data)
  local views = {
    "DAY_BOARD",
    "WEEK_BOARD",
    "ALL_BOARD"
  }
  self:reportEvent(views[self.select_rank_type], "GameStartButton", "view")
  local uin = mine.uin or AccountManager:getUin()
  local index = mine.index or 0
  self:reportEvent(views[self.select_rank_type], "RankingCard", "view", {slot = index, standby1 = uin})
end

function ArchiveInfoDetailCtrl:RankListItemRenderer(comp, idx, obj)
  local rank = self.model:GetRankList()
  local itemData = rank[idx + 1] or {}
  if not itemData then
    return
  end
  local creator_data = self.model:GetCreatorMapData()
  local select_idx = self.model:GetRankSelect()
  self.view:OnRankListItemRender(idx, obj, itemData, select_idx, creator_data)
  local views = {
    "DAY_BOARD",
    "WEEK_BOARD",
    "ALL_BOARD"
  }
  local uin = itemData.uin
  local index = itemData.index or idx + 1
  self:reportEvent(views[self.select_rank_type], "RankingCard", "view", {slot = index, standby1 = uin})
end

function ArchiveInfoDetailCtrl:OnClickRankItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local contentList = self.view.widgets.rankList
  local idx = item:getCustomData()
  if idx == self.model:GetRankSelect() then
    return
  end
  self:OnRankSelect(idx)
  local rank = self.model:GetRankList()
  local itemData = rank[idx + 1] or {}
  if itemData and next(itemData) then
    local uin = tonumber(itemData.uin)
    local index = itemData.index or idx + 1
    local views = {
      "DAY_BOARD",
      "WEEK_BOARD",
      "ALL_BOARD"
    }
    self:reportEvent(views[self.select_rank_type], "RankingCard", "click", {slot = index, standby1 = uin})
  end
end

function ArchiveInfoDetailCtrl:OnClickRankSelf(obj, context)
  if -1 == self.model:GetRankSelect() then
    return
  end
  self:OnRankSelect(-1)
  local mine = self.model:GetRankMine()
  local views = {
    "DAY_BOARD",
    "WEEK_BOARD",
    "ALL_BOARD"
  }
  local uin = AccountManager:getUin()
  local index = mine.index or 0
  self:reportEvent(views[self.select_rank_type], "RankingCard", "click", {slot = index, standby1 = uin})
end

function ArchiveInfoDetailCtrl:OnRankSelect(idx)
  self.model:SetRankSelect(idx)
  local uin, itemData
  if idx == -1 then
    local itemData = self.model:GetRankMine()
    uin = AccountManager:getUin()
  else
    local rank = self.model:GetRankList()
    itemData = rank[idx + 1] or {}
    if itemData and next(itemData) then
      uin = tonumber(itemData.uin or AccountManager:getUin())
    end
  end
  if uin then
    self.view:showAvatarView(uin)
    self:RefreshSelect()
    local views = {
      "DAY_BOARD",
      "WEEK_BOARD",
      "ALL_BOARD"
    }
    local index = itemData.index or idx + 1
    self:reportEvent(views[self.select_rank_type], "Avatar", "view", {slot = index, standby1 = uin})
  end
end

function ArchiveInfoDetailCtrl:RefreshSelect()
  if self.model:GetRankSelect() == -1 then
    self.view:OnRankSelfSelect(true)
  else
    self.view:OnRankSelfSelect(false)
  end
  self.view.widgets.rankList:refreshVirtualList()
end

function ArchiveInfoDetailCtrl:RefreshBodyView()
  local itemData = self.model:GetRankSelectData()
  if itemData and next(itemData) then
    local uin = tonumber(itemData.uin or AccountManager:getUin())
    self.view:showAvatarView(uin)
    local views = {
      "DAY_BOARD",
      "WEEK_BOARD",
      "ALL_BOARD"
    }
    self:reportEvent(views[self.select_rank_type], "Avatar", "view", {standby1 = uin})
  end
end

function ArchiveInfoDetailCtrl:OnAvatarClick(obj, context)
  local itemData = self.model:GetRankSelectData()
  if self.view.widgets.img_avatar:isVisible() == true then
    return
  end
  if getglobal("ShopSkinDisplay"):IsShown() then
    GetInst("UIManager"):GetCtrl("ShopSkinDisplay"):CloseBtnClicked()
    if IsUIFrameShown("ArchiveInfoFrameEx") then
      GetInst("UIManager"):Close("ArchiveInfoFrameEx")
    end
  end
  if getglobal("Shop"):IsShown() then
    GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
  end
  if getglobal("MiniWorksFrame"):IsShown() then
    MiniWorksFrameCloseBtn_OnClick()
    GetInst("UIManager"):Close("ArchiveInfoFrameEx")
    needCloseBack = false
  end
  if itemData then
    local uin = tonumber(itemData.uin or AccountManager:getUin())
    OpenNewPlayerCenter(uin)
    SearchWatchUin = uin
    if needCloseBack and inputArchiveWorldDesc then
      local owid = 0
      if inputArchiveWorldDesc.realowneruin == inputArchiveWorldDesc.owneruin then
        owid = inputArchiveWorldDesc.worldid
      else
        owid = inputArchiveWorldDesc.fromowid
      end
      PEC_SetCloseCallBack(function()
        ShowMiniWorksMapDetailByMapID(owid)
      end)
      GetInst("UIManager"):Close("ArchiveInfoFrameEx")
      GetInst("MiniUIManager"):CloseUI("ArchiveInfoDetailAutoGen")
    end
    local playerCenterLevel = getglobal("PlayerExhibitionCenter"):GetFrameLevel()
    GetInst("CommentSystemInterfaceNew"):SetArchiveInfoFrameLevel(playerCenterLevel - 10)
    MiniWorksTopicDetailSetLevel()
    local views = {
      "DAY_BOARD",
      "WEEK_BOARD",
      "ALL_BOARD"
    }
    self:reportEvent(views[self.select_rank_type], "Avatar", "click", {standby1 = uin})
  end
end

function ArchiveInfoDetailCtrl:avatarLoaderTouchBegin(obj, context)
  local modelView = self.view.widgets.avatarLoader:getOrInitModelView()
  self.yawAngle = modelView:getCameraYaw()
  self.start_pos = context:getInput():getPosition()
  context:captureTouch()
end

function ArchiveInfoDetailCtrl:avatarLoaderTouchMove(obj, context)
  local cur_pos = context:getInput():getPosition()
  local modelView = self.view.widgets.avatarLoader:getOrInitModelView()
  local deltaX = cur_pos.x - self.start_pos.x
  local angleX = self.yawAngle + deltaX
  modelView:setRotateAngle(-angleX)
end

function ArchiveInfoDetailCtrl:avatarLoaderTouchEnd(obj, context)
  local cur_pos = context:getInput():getPosition()
  local modelView = self.view.widgets.avatarLoader:getOrInitModelView()
  local deltaX = cur_pos.x - self.start_pos.x
  if math.abs(deltaX) < 10 then
    self:OnAvatarClick(obj, context)
  end
end

function ArchiveInfoDetailCtrl:GetFrameLevel()
  return self.view:GetFrameLevel()
end

function ArchiveInfoDetailCtrl:SetFrameLevel(level)
  return self.view:SetFrameLevel(level)
end

local GameHallContentSubCfgRoom = ClassEx("GameHallContentSubCfgRoom", ClassList.GameHallContentSubCfgTemplate)

function GameHallContentSubCfgRoom:Init(param)
  self.pageCount = param.pageCount or 20
  local cfgParam = copy_table(param)
  cfgParam.pullDownRefresh = true
  cfgParam.pullUpRefresh = true
  cfgParam.closeScrollBottomRefresh = true
  cfgParam.card = self:_TranRoomCardCfg(param.cardId)
  cfgParam.pagePackageName = "GameHall"
  cfgParam.pageUIName = "GameHallCompComList"
  cfgParam.fillRow = true
  cfgParam.supportSpreadCfg = false
  cfgParam.doNotCacheLastShow = true
  cfgParam.onlyOnePage = true
  self:InitCfg(cfgParam)
end

function GameHallContentSubCfgRoom:SyncRequest(curPageCnt, subCfg, curCount, customData)
  subCfg = table.clone(subCfg or {})
  curPageCnt = math.max(curPageCnt or 0, 0)
  local urlParams = {}
  urlParams.uuid = generateRequestID()
  local roomList = GetInst("RoomService"):GetSimpleRoomList(nil, nil, urlParams)
  roomList = roomList or {}
  local ret = self:PackRoomList(roomList, subCfg, customData, urlParams.uuid)
  local insertIdx = 1
  local handInsertRoom = {}
  local handInserted = false
  if 0 == curPageCnt then
    handInsertRoom, insertIdx = self:_in_sync_getHandACreateRoomInfos(subCfg.customInsertCfgId)
    local roomsList = handInsertRoom or {}
    handInsertRoom = self:PackRoomList(roomsList, subCfg, customData, urlParams.uuid) or {}
  end
  insertIdx = math.max(tonumber(insertIdx) or 1, 1)
  
  local function handSelectMapInsertFunc()
    if not handInserted then
      local tempInsertPos = insertIdx
      for index, info in ipairs(handInsertRoom) do
        table.insert(ret, tempInsertPos + index - 1, info)
      end
    end
    handInserted = true
  end
  
  local addpage = false
  for index, info in ipairs(ret) do
    addpage = true
    if index == insertIdx then
      handSelectMapInsertFunc()
      break
    end
  end
  handSelectMapInsertFunc()
  return ret, customData, addpage
end

function GameHallContentSubCfgRoom:PackRoomList(roomList, subCfg, customData, RptRequestID)
  local hasCanUseRoom = false
  local retDatas = {}
  for mindex, roomDesc in ipairs(roomList or {}) do
    local cacheInfo = {}
    local roomType = GetInst("RoomService"):GetRoomTypeByID(roomDesc.room_id)
    if roomType and AllRoomManager.RoomType.QuickupCloudServer ~= roomType then
      cacheInfo.roomType = roomType
      cacheInfo.roomID = roomDesc.room_id
      cacheInfo.roomName = roomDesc.room_name
      cacheInfo.mapName = roomDesc.map_name or ""
      cacheInfo.thumbnail = roomDesc.thumbnail
      cacheInfo.mapowid = roomDesc.map_id
      cacheInfo.hostName = roomDesc.nick_name or ""
      cacheInfo.hostUin = roomDesc.uin
      cacheInfo.playerNum = roomDesc.player_num or 0
      cacheInfo.roomCap = roomDesc.room_cap or 6
      cacheInfo.hasPwd = roomDesc.has_password == 1
      cacheInfo.stageLocked = roomDesc.locked or 0
      cacheInfo.connect_mode = roomDesc.connect_mode or 0
      cacheInfo.public_type = roomDesc.public_type or 0
      cacheInfo.ver = roomDesc.room_ver
      cacheInfo.label = roomDesc.label
      cacheInfo.hostHead = {
        model = roomDesc.uicon or 1,
        isHeadAvt = roomDesc.has_avatar,
        iconFrame = roomDesc.uicon_box or 1
      }
      if not cacheInfo.roomName or cacheInfo.roomName == "" then
        cacheInfo.roomName = roomDesc.map_name
      end
      cacheInfo.insertMapId = roomDesc.insertMapId
      cacheInfo.isShowPlayerNum = roomDesc.isShowPlayerNum
    else
      cacheInfo = nil
    end
    if cacheInfo then
      local rptInfo = self:CalculateCacheInfoReportTb(cacheInfo, #retDatas + 1)
      rptInfo.RptCardID = subCfg.RptCardID
      rptInfo.RptTraceId = subCfg.RptTraceId
      rptInfo.RptRequestID = RptRequestID
      local token = {
        mapowid = cacheInfo.mapowid,
        roomID = cacheInfo.roomID,
        rptInfo = rptInfo,
        srcData = cacheInfo
      }
      table.insert(retDatas, {
        data = cacheInfo,
        rptInfo = rptInfo,
        token = token
      })
    end
  end
  return retDatas
end

function GameHallContentSubCfgRoom:GetFriendCount(roomID)
  local friendNum = 0
  local friendlist = GetFriendList()
  for _, v in pairs(friendlist) do
    local is_ingame = v.is_ingame
    local _roomID = v.ingame_exdata and v.ingame_exdata.roomID or nil
    print("merci GameHallContentSubCfgRoom roomID ", is_ingame, _roomID, roomID)
    if is_ingame == true and _roomID and tostring(_roomID) == tostring(roomID) and v.uin ~= GetMiniCaptainUin() then
      friendNum = friendNum + 1
    end
  end
  print("merci GameHallContentSubCfgRoom GetFriendCount ", friendNum)
  return friendNum
end

function GameHallContentSubCfgRoom:OnClickCall(clickType, token)
  if "table" == type(token) then
    local rptInfo = copy_table(token.rptInfo or {})
    local roomType = GetInst("RoomService"):GetRoomTypeByID(token.roomID)
    if "OnClickMapName" == clickType then
      if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
        local curGuideData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
        if curGuideData and (curGuideData.meta.type == "mapcardguide1" or curGuideData.meta.type == "mapcardguide2") then
          local tb = {}
          tb.standby1 = curGuideData.meta.type
          local guideReport = GetInst("GuideReport")
          tb.standby2 = curGuideData.stepIndex
          guideReport:ReportData("Next", "click", tb)
        end
      end
      GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
        SceneId = EGuideScene.MultiLobby
      })
      local insertMapId = token.srcData.insertMapId
      if insertMapId then
        GetInst("GameHallToolInterface"):CommonMapJoinClickCall(insertMapId)
        return
      end
      if roomType == AllRoomManager.RoomType.Normal then
        rptInfo.RptCompID = "JoinButton"
      elseif roomType == AllRoomManager.RoomType.CloudServer or roomType == AllRoomManager.RoomType.QuickupCloudServer then
        rptInfo.RptCompID = "ServerJoinButton"
      end
      local joinInsertTb = {
        sceneid = rptInfo.RptSceneID,
        cardid = rptInfo.RptCardID,
        compid = rptInfo.RptCompID,
        trace_id = rptInfo.RptTraceId,
        requestid = rptInfo.RptRequestID,
        alg_inter = rptInfo.alg_inter
      }
      InsertStandReportGameJoinParamArg(joinInsertTb)
      GetInst("ReportGameDataManager"):NewGameJoinParam(rptInfo.RptSceneID, rptInfo.RptCardID, rptInfo.RptCompID, rptInfo.RptTraceId, rptInfo.alg_inter, rptInfo.RptRequestID)
      GetInst("ReportGameDataManager"):SetJoinSlot(rptInfo.slot)
      GetInst("GameHallToolInterface"):CommonRoomJoinClickCall(token.roomID, rptInfo)
      GetInst("RecentlyDataManager"):SetJoinRoomInfo(token.srcData)
    elseif "OnClickBg" == clickType or "OnClickTextureLoader" == clickType then
      if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
        local curGuideData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
        if curGuideData and (curGuideData.meta.type == "mapcardguide1" or curGuideData.meta.type == "mapcardguide2") then
          local tb = {}
          tb.standby1 = curGuideData.meta.type
          local guideReport = GetInst("GuideReport")
          tb.standby2 = curGuideData.stepIndex
          guideReport:ReportData("Next", "click", tb)
        end
      end
      GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
        SceneId = EGuideScene.MultiLobby
      })
      if not token or not token.srcData then
        return
      end
      local insertMapId = token.srcData.insertMapId
      if insertMapId then
        GetInst("GameHallToolInterface"):CommonMapCardClickCall(insertMapId)
        return
      end
      if roomType == AllRoomManager.RoomType.Normal then
        rptInfo.RptCompID = "RoomCard"
        GetInst("GameHallToolInterface"):OpenRoomDetail(token)
      elseif roomType == AllRoomManager.RoomType.CloudServer or roomType == AllRoomManager.RoomType.QuickupCloudServer then
        rptInfo.RptCompID = "ServerCard"
        if MiniUI_SvrMapDetail then
          MiniUI_SvrMapDetail.ShowUI(token.roomID, token.srcData.hostUin, token)
        end
      end
      standReportEvent(rptInfo.RptSceneID, rptInfo.RptCardID, rptInfo.RptCompID, "click", {
        cid = token.mapowid,
        slot = rptInfo.slot,
        standby1 = token.roomID
      })
    end
  end
end

function GameHallContentSubCfgRoom:CalculateCacheInfoReportTb(cacheInfo, slot)
  local rpt = {}
  rpt.standby1 = cacheInfo.roomID
  if AllRoomManager.RoomType.Normal == cacheInfo.roomType then
    rpt.standby2 = 0
  elseif AllRoomManager.RoomType.CloudServer == cacheInfo.roomType then
    rpt.standby2 = 1
  elseif AllRoomManager.RoomType.QuickupCloudServer == cacheInfo.roomType then
    rpt.standby2 = 1
  end
  rpt.cid = cacheInfo.mapowid
  rpt.slot = slot
  return rpt
end

function GameHallContentSubCfgRoom:_in_sync_getHandACreateRoomInfos(handSelectId)
  local roomInfos = {}
  local roomIdCfg, insertPos = GetInst("GameHallDataManager"):PopHandACreateRoomIds(handSelectId)
  print("-----insertroomIds----roomIdCfg-->", roomIdCfg)
  local roomIds = {}
  for _, value in ipairs(roomIdCfg) do
    table.insert(roomIds, value.roomId)
  end
  if 0 < #roomIds then
    roomInfos = GetInst("RoomService"):GetRoomListByRoomIds(roomIds) or {}
  end
  print("-----insertRooms----roomInfos-->", roomInfos)
  for _, value in ipairs(roomInfos) do
    for _, cfg in ipairs(roomIdCfg) do
      if tostring(value.room_id) == cfg.roomId then
        value.insertMapId = cfg.insertMapId
        value.isShowPlayerNum = cfg.isShowPlayerNum
        break
      end
    end
  end
  return roomInfos, insertPos
end

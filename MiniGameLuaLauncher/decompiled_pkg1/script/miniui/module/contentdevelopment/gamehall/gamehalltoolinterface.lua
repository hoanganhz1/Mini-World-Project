local GameHallToolInterface = Class("GameHallToolInterface")
local instance

function GameHallToolInterface:GetInst()
  if instance == nil then
    instance = ClassList.GameHallToolInterface.instance()
    instance:AfterInit()
  end
  return instance
end

function GameHallToolInterface:Init()
end

function GameHallToolInterface:AfterInit()
end

function GameHallToolInterface:ParseNode(node, mappingTab, infoTab)
  local parseRet = {}
  for subKey, subMappingTab in pairs(mappingTab) do
    parseRet[subKey] = {}
    if "controllers" == subKey then
      for _, value in ipairs(subMappingTab) do
        parseRet[subKey][value] = node:getController(value)
      end
    else
      for _, value in ipairs(subMappingTab) do
        if "table" == type(value) then
          local obj = node:getChild(value[1])
          if obj then
            parseRet[subKey][value[1]] = tolua.cast(obj, value[2] or "miniui.GComponent")
          end
        else
          parseRet[subKey][value] = node:getChild(value)
        end
      end
    end
  end
  if infoTab then
    for key, value in pairs(parseRet) do
      infoTab[key] = value
    end
  end
  return parseRet
end

function GameHallToolInterface:OpenRecentlyUI()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/GameHall",
    "miniui/miniworld/c_miniwork",
    "miniui/miniworld/c_hpm_common",
    "miniui/miniworld/c_hpm_commonicon"
  })
  GetInst("MiniUIManager"):OpenUI("RecentlyPlayed", "miniui/miniworld/GameHall", "RecentlyPlayedAutoGen")
end

function GameHallToolInterface:DownloadPng(node, url, defaultImg, must)
  if tolua.isnull(node) then
    return
  end
  if "string" == type(defaultImg) then
    node:setURL(defaultImg)
  end
  local customData = node:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  local key = tostring(gen_gid())
  customData.DownloadPngGenid = url
  node:setCustomData(customData)
  
  local function callback(status, errcode, filepath, userdata)
    if not tolua.isnull(node) then
      local customData = node:getCustomData()
      if "table" ~= type(customData) then
        customData = {}
      end
      userdata = userdata or {}
      if userdata.url == customData.DownloadPngGenid and status == NewMiniWorksServiceDownloadStatus.downloadSucess then
        node:setURL(filepath)
      end
    end
  end
  
  GetInst("NewMiniWorksService"):DownloadPng(url, nil, nil, 0, {url = url}, callback, must)
end

function GameHallToolInterface:_TransMapRankToTag(rank)
  if rank == 2 then
    return 1
  elseif rank == 3 then
    return 2
  end
end

function GameHallToolInterface:_In_MatchFridsRec(recReason)
  if recReason == 1 then
    return 1
  elseif recReason == 6 then
    return 2
  end
end

function GameHallToolInterface:TransFridsRecStr(recReason, firds)
  local matchRecReason = self:_In_MatchFridsRec(recReason) ~= nil
  if not firds or not (0 < #firds) then
    return nil, matchRecReason
  end
  local str
  if 1 == self:_In_MatchFridsRec(recReason) then
    if 1 < #firds then
      str = GetS(26202, tostring(#firds))
    else
      local fridName = firds[1].name or ""
      if fridName == "" then
        str = GetS(26201)
      else
        str = GetS(26203, GetInst("GameHallToolInterface"):CutStringByWord(fridName, 5))
      end
    end
  elseif 2 == self:_In_MatchFridsRec(recReason) then
    if 1 < #firds then
      str = GetS(26205, tostring(#firds))
    else
      local fridName = firds[1].name or ""
      if fridName == "" then
        str = GetS(26204)
      else
        str = GetS(26206, GetInst("GameHallToolInterface"):CutStringByWord(fridName, 5))
      end
    end
  end
  return str, matchRecReason
end

function GameHallToolInterface:TransNorRecStr(recReason)
  local kv = {
    [1] = GetS(26201),
    [2] = GetS(26207),
    [3] = GetS(26208),
    [4] = GetS(26209),
    [5] = GetS(26210),
    [6] = GetS(26204),
    [7] = GetS(26211),
    [8] = GetS(26212),
    [9] = GetS(26213),
    [10] = GetS(26214)
  }
  if kv[recReason] and kv[recReason] ~= "" then
    return kv[recReason]
  end
  return nil
end

function GameHallToolInterface:MatchRecFridAbTest()
  local _in_abkeys_firdmark = {exp_growth_friend_played_01 = 1, exp_growth_friend_played_02 = 2}
  for key, value in pairs(_in_abkeys_firdmark) do
    if ABTestMgr.IsABHitExpAccount(key) then
      return true, value
    end
  end
  return false, 0
end

local GTest = false

function GameHallToolInterface:TransSimpleMap(info, isLittleGame)
  if not info then
    return
  end
  local ret = {}
  ret.mapowid = info.map_id
  ret.title = info.map_name or ""
  ret.imgInfo = {
    localType = false,
    path = info.thumbnail
  }
  ret.label = tonumber(info.label)
  ret.authorName = info.author_name
  ret.authorUin = info.author_uin or 0
  ret.mapTag = info.map_type
  ret.btnTitle = GetS(4887)
  ret.collectNum = info.collect or 0
  ret.likeNum = info.like or 0
  local playingNum = GetInst("RoomService"):GetMapPlayerNum(ret.mapowid, true)
  if isLittleGame then
    playingNum = GetInst("RoomService"):GetLittleGameMapPlayerNum(ret.mapowid, true)
  end
  ret.playingNum = playingNum
  ret.playedNum = info.player_num
  ret.firds = {}
  ret.task_id = info.task_id
  if GTest then
    ret.collectNum = GTest_collect or 0
    ret.likeNum = GTest_like or 0
    ret.playingNum = GTest_playing or 0
    ret.playedNum = GTest_played or 0
    info.recommend_reason = math.random(1, 10)
    info.recommend_friends = {
      1000066100,
      1000041660,
      1000041207,
      734675745,
      1000042491
    }
    local rd = math.random(1, 5)
    for index = 1, rd do
      table.remove(info.recommend_friends, 1)
    end
  end
  if info.recommend_reason == nil then
    ret.recReason = 0
  else
    ret.recReason = info.recommend_reason
  end
  if "table" == type(info.recommend_friends) then
    for _, uin in ipairs(info.recommend_friends) do
      local fridData = GetFriendDataByUin(uin, false, true)
      if "table" == type(fridData) and fridData.uin and fridData.name == FriendMgr:GetNullName() and #ret.firds < 4 then
        fridData = GetFriendDataByUin(uin, true, true)
      end
      if "table" == type(fridData) and fridData.uin then
        local data = {
          uin = fridData.uin,
          name = fridData.name or "",
          headmodel = fridData.headmodel,
          headskin = fridData.headskin,
          HasAvatar = fridData.HasAvatar
        }
        table.insert(ret.firds, data)
      end
    end
  end
  local rptInfo = {
    cid = ret.mapowid,
    standby1 = ret.recReason,
    alg_inter = playingNum or 0
  }
  rptInfo.alg_inter = rptInfo.alg_inter .. "#" .. ret.recReason
  rptInfo.alg_inter = rptInfo.alg_inter .. "#" .. (ret.task_id or "null")
  if self:_In_MatchFridsRec(ret.recReason) and (#ret.firds == 0 or not self:MatchRecFridAbTest()) then
    rptInfo.standby1 = 0
  end
  return ret, rptInfo
end

function GameHallToolInterface:TransMapInfoToLittleGame(mapInfo)
  if not mapInfo then
    return
  end
  local ret = {}
  ret.mapowid = mapInfo.owid
  ret.title = mapInfo.name or ""
  local thumbType, thumbPath = GetMapThumbnailPath(mapInfo)
  ret.imgInfo = {
    localType = thumbType == 0,
    path = thumbPath
  }
  ret.label = tonumber(mapInfo.label)
  ret.authorName = mapInfo.author_name
  ret.authorUin = mapInfo.author_uin or 0
  ret.mapTag = self:_TransMapRankToTag(mapInfo.rank)
  ret.btnTitle = GetS(4887)
  ret.collectNum = mapInfo.collectc or 0
  ret.likeNum = mapInfo.like or 0
  ret.playingNum = GetInst("RoomService"):GetLittleGameMapPlayerNum(ret.mapowid, true)
  ret.playedNum = mapInfo.play_count or 0
  ret.firds = {}
  if GTest then
    ret.collectNum = GTest_collect or 0
    ret.likeNum = GTest_like or 0
    ret.playingNum = GTest_playing or 0
    ret.playedNum = GTest_played or 0
  end
  ret.recReason = 0
  local rptInfo = {
    cid = ret.mapowid,
    standby1 = ret.recReason,
    alg_inter = GetInst("RoomService"):GetLittleGameMapPlayerNum(ret.mapowid, false) or 0
  }
  rptInfo.alg_inter = rptInfo.alg_inter .. "#" .. ret.recReason
  rptInfo.alg_inter = rptInfo.alg_inter .. "#" .. (ret.task_id or "null")
  return ret, rptInfo
end

function GameHallToolInterface:TransRankMap(info)
  if not info then
    return
  end
  local ret = {}
  ret.mapowid = info.map_id
  ret.title = info.map_name or ""
  ret.imgInfo = {
    localType = false,
    path = info.thumbnail
  }
  ret.authorName = info.author_name
  ret.authorUin = info.author_uin or 0
  ret.hotNum = info.hot
  ret.btnTitle = GetS(4887)
  ret.rank = info.rank or 0
  ret.trend = info.trend or 0
  local rptInfo = {
    cid = ret.mapowid,
    standby1 = ret.rank,
    standby2 = ret.trend
  }
  return ret, rptInfo
end

function GameHallToolInterface:TransSelectMapInfo(info)
  if not info then
    return
  end
  local ret = {}
  ret.mapowid = info.map_id
  ret.title = info.map_name or ""
  ret.imgInfo = {
    localType = false,
    path = info.thumbnail
  }
  ret.label = tonumber(info.label)
  ret.authorName = info.author_name
  ret.authorUin = info.author_uin or 0
  ret.mapTag = info.map_type
  ret.isNew = info.is_new
  ret.btnTitle = GetS(4887)
  local rptInfo = {
    cid = ret.mapowid
  }
  return ret, rptInfo
end

function GameHallToolInterface:TransMapInfoToSelect(mapInfo)
  if not mapInfo then
    return
  end
  local ret = {}
  ret.mapowid = mapInfo.owid
  ret.title = mapInfo.name or ""
  local thumbType, thumbPath = GetMapThumbnailPath(mapInfo)
  ret.imgInfo = {
    localType = thumbType == 0,
    path = thumbPath
  }
  ret.label = tonumber(mapInfo.label)
  ret.authorName = mapInfo.author_name
  ret.authorUin = mapInfo.author_uin or 0
  ret.mapTag = self:_TransMapRankToTag(mapInfo.rank)
  ret.isNew = 0
  ret.btnTitle = GetS(4887)
  local rptInfo = {
    cid = ret.mapowid
  }
  return ret, rptInfo
end

function GameHallToolInterface:TransMapInfoToNor(mapInfo)
  if not mapInfo then
    return
  end
  local ret = {}
  ret.mapowid = mapInfo.owid
  ret.title = mapInfo.name or ""
  local thumbType, thumbPath = GetMapThumbnailPath(mapInfo)
  ret.imgInfo = {
    localType = thumbType == 0,
    path = thumbPath
  }
  ret.label = tonumber(mapInfo.label)
  ret.authorName = mapInfo.author_name
  ret.authorUin = mapInfo.author_uin or 0
  ret.mapTag = self:_TransMapRankToTag(mapInfo.rank)
  ret.playingNum = GetInst("RoomService"):GetMapPlayerNum(ret.mapowid, true)
  ret.playedNum = mapInfo.play_count or 0
  ret.btnTitle = GetS(4887)
  local rptInfo = {
    cid = ret.mapowid,
    alg_inter = GetInst("RoomService"):GetMapPlayerNum(ret.mapowid, false)
  }
  return ret, rptInfo
end

function GameHallToolInterface:ShowKindLabel(node, kindId, enable)
  if tolua.isnull(node) then
    return
  end
  if enable and kindId ~= nil then
    node:setVisible(true)
    GetInst("MapKindMgr"):ShowKind(kindId, 1, 1, nil, node:getChild("title"), nil, nil)
  else
    node:setVisible(false)
  end
end

function GameHallToolInterface:StandbyReport(sID, cID, oID, event, eventTb)
  eventTb = eventTb or {}
  if "string" == type(eventTb.RptRequestID) and #eventTb.RptRequestID > 0 then
    ReportMgr:setExpInfo(nil, nil, eventTb.RptRequestID)
  else
    ReportMgr:setExpInfo(nil, nil, "")
  end
  standReportEvent(sID, cID, oID, event, eventTb)
end

function GameHallToolInterface:CutStringByWord(inputstr, maxWord, appendStr)
  if not inputstr or type(inputstr) ~= "string" or #inputstr <= 0 then
    return ""
  end
  appendStr = appendStr or "..."
  local i, strlen, bDefault = 1, 0, false
  local words = {}
  local maxValue = maxWord * 2
  local holdValue = 0
  while true do
    local curByte = string.byte(inputstr, i)
    local byteCount = 1
    if 239 < curByte then
      byteCount = 4
    elseif 223 < curByte then
      byteCount = 3
    elseif 128 < curByte then
      byteCount = 2
    else
      byteCount = 1
    end
    table.insert(words, string.sub(inputstr, i, i + byteCount - 1))
    if 2 < byteCount then
      holdValue = holdValue + 2
    else
      local appendLength = get_game_lang() == 2 and 0.84 or 1.1
      if byteCount == 1 then
        if curByte == string.byte("W", 1) or curByte == string.byte("M", 1) then
          holdValue = holdValue + 2
        elseif curByte >= string.byte("A", 1) and curByte <= string.byte("Z", 1) then
          holdValue = holdValue + 1.6
        else
          holdValue = holdValue + appendLength
        end
      else
        holdValue = holdValue + appendLength
      end
    end
    strlen = strlen + byteCount
    i = i + byteCount
    if i > #inputstr or maxValue < holdValue then
      break
    end
  end
  if maxValue < holdValue then
    words[#words] = nil
    words[#words] = appendStr
  end
  return table.concat(words) or ""
end

function GameHallToolInterface:CutStringByChar(inputstr, maxWord, appendStr)
  if not inputstr or type(inputstr) ~= "string" or #inputstr <= 0 then
    return ""
  end
  appendStr = appendStr or "..."
  local i, strlen, bDefault = 1, 0, false
  local words = {}
  local maxValue = maxWord
  local holdValue = 0
  while true do
    local curByte = string.byte(inputstr, i)
    local byteCount = 1
    if 239 < curByte then
      byteCount = 4
    elseif 223 < curByte then
      byteCount = 3
    elseif 128 < curByte then
      byteCount = 2
    else
      byteCount = 1
    end
    table.insert(words, string.sub(inputstr, i, i + byteCount - 1))
    holdValue = holdValue + byteCount
    strlen = strlen + byteCount
    i = i + byteCount
    if i > #inputstr or maxValue < holdValue then
      break
    end
  end
  if maxValue < holdValue then
    words[#words] = nil
    words[#words] = appendStr
  end
  return table.concat(words) or ""
end

function GameHallToolInterface:FormatNumByW(number, fixZero)
  number = tonumber(number) or 0
  if fixZero and number == 0 then
    number = math.random(1, 10)
  end
  if lang_show_as_K() then
    if 1000 < number then
      return string.format("%0.1f", number / 1000) .. "k"
    else
      return tostring(number)
    end
  elseif 9999 < number then
    return string.format("%.1f", number / 10000) .. GetS(3841)
  else
    return tostring(number)
  end
end

function GameHallToolInterface:convertNums(num)
  num = tonumber(num)
  if not num then
    return num
  end
  if num <= 9999 then
    return num
  elseif 99999999 < num then
    return string.format("%.1f", num / 100000000) .. GetS(9000011)
  else
    return string.format("%.1f", num / 10000) .. GetS(3841)
  end
end

function GameHallToolInterface:TransTextToStringdef(inputstr)
  if "string" == type(inputstr) then
    local stringdefId = string.match(inputstr, "%$[0-9]+")
    if stringdefId then
      stringdefId = string.match(stringdefId, "[0-9]+")
      if tonumber(stringdefId) then
        return GetS(tonumber(stringdefId)) or inputstr
      end
    end
  end
  return inputstr
end

function GameHallToolInterface:CheckTimeValidity(timeRange)
  if "table" == type(timeRange) then
    local beginTime = timeRange[1]
    local endTime = timeRange[2]
    if not tonumber(beginTime) or not tonumber(endTime) then
      return false, false
    end
    local curTime = getServerTime() * 1000
    beginTime = tonumber(beginTime)
    endTime = tonumber(endTime)
    if beginTime >= endTime then
      return false, false
    end
    local isInTime = curTime >= beginTime and curTime < endTime
    if isInTime then
      return true, true
    else
      return false, curTime < beginTime and curTime < endTime
    end
  end
  return false, false
end

function GameHallToolInterface:JumpOpenTopicMapPage(topicId)
  topicId = tonumber(topicId)
  if not topicId then
    return
  end
  threadpool:work(function()
    local topicList = GetInst("GameHallDataManager"):SyncReqTopicContentByIds({topicId}, true, 3) or {}
    if topicList[1] then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/GameHall",
        "miniui/miniworld/c_hpm_common",
        "miniui/miniworld/c_hpm_commonicon"
      })
      GetInst("MiniUIManager"):OpenUI("TopicMaps", "miniui/miniworld/GameHall", "TopicMapsAutoGen", {
        topic = topicList[1],
        handMapIds = GetInst("GameHallDataManager"):GetTopicHandMapIds(topicList[1].id),
        exInfo = GetInst("GameHallDataManager"):GetTopicExInfo(topicList[1].id)
      })
    end
  end)
end

function GameHallToolInterface:CommonMapCardClickCall(owid, rptInfo)
  if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
    local curGuideData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
    if curGuideData and (curGuideData.meta.type == "mapcardguide2" or curGuideData.meta.type == "mapcardguide1") then
      local tb = {}
      tb.standby1 = curGuideData.meta.type
      local guideReport = GetInst("GuideReport")
      tb.standby2 = curGuideData.stepIndex
      guideReport:ReportData("Next", "click", tb)
    end
  end
  if owid then
    local append_trace_id, rptRequestID
    if rptInfo then
      self:StandbyReport(rptInfo.RptSceneID, rptInfo.RptCardID, rptInfo.RptCompID or "MapCard", "click", rptInfo)
      append_trace_id = rptInfo.RptTraceId
      rptRequestID = rptInfo.RptRequestID
    end
    ShowMiniWorksMapDetailByMapID(owid, {
      trace_id = append_trace_id,
      rptRequestID = rptRequestID,
      alg_inter = rptInfo and rptInfo.alg_inter
    })
  end
end

function GameHallToolInterface:CommonRoomJoinClickCall(roomID, rptInfo)
  if rptInfo and rptInfo.RptSceneID then
    self:StandbyReport(rptInfo.RptSceneID, rptInfo.RptCardID, rptInfo.RptCompID or "JoinButton", "click", rptInfo)
  end
  threadpool:work(function()
    local roomDesc, errorTips = GetInst("RoomService"):SyncQueryRoomDescByRoomID(roomID)
    if roomDesc then
      local slot = rptInfo and rptInfo.slot or 0
      if rptInfo and rptInfo.RptSceneID then
        InsertStandReportGameJoinParamArg({
          sceneid = rptInfo.RptSceneID,
          cardid = rptInfo.RptCardID,
          compid = rptInfo.RptCompID or "JoinButton",
          trace_id = rptInfo.RptTraceId,
          alg_inter = rptInfo.alg_inter,
          requestid = rptInfo.RptRequestID
        })
        GetInst("ReportGameDataManager"):NewGameJoinParam(rptInfo.RptSceneID, rptInfo.RptCardID, rptInfo.RptCompID or "JoinButton", rptInfo.RptTraceId, rptInfo.alg_inter, rptInfo.RptRequestID)
      end
      GetInst("RoomService"):EnterRoomByDesc(slot, false, roomDesc)
    else
      ShowGameTips(errorTips or GetS(9679), 3)
    end
  end)
end

function GameHallToolInterface:RecentlyMapCardClickCall(owid, append_trace_id)
  if owid then
    ShowMiniWorksMapDetailByMapID(owid, {trace_id = append_trace_id})
  end
end

function GameHallToolInterface:TopicMapCardClickCall(owid, append_trace_id)
  if owid then
    ShowMiniWorksMapDetailByMapID(owid, {trace_id = append_trace_id})
  end
end

function GameHallToolInterface:TopicMapCardClickCall(owid, append_trace_id)
  if owid then
    ShowMiniWorksMapDetailByMapID(owid, {trace_id = append_trace_id})
  end
end

function GameHallToolInterface:CommonMapJoinClickCall(owid, rptInfo)
  if owid then
    if rptInfo then
      if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
        local curGuideData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
        if curGuideData and (curGuideData.meta.type == "mapcardguide2" or curGuideData.meta.type == "mapcardguide1") then
          local tb = {}
          tb.standby1 = curGuideData.meta.type
          local guideReport = GetInst("GuideReport")
          tb.standby2 = curGuideData.stepIndex
          guideReport:ReportData("Next", "click", tb)
        end
      end
      RoomFrame_SetQuickMatchReportInfo(rptInfo.RptSceneID, rptInfo.RptCardID, "JoinButton", rptInfo.slot)
      InsertStandReportGameJoinParamArg({
        sceneid = rptInfo.RptSceneID,
        cardid = rptInfo.RptCardID,
        compid = "JoinButton"
      })
      GetInst("ReportGameDataManager"):NewGameJoinParam(rptInfo.RptSceneID, rptInfo.RptCardID, "JoinButton")
      self:StandbyReport(rptInfo.RptSceneID, rptInfo.RptCardID, "JoinButton", "click", rptInfo)
      if setReportParamsCache then
        setReportParamsCache(rptInfo.RptSceneID, rptInfo.RptCardID, "JoinButton", g_stat_game_src.multi_map_quickjoin_to_join)
      end
    end
    SetEnterMainMenuBy("multiplayer")
    ReqMapInfo({owid}, EnterMap)
  end
end

function GameHallToolInterface:RecentlyMapJoinClickCall(owid)
  if owid then
    SetEnterMainMenuBy("multiplayer")
    ReqMapInfo({owid}, EnterMap)
  end
end

function GameHallToolInterface:TopicMapJoinClickCall(owid)
  if owid then
    SetEnterMainMenuBy("multiplayer")
    ReqMapInfo({owid}, EnterMap)
  end
end

function GameHallToolInterface:CommonSpreadClickCall(spread, rptInfo)
  if "table" == type(spread) and spread.jumpInfo then
    local append_trace_id
    if rptInfo then
      self:StandbyReport(rptInfo.RptSceneID, rptInfo.RptCardID, "BillboardCard", "click", rptInfo)
      append_trace_id = rptInfo.RptTraceId
    end
    local jumpInfo = spread.jumpInfo
    if "table" == type(jumpInfo) and jumpInfo.action ~= 0 then
      pcall(function()
        global_jump_ui(jumpInfo.action, jumpInfo.params, jumpInfo.string_code)
      end)
    end
  end
end

function GameHallToolInterface:CommonBannerClickCall(banner, rptInfo)
  if "table" == type(banner) and banner.jumpInfo then
    local append_trace_id
    if rptInfo then
      self:StandbyReport(rptInfo.RptSceneID, rptInfo.RptCardID, "Banner", "click", rptInfo)
      append_trace_id = rptInfo.RptTraceId
    end
    local jumpInfo = banner.jumpInfo
    if "table" == type(jumpInfo) and jumpInfo.action ~= 0 then
      pcall(function()
        global_jump_ui(jumpInfo.action, jumpInfo.params, jumpInfo.string_code)
      end)
    end
  end
end

function GameHallToolInterface:OpenRoomDetail(param)
  MiniLog("LwtaoP OpenRoomDetail ")
  if type(param.itemData) == "table" and param.isRecentlyOpen then
    local itemData = param.itemData
    local roomInfo = itemData.roomInfo
    local norRoomShow = roomInfo and roomInfo.create_time and itemData.createTime and tostring(roomInfo.create_time) == tostring(itemData.createTime)
    if not norRoomShow then
      local tmpSrcData = {}
      tmpSrcData.roomName = itemData.name or ""
      tmpSrcData.hostUin = itemData.master or 0
      tmpSrcData.hostHead = {}
      tmpSrcData.hostName = ""
      tmpSrcData.hasPwd = false
      if itemData.extinfo then
        if itemData.extinfo.headInfo then
          tmpSrcData.hostHead = itemData.extinfo.headInfo
        end
        tmpSrcData.hostName = itemData.extinfo.hostName or ""
        tmpSrcData.hasPwd = itemData.extinfo.hasPwd or false
      end
      tmpSrcData.playerNum = 0
      tmpSrcData.roomCap = itemData.player_count
      param.srcData = tmpSrcData
    end
  end
  if not param or not param.srcData then
    return
  end
  local owid = param.mapowid
  
  local function RespRoomDetal(maps, userdata)
    if maps and 0 < #maps then
      local map = maps[1]
      if map and map.open ~= 2 and type(userdata) == "table" then
        userdata.map = map
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/common",
          "miniui/miniworld/c_hpm_commonicon",
          "miniui/miniworld/c_hpm_common"
        })
        GetInst("MiniUIManager"):OpenUI("RoomDetail", "miniui/miniworld/RoomDetail", "RoomDetailAutoGen", userdata)
      end
    end
  end
  
  if owid then
    ReqMapInfo({owid}, RespRoomDetal, param)
  end
end

GameHallToolInterface.autoBatchReqAchieveTaskCache = {
  nextTicker = nil,
  waitList = {},
  workingList = {},
  cache = {}
}

function GameHallToolInterface:AutoBatchReqAchieveTask(uin, callBack, userdata)
  uin = tonumber(uin)
  if not uin then
    return
  end
  if self.autoBatchReqAchieveTaskCache.cache[uin] then
    callBack(self.autoBatchReqAchieveTaskCache.cache[uin], userdata)
    return
  end
  local cbInfo = {callBack = callBack, userdata = userdata}
  if self.autoBatchReqAchieveTaskCache.workingList[uin] then
    table.insert(self.autoBatchReqAchieveTaskCache.workingList[uin].cbInfos, cbInfo)
    return
  end
  local found = false
  for index, temp in ipairs(self.autoBatchReqAchieveTaskCache.waitList) do
    if temp.uin == uin then
      table.insert(temp.cbInfos, cbInfo)
      found = true
      break
    end
  end
  if not found then
    local temp = {
      uin = uin,
      cbInfos = {}
    }
    table.insert(temp.cbInfos, cbInfo)
    table.insert(self.autoBatchReqAchieveTaskCache.waitList, temp)
  end
  self:TickAutoBatchReqAchieveTask()
end

function GameHallToolInterface:TickAutoBatchReqAchieveTask()
  if #self.autoBatchReqAchieveTaskCache.waitList <= 0 then
    return
  end
  if #self.autoBatchReqAchieveTaskCache.waitList >= 20 then
    self:WorkBatchReqAchieveTask()
  elseif not self.autoBatchReqAchieveTaskCache.nextTicker then
    self.autoBatchReqAchieveTaskCache.nextTicker = threadpool:delay(0.1, function()
      self.autoBatchReqAchieveTaskCache.nextTicker = nil
      self:WorkBatchReqAchieveTask()
    end)
  end
end

function GameHallToolInterface:WorkBatchReqAchieveTask()
  local waitList = self.autoBatchReqAchieveTaskCache.waitList
  self.autoBatchReqAchieveTaskCache.waitList = {}
  if #waitList <= 0 then
    return
  end
  local uins = {}
  for index, temp in ipairs(waitList) do
    table.insert(uins, temp.uin)
    self.autoBatchReqAchieveTaskCache.workingList[temp.uin] = temp
  end
  
  local function func()
    local function RespUseAchieveByUinlist(ret)
      if ret and ret.ret == 0 then
        for k, v in pairs(ret.data) do
          local uinnum = tonumber(v.uin)
          
          if uinnum then
            self.autoBatchReqAchieveTaskCache.cache[uinnum] = v.used_achieve
          end
        end
      end
      for index, uin in ipairs(uins) do
        local data = self.autoBatchReqAchieveTaskCache.workingList[uin]
        self.autoBatchReqAchieveTaskCache.workingList[uin] = nil
        if data and data.cbInfos then
          for index, cbInfo in ipairs(data.cbInfos) do
            if "function" == type(cbInfo.callBack) then
              SafeCallFunc(cbInfo.callBack, self.autoBatchReqAchieveTaskCache.cache[uin], cbInfo.userdata)
            end
          end
        end
      end
    end
    
    local uinStr = table.concat(uins, ",")
    local url_ = g_http_common .. "/miniw/achieve?act=query_others_achieve_task&op_uin=" .. uinStr .. "&" .. http_getS1()
    Log(url_)
    ns_http.func.rpc(url_, RespUseAchieveByUinlist, nil, nil, 2)
  end
  
  if threadpool.running then
    func()
  else
    threadpool:work(func)
  end
end

GameHallToolInterface.autoBatchReqProfileCache = {
  nextTicker = nil,
  waitListNum = 0,
  waitList = {},
  workingList = {}
}

function GameHallToolInterface:AutoBatchReqProfile(uin, callBack, userdata)
  if not uin then
    return
  end
  local profile = t_exhibition.getRetFromPool(uin)
  if profile then
    callBack(profile, userdata)
    return
  end
  local cbInfo = {callBack = callBack, userdata = userdata}
  if self.autoBatchReqProfileCache.workingList[uin] then
    table.insert(self.autoBatchReqProfileCache.workingList[uin], cbInfo)
    return
  end
  if not self.autoBatchReqProfileCache.waitList[uin] then
    self.autoBatchReqProfileCache.waitList[uin] = {}
    self.autoBatchReqProfileCache.waitListNum = self.autoBatchReqProfileCache.waitListNum + 1
  end
  table.insert(self.autoBatchReqProfileCache.waitList[uin], cbInfo)
  self:TickAutoBatchReqProfile()
end

function GameHallToolInterface:TickAutoBatchReqProfile()
  if self.autoBatchReqProfileCache.waitListNum <= 0 then
    return
  end
  if self.autoBatchReqProfileCache.waitListNum >= 20 then
    self:WorkBatchReqProfile()
  elseif not self.autoBatchReqProfileCache.nextTicker then
    self.autoBatchReqProfileCache.nextTicker = threadpool:delay(0.1, function()
      self.autoBatchReqProfileCache.nextTicker = nil
      self:WorkBatchReqProfile()
    end)
  end
end

function GameHallToolInterface:WorkBatchReqProfile()
  local waitList = self.autoBatchReqProfileCache.waitList
  local waitListNum = self.autoBatchReqProfileCache.waitListNum
  self.autoBatchReqProfileCache.waitList = {}
  self.autoBatchReqProfileCache.waitListNum = 0
  if waitListNum <= 0 then
    return
  end
  local uins = {}
  for k_uin, v_callbacks in pairs(waitList) do
    table.insert(uins, k_uin)
    self.autoBatchReqProfileCache.workingList[k_uin] = v_callbacks
  end
  
  local function func()
    print("lwtaoP req profile ", uins)
    local uinlist = table.concat(uins, ",")
    local myuin = AccountManager:getUin()
    local url = g_http_root_map .. "miniw/profile/?act=getProfileBatch&op_uin_list=" .. uinlist .. "&" .. http_getS1Map(myuin)
    
    local function respCallback(ret)
      if ret and 0 < #ret then
        for i, value in ipairs(ret) do
          t_exhibition.setRetToPoolByUin(value, value.uin)
        end
      end
      for index, uin in ipairs(uins) do
        local data = self.autoBatchReqProfileCache.workingList[uin]
        self.autoBatchReqProfileCache.workingList[uin] = nil
        if data then
          local profile = t_exhibition.getRetFromPool(uin)
          for index, cbInfo in ipairs(data) do
            if "function" == type(cbInfo.callBack) then
              SafeCallFunc(cbInfo.callBack, profile, cbInfo.userdata)
            end
          end
        end
      end
    end
    
    ns_http.func.rpc(url, respCallback)
  end
  
  if threadpool.running then
    func()
  else
    threadpool:work(func)
  end
end

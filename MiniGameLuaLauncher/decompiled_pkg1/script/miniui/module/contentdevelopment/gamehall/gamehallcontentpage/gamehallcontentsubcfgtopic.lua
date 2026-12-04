local GameHallContentSubCfgTopic = ClassEx("GameHallContentSubCfgTopic", ClassList.GameHallContentSubCfgTemplate)

function GameHallContentSubCfgTopic:Init(param)
  self.pageCount = param.pageCount or 20
  local cfgParam = copy_table(param)
  cfgParam.pullDownRefresh = true
  cfgParam.pullUpRefresh = true
  cfgParam.card = self:_TranTopicCardCfg(param.cardId)
  cfgParam.pagePackageName = "GameHall"
  cfgParam.pageUIName = "GameHallCompComList"
  self:InitCfg(cfgParam)
  for index, subCfg in ipairs(self.subTitles or {}) do
    if subCfg.type == 3 then
      subCfg.pullDownRefresh = false
      subCfg.pullUpRefresh = false
      subCfg.noDataTipType = 1
      subCfg.noDataRetrySupport = false
      subCfg.noDataTipTxt = GetS(28930)
      subCfg.evtListenCfg = {
        {
          evt = "GameHall_TopicAttendChange",
          funcType = "ReloadData"
        }
      }
    end
  end
end

function GameHallContentSubCfgTopic:SyncRequest(curPageCnt, subCfg, curCount, customData)
  subCfg = table.clone(subCfg or {})
  if subCfg.type == 3 then
    if curPageCnt == 0 then
      return self:GetMyPageData(subCfg)
    else
      return {}
    end
  else
    return self:SyncReqServerData(curPageCnt, subCfg, curCount, customData)
  end
end

function GameHallContentSubCfgTopic:PackTopicInfo(tpoic, subCfg, RptRequestID)
  local rptInfo = {}
  rptInfo.RptCardID = subCfg.RptCardID
  rptInfo.RptTraceId = subCfg.RptTraceId
  rptInfo.RptRequestID = RptRequestID
  local token = tpoic
  token.rptInfo = rptInfo
  return {
    showType = 0,
    data = tpoic,
    rptInfo = rptInfo,
    token = token
  }
end

function GameHallContentSubCfgTopic:SyncReqServerData(curPageCnt, subCfg, curCount, customData)
  curPageCnt = math.max(curPageCnt or 0, 0)
  local urlParams = copy_table(subCfg.urlParams or {})
  urlParams.orderId = urlParams.orderId or 9
  urlParams.page = curPageCnt + 1
  local url = mapservice.getserver() .. "/miniw/talk_topic?act=getTalkTopicList"
  for key, value in pairs(urlParams) do
    url = url .. "&" .. key .. "=" .. value
  end
  url = UrlAddAuth(url)
  local reqRet = GetInst("GameHallDataManager"):SyncRpc(url, nil, true, false) or {}
  local ret = {}
  for _, info in ipairs(reqRet) do
    local data = info
    if 10 == data.status then
      table.insert(ret, self:PackTopicInfo(data, subCfg, urlParams.uuid))
    end
  end
  return ret
end

function GameHallContentSubCfgTopic:PackMyCreateTopicMapInfo(mapInfo, topicSimp, topicId, subCfg)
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
  ret.mapTag = GetInst("GameHallToolInterface"):_TransMapRankToTag(mapInfo.rank)
  ret.createTime = mapInfo.create_time or 0
  ret.totalDownloadCount = mapInfo.total_download_count
  ret.topicId = topicId
  ret.topicState = topicSimp.state
  ret.topicUin = topicSimp.uin
  ret.topicTitle = topicSimp.topic
  ret.btnTitle = GetS(4887)
  local rptInfo = {}
  rptInfo.RptCardID = subCfg.RptCardID
  rptInfo.RptTraceId = subCfg.RptTraceId
  rptInfo.cid = ret.mapowid
  local token = ret
  token.rptInfo = rptInfo
  return {
    showType = 1,
    data = ret,
    rptInfo = rptInfo,
    token = token
  }
end

function GameHallContentSubCfgTopic:GetMyPageData(subCfg)
  local myPageTopicData = {}
  local uin = AccountManager:getUin()
  for _, value in pairs(mapservice.selfMapInfoList) do
    local topic = value.topic
    if topic ~= nil and type(topic) == "table" then
      local isSelfTopic = false
      local nextPos = next(topic)
      if nextPos then
        table.insert(myPageTopicData, self:PackMyCreateTopicMapInfo(value, topic[nextPos], nextPos, subCfg))
      end
    end
  end
  
  local function myCreateListSortByTime(src, des)
    return src.data.createTime > des.data.createTime
  end
  
  table.sort(myPageTopicData, myCreateListSortByTime)
  if 0 < #myPageTopicData then
    table.insert(myPageTopicData, 1, {
      TitleItemMode = true,
      Title = GetS(25245)
    })
  end
  local topicAttentionListData = GetInst("MiniWorksTopicDataManager"):GetAttentionTopic() or {}
  if 0 < #topicAttentionListData then
    table.insert(myPageTopicData, {
      TitleItemMode = true,
      Title = GetS(25246)
    })
    for index, topic in ipairs(topicAttentionListData) do
      table.insert(myPageTopicData, self:PackTopicInfo(topic, subCfg))
    end
  end
  threadpool:wait(0.01)
  return myPageTopicData
end

function GameHallContentSubCfgTopic:OnClickCall(clickType, token)
  if "table" == type(token) then
    if token.mapowid then
      local rptInfo = token.rptInfo
      local append_trace_id
      if "OnClickTextureLoader" == clickType or "OnClickBg" == clickType then
        GetInst("GameHallToolInterface"):CommonMapCardClickCall(token.mapowid, rptInfo)
      elseif "OnClickBtnExecute" == clickType then
        GetInst("GameHallToolInterface"):CommonMapJoinClickCall(token.mapowid, rptInfo)
      end
    elseif token.id then
      local rptInfo = token.rptInfo or {}
      GetInst("GameHallToolInterface"):StandbyReport(rptInfo.RptSceneID, rptInfo.RptCardID, "TopicCard", "click", rptInfo)
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/GameHall",
        "miniui/miniworld/c_hpm_common",
        "miniui/miniworld/c_hpm_commonicon"
      })
      GetInst("MiniUIManager"):OpenUI("TopicMaps", "miniui/miniworld/GameHall", "TopicMapsAutoGen", {
        topic = token,
        handMapIds = GetInst("GameHallDataManager"):GetTopicHandMapIds(token.id),
        exInfo = GetInst("GameHallDataManager"):GetTopicExInfo(token.id),
        appendTraceID = rptInfo.RptTraceId
      })
    end
  end
end

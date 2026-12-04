local GameHallContentSubCfgLittleGameMap = ClassEx("GameHallContentSubCfgLittleGameMap", ClassList.GameHallContentSubCfgTemplate)

function GameHallContentSubCfgLittleGameMap:Init(param)
  self.pageCount = param.pageCount or 20
  self.isFirstRefreshSeq = param.isFirstRefreshSeq or 86400
  local cfgParam = copy_table(param)
  cfgParam.pullDownRefresh = true
  cfgParam.pullUpRefresh = true
  cfgParam.card = self:_TranMapCardCfg(param.cardId)
  cfgParam.pagePackageName = "GameHall"
  cfgParam.pageUIName = "GameHallCompComList"
  cfgParam.fillRow = true
  cfgParam.supportSpreadCfg = true
  self:InitCfg(cfgParam)
end

function GameHallContentSubCfgLittleGameMap:_in_sync_getHandSelectMapInfos(handSelectId)
  local maps = {}
  local wids, insertPos = GetInst("GameHallDataManager"):PopHandLittleGameMapIds(handSelectId)
  if 0 < #wids then
    maps = GetInst("NSearchPlatformService"):SyncReqMapInfo(wids, nil, true, false) or {}
  end
  return maps, insertPos
end

function GameHallContentSubCfgLittleGameMap:SyncRequest(curPageCnt, subCfg, curCount, customData)
  subCfg = table.clone(subCfg or {})
  curPageCnt = math.max(curPageCnt or 0, 0)
  customData = customData or {}
  customData.hasMapIds = customData.hasMapIds or {}
  local urlParams = copy_table(subCfg.urlParams or {})
  urlParams.uuid = generateRequestID()
  urlParams.page = curPageCnt + 1
  if not urlParams.pagesize then
    urlParams.pagesize = 20
  end
  local reqRet = GetInst("GameHallDataManager"):SyncReqLittleGameMapList(urlParams, nil, true, false)
  local ret = {}
  local owids = {}
  local insertIdx = 1
  local handInsertMap = {}
  local handInserted = false
  if 0 == curPageCnt then
    handInsertMap, insertIdx = self:_in_sync_getHandSelectMapInfos(subCfg.customInsertCfgId)
  end
  insertIdx = math.max(tonumber(insertIdx) or 1, 1)
  for _, info in ipairs(handInsertMap) do
    table.insert(owids, info.owid)
  end
  for _, info in ipairs(reqRet) do
    table.insert(owids, info.map_id)
  end
  if 0 < #owids then
    GetInst("RoomService"):ReqLittleGameMapPlayerCount(owids, {outtime = 2})
  end
  
  local function handSelectMapInsertFunc()
    if not handInserted then
      for index, info in ipairs(handInsertMap) do
        local data, rptInfo = GetInst("GameHallToolInterface"):TransMapInfoToLittleGame(info)
        data.mapTag = 0
        local numId = tonumber(data.mapowid)
        if numId and not customData.hasMapIds[numId] then
          customData.hasMapIds[numId] = true
          rptInfo = rptInfo or {}
          rptInfo.RptCardID = subCfg.RptCardID
          rptInfo.RptTraceId = subCfg.RptTraceId
          rptInfo.RptRequestID = urlParams.uuid
          local token = {
            mapowid = data.mapowid,
            rptInfo = rptInfo
          }
          table.insert(ret, {
            showType = 0,
            data = data,
            rptInfo = rptInfo,
            token = token
          })
        else
          print("GameHallContentSubCfgLittleGameMap:SyncRequest hased " .. tostring(numId))
        end
      end
    end
    handInserted = true
  end
  
  local addpage = false
  for index, info in ipairs(reqRet) do
    addpage = true
    if index == insertIdx then
      handSelectMapInsertFunc()
    end
    local data, rptInfo = GetInst("GameHallToolInterface"):TransSimpleMap(info, true)
    data.mapTag = 0
    local numId = tonumber(data.mapowid)
    if numId and not customData.hasMapIds[numId] then
      customData.hasMapIds[numId] = true
      rptInfo = rptInfo or {}
      rptInfo.RptCardID = subCfg.RptCardID
      rptInfo.RptTraceId = subCfg.RptTraceId
      rptInfo.RptRequestID = urlParams.uuid
      local token = {
        mapowid = data.mapowid,
        rptInfo = rptInfo
      }
      table.insert(ret, {
        showType = 0,
        data = data,
        rptInfo = rptInfo,
        token = token
      })
    else
      print("GameHallContentSubCfgLittleGameMap:SyncRequest " .. tostring(numId))
    end
  end
  handSelectMapInsertFunc()
  MiniLog("-GameHallContentSubCfgLittleGameMap:SyncRequest-finish")
  return ret, customData, addpage
end

function GameHallContentSubCfgLittleGameMap:OnClickCall(clickType, token)
  if "table" == type(token) then
    local rptInfo = token.rptInfo
    local append_trace_id
    if token.mapowid then
      if "OnClickTextureLoader" == clickType or "OnClickBg" == clickType then
        GetInst("GameHallToolInterface"):CommonMapCardClickCall(token.mapowid, rptInfo)
      elseif "OnClickBtnExecute" == clickType then
        GetInst("GameHallToolInterface"):CommonMapJoinClickCall(token.mapowid, rptInfo)
      end
      GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
        SceneId = EGuideScene.MultiLobby
      })
    elseif token.spread then
      GetInst("GameHallToolInterface"):CommonSpreadClickCall(token.spread, rptInfo)
      GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
        SceneId = EGuideScene.MultiLobby
      })
    end
  end
end

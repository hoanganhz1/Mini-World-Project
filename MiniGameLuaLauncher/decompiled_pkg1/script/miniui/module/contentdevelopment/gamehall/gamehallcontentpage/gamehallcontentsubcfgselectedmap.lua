local GameHallContentSubCfgSelectedMap = ClassEx("GameHallContentSubCfgSelectedMap", ClassList.GameHallContentSubCfgTemplate)

function GameHallContentSubCfgSelectedMap:Init(param)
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

function GameHallContentSubCfgSelectedMap:_in_sync_getHandSelectMapInfos(handSelectId)
  local maps = {}
  local wids, insertPos = GetInst("GameHallDataManager"):PopHandSelectedMapIds(handSelectId)
  if 0 < #wids then
    maps = GetInst("NSearchPlatformService"):SyncReqMapInfo(wids, nil, true, false) or {}
  end
  return maps, insertPos
end

function GameHallContentSubCfgSelectedMap:GetIsFirstValue(seq)
  local cache = safe_string2table(tostring(getkv("GameHall_Select_IsFirst"))) or {}
  local perTime = cache.time or 0
  seq = seq or 86400
  local curTime = os.time()
  local curDate = os.date("%Y%m%d", curTime)
  local perDate = os.date("%Y%m%d", perTime)
  if curDate ~= perDate then
    return 1
  elseif seq <= curTime - perTime then
    return 1
  else
    return 0
  end
end

function GameHallContentSubCfgSelectedMap:RefreshIsFirstValue()
  local cache = {}
  cache.time = os.time()
  setkv("GameHall_Select_IsFirst", table_tostring(cache))
end

function GameHallContentSubCfgSelectedMap:SyncRequest(curPageCnt, subCfg, curCount, customData)
  subCfg = table.clone(subCfg or {})
  curPageCnt = math.max(curPageCnt or 0, 0)
  customData = customData or {}
  customData.hasMapIds = customData.hasMapIds or {}
  local urlParams = copy_table(subCfg.urlParams or {})
  local isFirst = customData.isFirst or 0
  local insertIdx = 1
  if curPageCnt == 0 then
    isFirst = self:GetIsFirstValue(self.isFirstRefreshSeq)
  end
  local urlParams = copy_table(subCfg.urlParams or {})
  urlParams.uuid = generateRequestID()
  urlParams.is_first = isFirst
  urlParams.page = curPageCnt + 1
  local new_count = tonumber(urlParams.new_count)
  local opreator_count = tonumber(urlParams.opreator_count)
  local old_count = tonumber(urlParams.old_count)
  local reqRet = {}
  if (new_count == nil or new_count == 0) and (opreator_count == nil or opreator_count == 0) and (old_count == nil or old_count == 0) then
    threadpool:wait(0.05)
  else
    reqRet = GetInst("GameHallDataManager"):SyncReqSelectedMapList(urlParams, nil, true, false)
  end
  local ret = {}
  local owids = {}
  local handInsertMap = {}
  local handInserted = false
  if 0 == curPageCnt then
    handInsertMap, insertIdx = self:_in_sync_getHandSelectMapInfos(subCfg.customInsertCfgId)
  end
  insertIdx = math.max(tonumber(insertIdx) or 1, 1)
  for _, info in ipairs(handInsertMap) do
    table.insert(owids, info.owid)
  end
  CheckSupportAllCloud_SyncReqWeakCheck(owids, 3, false)
  for _, info in ipairs(reqRet) do
    table.insert(owids, info.map_id)
  end
  if 0 < #owids then
  end
  
  local function packFunc(data, rptInfo)
    rptInfo = rptInfo or {}
    rptInfo.RptCardID = subCfg.RptCardID
    rptInfo.RptTraceId = subCfg.RptTraceId
    rptInfo.RptRequestID = urlParams.uuid
    if subCfg.ingorSltValue and data.mapTag == 1 then
      data.mapTag = 0
    elseif subCfg.ingorRmdValue and data.mapTag == 2 then
      data.mapTag = 0
    end
    local token = {
      mapowid = data.mapowid,
      rptInfo = rptInfo
    }
    return {
      showType = 0,
      data = data,
      rptInfo = rptInfo,
      token = token
    }
  end
  
  local function handSelectMapInsertFunc()
    if not handInserted then
      for index, info in ipairs(handInsertMap) do
        local data, rptInfo = GetInst("GameHallToolInterface"):TransMapInfoToSelect(info)
        local numId = tonumber(data.mapowid)
        if numId and not customData.hasMapIds[numId] then
          table.insert(ret, packFunc(data, rptInfo))
          customData.hasMapIds[numId] = true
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
    local data, rptInfo = GetInst("GameHallToolInterface"):TransSelectMapInfo(info)
    local numId = tonumber(data.mapowid)
    if numId and not customData.hasMapIds[numId] then
      table.insert(ret, packFunc(data, rptInfo))
      customData.hasMapIds[numId] = true
    end
  end
  handSelectMapInsertFunc()
  if 0 < #reqRet and 1 == isFirst and 0 == curPageCnt then
    self:RefreshIsFirstValue()
  end
  customData.isFirst = isFirst
  return ret, customData, addpage
end

function GameHallContentSubCfgSelectedMap:OnClickCall(clickType, token)
  if "table" == type(token) and token.mapowid then
    local rptInfo = token.rptInfo
    local append_trace_id
    if token.mapowid then
      if "OnClickTextureLoader" == clickType or "OnClickBg" == clickType then
        GetInst("GameHallToolInterface"):CommonMapCardClickCall(token.mapowid, rptInfo)
      elseif "OnClickBtnExecute" == clickType then
        GetInst("GameHallToolInterface"):CommonMapJoinClickCall(token.mapowid, rptInfo)
      end
    elseif token.spread then
      GetInst("GameHallToolInterface"):CommonSpreadClickCall(token.spread, rptInfo)
    end
  end
end

local GameHallContentSubCfgMap = ClassEx("GameHallContentSubCfgMap", ClassList.GameHallContentSubCfgTemplate)

function GameHallContentSubCfgMap:Init(param)
  self.pageCount = param.pageCount or 20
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

function GameHallContentSubCfgMap:SyncRequest(curPageCnt, subCfg, curCount, customData)
  subCfg = table.clone(subCfg or {})
  curPageCnt = math.max(curPageCnt or 0, 0)
  local urlParams = copy_table(subCfg.urlParams or {})
  customData = customData or {}
  if not urlParams.pagesize then
    urlParams.pagesize = self.pageCount
  end
  customData.hasMapIds = customData.hasMapIds or {}
  urlParams.page = curPageCnt + 1
  urlParams.uuid = generateRequestID()
  local data = GetInst("GameHallDataManager"):SyncReqSimpleMapList(urlParams, nil, true, false)
  local ret = {}
  local owids = {}
  for _, info in ipairs(data) do
    table.insert(owids, info.map_id)
  end
  if 0 < #owids then
    GetInst("RoomService"):ReqMapPlayerCount(owids, {outtime = 2, showLoadLoop = false})
  end
  for _, info in ipairs(data) do
    local data, rptInfo = GetInst("GameHallToolInterface"):TransSimpleMap(info)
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
      print("GameHallContentSubCfgMap hased " .. tostring(numId))
    end
  end
  return ret, customData
end

function GameHallContentSubCfgMap:OnClickCall(clickType, token)
  if "table" == type(token) then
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

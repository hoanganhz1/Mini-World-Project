local GameHallContentSubCfgHotRankMap = ClassEx("GameHallContentSubCfgHotRankMap", ClassList.GameHallContentSubCfgTemplate)

function GameHallContentSubCfgHotRankMap:Init(param)
  local cfgParam = copy_table(param)
  cfgParam.pullDownRefresh = true
  cfgParam.pullUpRefresh = false
  cfgParam.card = self:_TranMapCardCfg(param.cardId)
  cfgParam.pagePackageName = "GameHall"
  cfgParam.pageUIName = "GameHallCompComList"
  self:InitCfg(cfgParam)
  for index, subCfg in ipairs(self.subTitles or {}) do
    subCfg.noDataTipType = 1
    subCfg.noDataTipTxt = GetS(1334)
  end
end

function GameHallContentSubCfgHotRankMap:SyncRequest(curPageCnt, subCfg)
  subCfg = table.clone(subCfg or {})
  curPageCnt = math.max(curPageCnt or 0, 0)
  local urlParams = copy_table(subCfg.urlParams or {})
  urlParams.uuid = generateRequestID()
  local data = GetInst("GameHallDataManager"):SyncReqHotRankList(subCfg.urlParams, nil, true, false)
  local ret = {}
  for _, info in ipairs(data) do
    local data, rptInfo = GetInst("GameHallToolInterface"):TransRankMap(info)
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
  end
  table.sort(ret, function(a, b)
    return a.data.rank < b.data.rank
  end)
  return ret
end

function GameHallContentSubCfgHotRankMap:OnClickCall(clickType, token)
  if "table" == type(token) and token.mapowid then
    local rptInfo = token.rptInfo
    local append_trace_id
    if "OnClickTextureLoader" == clickType or "OnClickBg" == clickType then
      GetInst("GameHallToolInterface"):CommonMapCardClickCall(token.mapowid, rptInfo)
    elseif "OnClickBtnExecute" == clickType then
      GetInst("GameHallToolInterface"):CommonMapJoinClickCall(token.mapowid, rptInfo)
    end
  end
end

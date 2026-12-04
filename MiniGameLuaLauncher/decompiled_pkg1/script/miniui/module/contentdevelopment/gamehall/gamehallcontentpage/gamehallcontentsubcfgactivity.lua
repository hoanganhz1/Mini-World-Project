local GameHallContentSubCfgActivity = ClassEx("GameHallContentSubCfgActivity", ClassList.GameHallContentSubCfgTemplate)

function GameHallContentSubCfgActivity:Init(param)
  self.pageCount = param.pageCount or 20
  local cfgParam = copy_table(param)
  cfgParam.pullDownRefresh = true
  cfgParam.pullUpRefresh = true
  cfgParam.card = self:_TranMapCardCfg(param.cardId)
  cfgParam.pagePackageName = "GameHall"
  cfgParam.pageUIName = "GameHallCompComList"
  self:InitCfg(cfgParam)
end

function GameHallContentSubCfgActivity:SyncRequest(curPageCnt, subCfg, curCount, customData)
  customData = customData or {}
  customData.hasMapIds = customData.hasMapIds or {}
  subCfg = table.clone(subCfg or {})
  curPageCnt = math.max(curPageCnt or 0, 0)
  local owidlist = self:ReqServer(subCfg, curPageCnt)
  if "table" ~= type(owidlist) then
    owidlist = {}
  end
  local addpage = 0 < #owidlist
  local reqIds = {}
  for index, value in ipairs(owidlist) do
    table.insert(reqIds, tonumber(value))
  end
  if curPageCnt == 0 then
    local hiids, insertPos = self:GetHandInsetIds(subCfg)
    insertPos = math.max(1, insertPos)
    for index, value in ipairs(hiids) do
      if insertPos > #reqIds then
        table.insert(reqIds, value)
      else
        table.insert(reqIds, insertPos, value)
      end
      insertPos = insertPos + 1
    end
  end
  local retList = self:PackOwidList(reqIds, subCfg, customData)
  return retList, customData, addpage
end

function GameHallContentSubCfgActivity:AddAuth(base, authType)
  if "race" == authType then
    local s2_, s2t_, pure_s2t_ = get_login_sign()
    local now_ = getServerNow()
    local time = now_
    local uin = AccountManager:getUin() or get_default_uin()
    local md5 = gFunc_getmd5(time .. s2_ .. uin)
    local lang = get_game_lang() or "nil"
    local ver_ = GetGameInfo():clientVersionToStr(GetGameInfo():clientVersion()) or "nil"
    local channel_id = isEducationalVersion and (GetGameInfo().getChannelId and GetGameInfo():getChannelId() or 0) or 0
    base = base .. "&auth=" .. md5 .. "&time=" .. time .. s2t_ .. "&langId=" .. lang .. "&uid=" .. uin
    base = base .. "&version=" .. ver_ .. "&channelId=" .. channel_id
    return base
  else
    return UrlAddAuth(base)
  end
end

function GameHallContentSubCfgActivity:ReqServer(subCfg, curPageCnt)
  local owidlist = {}
  local urlParams = copy_table(subCfg.urlParams or {})
  local domain = string.gsub(urlParams.domain or "", "%s+", "")
  local actstr = string.gsub(urlParams.act or "", "%s+", "")
  local append = string.gsub(urlParams.append or "", "%s+", "")
  local postBody = string.gsub(urlParams.post or "", "%s+", "")
  local needReq = actstr ~= ""
  if needReq then
    append = string.gsub(append, "%[%%pageCnt%%%]", tostring(curPageCnt))
    postBody = string.gsub(postBody, "%[%%pageCnt%%%]", tostring(curPageCnt))
    local url = ""
    if "" == domain then
      url = mapservice.getserver()
    else
      url = domain
    end
    url = string.gsub(url, "/$", "") .. "/"
    if "" ~= actstr then
      url = url .. string.gsub(actstr, "^/", "")
    end
    url = string.gsub(url, "&$", "")
    if "" ~= append then
      if string.find(url, "%?") then
        url = url .. "&"
      else
        url = url .. "?"
      end
      url = url .. string.gsub(append, "^&", "")
    end
    url = string.gsub(url, "&$", "")
    if not string.find(url, "%?") then
      url = url .. "?"
    end
    local reqRetStr
    if urlParams.reqType == "post" then
      local addParams = {}
      url, addParams = url_addParams(url)
      postBody = string.gsub(postBody, "&$", "")
      postBody = string.gsub(postBody, "^&", "")
      for key, value in pairs(addParams) do
        if value ~= "" then
          postBody = postBody .. "&" .. key .. "=" .. value
        end
      end
      postBody = string.gsub(postBody, "^&", "")
      if tonumber(urlParams.authPos) == "body" then
        postBody = self:AddAuth(postBody, urlParams.authType)
        postBody = string.gsub(postBody, "^&", "")
      else
        url = self:AddAuth(url, urlParams.authType)
      end
      reqRetStr = GetInst("GameHallDataManager"):SyncRpcPost(url, postBody, nil, true, false)
    else
      url = self:AddAuth(url, urlParams.authType)
      reqRetStr = GetInst("GameHallDataManager"):SyncRpcString(url, nil, true, false)
    end
    owidlist = self:ParseReqRetStr(reqRetStr, urlParams.retParser)
  end
  if not needReq then
    threadpool:wait(0.05)
  end
  return owidlist
end

function GameHallContentSubCfgActivity:GetHandInsetIds(subCfg)
  local wids = {}
  local insertPos = 1
  if "table" == type(subCfg.handInstCfg) then
    wids = GetInst("GameHallDataManager"):PopHandActivityMapIds(subCfg.handInstCfg.cfgId, subCfg.handInstCfg.cnt)
    insertPos = math.max(tonumber(subCfg.handInstCfg.pos) or 1, 1)
  end
  return wids, insertPos
end

function GameHallContentSubCfgActivity:ParseReqRetStr(reqRetStr, retParser)
  local retList = {}
  if "table" == type(retParser) and reqRetStr then
    local retReq = {}
    if retParser.formatType == "json" then
      local ok, result = pcall(JSON.decode, JSON, reqRetStr)
      if ok and type(result) == "table" then
        retReq = result
      end
    else
      retReq = safe_string2table(reqRetStr) or {}
    end
    if next(retReq) then
      local function mathFunc(pathStr, sourceTb)
        pathStr = string.gsub(pathStr or "", "%s+", "")
        
        local pathTb = {}
        if pathStr ~= "" then
          pathTb = string.split(pathStr, ".")
        end
        local matched = sourceTb
        for index, pathKey in ipairs(pathTb) do
          if "table" == type(matched) then
            matched = matched[pathKey]
          else
            matched = nil
          end
          if not matched then
            break
          end
        end
        return matched
      end
      
      local matchCode = mathFunc(retParser.codePath, retReq)
      local matchData = mathFunc(retParser.dataPath, retReq)
      if matchCode and tostring(matchCode) == retParser.codeValue then
        retList = matchData
      end
    end
  end
  return retList
end

function GameHallContentSubCfgActivity:PackOwidList(owidlist, subCfg, customData)
  local ret = {}
  local owids = {}
  for index, value in ipairs(owidlist or {}) do
    value = tonumber(value)
    if value and not customData.hasMapIds[value] then
      table.insert(owids, value)
    end
  end
  if 0 < #owids then
    local gid = gen_gid()
    local bNeedWaiting = 2
    local tmpRet = {}
    local waitTime = 3
    
    local function callback()
      bNeedWaiting = bNeedWaiting - 1
      if bNeedWaiting == 0 then
        threadpool:notify(gid, ErrorCode.OK)
      end
    end
    
    threadpool:work(function()
      GetInst("RoomService"):ReqMapPlayerCount(owids, {outtime = waitTime, showLoadLoop = false})
      callback()
    end)
    threadpool:work(function()
      CheckSupportAllCloud_SyncReqWeakCheck(owids, waitTime, true)
      callback()
    end)
    if 0 < bNeedWaiting then
      threadpool:wait(gid, waitTime)
    end
  end
  if 0 < #owids then
    local function packFunc(data, rptInfo)
      rptInfo = rptInfo or {}
      
      rptInfo.RptCardID = subCfg.RptCardID
      rptInfo.RptTraceId = subCfg.RptTraceId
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
    
    local maps = GetInst("NSearchPlatformService"):SyncReqMapInfo(owids, nil, true, true) or {}
    for index, info in ipairs(maps) do
      local data, rptInfo = GetInst("GameHallToolInterface"):TransMapInfoToNor(info)
      local numId = tonumber(data.mapowid)
      if numId and not customData.hasMapIds[numId] then
        table.insert(ret, packFunc(data, rptInfo))
        customData.hasMapIds[numId] = true
      end
    end
  end
  return ret
end

function GameHallContentSubCfgActivity:OnClickCall(clickType, token)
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
      local rptInfo = token.rptInfo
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
        exInfo = GetInst("GameHallDataManager"):GetTopicExInfo(token.id)
      })
    end
  end
end

local SvrCommentSystemService = Class("SvrCommentSystemService")
LikeType = {Like = "LIKE", Unlike = "UNLIKE"}
local SvrCommentsInst

function SvrCommentSystemService:GetInst()
  if not SvrCommentsInst then
    SvrCommentsInst = ClassList.SvrCommentSystemService.instance()
  end
  return SvrCommentsInst
end

function SvrCommentSystemService:Init()
  self.MapCommentTimeCache = {}
  self.MapCommentInfoCache = {}
  self.MapCommentListCache = {}
  self.CurrMapCommentCount = 0
  self.CurrMapSubCommentCache = {}
  self.LastOperateTime = {}
  self.OpIntervalTime = {1, 3}
  self.reqIntalTick = {}
end

function SvrCommentSystemService:CheckCanOperate(optype)
  if not self.LastOperateTime[optype] then
    self.LastOperateTime[optype] = os.time()
  else
    local deltaTime = os.time() - self.LastOperateTime[optype]
    if deltaTime < self.OpIntervalTime[optype] then
      ShowGameTipsWithoutFilter(GetS(70723))
      return false
    else
      self.LastOperateTime[optype] = os.time()
    end
  end
  return true
end

function SvrCommentSystemService:ClearData()
  self.CurrMapCommentCount = 0
  self.CurrMapSubCommentCache = {}
end

function SvrCommentSystemService:GetCommentByMap(worldid)
  return self.MapCommentListCache[tostring(worldid)]
end

function SvrCommentSystemService:GetSecondCommentList(key)
  return self.CurrMapSubCommentCache[key]
end

function SvrCommentSystemService:GetCommentTotal()
  return self.CurrMapCommentCount
end

function SvrCommentSystemService:InitLikeCache()
  self.MapLikeDataCache = self:LoadLikeData()
  if not self.MapLikeDataCache then
    self.MapLikeDataCache = {
      LIKE = {},
      UNLIKE = {}
    }
  end
end

function SvrCommentSystemService:IsAuthorLike(key)
  if not CurArchiveMap then
    return false
  end
  local owneruin = CurArchiveMap.author_uin
  if owneruin == AccountManager:getUin() then
    return self.MapLikeDataCache.LIKE[key]
  end
  return false
end

function SvrCommentSystemService:GetIsGiveLikeComment(key, ptype)
  ptype = ptype or LikeType.Like
  return self.MapLikeDataCache[ptype][key]
end

function SvrCommentSystemService:SetIsGiveLikeComment(key, ptype, dolink)
  ptype = ptype or LikeType.Like
  if dolink then
    self.MapLikeDataCache[ptype][key] = true
  else
    self.MapLikeDataCache[ptype][key] = nil
  end
  self:SaveLikeData(self.MapLikeDataCache)
end

function SvrCommentSystemService:GetCommentStatus(worldid, needUpdateCache)
  if not worldid then
    return -1
  end
  local mapIsValid = self:CheckMapValid(worldid)
  if not mapIsValid then
    return 4
  end
  worldid = worldid and tostring(worldid)
  if needUpdateCache then
    self.MapCommentInfoCache[worldid] = nil
    return 0
  end
  local datainfo = self.MapCommentInfoCache[worldid]
  if not datainfo then
    return 0
  end
  local result = 3
  if not next(datainfo) or datainfo.ret == 8 then
    result = 1
  elseif datainfo.ret == 0 and datainfo.status == 1 then
    result = 2
  elseif datainfo.ret == 9 then
    result = 4
  end
  return result
end

function SvrCommentSystemService:CheckMapValid(worldid)
  local worldDesc = AccountManager:findWorldDesc(worldid)
  if not worldDesc then
    return true
  end
  local opensvr = worldDesc.OpenSvr
  if worldDesc.open ~= 0 and (opensvr == 4 or opensvr == 14) then
    return false
  end
  local mapowneruin = worldDesc.owneruin
  local maprealowneruin = worldDesc.realowneruin
  local isDownLoadMap = maprealowneruin ~= 0 and maprealowneruin ~= 1 and mapowneruin ~= maprealowneruin
  local env_ = get_game_env()
  if env_ < 10 and worldDesc.open == 1 and not isDownLoadMap and (opensvr == 0 or opensvr == 2 or opensvr == 9) then
    return false
  end
  return true
end

function SvrCommentSystemService:NeedUpdate(worldid)
  return true
end

function SvrCommentSystemService:CheckCanReq(key)
  if self.reqIntalTick[key] and os.time() - self.reqIntalTick[key] <= 2.5 then
    return false
  end
  self.reqIntalTick[key] = os.time()
  return true
end

function SvrCommentSystemService:getReqURL(action, params)
  print("CommentService=====>>>", "act=" .. action)
  local url = mapservice.getserver() .. "/miniw/server_comment?act=" .. action
  params.apiid = GetClientInfo():GetAppId()
  if isAbroadEvn() then
    params.lang = get_game_lang() or "nil"
    params.country = get_game_country() or "nil"
  end
  local param_s = ""
  for key, value in pairs(params) do
    if type(value) == "string" then
      value = gFunc_urlEscape(value)
    end
    local ptemp = string.format("%s=%s", key, tostring(value))
    param_s = param_s .. "&" .. ptemp
  end
  url = url .. ("&uin=" .. AccountManager:getUin()) .. param_s
  return UrlAddAuth(url)
end

function SvrCommentSystemService:ReqCommentInfo(worldid, callback)
  if not worldid or worldid == 0 then
    return
  end
  local url = self:getReqURL("info", {id1 = worldid})
  
  local function RespCommentInfo(retstr, userData)
    local result = safe_string2table(retstr)
    if not result then
      ShowGameTipsWithoutFilter(GetS(30195) .. "(commentSystemError:0)", 3)
      return
    end
    local commInfo = {
      ret = result.ret
    }
    if result.msg then
      commInfo.count = result.msg.count
      commInfo.status = result.msg.status
    end
    local worldid = userData.worldid
    self.MapCommentInfoCache[worldid] = commInfo
    local count = commInfo.count or 0
    self.CurrMapCommentCount = count
    local status = self:GetCommentStatus(worldid)
    if callback then
      callback(status, count)
    end
  end
  
  local userData = {}
  userData.worldid = tostring(worldid)
  ns_http.func.rpc_string_raw_ex(url, RespCommentInfo, userData, nil, true)
end

function SvrCommentSystemService:ReqCommentList(worldid, order, offset, bForceRequest, callback)
  if not worldid or worldid == 0 then
    return
  end
  if not bForceRequest and not self:NeedUpdate(worldid) then
    return
  end
  order = order or SvrSvrCommentSystemInterface_Order.time
  local params = {
    id1 = worldid,
    order = order,
    offset = offset
  }
  local url = self:getReqURL("list", params)
  if not self:CheckCanReq(url) then
    return
  end
  
  local function RespCommentList(retstr, userData)
    ShowLoadLoopFrame2(false)
    local result = safe_string2table(retstr)
    if not result then
      ShowGameTipsWithoutFilter(GetS(30195) .. "(commentSystemError:1)", 3)
      return
    end
    if result.ret > 0 and result.ret ~= 8 then
      if callback then
        callback(result.ret)
      end
      return
    end
    if offset == 0 then
      self.CurrMapCommentCount = result.msg and result.msg.count or 0
    end
    local comments = result.msg and result.msg.comment
    comments = comments or {}
    local worldid = userData.worldid or 0
    if offset == 0 then
      self.MapCommentListCache[worldid] = {}
    end
    if not self.MapCommentListCache[worldid] then
      self.MapCommentListCache[worldid] = {}
    end
    local list = self.MapCommentListCache[worldid]
    for index, value in ipairs(comments) do
      if not value.head then
        value.headInfo = {}
      else
        local info = JSON:decode(value.head)
        value.headInfo = {}
        local j = 1
        for i, v in pairs(info) do
          value.headInfo[j] = v
          j = j + 1
        end
        self:SortTable(value.headInfo)
      end
      table.insert(list, value)
    end
    self.MapCommentTimeCache[worldid] = os.time()
    if callback then
      callback(0)
    end
  end
  
  local userData = {}
  userData.worldid = tostring(worldid)
  ShowLoadLoopFrame2(true, "file:SvrCommentSystemService - func:ReqCommentList", 3)
  ns_http.func.rpc_string_raw_ex(url, RespCommentList, userData, nil, true)
end

function SvrCommentSystemService:LocationReqCommentList(worldid, param, callback)
  if not worldid or worldid == 0 then
    return
  end
  local dir = param.dir
  local url = self:getReqURL("list_locate", param)
  if not self:CheckCanReq(url) then
    ShowGameTipsWithoutFilter(GetS(100980))
    return
  end
  
  local function RespCommentList(retstr, userData)
    local result = safe_string2table(retstr)
    if not result then
      ShowGameTipsWithoutFilter(GetS(30195) .. "(commentSystemError:2)", 3)
      return
    end
    if result.ret > 0 then
      if callback then
        callback(result.ret)
      end
      return
    end
    if not dir then
      self.CurrMapCommentCount = result.msg and result.msg.count or 0
    end
    local comments = result.msg and result.msg.comment
    if not comments then
      return
    end
    local worldid = userData.worldid or 0
    for index, value in ipairs(comments) do
      if not value.head then
        value.headInfo = {}
      else
        local info = JSON:decode(value.head)
        value.headInfo = {}
        local j = 1
        for i, v in pairs(info) do
          value.headInfo[j] = v
          j = j + 1
        end
        self:SortTable(value.headInfo)
      end
    end
    if not dir then
      self.MapCommentListCache[worldid] = comments
    elseif dir == "down" then
      local list = self.MapCommentListCache[worldid]
      for index, value in ipairs(comments) do
        table.insert(list, value)
      end
    else
      local list = self.MapCommentListCache[worldid]
      for index, value in ipairs(comments) do
        table.insert(list, index, value)
      end
    end
    self.MapCommentTimeCache[worldid] = os.time()
    if callback then
      callback(0, result.msg.top, result.msg.bottom)
    end
  end
  
  local userData = {}
  userData.worldid = tostring(worldid)
  ShowLoadLoopFrame2(true, "file:SvrCommentSystemService - func:LocationReqCommentList", 3)
  ns_http.func.rpc_string_raw_ex(url, RespCommentList, userData, nil, true)
end

function SvrCommentSystemService:ReqWriteComment1(worldid, text, params, callback)
  if not worldid or worldid == 0 then
    return
  end
  if not self:CheckCanOperate(2) then
    return
  end
  local url = self:getReqURL("comment1", params)
  if not self:CheckCanReq(url) then
    ShowGameTipsWithoutFilter(GetS(100980))
    return
  end
  
  local function RespWriteComment1(retstr, userData)
    local result = safe_string2table(retstr)
    if not result then
      ShowGameTipsWithoutFilter(GetS(30195) .. "(commentSystemError:3)", 3)
      return
    end
    local worldid = userData.worldid or 0
    if callback then
      callback(result)
    end
  end
  
  local userData = {}
  userData.worldid = tostring(worldid)
  ns_http.func.rpc_string_raw_ex(url, RespWriteComment1, userData, nil, true)
end

function SvrCommentSystemService:ReqRemoveComment1(worldid, params, callback)
  if not worldid or worldid == 0 then
    return
  end
  local url = self:getReqURL("delete_comment1", params)
  if not self:CheckCanReq(url) then
    ShowGameTipsWithoutFilter(GetS(100980))
    return
  end
  
  local function RespRemoveComment1(retstr, userData)
    local result = safe_string2table(retstr)
    ShowLoadLoopFrame2(false)
    if not result then
      ShowGameTipsWithoutFilter(GetS(30195) .. "(commentSystemError:4)", 3)
      return
    end
    if result.ret == 8 or result.ret == 5 then
      ShowGameTipsWithoutFilter(GetS(1001020))
      return
    end
    if result.ret > 0 then
      ShowGameTipsWithoutFilter(GetS(1001019))
      return
    end
    local worldid = userData.worldid or 0
    ShowGameTipsWithoutFilter(GetS(1001018))
    if callback then
      callback(0)
    end
  end
  
  local userData = {}
  userData.worldid = tostring(worldid)
  ShowLoadLoopFrame2(true, "file:SvrCommentSystemService - func:ReqRemoveComment1", 3)
  ns_http.func.rpc_string_raw_ex(url, RespRemoveComment1, userData, nil, true)
end

function SvrCommentSystemService:ReqWriteComment2(worldid, params, callback)
  if not worldid or worldid == 0 then
    return
  end
  if not self:CheckCanOperate(2) then
    return
  end
  local url = self:getReqURL("comment2", params)
  if not self:CheckCanReq(url) then
    ShowGameTipsWithoutFilter(GetS(100980))
    return
  end
  
  local function RespWriteComment2(retstr, userData)
    ShowLoadLoopFrame2(false)
    local result = safe_string2table(retstr)
    if not result then
      ShowGameTipsWithoutFilter(GetS(30195) .. "(commentSystemError:5)", 3)
      return
    end
    if result.ret == 8 or result.ret == 5 then
      ShowGameTipsWithoutFilter(GetS(1001020))
      return
    end
    if callback then
      callback(result)
    end
  end
  
  local userData = {}
  userData.worldid = tostring(worldid)
  ShowLoadLoopFrame2(true, "file:SvrCommentSystemService - func:ReqWriteComment2", 3)
  ns_http.func.rpc_string_raw_ex(url, RespWriteComment2, userData, nil, true)
end

function SvrCommentSystemService:ReqRemoveComment2(worldid, params, callback)
  if not worldid or worldid == 0 then
    return
  end
  local url = self:getReqURL("delete_comment2", params)
  if not self:CheckCanReq(url) then
    ShowGameTipsWithoutFilter(GetS(100980))
    return
  end
  
  local function RespRemoveComment2(retstr, userData)
    local result = safe_string2table(retstr)
    ShowLoadLoopFrame2(false)
    if not result then
      ShowGameTipsWithoutFilter(GetS(30195) .. "(commentSystemError:6)", 3)
      return
    end
    if result.ret == 8 or result.ret == 5 then
      ShowGameTipsWithoutFilter(GetS(1001020))
      return
    end
    if result.ret > 0 then
      ShowGameTipsWithoutFilter(GetS(1001019))
      return
    end
    ShowGameTipsWithoutFilter(GetS(1001018))
    if callback then
      callback(0)
    end
  end
  
  local userData = {}
  userData.worldid = tostring(worldid)
  ShowLoadLoopFrame2(true, "file:SvrCommentSystemService - func:ReqRemoveComment2", 3)
  ns_http.func.rpc_string_raw_ex(url, RespRemoveComment2, userData, nil, true)
end

function SvrCommentSystemService:ReqDetailComment(worldid, params, callback)
  if not worldid or worldid == 0 then
    return
  end
  local url = self:getReqURL("detail", params)
  if not self:CheckCanReq(url) then
    ShowGameTipsWithoutFilter(GetS(100980))
    return
  end
  local offset = params.offset
  
  local function RespDetailComment(retstr, userData)
    local result = safe_string2table(retstr)
    if not result then
      ShowGameTipsWithoutFilter(GetS(30195) .. "(commentSystemError:7)", 3)
      return
    end
    if result.ret == 8 or result.ret == 5 then
      ShowGameTipsWithoutFilter(GetS(1001020))
      return
    end
    if result.ret > 0 then
      if callback then
        callback(result.ret)
      end
      return
    end
    local worldid = userData.worldid or 0
    local key = userData.key
    if offset == 0 then
      self.CurrMapSubCommentCache[key] = result.msg.rsp
    else
      if not self.CurrMapSubCommentCache[key] then
        self.CurrMapSubCommentCache[key] = {}
      end
      local list = self.CurrMapSubCommentCache[key]
      for index, value in ipairs(result.msg.rsp) do
        table.insert(list, value)
      end
    end
    if callback then
      callback(0)
    end
  end
  
  local userData = {}
  userData.worldid = tostring(worldid)
  userData.key = params.id1 .. params.id2
  ns_http.func.rpc_string_raw_ex(url, RespDetailComment, userData, nil, true)
end

function SvrCommentSystemService:ReqLocationDetailComment(worldid, params, callback)
  if not worldid or worldid == 0 then
    return
  end
  local url = self:getReqURL("detail_locate", params)
  if not self:CheckCanReq(url) then
    ShowGameTipsWithoutFilter(GetS(100980))
    return
  end
  local offset = params.offset
  local dir = params.dir
  
  local function RespDetailComment(retstr, userData)
    local result = safe_string2table(retstr)
    if not result then
      ShowGameTipsWithoutFilter(GetS(30195) .. "(commentSystemError:8)", 3)
      return
    end
    if result.ret > 0 then
      if callback then
        callback(result.ret)
      end
      return
    end
    local worldid = userData.worldid
    local key = userData.key
    if not dir then
      self.CurrMapSubCommentCache[key] = result.msg.rsp
    else
      if not self.CurrMapSubCommentCache[key] then
        self.CurrMapSubCommentCache[key] = {}
      end
      if dir == "down" then
        local list = self.CurrMapSubCommentCache[key]
        for index, value in ipairs(result.msg.rsp) do
          table.insert(list, value)
        end
      else
        local list = self.CurrMapSubCommentCache[key]
        for index, value in ipairs(result.msg.rsp) do
          table.insert(list, index, value)
        end
      end
    end
    if result.msg.comment and worldid and not dir then
      self.MapCommentListCache[worldid] = result.msg.comment
    end
    if callback then
      callback(0, result.msg.top, result.msg.bottom)
    end
  end
  
  local userData = {}
  userData.worldid = tostring(worldid)
  userData.key = params.id1 .. params.id2
  ns_http.func.rpc_string_raw_ex(url, RespDetailComment, userData, nil, true)
end

function SvrCommentSystemService:ReqGiveLikeOrBad(worldid, index, params, callback)
  if not worldid or worldid == 0 then
    return
  end
  if not self:CheckCanOperate(1) then
    return
  end
  local url = self:getReqURL("niceBad", params)
  if not self:CheckCanReq(url) then
    ShowGameTipsWithoutFilter(GetS(100980))
    return
  end
  local userData = {}
  userData.nice = params.nice == 1
  userData.worldid = tostring(worldid)
  userData.index = index
  userData.id2 = params.id2
  userData.id3 = params.id3
  userData.skey = params.id1 .. params.id2
  userData.key = userData.skey .. (params.id3 or "")
  
  local function RespGiveLike(retstr, userData)
    getglobal("LoadLoopFrame2"):Hide()
    local result = safe_string2table(retstr)
    if not result then
      ShowGameTipsWithoutFilter(GetS(30195) .. "(commentSystemError:9)", 3)
      return
    end
    if result.ret == 0 then
      self:ChangeCacheGiveLikeData(userData, true, 1)
    end
    if result.ret == 8 or result.ret == 5 then
      ShowGameTipsWithoutFilter(GetS(1001020))
      return
    end
    if result.ret > 0 then
      return
    end
    if callback then
      local authorLike = self:IsAuthorLike(userData.key)
      callback(result.ret, authorLike)
    end
  end
  
  if not ifNetworkStateOK() then
    return
  end
  local loopTag = "file:CommentService - func:ReqGiveLikeOrBad"
  ShowLoadLoopFrame2(true, loopTag, 3)
  ns_http.func.rpc_string_raw_ex(url, RespGiveLike, userData, nil, true)
end

function SvrCommentSystemService:ReqCancelGiveLikeOrBad(worldid, index, params, callback)
  if not worldid or worldid == 0 then
    return
  end
  if not self:CheckCanOperate(1) then
    return
  end
  local url = self:getReqURL("delete_niceBad", params)
  if not self:CheckCanReq(url) then
    ShowGameTipsWithoutFilter(GetS(100980))
    return
  end
  local userData = {}
  userData.key = key
  userData.nice = params.nice == 1
  userData.worldid = tostring(worldid)
  userData.index = index
  userData.id2 = params.id2
  userData.id3 = params.id3
  userData.skey = params.id1 .. params.id2
  userData.key = userData.skey .. (params.id3 or "")
  
  local function RespCancelGiveLike(retstr, userData)
    getglobal("LoadLoopFrame2"):Hide()
    local result = safe_string2table(retstr)
    if not result then
      ShowGameTipsWithoutFilter(GetS(30195) .. "(commentSystemError:10)", 3)
      return
    end
    if result.ret == 0 then
      self:ChangeCacheGiveLikeData(userData, false, -1)
    end
    if result.ret == 8 or result.ret == 5 then
      ShowGameTipsWithoutFilter(GetS(1001020))
      return
    end
    if result.ret > 0 then
      return
    end
    if callback then
      local authorLike = self:IsAuthorLike(userData.key)
      callback(result.ret, authorLike)
    end
  end
  
  if not ifNetworkStateOK() then
    return
  end
  local loopTag = "file:CommentService - func:ReqCancelGiveLikeOrBad"
  ShowLoadLoopFrame2(true, loopTag, 3)
  ns_http.func.rpc_string_raw_ex(url, RespCancelGiveLike, userData, nil, true)
end

function SvrCommentSystemService:ChangeCacheGiveLikeData(userData, isOpDone, step)
  local datas
  if userData.id3 then
    datas = self.CurrMapSubCommentCache[userData.skey]
  else
    datas = self.MapCommentListCache[userData.worldid]
  end
  if not datas or not datas[userData.index] then
    return
  end
  if userData.nice then
    datas[userData.index].nice = datas[userData.index].nice + step
    self:SetIsGiveLikeComment(userData.key, LikeType.Like, isOpDone)
    if isOpDone then
      if self.MapLikeDataCache[LikeType.Unlike][userData.key] then
        datas[userData.index].bad = datas[userData.index].bad - 1
      end
      self:SetIsGiveLikeComment(userData.key, LikeType.Unlike, not isOpDone)
    end
  else
    datas[userData.index].bad = datas[userData.index].bad + step
    self:SetIsGiveLikeComment(userData.key, LikeType.Unlike, isOpDone)
    if isOpDone then
      if self.MapLikeDataCache[LikeType.Like][userData.key] then
        datas[userData.index].nice = datas[userData.index].nice - 1
      end
      self:SetIsGiveLikeComment(userData.key, LikeType.Like, not isOpDone)
    end
  end
end

function SvrCommentSystemService:ReqOpenComment(worldid, cuin, map, callback)
  if not worldid or worldid == 0 then
    return
  end
  local url = self:getReqURL("open", {
    id1 = worldid,
    cuin = cuin,
    map = map
  })
  if not self:CheckCanReq(url) then
    ShowGameTipsWithoutFilter(GetS(100980))
    return
  end
  
  local function RespOpenComment(retstr, userData)
    ShowLoadLoopFrame2(false)
    local result = safe_string2table(retstr)
    if not result then
      ShowGameTipsWithoutFilter(GetS(30195) .. "(commentSystemError:11)", 3)
      return
    end
    local worldid = userData.worldid or 0
    local datainfo = self.MapCommentInfoCache[worldid]
    if datainfo then
      datainfo.status = 0
    end
    if callback then
      callback(result)
    end
  end
  
  local userData = {}
  userData.worldid = tostring(worldid)
  ShowLoadLoopFrame2(true, "file:CommentService - func:ReqOpenComment", 3)
  ns_http.func.rpc_string_raw_ex(url, RespOpenComment, userData, nil, true)
end

function SvrCommentSystemService:ReqCloseComment(worldid, cuin, map, callback)
  if not worldid or worldid == 0 then
    return
  end
  local url = self:getReqURL("close", {
    id1 = worldid,
    cuin = cuin,
    map = map
  })
  if not self:CheckCanReq(url) then
    ShowGameTipsWithoutFilter(GetS(100980))
    return
  end
  
  local function RespCloseComment(retstr, userData)
    ShowLoadLoopFrame2(false)
    local result = safe_string2table(retstr)
    if not result then
      ShowGameTipsWithoutFilter(GetS(30195) .. "(commentSystemError:12)", 3)
      return
    end
    local worldid = userData.worldid or 0
    local datainfo = self.MapCommentInfoCache[worldid]
    if datainfo then
      datainfo.status = 1
    end
    if callback then
      callback(result)
    end
  end
  
  local userData = {}
  userData.worldid = tostring(worldid)
  ShowLoadLoopFrame2(true, "file:CommentService - func:ReqCloseComment", 3)
  ns_http.func.rpc_string_raw_ex(url, RespCloseComment, userData, nil, true)
end

function SvrCommentSystemService:ReqCommentStrick(worldid, param, callback)
  if not worldid or worldid == 0 then
    return
  end
  if not self:CheckCanOperate(1) then
    return
  end
  local url = self:getReqURL("top", param)
  if not self:CheckCanReq(url) then
    ShowGameTipsWithoutFilter(GetS(100980))
    return
  end
  
  local function RespCommentStrick(retstr)
    local result = safe_string2table(retstr)
    if not result then
      ShowGameTipsWithoutFilter(GetS(30195) .. "(commentSystemError:13)", 3)
      return
    end
    if result.ret == 8 or result.ret == 5 then
      ShowGameTipsWithoutFilter(GetS(1001020))
      return
    end
    if result.ret ~= 0 then
      ShowGameTips("Strick ret is not 0:" .. result.ret, 3)
    end
    result.doStick = true
    if callback then
      callback(result)
    end
  end
  
  ns_http.func.rpc_string_raw_ex(url, RespCommentStrick, nil, nil, true)
end

function SvrCommentSystemService:ReqCancelCommentStrick(worldid, param, callback)
  if not worldid or worldid == 0 then
    return
  end
  if not self:CheckCanOperate(1) then
    return
  end
  local url = self:getReqURL("cancel_top", param)
  if not self:CheckCanReq(url) then
    ShowGameTipsWithoutFilter(GetS(100980))
    return
  end
  
  local function RespCommentCancelStrick(retstr)
    local result = safe_string2table(retstr)
    if not result then
      ShowGameTipsWithoutFilter(GetS(30195) .. "(commentSystemError:14)", 3)
      return
    end
    if result.ret == 8 or result.ret == 5 then
      ShowGameTipsWithoutFilter(GetS(1001020))
      return
    end
    if result.ret ~= 0 then
      ShowGameTips("cancel Strick ret is not 0:" .. result.ret, 3)
    end
    if callback then
      callback(result)
    end
  end
  
  ns_http.func.rpc_string_raw_ex(url, RespCommentCancelStrick, nil, nil, true)
end

function SvrCommentSystemService:SortTable(array)
  local function sortCallback(A, B)
    return B.time > A.time
  end
  
  table.sort(array, sortCallback)
end

function SvrCommentSystemService:LoadLikeData()
  local uin = AccountManager:getUin()
  local timestamp = AccountManager:getSvrTime() or os.time()
  local curday = math.floor(timestamp / 86400)
  local filename = "MapCommentLikeCache"
  if uin and curday then
    filename = filename .. uin .. "_" .. curday
    return container:load_from_file(filename)
  end
end

function SvrCommentSystemService:SaveLikeData(alldata)
  local uin = AccountManager:getUin()
  local timestamp = AccountManager:getSvrTime() or os.time()
  local curday = math.floor(timestamp / 86400)
  local filename = "MapCommentLikeCache"
  if uin and curday then
    filename = filename .. uin .. "_" .. curday
    container:save_to_file(filename, alldata)
  end
end

local function onRespMapCommentTranslate(rsp, userdata)
  local print = print
  local translation
  local callback = userdata.callback
  local worldId = userdata.worldId
  local id2 = userdata.id2
  local id3 = userdata.id3
  local result = safe_string2table(rsp)
  if not result then
    local errMsg = GetS(30195) .. "(commentSystemError:0)"
    print(errMsg)
    ShowGameTipsWithoutFilter(errMsg, 3)
  elseif result.ret == ErrorCode.OK then
    translation = result.msg
  else
    local errMsg = GetS(30195) .. "(commentSystemError:0)" .. string.format(" ret:%s,msg:%s", tostring(result.ret), tostring(result.msg))
    print(errMsg)
    ShowGameTipsWithoutFilter(errMsg, 3)
  end
  print("onRespMapCommentTranslate translation: ", translation)
  if callback then
    callback(translation, worldId, id2, id3)
  end
end

function SvrCommentSystemService:ReqMapCommentTranslate(worldId, id2, id3, callback)
  local print = print
  if not callback then
    return
  end
  local param = {id1 = worldId, id2 = id2}
  if id3 and id3 ~= "" then
    param.id3 = id3
  end
  local url = self:getReqURL("trans", param)
  if not self:CheckCanReq(url) then
    ShowGameTipsWithoutFilter(GetS(100980))
    return
  end
  local userdata = {
    callback = callback,
    worldId = worldId,
    id2 = id2,
    id3 = id3
  }
  print("SvrCommentSystemService:ReqMapCommentTranslate", url)
  ns_http.func.rpc_string_raw_ex(url, onRespMapCommentTranslate, userdata, nil, true)
end

function SvrCommentSystemService:mapCommentTranslate(worldId, id2, id3)
  local seq = gen_gid()
  local timeout = 10
  self:ReqMapCommentTranslate(worldId, id2, id3, function(...)
    threadpool:notify(seq, ErrorCode.OK, ...)
  end)
  local code, text, worldId, id2, id3 = threadpool:wait(seq, timeout)
  if code == ErrorCode.OK then
    return text, worldId, id2, id3
  else
    return nil
  end
end

SvrCommentSystemService:GetInst()

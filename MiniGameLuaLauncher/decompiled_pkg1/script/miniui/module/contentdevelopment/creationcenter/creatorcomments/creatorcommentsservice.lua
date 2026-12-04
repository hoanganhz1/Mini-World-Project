local CreatorCommentsService = ClassEx("CreatorCommentsService")
local instance

function CreatorCommentsService:GetInst()
  if instance == nil then
    instance = ClassList.CreatorCommentsService.instance()
  end
  return instance
end

function CreatorCommentsService:Init()
end

function CreatorCommentsService:ReqCommentListByNum(num, offset, callback)
  local function RespCommentList(retstr, userData)
    local result = safe_string2table(retstr)
    
    if not result then
      return
    end
    if result.ret > 0 then
      if callback then
        callback(result.ret)
      end
      return
    end
    if callback then
      callback(0, result.msg)
    end
  end
  
  local order = CommentSystemInterface_Order.time
  local params = {
    num = num,
    order = order,
    offset = offset
  }
  local url = self:getReqURL("clist", params)
  ns_http.func.rpc_string_raw_ex(url, RespCommentList, nil, nil, true)
end

function CreatorCommentsService:ReqWriteComment1(worldid, text, params, callback)
  if not worldid or worldid == 0 then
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
  local url = self:getReqURL("comment2", params)
  ns_http.func.rpc_string_raw_ex(url, RespWriteComment1, userData, nil, true)
end

function CreatorCommentsService:CheckCanOperate(optype)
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

function CreatorCommentsService:CheckMapValid(worldid)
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

function CreatorCommentsService:getReqURL(action, params)
  print("CommentService=====>>>", "act=" .. action)
  local url = mapservice.getserver() .. "/miniw/comment?act=" .. action
  params.apiid = GetClientInfo():GetAppId()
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

local NationalCreateFestivalService = ClassEx("NationalCreateFestivalService")
local instance

function NationalCreateFestivalService:GetInst()
  if instance == nil then
    instance = ClassList.NationalCreateFestivalService.instance()
  end
  return instance
end

function NationalCreateFestivalService:Init()
end

function NationalCreateFestivalService:ReqTaskInfo(callback)
  local function RespCb(retstr)
    if callback then
      local ret = safe_string2table(retstr)
      
      if ret and ret.ret == 0 then
        callback(ret.msg)
      end
    end
  end
  
  local url = self:getTaskUrl("share_mission_status", {mission_type = "all_create"})
  ns_http.func.rpc_string_raw_ex(url, RespCb, nil, nil, false)
end

function NationalCreateFestivalService:ReqGoodsInfo(callback)
  local function RespCb(retstr)
    if callback then
      local ret = safe_string2table(retstr)
      
      if ret and ret.ret == 0 then
        callback(ret.msg)
      end
    end
  end
  
  local url = self:getTaskUrl("share_exchange_status", {mission_type = "all_create"})
  ns_http.func.rpc_string_raw_ex(url, RespCb, nil, nil, false)
end

function NationalCreateFestivalService:SendClickGainAward(taskId, callback)
  if not taskId then
    return
  end
  
  local function RespCb(retstr)
    if callback then
      local ret = safe_string2table(retstr)
      if ret and ret.ret == 0 then
        callback(ret.msg)
      end
    end
  end
  
  local url = self:getTaskUrl("share_mission_getaward", {mission_type = "all_create", taskId = taskId})
  ns_http.func.rpc_string_raw_ex(url, RespCb, nil, nil, false)
end

function NationalCreateFestivalService:SendClickExchange(param, callback)
  local function RespCb(retstr)
    if callback then
      local ret = safe_string2table(retstr)
      
      if ret and ret.ret == 0 then
        callback(ret.msg)
      elseif ret and ret.msg then
        ShowGameTips(ret.msg)
      end
    end
  end
  
  param.mission_type = "all_create"
  local url = self:getTaskUrl("share_mission_exchange", param)
  ns_http.func.rpc_string_raw_ex(url, RespCb, nil, nil, false)
end

function NationalCreateFestivalService:SendTaskFinish(event, value, callback)
  local function RespCb(retstr)
    if callback then
      local ret = safe_string2table(retstr)
      
      if ret and ret.ret == 0 then
        callback(ret.msg)
      else
        ShowGameTips(ret.msg)
      end
    end
  end
  
  local url = self:getTaskUrl("share_mission_event", {
    mission_type = "all_create",
    event = event,
    value = value
  })
  ns_http.func.rpc_string_raw_ex(url, RespCb, nil, nil, false)
end

function NationalCreateFestivalService:getTaskUrl(act, param, disable_param_key)
  local web = mapservice.getserver() .. "/miniw/mission"
  local url = string.format("%s?act=%s", web, act or "")
  local uin_ = AccountManager:getUin() or get_default_uin()
  local createTime_ = CSMgr:getAccountCreateTime()
  local ver_ = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
  local apiid_ = GetClientInfo():GetAppId() or "nil"
  local lang_ = get_game_lang() or "nil"
  local cnty_ = get_game_country() or "nil"
  local default_param = {
    uin = uin_,
    createTime = createTime_,
    country = cnty_,
    apiid = apiid_,
    ver = ver_,
    lang = lang_
  }
  for k, v in pairs(default_param) do
    if not disable_param_key or not disable_param_key[k] then
      url = url .. "&" .. k .. "=" .. v
    end
  end
  if param then
    for key, value in pairs(param) do
      url = url .. "&" .. key .. "=" .. ns_http.func.url_encode(value)
    end
  end
  url = url .. "&" .. http_getS1(true)
  return url
end

function NationalCreateFestivalService:DownloadPng(node, url)
  if tolua.isnull(node) then
    return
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
  
  GetInst("NewMiniWorksService"):DownloadPng(url, nil, nil, 0, {url = url}, callback)
end

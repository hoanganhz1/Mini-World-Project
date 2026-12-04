local MiniWorkerService = Class("MiniWorkerService")
local instance

function MiniWorkerService:GetInst()
  if instance == nil then
    instance = ClassList.MiniWorkerService.instance()
  end
  return instance
end

function MiniWorkerService:getRequireUrl(act, param, disable_param_key)
  local web = mapservice.getserver() .. "/miniw/mission"
  local url = string.format("%s?act=%s", web, act or "")
  local uin_ = AccountManager:getUin() or get_default_uin()
  local createTime_ = CSMgr:getAccountCreateTime()
  local ver_ = GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion()) or "nil"
  local apiid_ = GetClientInfo():getApiId() or "nil"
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
  print("[MiniWorkerService:getRequireUrl] url:", url)
  return url
end

function MiniWorkerService:Init()
end

function MiniWorkerService:ReqMissionStatus(missionType, callback, callback2)
  local url = self:getRequireUrl("share_mission_status", {mission_type = missionType})
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    if callback then
      local ret = safe_string2table(retstr)
      callback(ret, callback2)
    end
  end, nil, nil, true)
end

function MiniWorkerService:ReqGetReward(missionType, taskID, taskIndex, callback, callback2)
  local url = self:getRequireUrl("share_mission_getaward", {mission_type = missionType, taskId = taskIndex})
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    if callback then
      local ret = safe_string2table(retstr)
      callback(ret, taskID, taskIndex, callback2)
    end
  end, nil, nil, true)
end

function MiniWorkerService:ReqMissionLuaConfig(call_back)
  local file_name_, download_ = getLuaConfigFileInfo("mission")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.mission, call_back, "cdn")
end

function MiniWorkerService:ReqExchangeStatus(missionType, callback, callback2)
  local url = self:getRequireUrl("share_exchange_status", {mission_type = missionType})
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    if callback then
      local ret = safe_string2table(retstr)
      callback(ret, callback2)
    end
  end, nil, nil, true)
end

function MiniWorkerService:ReqExchangeProp(missionType, itemId, itemNum, callback)
  local param = {}
  param.mission_type = missionType
  param.itemId = itemId
  param.itemNum = itemNum
  local url = self:getRequireUrl("share_mission_exchange", param or {})
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    if callback then
      local ret = safe_string2table(retstr)
      callback(ret)
    end
  end, nil, nil, true)
end

function MiniWorkerService:ReqMiniWorkerTaskData(pointsNum, callback, param)
  local param = param or {}
  param.mission_type = "mini_worker_mission"
  param.event = 7
  param.value = pointsNum
  local url = self:getRequireUrl("share_mission_event", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    local rec = safe_string2table(retstr)
    if rec then
      if rec.ret == 0 then
        if callback then
          callback(rec.msg)
        end
      else
        print(rec.msg)
      end
    else
      print("ReqActivityInfo rec is nil")
    end
  end, nil, nil, true)
end

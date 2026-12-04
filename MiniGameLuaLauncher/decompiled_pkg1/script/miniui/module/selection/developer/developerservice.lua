local developerService = Class("developerService")
local instance

function developerService:GetInst()
  if instance == nil then
    instance = ClassList.developerService.instance()
  end
  return instance
end

function developerService:getRequireUrl(act, param, disable_param_key)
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
  print("[developerService:getRequireUrl] url:", url)
  return url
end

function developerService:Init()
end

function developerService:OpenUI(param)
  if param.viewType == 1 then
    if param.activityType == "contest_map" then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/Selection",
        "miniui/miniworld/c_selection"
      })
      GetInst("MiniUIManager"):OpenUI("developer", "miniui/miniworld/Selection", "developerAutoGen", param)
    elseif param.activityType == "contest_video" then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/Selection",
        "miniui/miniworld/c_selection"
      })
      GetInst("MiniUIManager"):OpenUI("VideoCreation", "miniui/miniworld/Selection", "VideoCreationAutoGen", param)
    elseif param.activityType == "contest_social" then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/Selection",
        "miniui/miniworld/c_selection"
      })
      GetInst("MiniUIManager"):OpenUI("Communitystar", "miniui/miniworld/Selection", "CommunitystarAutoGen", param)
    end
    standReportEvent("57", "ANNUAL_VOTE", "", "view")
  elseif param.viewType == 2 then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/Selection",
      "miniui/miniworld/c_selection"
    })
    GetInst("MiniUIManager"):OpenUI("rankPage", "miniui/miniworld/Selection", "rankPageAutoGen", param)
    standReportEvent("57", "ANNUAL_RESULT", "", "view")
  end
end

function developerService:ReqMissionStatus(missionType, callback, callback2)
  local url = self:getRequireUrl("share_mission_status", {mission_type = missionType})
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    if callback then
      local ret = safe_string2table(retstr)
      callback(ret, callback2)
    end
  end, nil, nil, true)
end

function developerService:ReqGetReward(missionType, taskID, taskIndex, callback, callback2)
  local url = self:getRequireUrl("share_mission_getaward", {mission_type = missionType, taskId = taskIndex})
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    if callback then
      local ret = safe_string2table(retstr)
      callback(ret, taskID, taskIndex, callback2)
    end
  end, nil, nil, true)
end

function developerService:ReqMissionLuaConfig(call_back)
  local file_name_, download_ = getLuaConfigFileInfo("mission")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.mission, call_back, "cdn")
end

function developerService:ReqMissionEvent(param, callback, callback2)
  local url = self:getRequireUrl("share_mission_event", param or {})
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    if callback then
      local ret = safe_string2table(retstr)
      callback(ret, callback2)
    end
  end, nil, nil, true)
end

function developerService:ReqExchangeProp(missionType, itemId, itemNum, callback, callback2)
  local param = {}
  param.mission_type = missionType
  param.itemId = itemId
  param.itemNum = itemNum
  local url = self:getRequireUrl("share_mission_exchange", param or {})
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    if callback then
      local ret = safe_string2table(retstr)
      callback(ret, param, callback2)
    end
  end, nil, nil, true)
end

function developerService:ReqListStatus(mission_type, callback, callback2)
  local param = {}
  param.mission_type = mission_type
  local url = self:getRequireUrl("annual_contest_status", param or {})
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    if callback then
      local ret = safe_string2table(retstr)
      callback(ret, callback2)
    end
  end, nil, nil, true)
end

function developerService:ReqVoteCandidate(missionType, targetUin, callback, callback2)
  local param = {}
  param.mission_type = missionType
  param.target_uin = targetUin
  local url = self:getRequireUrl("annual_contest_vote", param or {})
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    if callback then
      local ret = safe_string2table(retstr)
      callback(ret, callback2)
    end
  end, nil, nil, true)
end

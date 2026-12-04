local ActivityDouluoService = Class("ActivityDouluoService", ClassList.ActivityBaseService)
local instance

function ActivityDouluoService:GetInst()
  if instance == nil then
    instance = ClassList.ActivityDouluoService.instance()
  end
  return instance
end

function ActivityDouluoService:getRequireUrl(act, param, disable_param_key)
  return self.super:getRequireUrl(act, param, disable_param_key)
end

function ActivityDouluoService:ReqMissionLuaConfig(call_back)
  self.super:ReqMissionLuaConfig(call_back)
end

function ActivityDouluoService:reqBindPhoneReward(callback)
  local param = param or {}
  param.mission_type = "boat_festival"
  local url = GetInst("ActivityDouluoService"):getRequireUrl("bind_phone_rewards", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    local rec = safe_string2table(retstr)
    if rec then
      if rec.ret == 0 then
        if callback then
          callback(rec.msg)
        end
      else
        ShowGameTipsWithoutFilter(rec.msg)
      end
    else
      ShowLoadLoopFrame(false)
      print("reqBindPhoneReward rec is nil")
    end
  end, nil, nil, true)
end

function ActivityDouluoService:ReqMainDatas(param, callback)
  if self.isReqMainDataFlag then
    return
  end
  self.isReqMainDataFlag = true
  local param = param or {}
  param.mission_type = "douluodalu"
  param.cloud_url = self:getDouLuoCloudServerUrl()
  param.map_id = self:getDouLuoCloudServerMapId()
  ShowLoadLoopFrame(true, "ActivityDouluoService:ReqMainDatas")
  local url = GetInst("ActivityDouluoService"):getRequireUrl("douluodalu_client_info", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    local rec = safe_string2table(retstr)
    if rec then
      if rec.ret == 0 then
        GetInst("ActivityDouluoModel"):SetMainMsg(rec.msg)
        if callback then
          callback(rec.msg)
        end
      else
        ShowGameTips(GetS(170129))
      end
    else
      print("ReqMainDatas rec is nil")
    end
    self.isReqMainDataFlag = false
    ShowLoadLoopFrame(false)
  end, nil, nil, true)
end

function ActivityDouluoService:ReqBooking(callback)
  local param = param or {}
  param.mission_type = "douluodalu"
  local url = GetInst("ActivityDouluoService"):getRequireUrl("douluodalu_booking", param)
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
      print("ReqBooking rec is nil")
    end
  end, nil, nil, true)
end

function ActivityDouluoService:ReqPickRewards(pick_type, callback)
  local param = param or {}
  param.mission_type = "douluodalu"
  param.pick_type = pick_type
  local url = GetInst("ActivityDouluoService"):getRequireUrl("douluodalu_pick_rewards", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    local rec = safe_string2table(retstr)
    if rec then
      if rec.ret == 0 then
        GetInst("ActivityDouluoModel"):SetMainMsg(rec.msg)
        if callback then
          callback(rec.msg)
        end
      else
        print(rec.msg)
      end
    else
      print("ReqPickRewards rec is nil")
    end
  end, nil, nil, true)
end

function ActivityDouluoService:ReqFinishMap()
  local param = param or {}
  param.mission_type = "douluodalu"
  param.cloud_url = self:getDouLuoCloudServerUrl()
  param.map_id = self:getDouLuoCloudServerMapId()
  local url = GetInst("ActivityDouluoService"):getRequireUrl("douluodalu_finish_map", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    print("douluodalu_finish_map", retstr)
  end, nil, nil, true)
end

function ActivityDouluoService:ReqRankingData(param, callback)
  local param = param or {}
  param.mission_type = "douluodalu"
  local url = self:getRequireUrl("douluodalu_get_rank_top", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    ShowLoadLoopFrame(false)
    local rec = safe_string2table(retstr)
    callback(rec)
  end, nil, nil, true)
end

function ActivityDouluoService:ReqUpdateRank(param, callback)
  local param = param or {}
  param.mission_type = "douluodalu"
  local url = GetInst("ActivityDouluoService"):getRequireUrl("douluodalu_update_score", param)
  ns_http.func.rpc_string_raw_ex(url, nil, nil, nil, true)
end

function ActivityDouluoService:ReqTeamListData(param, callback)
  local param = param or {}
  param.mission_type = "douluodalu"
  param.cloud_url = self:getDouLuoCloudServerUrl()
  param.map_id = self:getDouLuoCloudServerMapId()
  local url = GetInst("ActivityDouluoService"):getRequireUrl("douluodalu_client_info", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    ShowLoadLoopFrame(false)
    local rec = safe_string2table(retstr)
    callback(rec)
  end, nil, nil, true)
end

function ActivityDouluoService:ReqJoinTeam(param, callback)
  local param = param or {}
  param.mission_type = "douluodalu"
  local url = GetInst("ActivityDouluoService"):getRequireUrl("douluodalu_join_team", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    ShowLoadLoopFrame(false)
    local rec = safe_string2table(retstr)
    callback(rec)
  end, nil, nil, true)
end

function ActivityDouluoService:getDouLuoCloudServerUrl()
  local cloudUrl = GetCloudServerByCountryCode("apiUrl")
  local ret = string.find(cloudUrl, "https")
  if not ret then
    cloudUrl = "http://" .. cloudUrl
  end
  return cloudUrl
end

function ActivityDouluoService:getDouLuoCloudServerMapId()
  local mapIdConfigs = {
    [1] = {mapid = 1000004},
    [2] = {mapid = 1000004},
    [3] = {mapid = 1000004},
    [4] = {mapid = 1000004},
    [5] = {mapid = 1000004},
    [6] = {mapid = 1000004}
  }
  local cz = gFunc_getCountry()
  local serCountry = ns_version.cloud_service_country or {}
  local czIdx = serCountry[cz] and serCountry[cz] or 1
  return mapIdConfigs[czIdx].mapid
end

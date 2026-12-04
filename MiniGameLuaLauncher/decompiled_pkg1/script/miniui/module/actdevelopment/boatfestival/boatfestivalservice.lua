local BoatFestivalService = Class("BoatFestivalService", ClassList.ActivityBaseService)
local instance

function BoatFestivalService:GetInst()
  if instance == nil then
    instance = ClassList.BoatFestivalService.instance()
  end
  return instance
end

function BoatFestivalService:getRequireUrl(act, param, disable_param_key)
  return self.super:getRequireUrl(act, param, disable_param_key)
end

function BoatFestivalService:ReqMissionLuaConfig(call_back)
  self.super:ReqMissionLuaConfig(call_back)
end

function BoatFestivalService:ReqBoatFestivalShareCode(param, callback)
  local param = param or {}
  param.mission_type = "boat_festival"
  local url = GetInst("BoatFestivalService"):getRequireUrl("share_request_code", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    local rec = safe_string2table(retstr)
    if rec then
      if rec.ret == 0 then
        if callback then
          callback(rec.msg)
        end
      else
        ShowGameTips(rec.msg)
      end
    else
      print("ReqBoatFestivalShareCode rec is nil")
    end
  end, nil, nil, true)
end

function BoatFestivalService:ExchangeBoatFestivalShareCode(param, callback)
  local param = param or {}
  param.mission_type = "boat_festival"
  local url = GetInst("BoatFestivalService"):getRequireUrl("share_code_exchange", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    local rec = safe_string2table(retstr)
    if rec then
      if callback then
        callback(rec)
      end
    else
      ShowLoadLoopFrame(false)
      print("ExchangeBoatFestivalShareCode rec is nil")
    end
  end, nil, nil, true)
end

function BoatFestivalService:ReqRankingData(param, callback)
  local param = param or {}
  local url = GetInst("BoatFestivalService"):getRequireUrl("boat_festival_rank_top", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    ShowLoadLoopFrame(false)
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
      print("ReqRankTop rec is nil")
    end
  end, nil, nil, true)
end

function BoatFestivalService:ReqUpdateRank(param)
  local param = param or {}
  local url = GetInst("BoatFestivalService"):getRequireUrl("boat_festival_rank_update", param)
  ns_http.func.rpc_string_raw_ex(url, nil, nil, nil, true)
end

function BoatFestivalService:ReqShopData(param, callback)
  local param = param or {}
  param.mission_type = "boat_festival"
  local url = GetInst("BoatFestivalService"):getRequireUrl("share_exchange_status", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    print("BoatFestivalService  ReqShopData ", retstr)
    if callback then
      local ret = safe_string2table(retstr)
      callback(ret)
    end
  end, nil, nil, true)
end

function BoatFestivalService:ReqExchange(param, callback)
  local param = param or {}
  param.mission_type = "boat_festival"
  local url = GetInst("BoatFestivalService"):getRequireUrl("share_mission_exchange", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    print("BoatFestivalService  share_mission_exchange ", retstr)
    if callback then
      local ret = safe_string2table(retstr)
      callback(ret)
    end
  end, nil, nil, true)
end

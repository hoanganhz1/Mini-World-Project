local ActivityAnniversaryService = Class("ActivityAnniversaryService")
local instance

function ActivityAnniversaryService:GetInst()
  if instance == nil then
    instance = ClassList.ActivityAnniversaryService.instance()
  end
  return instance
end

function ActivityAnniversaryService:getRequireUrl(act, param, disable_param_key)
  local web = mapservice.getserver() .. "/miniw/mission"
  local url = string.format("%s?act=%s", web, act or "")
  local uin_ = AccountManager:getUin() or get_default_uin()
  local createTime_ = CSMgr:getAccountCreateTime()
  local ver_ = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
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
  param = param or {}
  if param then
    for key, value in pairs(param) do
      url = url .. "&" .. key .. "=" .. ns_http.func.url_encode(value)
    end
  end
  url = url .. "&" .. http_getS1(true)
  print("[ActivityAnniversaryService:getRequireUrl] url:", url)
  return url
end

function ActivityAnniversaryService:ReqMissionLuaConfig(call_back)
  local file_name_, download_ = getLuaConfigFileInfo("mission")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.mission, call_back, "cdn")
end

function ActivityAnniversaryService:ReqBirthdayInfo(param, callback)
  param = param or {}
  param.mission_type = "mini_party"
  local url = GetInst("ActivityAnniversaryService"):getRequireUrl("share_mission_status", param)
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
      ShowLoadLoopFrame(false)
      print("ReqBirthdayInfo rec is nil")
    end
  end, nil, nil, true)
end

function ActivityAnniversaryService:ReqBirthdayMakeCake(callback)
  param = param or {}
  param.mission_type = "mini_party"
  param.value = 1
  local url = GetInst("ActivityAnniversaryService"):getRequireUrl("make_mini_cake", param)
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
      ShowLoadLoopFrame(false)
      print("ReqActivityInfo rec is nil")
    end
  end, nil, nil, true)
end

function ActivityAnniversaryService:ReqBirthdayUpLoadGetItem(itemId, callback)
  local param = param or {}
  param.mission_type = "mini_party"
  param.event = 30
  param.value = itemId
  local url = GetInst("ActivityAnniversaryService"):getRequireUrl("share_mission_event", param)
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
      ShowLoadLoopFrame(false)
      print("ReqActivityInfo rec is nil")
    end
  end, nil, nil, true)
end

function ActivityAnniversaryService:ReqVoidInvadeData(pointsNum, callback)
  local param = param or {}
  param.mission_type = "void_invade"
  param.event = 32
  param.value = pointsNum
  local url = GetInst("ActivityAnniversaryService"):getRequireUrl("share_mission_event", param)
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
      ShowLoadLoopFrame(false)
      print("ReqActivityInfo rec is nil")
    end
  end, nil, nil, true)
end

function ActivityAnniversaryService:ReqBuildGreatWallInfo(param, callback)
  param = param or {}
  param.mission_type = "build_greatwall"
  local url = GetInst("ActivityAnniversaryService"):getRequireUrl("share_mission_status", param)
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
      ShowLoadLoopFrame(false)
      print("ReqBuildGreatWallInfo rec is nil")
    end
  end, nil, nil, true)
end

function ActivityAnniversaryService:ReqBuildGreatWallUpLoadGetItem(param, callback)
  param = param or {}
  param.mission_type = "build_greatwall"
  local url = GetInst("ActivityAnniversaryService"):getRequireUrl("share_mission_event", param)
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
      ShowLoadLoopFrame(false)
      print("ReqBuildGreatWallUpLoadGetItem rec is nil")
    end
  end, nil, nil, true)
end

function ActivityAnniversaryService:ReqGetGreatWallAward(index, callback)
  param = param or {}
  param.mission_type = "build_greatwall"
  param.taskId = index
  local url = GetInst("ActivityAnniversaryService"):getRequireUrl("share_mission_getaward", param)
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
      ShowLoadLoopFrame(false)
      print("ReqGetGreatWallAward rec is nil")
    end
  end, nil, nil, true)
end

function ActivityAnniversaryService:ReqPartyBoxStatus(callback, param)
  param = param or {}
  param.mission_type = "anniversary_roll"
  local url = self:getRequireUrl("share_roll_status", param)
  ns_http.func.rpc(url, callback, nil, nil, nil, true)
end

function ActivityAnniversaryService:ReqPartyBoxGetAward(callback, param)
  param = param or {}
  param.mission_type = "anniversary_roll"
  local url = self:getRequireUrl("share_roll", param)
  ns_http.func.rpc(url, callback, nil, nil, nil, true)
end

function ActivityAnniversaryService:ReqJoinGuardTeam(callback, param)
  param = param or {}
  param.mission_type = "create_convoy"
  local url = self:getRequireUrl("join_convoy", param)
  ns_http.func.rpc(url, callback, nil, nil, nil, true)
end

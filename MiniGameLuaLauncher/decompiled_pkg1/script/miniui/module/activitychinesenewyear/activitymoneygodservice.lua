local ActivityMoneyGodService = Class("ActivityMoneyGodService")
local instance

function ActivityMoneyGodService:GetInst()
  if instance == nil then
    instance = ClassList.ActivityMoneyGodService.instance()
  end
  return instance
end

function ActivityMoneyGodService:getRequireUrl(act, param, disable_param_key)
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
    lang = lang_,
    timezone = GameZoneCsv:getTimeZone(cnty_)
  }
  for k, v in pairs(default_param) do
    if not disable_param_key or not disable_param_key[k] then
      url = url .. "&" .. k .. "=" .. v
    end
  end
  param = param or {}
  param.mission_type = "wealth_god"
  if param then
    for key, value in pairs(param) do
      url = url .. "&" .. key .. "=" .. ns_http.func.url_encode(value)
    end
  end
  url = url .. "&" .. http_getS1(true)
  print("[ActivityMoneyGodService:getRequireUrl] url:", url)
  return url
end

function ActivityMoneyGodService:ReqMissionLuaConfig(call_back)
  local file_name_, download_ = getLuaConfigFileInfo("mission")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.mission, call_back, "cdn")
end

function ActivityMoneyGodService:ReqActivityInfo(param, callback)
  local url = GetInst("ActivityMoneyGodService"):getRequireUrl("share_mission_status", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    local rec = safe_string2table(retstr)
    if rec then
      if rec.ret == 0 then
        if rec.msg.status == -1 then
          ShowGameTipsWithoutFilter(GetS(102025))
        else
          if callback then
            callback(rec.msg)
          else
          end
        end
      end
    else
      ShowLoadLoopFrame(false)
      ShowGameTipsWithoutFilter("ReqActivityInfo rec is nil")
    end
  end, nil, nil, true)
end

function ActivityMoneyGodService:ReqOpenSubscribe(param, callback)
  param = param or {}
  param.mission_type = "wealth_god"
  param.event = 27
  param.value = 1
  param.god_type = "red_envelope"
  local url = GetInst("ActivityMoneyGodService"):getRequireUrl("share_mission_event", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    local rec = safe_string2table(retstr)
    if rec then
      if rec.ret == 0 then
        if rec.msg.status == -1 then
          ShowGameTipsWithoutFilter(GetS(102025))
        else
          do
            local msg = GetInst("ActivityMoneyGodManager"):updateActivityMsgValue("status", rec.msg.status)
            local ctrl = GetInst("MiniUIManager"):GetCtrl("main_khbycs")
            if ctrl then
              ctrl:RefreshView(msg, true)
            end
            if callback then
              callback(rec)
            else
            end
          end
        end
      end
    else
      ShowGameTipsWithoutFilter("ReqOpenSubscribe rec is nil")
    end
  end, nil, nil, true)
end

function ActivityMoneyGodService:ReqGetRedpacket(param, callback)
  param = param or {}
  param.mission_type = "wealth_god"
  param.taskId = 1
  param.god_type = "red_envelope"
  local url = GetInst("ActivityMoneyGodService"):getRequireUrl("share_mission_getaward", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    local rec = safe_string2table(retstr)
    if rec then
      if rec.ret == 0 then
        GetInst("ActivityMoneyGodManager"):updateActivityMsgValue("status", rec.msg.status)
        do
          local msg = GetInst("ActivityMoneyGodManager"):updateActivityMsgValue("exchange_num", rec.msg.exchange_num)
          local ctrl = GetInst("MiniUIManager"):GetCtrl("main_khbycs")
          if ctrl then
            ctrl:RefreshView(msg, true)
          end
          if callback then
            callback(rec.msg)
          else
          end
        end
      end
    else
      ShowGameTipsWithoutFilter("ReqGetRedpacket rec is nil")
    end
  end, nil, nil, true)
end

function ActivityMoneyGodService:ReqNotifGetCond(param, callback)
  local msg = GetInst("ActivityMoneyGodManager"):getActivityMsg()
  if msg.status == 3 then
    return
  end
  param = param or {}
  param.mission_type = "wealth_god"
  param.event = 27
  param.value = 1
  param.god_type = "pool_qu"
  local url = GetInst("ActivityMoneyGodService"):getRequireUrl("share_mission_event", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    local rec = safe_string2table(retstr)
    if rec then
      if rec.msg.status == -1 then
        ShowGameTipsWithoutFilter(GetS(102025))
      elseif rec.ret == 0 then
        do
          local msg = GetInst("ActivityMoneyGodManager"):updateActivityMsgValue("status", rec.msg.status)
          local ctrl = GetInst("MiniUIManager"):GetCtrl("main_khbycs")
          if ctrl then
            ctrl:RefreshView(msg, true)
          end
          if callback then
            callback(rec.msg)
          else
          end
        end
      end
    else
      ShowGameTipsWithoutFilter("ReqNotifGetCond rec is nil")
    end
  end, nil, nil, true)
end

function ActivityMoneyGodService:ReqNotifGetAward(order, callback)
  param = param or {}
  param.mission_type = "wealth_god"
  param.taskId = 1
  param.god_type = "help"
  param.order = order
  local url = GetInst("ActivityMoneyGodService"):getRequireUrl("share_mission_getaward", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    local rec = safe_string2table(retstr)
    if rec then
      if rec.ret == 0 then
        GetInst("ActivityMoneyGodManager"):updateActivityMsgValue("exchange_num", rec.msg.exchange_num)
        GetInst("ActivityMoneyGodManager"):updateActivityMsgValue("status", rec.msg.status)
        do
          local msg = GetInst("ActivityMoneyGodManager"):updateActivityMsgValue("awards", rec.msg.awards)
          local ctrl = GetInst("MiniUIManager"):GetCtrl("main_khbycs")
          if ctrl then
            ctrl:RefreshView(msg, true)
          end
          if callback then
            callback(msg)
          else
          end
        end
      end
    else
      ShowGameTipsWithoutFilter("ReqNotifGetAward rec is nil")
    end
  end, nil, nil, true)
end

function ActivityMoneyGodService:ReqAddPower(code, callback)
  if code == nil or code == "" then
    ShowGameTipsWithoutFilter("\229\138\169\229\138\155\231\160\129\228\184\186\231\169\186")
    return
  end
  param = param or {}
  param.mission_type = "wealth_god"
  param.event = 27
  param.value = 1
  param.god_type = "help"
  param.wealth_god_code = code
  local url = GetInst("ActivityMoneyGodService"):getRequireUrl("share_mission_event", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    local rec = safe_string2table(retstr)
    if rec then
      if rec.ret == 0 then
        do
          local msg = GetInst("ActivityMoneyGodManager"):updateActivityMsgValue("status", rec.msg.status)
          local ctrl = GetInst("MiniUIManager"):GetCtrl("main_khbycs")
          if ctrl then
            ctrl:RefreshView(msg, true)
          end
          if callback then
            callback(rec.msg)
          else
          end
        end
      end
    else
      ShowGameTipsWithoutFilter("ReqAddPower rec is nil")
    end
  end, nil, nil, true)
end

function ActivityMoneyGodService:ReqCarveUpAward(param, callback)
  param = param or {}
  param.mission_type = "wealth_god"
  param.taskId = 1
  param.god_type = "pool_qu"
  local url = GetInst("ActivityMoneyGodService"):getRequireUrl("share_mission_getaward", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    local rec = safe_string2table(retstr)
    if rec then
      if rec.ret == 0 then
        GetInst("ActivityMoneyGodManager"):updateActivityMsgValue("awards", rec.msg.awards)
        GetInst("ActivityMoneyGodManager"):updateActivityMsgValue("exchange_num", rec.msg.exchange_num)
        GetInst("ActivityMoneyGodManager"):updateActivityMsgValue("wealth_god_code", rec.msg.wealth_god_code)
        local msg = GetInst("ActivityMoneyGodManager"):updateActivityMsgValue("status", rec.msg.status)
        local ctrl = GetInst("MiniUIManager"):GetCtrl("main_khbycs")
        if ctrl then
          ctrl:RefreshView(msg, true)
        end
        if callback then
          callback(msg)
        end
      elseif callback then
        callback(nil)
      end
    else
      if callback then
        callback(nil)
      end
      ShowGameTipsWithoutFilter("ReqCarveUpAward rec is nil")
    end
  end, nil, nil, true)
end

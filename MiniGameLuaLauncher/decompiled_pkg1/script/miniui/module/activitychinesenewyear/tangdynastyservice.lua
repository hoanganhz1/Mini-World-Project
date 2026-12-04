local TangDynastyService = Class("TangDynastyService")
local instance

function TangDynastyService:GetInst()
  if instance == nil then
    instance = ClassList.TangDynastyService.instance()
  end
  return instance
end

function TangDynastyService:getRequireUrl(act, param, disable_param_key)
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
  if param then
    for key, value in pairs(param) do
      url = url .. "&" .. key .. "=" .. ns_http.func.url_encode(value)
    end
  end
  url = url .. "&" .. http_getS1(true)
  print("[TangDynastyService:getRequireUrl] url:", url)
  return url
end

function TangDynastyService:ReqMissionLuaConfig(call_back)
  local file_name_, download_ = getLuaConfigFileInfo("mission")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.mission, call_back, "cdn")
end

function TangDynastyService:GetMusicTaskStatus(callback)
  local url = GetInst("UserTaskService"):getRequireUrl("concert_status")
  ns_http.func.rpc_string_raw_ex(url, callback, nil, nil, true)
end

function TangDynastyService:OpenUI(uiname, param)
  local function openfunc(param)
  end
  
  if uiname == "main_Carnival_01" then
    function openfunc(param)
      standReportEvent("9806", "WATER_CARNIVAL", "", "view", {
        standby1 = GetInst("TangDynastyDataManager"):GetItemNum()
      })
      GetInst("MiniUIManager"):OpenUI("main_Carnival_01", "miniui/miniworld/activity_Water_Carnival", "main_mlbxtrAutoGen", param)
    end
  end
  ShowLoadLoopFrame(true, "TangDynastyService:OpenUI")
  GetInst("chinesenewyearMgr"):reqMission(1, 3, nil, function(retstr)
    print("self:TangDynastyService mission status ", retstr)
    ShowLoadLoopFrame(false)
    threadpool:work(function()
      local dataMgr = GetInst("TangDynastyDataManager")
      local ret = safe_string2table(retstr)
      if ret and ret.ret and ret.ret == 0 then
        dataMgr.itemNum = ret.msg.exchange_num
        dataMgr:UpdateTangPeopleTask(ret.msg)
        openfunc(param)
        self.uin = AccountManager:getUin()
        self.lastUpdateTime = getServerTime()
      end
      return
    end)
  end)
end

function TangDynastyService:UpdateTaskStatus(callback)
  GetInst("chinesenewyearMgr"):reqMission(1, 3, nil, function(retstr)
    local ret = safe_string2table(retstr)
    print("TangDynastyService:UpdateTaskStatus ", ret)
    if not ret then
      return
    end
    if ret and ret.ret ~= 0 then
      return
    end
    local dataMgr = GetInst("TangDynastyDataManager")
    dataMgr:UpdateTangPeopleTask(ret.msg)
    if callback then
      callback()
    end
  end)
end

function TangDynastyService:ReqCodeStatus(callback, param)
  local url = self:getRequireUrl("share_request_code", param)
  ns_http.func.rpc_string_raw_ex(url, callback, nil, nil, true)
end

function TangDynastyService:ReqCodeExchange(callback, param)
  local url = self:getRequireUrl("share_code_exchange", param)
  ns_http.func.rpc_string_raw_ex(url, callback, nil, nil, true)
end

function TangDynastyService:ReqLanternStatus(callback, param)
  param = param or {}
  param.mission_type = "lantern_festival"
  local url = self:getRequireUrl("share_mission_status", param)
  ns_http.func.rpc(url, callback, nil, nil, nil, true)
end

function TangDynastyService:ReqLanternEvent(callback, param)
  param = param or {}
  param.mission_type = "lantern_festival"
  local url = self:getRequireUrl("share_mission_event", param)
  ns_http.func.rpc(url, callback, nil, nil, nil, true)
end

function TangDynastyService:ReqLanternGetAward(callback, param)
  param = param or {}
  param.mission_type = "lantern_festival"
  local url = self:getRequireUrl("share_mission_getaward", param)
  ns_http.func.rpc(url, callback, nil, nil, nil, true)
end

function TangDynastyService:ReqTreasureBoxStatus(callback, param)
  param = param or {}
  param.mission_type = "year_roll"
  local url = self:getRequireUrl("share_roll_status", param)
  ns_http.func.rpc(url, callback, nil, nil, nil, true)
end

function TangDynastyService:ReqTreasureBoxGetAward(callback, param)
  param = param or {}
  param.mission_type = "year_roll"
  local url = self:getRequireUrl("share_roll", param)
  ns_http.func.rpc(url, callback, nil, nil, nil, true)
end

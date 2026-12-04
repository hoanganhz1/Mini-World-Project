local UserTaskService = Class("UserTaskService")
local instance

function UserTaskService:GetInst()
  if instance == nil then
    instance = ClassList.UserTaskService.instance()
  end
  return instance
end

function UserTaskService:Init()
  self.mRequestActList = {
    mission = "hw_mission",
    mission_status = "hw_mission_status",
    mission_event = "hw_mission_event",
    mission_finish = "hw_mission_finish",
    twoback_getaward = "hw_twoback_getaward",
    twoback_task_event = "hw_twoback_task_event",
    twoback_get_task_status = "hw_twoback_get_task_status"
  }
  self.mNewRequestActList = {
    novice_task_status = "hw_novice_task_status",
    novice_task_accept = "hw_novice_task_accept",
    novice_task_event = "hw_novice_task_event",
    novice_task_getaward = "hw_novice_task_getaward",
    novice_task_getaward_total = "hw_novice_task_getaward_total",
    novice_task_getaward_expire = "hw_novice_task_getaward_expire",
    novice_task_getaward_final = "hw_novice_task_getaward_final"
  }
end

function UserTaskService:getRequireUrl(act, param, disable_param_key)
  local web = mapservice.getserver() .. "/miniw/mission"
  local url = string.format("%s?act=%s", web, act or "")
  local s2, s2t, s2tpure = get_login_sign()
  local uin_ = AccountManager:getUin() or get_default_uin()
  local createTime_ = CSMgr:getAccountCreateTime()
  local now_ = os.time()
  local md5_ = gFunc_getmd5(now_ .. s2 .. uin_)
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
  print("[UserTask:getRequireUrl] url:", url)
  return url
end

function UserTaskService:ReqMissionLuaConfig(param, call_back)
  local act = self:getRequestAct("mission") or "mission"
  local langIdx = get_game_lang()
  local taskName = act
  if CheckIsLoadLocalConfig(langIdx) then
    taskName = act .. "_" .. get_game_lang()
  end
  local file_name_, download_ = getLuaConfigFileInfo(taskName)
  local requestId = gen_gid()
  TechRecordUtils.RecordReq("9999", ETechRecordType.Query_Mission_List, {}, {request_id = requestId})
  DebugMissionLog("\229\155\158\230\181\129-ReqMissionLuaConfig \232\175\183\230\177\130\228\187\187\229\138\161\233\133\141\231\189\174\232\161\168 taskName=", taskName, file_name_, download_, gDebugTraceback())
  local user_data = {request_id = requestId}
  local status = xpcall(function()
    ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s[taskName], call_back, "cdn", user_data)
  end, function(s)
    SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeMission", MNSandbox.SandboxContext())
  end)
  print("mission status: ", status)
end

function UserTaskService:ReqMissionStatus(param, call_back, user_data, notuse_cache)
  if g_HttpMergeData.hw_mission_status and g_HttpMergeData.hw_mission_status.data and not notuse_cache then
    DebugMissionLog("ReqMissionStatus \228\187\187\229\138\161\231\138\182\230\128\129\229\136\151\232\161\168-\232\191\148\229\155\158\231\188\147\229\173\152 hw_mission_status")
    call_back(g_HttpMergeData.hw_mission_status.data, user_data)
  else
    local act = self:getRequestAct("mission_status") or "hw_mission_status"
    local url = self:getRequireUrl(act, param or {})
    
    local function cb(ret, userdata)
      if not g_HttpMergeData.hw_mission_status then
        g_HttpMergeData.hw_mission_status = {}
      end
      g_HttpMergeData.hw_mission_status.data = ret
      g_HttpMergeData.hw_mission_status.time = os.time()
      DebugMissionLog("ReqMissionStatus \228\187\187\229\138\161\231\138\182\230\128\129\229\136\151\232\161\168-\232\191\148\229\155\158\232\175\183\230\177\130")
      call_back(ret, userdata)
    end
    
    DebugMissionLog("ReqMissionStatus \228\187\187\229\138\161\231\138\182\230\128\129\229\136\151\232\161\168-\232\175\183\230\177\130 url=", url)
    ns_http.func.rpc_string_raw_ex(url, cb, user_data, nil, true)
  end
end

function UserTaskService:ReqNationalDayMissionStatus(param, call_back, user_data, notuse_cache)
  if g_HttpMergeData.nationalday_get_task_status and g_HttpMergeData.nationalday_get_task_status.data and not notuse_cache then
    call_back(g_HttpMergeData.nationalday_get_task_status.data, user_data)
  else
    local function cb(ret, userdata)
      if not g_HttpMergeData.nationalday_get_task_status then
        g_HttpMergeData.nationalday_get_task_status = {}
      end
      g_HttpMergeData.nationalday_get_task_status.data = ret
      g_HttpMergeData.nationalday_get_task_status.time = os.time()
      call_back(ret, userdata)
    end
    
    local url = self:getRequireUrl("nationalday_get_task_status", param or {})
    ns_http.func.rpc_string_raw_ex(url, cb, user_data, nil, true)
  end
end

function UserTaskService:ReqMissionEvent(param, call_back, user_data)
  local act = self:getRequestAct("mission_event") or "hw_mission_event"
  local url = self:getRequireUrl(act, param or {}, {createTime = "disable"})
  DebugMissionLog("ReqMissionEvent \232\175\183\230\177\130\228\187\187\229\138\161\228\186\139\228\187\182\228\184\138\230\138\165 url=", url)
  ns_http.func.rpc_string_raw_ex(url, call_back, user_data, nil, true)
end

function UserTaskService:ReqNationalMissionEvent(param, call_back, user_data)
  local url = self:getRequireUrl("nationalday_task_event", param or {}, {createTime = "disable"})
  ns_http.func.rpc_string_raw_ex(url, call_back, user_data, nil, true)
end

function UserTaskService:ReqMissionFinish(param, call_back, user_data)
  local act = self:getRequestAct("mission_finish") or "hw_mission_finish"
  local url = self:getRequireUrl(act, param or {}, {createTime = "disable"})
  DebugMissionLog("-ReqMissionFinish \232\175\183\230\177\130\233\162\134\229\143\150\229\165\150\229\138\177\231\137\169\229\147\129 url=", url)
  ns_http.func.rpc_string_raw_ex(url, call_back, user_data, nil, true)
end

function UserTaskService:ReqNationalDayMissionFinish(param, call_back, user_data)
  local url = self:getRequireUrl("nationalday_getaward", param or {}, {createTime = "disable"})
  ns_http.func.rpc_string_raw_ex(url, call_back, user_data, nil, true)
end

function UserTaskService:ReqNationalDayExchangeGift(param, call_back, user_data)
  local url = self:getRequireUrl("nationalday_exchange_award", param or {}, {createTime = "disable"})
  ns_http.func.rpc_string_raw_ex(url, call_back, user_data, nil, true)
end

function UserTaskService:ReqOutmanUpload(param, call_back, user_data)
  local url = self:getRequireUrl("outman_upload", param or {}, {createTime = "disable"})
  ns_http.func.rpc_string_raw_ex(url, call_back, user_data, nil, true)
end

function UserTaskService:ReqRotateStatus(call_back, user_data)
  local url = self:getRequireUrl("rotate_status", nil, {})
  ns_http.func.rpc_string_raw_ex(url, call_back, user_data, nil, true)
end

function UserTaskService:ReqRotate(call_back, user_data)
  local param = {}
  if AccountManager:is_ever_recharge() then
    param.rich = 1
  end
  local url = self:getRequireUrl("rotate", param, {})
  ns_http.func.rpc_string_raw_ex(url, call_back, user_data, nil, true)
end

function UserTaskService:ReqNationalDayMissionEvent(param, call_back, user_data)
  local url = self:getRequireUrl("nationalday_task_event", param or {}, {createTime = "disable"})
  ns_http.func.rpc_string_raw_ex(url, call_back, user_data, nil, true)
end

function UserTaskService:ReqNewComeBackGetAward(param, call_back, user_data)
  local s1 = http_getS1()
  local act = self:getRequestAct("twoback_getaward") or "hw_twoback_getaward"
  local url = string.format("%sminiw/mission?act=%s&event=%s&target=%s&%s", g_http_root, act, param.event, param.target, s1)
  if param.flag_number then
    url = url .. "&flag_number=" .. param.flag_number
  end
  if param.taskId then
    url = url .. "&taskId=" .. param.taskId
  end
  DebugMissionLog("\229\155\158\230\181\129-ReqNewComeBackGetAward \232\175\183\230\177\130\233\162\134\229\143\150\229\155\158\230\181\129\228\187\187\229\138\161\229\165\150\229\138\177 hw_twoback_getaward url=", url)
  ns_http.func.rpc(url, call_back, nil, nil, true)
end

function UserTaskService:ReqNewComeBackEvent(param, call_back, user_data)
  local s1 = http_getS1()
  local act = self:getRequestAct("twoback_task_event") or "hw_twoback_task_event"
  local url = string.format("%sminiw/mission?act=%s&event=%s&%s", g_http_root, act, param.event, s1)
  if param.taskId then
    url = url .. "&taskId=" .. param.taskId
  end
  DebugMissionLog("\229\155\158\230\181\129-ReqNewComeBackEvent hw_twoback_task_event url=", url)
  ns_http.func.rpc(url, call_back, nil, nil, true)
end

function UserTaskService:ReqNewComeBackStatus(param, call_back, user_data, notuse_cache)
  if g_HttpMergeData.hw_twoback_get_task_status and g_HttpMergeData.hw_twoback_get_task_status.data and not notuse_cache then
    DebugMissionLog("\229\155\158\230\181\129-\231\138\182\230\128\129-\232\191\148\229\155\158\231\188\147\229\173\152 hw_twoback_get_task_status")
    if type(g_HttpMergeData.hw_twoback_get_task_status.data) == "string" then
      g_HttpMergeData.hw_twoback_get_task_status.data = safe_string2table(g_HttpMergeData.hw_twoback_get_task_status.data)
    end
    call_back(g_HttpMergeData.hw_twoback_get_task_status.data, user_data)
  else
    local s1 = http_getS1()
    local act = self:getRequestAct("twoback_get_task_status") or "hw_twoback_get_task_status"
    local url = string.format("%sminiw/mission?act=%s&%s", g_http_root, act, s1)
    
    local function cb(ret, userdata)
      if not g_HttpMergeData.hw_twoback_get_task_status then
        g_HttpMergeData.hw_twoback_get_task_status = {}
      end
      g_HttpMergeData.hw_twoback_get_task_status.data = ret
      g_HttpMergeData.hw_twoback_get_task_status.time = os.time()
      DebugMissionLog("\229\155\158\230\181\129-\231\138\182\230\128\129-\232\191\148\229\155\158\232\175\183\230\177\130")
      call_back(ret, userdata)
    end
    
    DebugMissionLog("\229\155\158\230\181\129-\231\138\182\230\128\129-\232\175\183\230\177\130 url=", url)
    ns_http.func.rpc(url, cb, user_data, nil, true)
  end
end

function UserTaskService:ReqNewNoviceTaskStatus(param, call_back, user_data)
  local act = self:getNewRequestAct("novice_task_status") or "hw_novice_task_status"
  local url = self:getNewRequireUrl(act, param or {})
  DebugMissionLog("\230\150\176\230\137\139\228\187\187\229\138\161-ReqNewNoviceTaskStatus \232\142\183\229\143\150v2\228\187\187\229\138\161\231\138\182\230\128\129\229\136\151\232\161\168 ", url)
  ns_http.func.rpc(url, call_back, user_data, nil, true, true)
end

function UserTaskService:ReqNewNoviceTaskEvent(param, call_back, user_data)
  local act = self:getNewRequestAct("novice_task_event") or "hw_novice_task_event"
  local url = self:getNewRequireUrl(act, param or {}, {createTime = "disable"})
  DebugMissionLog("\230\150\176\230\137\139\228\187\187\229\138\161-ReqNewNoviceTaskEvent \232\175\183\230\177\130v2\228\187\187\229\138\161\228\186\139\228\187\182\228\184\138\230\138\165 url=", url)
  ns_http.func.rpc(url, call_back, user_data, nil, true, true)
end

function UserTaskService:ReqNewNoviceTaskGetAward(param, call_back, user_data)
  local act = self:getNewRequestAct("novice_task_getaward") or "hw_novice_task_getaward"
  local url = self:getNewRequireUrl(act, param or {}, {createTime = "disable"})
  DebugMissionLog("\230\150\176\230\137\139\228\187\187\229\138\161-ReqNewNoviceTaskGetAward \232\175\183\230\177\130v2\233\162\134\229\143\150\229\165\150\229\138\177\231\137\169\229\147\129 url=", url)
  ns_http.func.rpc(url, call_back, user_data, nil, true, true)
end

function UserTaskService:ReqNewNoviceTaskGetTotalAward(param, call_back, user_data)
  local act = self:getNewRequestAct("novice_task_getaward_total") or "hw_novice_task_getaward_total"
  local url = self:getNewRequireUrl(act, param or {}, {createTime = "disable"})
  DebugMissionLog("\230\150\176\230\137\139\228\187\187\229\138\161-ReqNewNoviceTaskGetTotalAward \232\175\183\230\177\130v2\233\162\134\229\143\150\229\133\168\233\131\168\229\165\150\229\138\177\231\137\169\229\147\129 url=", url)
  ns_http.func.rpc(url, call_back, user_data, nil, true, true)
end

function UserTaskService:ReqNewNoviceTaskGetExpireAward(param, call_back, user_data)
  local act = self:getNewRequestAct("novice_task_getaward_expire") or "hw_novice_task_getaward_expire"
  local url = self:getNewRequireUrl(act, param or {}, {createTime = "disable"})
  DebugMissionLog("\230\150\176\230\137\139\228\187\187\229\138\161-ReqNewNoviceTaskGetExpireAward \232\175\183\230\177\130v2\233\162\134\229\143\150\229\164\177\230\149\136\229\165\150\229\138\177\231\137\169\229\147\129 url=", url)
  ns_http.func.rpc(url, call_back, user_data, nil, true, true)
end

function UserTaskService:ReqNewNoviceTaskGetFinalAward(param, call_back, user_data)
  local act = self:getNewRequestAct("novice_task_getaward_final") or "hw_novice_task_getaward_final"
  local url = self:getNewRequireUrl(act, param or {}, {createTime = "disable"})
  DebugMissionLog("\230\150\176\230\137\139\228\187\187\229\138\161-ReqNewNoviceTaskGetFinalAward \232\175\183\230\177\130v2\233\162\134\229\143\150\229\164\167\229\165\150 url=", url)
  ns_http.func.rpc(url, call_back, user_data, nil, true, true)
end

function UserTaskService:ReqAcceptNoviceTask(param, call_back)
  local act = self:getNewRequestAct("novice_task_accept") or "hw_novice_task_accept"
  local url = self:getNewRequireUrl(act, param or {})
  DebugMissionLog("\230\150\176\230\137\139\228\187\187\229\138\161-ReqAcceptNoviceTask \232\142\183\229\143\150v2\228\187\187\229\138\161\231\138\182\230\128\129\229\136\151\232\161\168 ", url)
  ns_http.func.rpc(url, call_back, user_data, nil, true, true)
end

function UserTaskService:getRequestAct(cmd)
  if not (self.mRequestActList and self.mRequestActList[cmd]) or "" == self.mRequestActList[cmd] then
    return cmd
  end
  return self.mRequestActList[cmd]
end

function UserTaskService:getNewRequestAct(cmd)
  if not (self.mNewRequestActList and self.mNewRequestActList[cmd]) or "" == self.mNewRequestActList[cmd] then
    return cmd
  end
  return self.mNewRequestActList[cmd]
end

function UserTaskService:getNewRequireUrl(act, param, disable_param_key)
  local web = ClientUrl:GetUrlString("HttpUserTask")
  local url = string.format("%sact=%s", web, act or "")
  local s2, s2t, s2tpure = get_login_sign()
  local uin_ = AccountManager:getUin() or get_default_uin()
  local createTime_ = AccountManager.get_account_create_time and AccountManager:get_account_create_time() or 0
  local now_ = os.time()
  local md5_ = gFunc_getmd5(now_ .. s2 .. uin_)
  local ver_ = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
  local apiid_ = GetClientInfo():getApiId() or "nil"
  local lang_ = get_game_lang() or "nil"
  local cnty_ = get_game_country() or "nil"
  local timezone_ = utils.timezone or "nil"
  local default_param = {
    uin = uin_,
    createTime = createTime_,
    country = cnty_,
    apiid = apiid_,
    ver = ver_,
    lang = lang_,
    timezone = timezone_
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
  print("[UserTask:getRequireUrl] url:", url)
  return url
end

function UserTaskService:getRequireUrl(act, param, disable_param_key)
  local web = mapservice.getserver() .. "/miniw/mission"
  local url = string.format("%s?act=%s", web, act or "")
  local s2, s2t, s2tpure = get_login_sign()
  local uin_ = AccountManager:getUin() or get_default_uin()
  local createTime_ = AccountManager.get_account_create_time and AccountManager:get_account_create_time() or 0
  local now_ = os.time()
  local md5_ = gFunc_getmd5(now_ .. s2 .. uin_)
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
  print("[UserTask:getRequireUrl] url:", url)
  return url
end

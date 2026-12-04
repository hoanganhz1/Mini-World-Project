local VipActDataManager = Class("VipActDataManager")
local instance

function VipActDataManager:GetInst()
  if instance == nil then
    instance = ClassList.VipActDataManager.instance()
  end
  return instance
end

function VipActDataManager:Init()
  SandboxLua.eventDispatcher:CreateEvent(nil, "ENTER_WORLD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "ENTER_WORLD", function(context)
    if AccountManager:getMultiPlayer() ~= 0 and (not IsInHomeLandMap or not IsInHomeLandMap()) then
      GetInst("VipActDataManager"):ReportMapEnter()
    end
    GetInst("MiniUIManager"):CloseUI("Party_mainAutoGen", true)
    GetInst("MiniUIManager"):CloseUI("Member_groupAutoGen", true)
    GetInst("MiniUIManager"):CloseUI("Integral_taskAutoGen", true)
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "MINIBEAN_CHANGE")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "MINIBEAN_CHANGE", function(context)
    local num = context:GetData_Number("num")
    if num < 0 then
      GetInst("VipActDataManager"):ReportCostBean(math.abs(num))
    end
  end)
end

function VipActDataManager:GetTimeStr(start_time, end_time)
  local _, _, y, m, d, h, min, s = string.find(start_time, "(%d+)-(%d+)-(%d+)%s*(%d+):(%d+):(%d+)")
  local _2, _2, y2, m2, d2, h2, min2, s2 = string.find(end_time, "(%d+)-(%d+)-(%d+)%s*(%d+):(%d+):(%d+)")
  local timeStr = string.format("%s.%s.%s~%s.%s", y, m, d, m2, d2)
  return timeStr
end

function VipActDataManager:GetTotalTime()
  return self:GetTimeStr(self.config_parse.startTime, self.config_parse.endTime)
end

function VipActDataManager:GetConfig()
  return self.config_parse
end

function VipActDataManager:InitMissionConfg(config_parse)
  if not config_parse or not config_parse[25] then
    return
  end
  self.config_parse = config_parse[25]
end

function VipActDataManager:GetPointAwardItem()
  if self.config_parse and self.config_parse.vip_theme and self.config_parse.vip_theme.prize then
    return self.config_parse.vip_theme.prize
  end
  return {}
end

function VipActDataManager:GetGroupDiscount()
  if self.config_parse and self.config_parse.vip_theme and self.config_parse.vip_theme.discount then
    return self.config_parse.vip_theme.discount
  end
  return {}
end

function VipActDataManager:GetPointUpgradePrice()
  if self.config_parse and self.config_parse.vip_theme and self.config_parse.vip_theme.upgrade_price then
    return self.config_parse.vip_theme.upgrade_price
  end
  return 0
end

function VipActDataManager:GetTaskListCfg()
  if self.config_parse and self.config_parse.taskList and self.config_parse.taskList[1] and self.config_parse.taskList[1].mission then
    return self.config_parse.taskList[1].mission
  end
  return {}
end

function VipActDataManager:GetTaskMaxTimes()
  if self.config_parse and self.config_parse.vip_theme and self.config_parse.vip_theme.task_max_times and self.config_parse.vip_theme.task_max_times[1] then
    return self.config_parse.vip_theme.task_max_times[1]
  end
  return {}
end

function VipActDataManager:IsOpen()
  local startTime = self.config_parse.vip_theme.startTime
  local endTime = self.config_parse.vip_theme.endTime
  local now_ = getServerNow()
  if startTime and endTime then
    local start_time_ = uu.get_time_stamp(startTime)
    local end_time_ = uu.get_time_stamp(endTime)
    if now_ >= start_time_ and now_ <= end_time_ then
      return true
    end
  end
  return false
end

function VipActDataManager:GetInfo()
  self.info = self.info or {}
  return self.info
end

function VipActDataManager:GetGroupInfo(callback)
  local url = g_http_root .. "/miniw/mission?"
  local act = "batchbuy_vip_get_data"
  local reqParams = {}
  local url = self:getRequireUrl(act, reqParams)
  
  local function reqCallBack(retStr)
    local ret = safe_string2table(retStr)
    print("batchbuy_vip_get_data ", ret)
    if ret and ret.ret then
      if ret.ret == 0 then
        self.info = ret.msg
        if callback then
          callback(ret.msg)
        end
      else
        ShowGameTipsWithoutFilter(GetS(ret.ret))
      end
    end
  end
  
  ns_http.func.rpc_string_raw_ex(url, reqCallBack, nil, nil, true)
end

function VipActDataManager:getNameStr(nickname)
  return ns_http.func.url_encode(nickname)
end

function VipActDataManager:GroupBuy(list, callback)
  local url = g_http_root .. "/miniw/mission?"
  local act = "vip_batchbuy_req"
  local list_uin = tostring(GetMyUin())
  local list_name = self:getNameStr(AccountManager:getNickName())
  for k, v in pairs(list) do
    list_uin = list_uin .. "_" .. v.uin
    list_name = list_name .. "_" .. self:getNameStr(v.nickname)
  end
  local reqParams = {uin_lst = list_uin, name_lst = list_name}
  local url = self:getRequireUrl(act, reqParams)
  
  local function reqCallBack(retStr)
    local ret = safe_string2table(retStr)
    print("vip_batchbuy_req ", ret)
    if ret and ret.ret then
      if ret.ret == 0 then
        self.info = ret.msg
        GetInst("MembersSysMgr"):ReqMembersData()
        if callback then
          callback(ret)
        end
      else
        self:HandleBuyMsg(ret)
      end
    end
  end
  
  ns_http.func.rpc_string_raw_ex(url, reqCallBack, nil, nil, true)
end

function VipActDataManager:SingleBuy(list, blessStr, callback)
  local url = g_http_root .. "/miniw/mission?"
  local act = "vip_friendbuy_req"
  local uinname = self:getNameStr(AccountManager:getNickName())
  local friend_uin, friendname
  for k, v in pairs(list) do
    friend_uin = v.uin
    friendname = self:getNameStr(v.nickname)
  end
  local reqParams = {
    uinname = uinname,
    friend_uin = friend_uin,
    friendname = friendname,
    bless = self:getNameStr(blessStr)
  }
  local url = self:getRequireUrl(act, reqParams)
  
  local function reqCallBack(retStr)
    local ret = safe_string2table(retStr)
    print("vip_friendbuy_req ", ret)
    if ret and ret.ret then
      if ret.ret == 0 then
        self.info = ret.msg
        GetInst("MembersSysMgr"):ReqMembersData()
        if callback then
          callback(ret)
        end
      else
        self:HandleBuyMsg(ret)
      end
    end
  end
  
  ns_http.func.rpc_string_raw_ex(url, reqCallBack, nil, nil, true)
end

function VipActDataManager:HandleBuyMsg(ret)
  if ret.ret == 70759 then
    ShowGameTipsWithoutFilter(GetS(171162))
  elseif ret.ret == 171307 then
    local errorCodeTbl = {
      [70758] = {},
      [171199] = {}
    }
    for uin, errorCode in pairs(ret.msg) do
      if errorCodeTbl[errorCode] then
        table.insert(errorCodeTbl[errorCode], uin)
      end
    end
    local errorStr = GetS(171307) .. ":\n"
    for errorCode, allUinTbl in pairs(errorCodeTbl) do
      for i, uin in ipairs(allUinTbl) do
        if i == #allUinTbl then
          errorStr = errorStr .. uin
          if errorCode == 70758 then
            errorStr = errorStr .. GetS(171305) .. "\n"
          elseif errorCode == 171199 then
            errorStr = errorStr .. GetS(171306) .. "\n"
          end
        else
          errorStr = errorStr .. uin .. ","
        end
      end
    end
    MessageBox(4, errorStr)
  else
    ShowGameTipsWithoutFilter(GetS(ret.ret))
  end
end

function VipActDataManager:PointUpgrade(callback)
  local url = g_http_root .. "/miniw/mission?"
  local act = "task_prize_upgrade"
  local reqParams = {}
  local url = self:getRequireUrl(act, reqParams)
  
  local function reqCallBack(retStr)
    local ret = safe_string2table(retStr)
    print("task_prize_upgrade ", ret)
    if ret and ret.ret then
      if ret.ret == 0 then
        self.info = ret.msg
        if callback then
          callback(ret.msg)
        end
      elseif ret.ret == ErrorCode.PRECHECK_MINICOIN_NOT_ENOUGH then
        ShowGameTipsWithoutFilter(GetS(171162))
      else
        ShowGameTipsWithoutFilter(GetS(ret.ret))
      end
    end
  end
  
  ns_http.func.rpc_string_raw_ex(url, reqCallBack, nil, nil, true)
end

function VipActDataManager:PointOneKeyGetAward(callback)
  local url = g_http_root .. "/miniw/mission?"
  local act = "task_prize_get_reward"
  local reqParams = {}
  local url = self:getRequireUrl(act, reqParams)
  
  local function reqCallBack(retStr)
    local ret = safe_string2table(retStr)
    print("task_prize_get_reward ", ret)
    if ret and ret.ret then
      if ret.ret == 0 then
        self.info = ret.msg
        if callback then
          callback(ret.msg)
        end
      else
        ShowGameTipsWithoutFilter(GetS(ret.ret))
      end
    end
  end
  
  ns_http.func.rpc_string_raw_ex(url, reqCallBack, nil, nil, true)
end

function VipActDataManager:PointMission(param, callback)
  local url = g_http_root .. "/miniw/mission?"
  local act = "share_mission_event"
  local reqParams = {}
  reqParams.mission_type = "vip_theme"
  reqParams.event = param.eventType
  reqParams.value = param.value
  local paramStr, md5 = http_getParamMD5(reqParams)
  local url = self:getRequireUrl(act, reqParams)
  
  local function reqCallBack(retStr)
    local ret = safe_string2table(retStr)
    print("share_mission_event ", ret)
    if ret and ret.ret then
      if ret.ret == 0 then
        self.info.task_data = ret.msg.tasks
        if callback then
          callback(ret)
        end
      else
        ShowGameTipsWithoutFilter(GetS(ret.ret))
      end
    end
  end
  
  ns_http.func.rpc_string_raw_ex(url, reqCallBack, nil, nil, true)
end

function VipActDataManager:CanReport(i)
  local info = self:GetInfo()
  info.task_data = info.task_data or {}
  info.task_data[i] = info.task_data[i] or {total = 0}
  if info and info.task_data and info.task_data[i] then
    local task_max_times = info.task_max_times or self:GetTaskMaxTimes()
    return info.task_data[i].total < task_max_times[i]
  end
end

function VipActDataManager:ReportShare(callback)
  if not self:IsOpen() then
    return
  end
  if not self:CanReport(2) then
    return
  end
  local eventType = self:GetTaskListCfg()[2].event
  local value = 1
  self:PointMission({eventType = eventType, value = value}, callback)
end

function VipActDataManager:ReportMapEnter()
  if not self:IsOpen() then
    return
  end
  if not self:CanReport(3) then
    return
  end
  local eventType = self:GetTaskListCfg()[3].event
  local value = 1
  self:PointMission({eventType = eventType, value = value})
end

function VipActDataManager:ReportCostBean(num)
  if not self:IsOpen() then
    return
  end
  if not self:CanReport(4) then
    return
  end
  local eventType = self:GetTaskListCfg()[4].event
  local value = num
  self:PointMission({eventType = eventType, value = value})
end

function VipActDataManager:getRequireUrl(act, param, disable_param_key)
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
  param = param or {}
  if param then
    for key, value in pairs(param) do
      url = url .. "&" .. key .. "=" .. ns_http.func.url_encode(value)
    end
  end
  url = url .. "&" .. http_getS1(true)
  print("[VipActDataManager:getRequireUrl] url:", url)
  return url
end

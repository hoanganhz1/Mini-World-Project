local RecruitDataService = Class("RecruitDataService")
local instance

function RecruitDataService:GetInst()
  if instance == nil then
    instance = ClassList.RecruitDataService.instance()
  end
  return instance
end

function RecruitDataService:Init()
  self.teamTagInfo = {}
  self.recruitList = {}
  if AccountManager and type(AccountManager.service) == "table" then
    AccountManager.service:listento("receive_recruit", self:handler(self, self.OnReceiveRecruitNotify))
  end
  self.teamTags = {}
  local cfg = GetInst("VisualCfgMgr"):GetCfg("ComPolicyTestABkeys")
  if cfg and cfg.ComPolicyTestABkeys and cfg.ComPolicyTestABkeys.teamTag then
    for key, value in pairs(cfg.ComPolicyTestABkeys.teamTag.teamTags) do
      self.teamTags[value.id] = value
    end
  end
  self.mapInfos = {}
  self.standbyParams = {}
  self.bolRecruit = false
  self.recruit_cd = 45
  self.recruit_id = ""
  self.recruitType = 1
  if cfg and cfg.ComPolicyTestABkeys and cfg.ComPolicyTestABkeys.teamRecruitCD then
    self.recruit_cd = tonumber(cfg.ComPolicyTestABkeys.teamRecruitCD.recruitCD)
  end
  self.recruitRecrod = {}
end

function RecruitDataService:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function RecruitDataService:OnReceiveRecruitNotify(msg)
  if not msg or type(msg) ~= "table" then
    return
  end
  local cmd = msg.cmd
  if cmd == "receive_recruit" then
    local base64_decode_jsonStr = ns_http.func.base64_decode(msg.uin_list)
    msg.uin_list = JSON:decode(base64_decode_jsonStr)
    base64_decode_jsonStr = ns_http.func.base64_decode(msg.tag_list)
    msg.tag_list = JSON:decode(base64_decode_jsonStr)
    local tag = {}
    for key, value in pairs(msg.tag_list) do
      table.insert(tag, self.teamTags[value].name)
    end
    msg.tag_list = tag
    msg.unRead = true
    table.insert(self.recruitList, msg)
    SandboxLua.eventDispatcher:Emit(nil, "RECEIVE_RECRUIT_MSG", MNSandbox.SandboxContext())
    SandboxLua.eventDispatcher:Emit(nil, "ON_MSG_RECIVE", MNSandbox.SandboxContext():SetData_String("data", JSON:encode({
      channle = "RECRUIT",
      targetUin = msg.uin,
      msg = msg
    })))
  end
end

function RecruitDataService:InsertRecruitInfo(data)
  local temp = copy_table(data)
  temp.unRead = true
  local tag = {}
  for key, value in pairs(temp.tag_list) do
    table.insert(tag, self.teamTags[value].name)
  end
  temp.tag_list = tag
  table.insert(self.recruitList, temp)
  SandboxLua.eventDispatcher:Emit(nil, "RECEIVE_RECRUIT_MSG", MNSandbox.SandboxContext())
  SandboxLua.eventDispatcher:Emit(nil, "ON_MSG_RECIVE", MNSandbox.SandboxContext():SetData_String("data", JSON:encode({
    channle = "RECRUIT",
    targetUin = temp.uin,
    msg = temp
  })))
end

function RecruitDataService:SetMapInfo(v)
  self.mapInfos = v
end

function RecruitDataService:GetMapInfo()
  return #self.mapInfos
end

function RecruitDataService:SetStandbyParams(v)
  self.standbyParams = v
end

function RecruitDataService:GetStandbyParams()
  return self.standbyParams
end

function RecruitDataService:GetTeamTagConfig()
  return self.teamTags
end

function RecruitDataService:GetRecruitList()
  return self.recruitList
end

function RecruitDataService:SetTeamTagInfo(v)
  self.teamTagInfo = copy_table(v)
end

function RecruitDataService:GetTeamTagInfo()
  return self.teamTagInfo
end

function RecruitDataService:SetBolRecruit(v)
  self.bolRecruit = v
end

function RecruitDataService:GetBolRecruit()
  return self.bolRecruit
end

function RecruitDataService:ResetRecruitId()
  if self.recruit_id ~= "" then
    self:ReportInvalidRecruit()
    self.recruit_id = ""
  end
end

function RecruitDataService:GetRecruitId()
  return self.recruit_id
end

function RecruitDataService:Getserver()
  if not self.serverurl then
    self.serverurl = g_http_root_map
  end
  return self.serverurl
end

function RecruitDataService:getUrl(act, typeVal, id)
  local web = self:Getserver() .. "/miniw/recux?"
  local reqParams = {
    act = act,
    type = typeVal,
    encrypt_ver = 3,
    id = id
  }
  if act == "get_recruit_list" or act == "report_invalid_recruit" then
    local ver = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
    reqParams.ver = ver
  end
  if act == "report_invalid_recruit" then
    reqParams.recruit_id = self.recruit_id
  end
  if param then
    for key, value in pairs(param) do
      reqParams[key] = urlEncode(value)
    end
  end
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = web .. paramStr .. "&md5=" .. md5
  return url
end

function RecruitDataService:ReqSendRecruitInfo(param, recruitType, frompage)
  local ok, jsonStr = pcall(JSON.encode, JSON, param)
  local hollowNigtStatus = GetInst("IceFieldHomePageInterface"):GetHollowNigtStatus()
  if hollowNigtStatus ~= nil then
    local code = hollowNigtStatus and 1 or 0
    param.xkzy_flag = code
  end
  self.recruitRecrod[param.map_id] = param
  self.recruitRecrod[param.map_id].recruitType = recruitType
  local postStr = JSON:encode({adaptexclude = param})
  local https_header = "Content-Type: application/json;charset:utf-8"
  local url = self:getUrl("send_recux_info", recruitType)
  local sceneid = "1003"
  self.recruitType = recruitType
  if recruitType == 1 then
    if frompage and frompage == "teamRecruit" then
      sceneid = "1005"
    else
      sceneid = "67"
    end
    standReportEvent(sceneid, "TEAM_RECRUIT_POPUP", "Release", "request", self:GetStandbyParams())
  else
    standReportEvent(sceneid, "ROOM_RECRUIT_POPUP", "Release", "request", self:GetStandbyParams())
  end
  
  local function rpcCallBack(retStr)
    ShowLoadLoopFrame2(false)
    local resp = safe_string2table(retStr)
    if "table" ~= type(resp) then
      TipsInDevEnv("rsp\230\160\188\229\188\143\233\148\153\232\175\175" .. tostring(retStr))
      return
    end
    if 0 ~= resp.code then
      TipsInDevEnv("rsp.code\228\184\141\228\184\1860 = " .. tostring(resp.code))
      local standbyParams = self:GetStandbyParams()
      standbyParams.standby4 = ret.msg
      if recruitType == 1 then
        standReportEvent(sceneid, "TEAM_RECRUIT_POPUP", "Release", "failed", standbyParams)
      else
        standReportEvent(sceneid, "ROOM_RECRUIT_POPUP", "Release", "failed", standbyParams)
      end
      return
    end
    if resp.data and resp.data.recruit_id then
      self.recruit_id = resp.data.recruit_id
    end
    if recruitType == 1 then
      standReportEvent(sceneid, "TEAM_RECRUIT_POPUP", "Release", "success", self:GetStandbyParams())
      local teamupSer = GetInst("TeamupService")
      local paramUpdate = {
        is_private = 0,
        teamTags = teamupSer:GetJsonTags()
      }
      
      local function callback()
        if GetInst("MiniUIManager"):IsShown("TeamupMain") then
          GetInst("MiniUIManager"):GetCtrl("TeamupMain"):UpdateTeamStatus(0)
        end
      end
      
      GetInst("TeamupPreSetService"):ReqTeamInfoUpdate(paramUpdate, callback)
    else
      standReportEvent(sceneid, "ROOM_RECRUIT_POPUP", "Release", "success", self:GetStandbyParams())
    end
    ShowGameTips(GetS(9315010), 3)
  end
  
  ShowLoadLoopFrame2(true, "RecruitDataService:ReqSendRecruitInfo")
  local curTime = getServerNow() or os.time()
  setkv("send_recruit", curTime)
  SandboxLua.eventDispatcher:Emit(nil, "SEND_RECUIRT_MSG", MNSandbox.SandboxContext():SetData_Number("Time", curTime))
  ns_http.func.rpc_do_http_post_custom_timeout(url, rpcCallBack, nil, postStr, https_header)
end

function RecruitDataService:ReqPlayerBolOnline(bolonlineType)
  local onlineType = 2
  if bolonlineType then
    onlineType = 1
  end
  local url = self:getUrl("report_player_event", onlineType)
  
  local function rpcCallBack(retStr)
  end
  
  ns_http.func.rpc(url, rpcCallBack, nil, nil, true, true)
end

function RecruitDataService:GetRecruitCD()
  return self.recruit_cd
end

function RecruitDataService:GetRandomRecommendMapInfo()
  local chooseIndex = 0
  local len = #self.mapInfos
  local mapInfo
  local teamupSer = GetInst("TeamupService")
  if 0 < len then
    while chooseIndex == 0 do
      local index = math.random(2, len)
      mapInfo = self.mapInfos[index]
      local isCloudServer = CheckSupportAllCloud_IsSupport(mapInfo.owid) or teamupSer:IsMatchTeamMap(mapInfo.owid)
      if isCloudServer then
        if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
          local matchData = teamupSer:GetMatchTeamupConfig(mapInfo.owid)
          if matchData and next(matchData) then
            local members = teamupSer:GetTeamupData().members
            local maxPlayerNum = matchData[#matchData].memberNum
            if maxPlayerNum >= #members then
              chooseIndex = index
            end
          else
            chooseIndex = index
          end
        else
          chooseIndex = index
        end
      end
    end
  end
  if 0 < chooseIndex then
    self.mapInfos[chooseIndex].isCloudServer = true
    return self.mapInfos[chooseIndex]
  else
    return {}
  end
end

function RecruitDataService:SendRandomMap()
  local mapInfo
  if self:GetMapInfo() > 0 then
    mapInfo = self:GetRandomRecommendMapInfo()
    mapInfo.type = "random"
    g_LuaEvent:dispatchEvent(ET.TEAMUP_CHOOSE_MAP, {mapInfo = mapInfo})
    mapInfo.type = nil
  else
    threadpool:work(function()
      local teamup_map_config = GetInst("TeamupService"):GetRecommendMapListSync()
      local mapids = deep_copy_table(teamup_map_config.recommend_map_list or {})
      local matchids = teamup_map_config.match_map_list or {}
      GetInst("TeamupService"):TeamupMapConfig(teamup_map_config)
      for k, v in pairs(matchids) do
        table.insert(mapids, 1, tonumber(k))
      end
      NewReqMapInfo(mapids, nil, function(mapInfos)
        mapInfos = mapInfos or {}
        self:SetMapInfo(mapInfos)
        mapInfo = self:GetRandomRecommendMapInfo()
        mapInfo.type = "random"
        g_LuaEvent:dispatchEvent(ET.TEAMUP_CHOOSE_MAP, {mapInfo = mapInfo})
        mapInfo.type = nil
      end)
    end)
  end
end

function RecruitDataService:ReqGetRecruitHallList(recruitType)
  local url = self:getUrl("get_recruit_list", recruitType)
  
  local function rpcCallBack(retStr)
    ShowLoadLoopFrame2(false)
    local resp = retStr
    if "table" ~= type(resp) then
      TipsInDevEnv("rsp\230\160\188\229\188\143\233\148\153\232\175\175" .. tostring(retStr))
      return
    end
    if 0 ~= resp.code then
      TipsInDevEnv("rsp.code\228\184\141\228\184\1860 = " .. tostring(resp.code))
      return
    end
    local list = {}
    for key, value in pairs(resp.data.list) do
      if value.recruitType ~= 1 then
        table.insert(list, value)
      end
    end
    resp.data.list = list
    g_LuaEvent:dispatchEvent(ET.RECRUIT_DATA_LIST, {
      listType = recruitType,
      list = resp.data.list
    })
  end
  
  ShowLoadLoopFrame2(true, "RecruitDataService:ReqGetRecruitHallList")
  ns_http.func.rpc(url, rpcCallBack, nil, nil, true, true)
end

function RecruitDataService:ReportInvalidRecruit(recruit_id, recruit_Type)
  if recruit_id ~= nil then
    self.recruit_id = recruit_id
  end
  if recruitType ~= nil then
    self.recruitType = recruit_Type
  end
  local url = self:getUrl("report_invalid_recruit", self.recruitType)
  
  local function rpcCallBack(retStr)
    local resp = retStr
    if "table" ~= type(resp) then
      TipsInDevEnv("rsp\230\160\188\229\188\143\233\148\153\232\175\175" .. tostring(retStr))
      return
    end
    if 0 ~= resp.code then
      TipsInDevEnv("rsp.code\228\184\141\228\184\1860 = " .. tostring(resp.code))
      return
    end
  end
  
  ns_http.func.rpc(url, rpcCallBack, nil, nil, true, true)
  self.recruit_id = ""
end

function RecruitDataService:ReportInvalidRecruitInfo(id, recruit_Type)
  local web = self:Getserver() .. "/miniw/recux?"
  local ver = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
  local reqParams = {
    act = "report_invalid_recruit",
    type = recruit_Type,
    encrypt_ver = 3,
    ver = ver,
    subID = id
  }
  if param then
    for key, value in pairs(param) do
      reqParams[key] = urlEncode(value)
    end
  end
  local paramStr, md5 = http_getParamMD5(reqParams)
  local url = web .. paramStr .. "&md5=" .. md5
  
  local function rpcCallBack(retStr)
    local resp = retStr
    if "table" ~= type(resp) then
      TipsInDevEnv("rsp\230\160\188\229\188\143\233\148\153\232\175\175" .. tostring(retStr))
      return
    end
    if 0 ~= resp.code then
      TipsInDevEnv("rsp.code\228\184\141\228\184\1860 = " .. tostring(resp.code))
      return
    end
  end
  
  ns_http.func.rpc(url, rpcCallBack, nil, nil, true, true)
  self.recruit_id = ""
end

function RecruitDataService:ReqChangeRecruit_HollowNightStatus(mapId, status)
  local ok, jsonStr = pcall(JSON.encode, JSON, param)
  local param = deep_copy_table(self.recruitRecrod[mapId])
  if not param then
    MiniLog("ReqChangeRecruit_HollowNightStatus err, no recruit record", mapId)
    return
  end
  local recruitType = param.recruitType
  local newParam = {}
  if param.room_id then
    newParam.id = param.room_id
  else
    newParam.id = param.team_id
  end
  newParam.xkzy_flag = status
  local postStr = JSON:encode({adaptexclude = newParam})
  local https_header = "Content-Type: application/json;charset:utf-8"
  local url = self:getUrl("recruit_info_changed", recruitType, newParam.id)
  
  local function rpcCallBack(retStr)
    ShowLoadLoopFrame2(false)
    local resp = safe_string2table(retStr)
    if "table" ~= type(resp) then
      TipsInDevEnv("rsp\230\160\188\229\188\143\233\148\153\232\175\175" .. tostring(retStr))
      return
    end
    if 0 ~= resp.code then
      TipsInDevEnv("rsp.code\228\184\141\228\184\1860 = " .. tostring(resp.code))
      return
    end
  end
  
  ns_http.func.rpc_do_http_post_custom_timeout(url, rpcCallBack, nil, postStr, https_header)
end

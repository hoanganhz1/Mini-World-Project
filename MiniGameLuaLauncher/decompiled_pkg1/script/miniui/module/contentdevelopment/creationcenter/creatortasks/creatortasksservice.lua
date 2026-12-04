local CreatorTasksService = ClassEx("CreatorTasksService")
local instance

function CreatorTasksService:GetInst()
  if instance == nil then
    instance = ClassList.CreatorTasksService.instance()
  end
  return instance
end

function CreatorTasksService:Init()
end

function CreatorTasksService:ReqTaskLibData(callback)
  if self.taskLib and next(self.taskLib) ~= nil and callback then
    callback(self.taskLib)
    return
  end
  self.taskLib = nil
  GetInst("VisualCfgMgr"):ReqCfg("CreatorTaskLib", function(code, ret)
    if code == 0 then
      self.taskLib = {}
      if ret.list then
        for _, value in ipairs(ret.list) do
          self.taskLib[value.id] = value
        end
      end
      if callback then
        callback(self.taskLib)
      end
    elseif callback then
      callback(nil)
    end
  end)
end

function CreatorTasksService:GetTaskLibData()
  return self.taskLib
end

function CreatorTasksService:ReqCreatorTaskInfo(callback)
  local function RespCb(retstr)
    if callback then
      local ret = safe_string2table(retstr)
      
      if ret and ret.ret == 0 and ret.msg then
        self.curTaskInfo = {}
        if ret.msg.tasks then
          for _, taskInfo in ipairs(ret.msg.tasks) do
            self.curTaskInfo[taskInfo.id] = taskInfo
          end
        end
        if callback then
          callback(ret.msg)
        end
      elseif callback then
        callback(nil)
      end
    end
  end
  
  local url = self:getTaskUrl("level_mission_status", {mission_type = "creator"})
  ns_http.func.rpc_string_raw_ex(url, RespCb, nil, nil, false)
end

function CreatorTasksService:RefreshTaskInfo()
  threadpool:work(function()
    local mCtrl = GetInst("MiniUIManager"):GetCtrl("CreationCenterMain")
    if mCtrl and mCtrl.view then
      local homeCtrl = mCtrl.view:GetPageCodeCtrl(TabIndexEnum.CREATIVE_SERVICES)
      if homeCtrl then
        homeCtrl:InitCreatorInfo()
      end
    end
  end)
end

function CreatorTasksService:SubmibTaskFinish(taskId, value, callback)
  local function ReqSumbit(curTaskInfo, taskLib)
    if curTaskInfo then
      local taskInfo = curTaskInfo[taskId]
      
      local taskData = taskLib[taskId]
      if taskInfo and taskData and taskData.isClientReport == 1 and taskInfo.status == 0 then
        local function RespCb(retstr)
          local ret = safe_string2table(retstr)
          
          if ret and ret.ret == 0 then
            self:RefreshTaskInfo()
            if callback then
              callback()
            end
          elseif callback then
            callback()
          end
        end
        
        local url = self:getTaskUrl("level_mission_event", {
          mission_type = "creator",
          event = taskInfo.event,
          value = value
        })
        ns_http.func.rpc_string_raw_ex(url, RespCb, nil, nil, false)
      end
    end
  end
  
  if self.taskLib then
    self:ReqCreatorTaskInfo(function()
      ReqSumbit(self.curTaskInfo, self.taskLib)
    end)
  else
    self:ReqTaskLibData(function()
      self:ReqCreatorTaskInfo(function()
        ReqSumbit(self.curTaskInfo, self.taskLib)
      end)
    end)
  end
end

function CreatorTasksService:ReqGetTaskAward(taskId, callback)
  if not taskId then
    return
  end
  
  local function RespCb(retstr)
    if callback then
      local ret = safe_string2table(retstr)
      if ret and ret.ret == 0 then
        self:RefreshTaskInfo()
        callback(true)
      else
        callback(false)
      end
    end
  end
  
  local url = self:getTaskUrl("level_mission_getaward", {mission_type = "creator", taskId = taskId})
  ns_http.func.rpc_string_raw_ex(url, RespCb, nil, nil, false)
end

function CreatorTasksService:ReqGetLevelAwardState(callback)
  self.lvlAdStData = nil
  
  local function RespCb(retstr)
    if callback then
      local ret = safe_string2table(retstr)
      if ret and ret.ret == 0 and ret.msg then
        self.lvlAdStData = ret.msg
        if callback then
          callback(ret.msg)
        end
      elseif callback then
        callback(nil)
      end
    end
  end
  
  local url = self:getTaskUrl("creator_level_mission_status", {mission_type = "creator"})
  ns_http.func.rpc_string_raw_ex(url, RespCb, nil, nil, false)
end

function CreatorTasksService:GetLevelAwardState()
  return self.lvlAdStData
end

function CreatorTasksService:ReqGetLevelAward(taskId, curLevel, callback)
  if not taskId then
    return
  end
  
  local function RespCb(retstr)
    if callback then
      local ret = safe_string2table(retstr)
      if ret and ret.ret == 0 then
        callback(true)
      else
        callback(false)
      end
    end
  end
  
  local url = self:getTaskUrl("level_mission_getaward", {
    mission_type = "creator",
    taskId = taskId,
    level = curLevel
  })
  ns_http.func.rpc_string_raw_ex(url, RespCb, nil, nil, false)
end

function CreatorTasksService:getTaskUrl(act, param, disable_param_key)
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
  return url
end

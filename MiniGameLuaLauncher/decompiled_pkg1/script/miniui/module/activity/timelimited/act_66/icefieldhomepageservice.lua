local IceFieldHomePageService = ClassEx("IceFieldHomePageService")
local n_CFG_CHANGE = 1000031
local instance

function IceFieldHomePageService:GetInst()
  if instance == nil then
    instance = ClassList.IceFieldHomePageService.instance()
  end
  return instance
end

function IceFieldHomePageService:Init()
end

function IceFieldHomePageService:getUrl(act, param)
  local url = mapservice.getserver() .. "/miniw/mission_activity?"
  
  local function urlEncode(s)
    s = string.gsub(s, "([^%w%.%- _])", function(c)
      return string.format("%%%02X", string.byte(c))
    end)
    return string.gsub(s, " ", "+")
  end
  
  local reqParams = {act = act, act_id = "ice_field"}
  if param then
    for key, value in pairs(param) do
      reqParams[key] = urlEncode(value)
    end
  end
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  return url
end

function IceFieldHomePageService:ReqUserInfo(callback)
  local function RespCb(retstr)
    local ret = safe_string2table(retstr)
    
    if ret and ret.ret == 0 and ret.data then
      GetInst("IceFieldHomePageData"):SetUserDatas(ret.data)
      GetInst("IceFieldHomePageInterface"):SortByTaskStatus()
      if callback then
        callback(ret.data)
      end
    else
      ShowGameTipsWithoutFilter(ret.data)
    end
  end
  
  local url = self:getUrl("ice_field_get_data")
  ns_http.func.rpc_string_raw_ex(url, RespCb)
end

function IceFieldHomePageService:ReqReportTask(event_id, value, fcallback)
  local function RespCb(retstr)
    local ret = safe_string2table(retstr)
    
    if ret and ret.ret == 0 and ret.data then
      GetInst("IceFieldHomePageData"):SetUserDatas(ret.data)
      if fcallback then
        fcallback(ret.data)
      end
      if GetInst("MiniUIManager"):GetCtrl("IceFieldHomePage") then
        GetInst("MiniUIManager"):GetCtrl("IceFieldHomePage"):RefreshView()
      else
      end
    end
  end
  
  local iceFieldMgr = GetInst("IceFieldHomePageInterface")
  
  local function CheckActOutOfDate(callback)
    if iceFieldMgr.activityCfgs then
      local flag = iceFieldMgr:ActivityTimeIsEnd()
      if callback then
        callback(flag == 0)
      end
    else
      GetInst("ActivityMgr"):ReqActCfgById(iceFieldMgr.actId, function(code, ret)
        if code == 0 and ret then
          iceFieldMgr.activityCfgs = ret
          local flag = iceFieldMgr:ActivityTimeIsEnd()
          if callback then
            callback(flag == 0)
          end
        end
      end)
    end
  end
  
  local function CheckTaskStateAndReport()
    if iceFieldMgr.activityCfgs and iceFieldMgr.activityCfgs.cfg and iceFieldMgr.activityCfgs.cfg.task then
      for i, taskCfg in pairs(iceFieldMgr.activityCfgs.cfg.task) do
        if event_id == taskCfg.event then
          local msg = GetInst("IceFieldHomePageData"):GetUserDatas()
          if msg then
            for j, task in pairs(msg.task) do
              if task.status == 0 and task.task_id == taskCfg.task_id then
                local url = self:getUrl("ice_field_event_task", {event_id = event_id, value = value})
                ns_http.func.rpc_string_raw_ex(url, RespCb)
                return
              end
            end
          end
        end
      end
    end
  end
  
  CheckActOutOfDate(function(isOpen)
    if isOpen then
      local msg = GetInst("IceFieldHomePageData"):GetUserDatas()
      if msg then
        CheckTaskStateAndReport()
      else
        self:ReqUserInfo(function()
          CheckTaskStateAndReport()
        end)
      end
    end
  end)
end

function IceFieldHomePageService:ReqGetAward(task_id, callback)
  local function RespCb(retstr)
    local ret = safe_string2table(retstr)
    
    if ret and ret.ret == 0 and ret.data then
      GetInst("IceFieldHomePageData"):SetUserDatas(ret.data)
      GetInst("IceFieldHomePageInterface"):SortByTaskStatus()
      if callback then
        callback(ret.data)
      end
    else
      ShowGameTipsWithoutFilter(ret.data)
    end
  end
  
  local url = self:getUrl("ice_field_task_rewards", {task_id = task_id})
  ns_http.func.rpc_string_raw_ex(url, RespCb)
end

function IceFieldHomePageService:ReqScoreExchange(index, itemId, score, num, t, curBuyCount, callback)
  local function RespCb(retstr)
    local ret = safe_string2table(retstr)
    
    if ret then
      if ret.ret == 0 and ret.data then
        GetInst("IceFieldHomePageData"):SetUserDatas(ret.data)
        if callback and ret.data.items then
          callback(ret.data.items[1])
        end
      elseif ret.ret == n_CFG_CHANGE then
        ShowGameTipsWithoutFilter("\229\174\162\230\136\183\231\171\175\228\184\142\230\156\141\229\138\161\229\153\168\233\133\141\231\189\174\228\184\141\228\184\128\232\135\180")
        GetInst("IceFieldHomePageInterface"):ReqCfgs(function()
        end, true)
      end
    else
      ShowGameTipsWithoutFilter(ret.ret)
    end
  end
  
  local url = self:getUrl("ice_field_exchange_rewards", {
    index = index,
    itemId = itemId,
    score = score,
    num = num,
    type = t,
    count = curBuyCount
  })
  ns_http.func.rpc_string_raw_ex(url, RespCb)
end

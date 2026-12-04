local InspireDataService = Class("InspireDataService")
local instance

function InspireDataService:GetInst()
  if instance == nil then
    instance = ClassList.InspireDataService.instance()
  end
  return instance
end

function InspireDataService:Init()
  self.def_cfgKey = "CreationCenter"
  self.InspireVar = {
    "download",
    "browse",
    "play_count",
    "play_time",
    "play_avg_time",
    "praise",
    "collect",
    "player",
    "y_download",
    "y_browse",
    "y_play_count",
    "y_play_time",
    "y_play_avg_time",
    "y_praise",
    "y_collect",
    "y_player"
  }
end

function InspireDataService:ReqCreatorCenterCfg(callback)
  GetInst("VisualCfgMgr"):ReqCfg(self.def_cfgKey, function(code, ret)
    if code == 0 then
      self:InitCfg()
      if callback then
        callback()
      end
    end
  end)
end

function InspireDataService:InitCfg()
  local tb = GetInst("VisualCfgMgr"):GetCfg(self.def_cfgKey) or {}
  print("---wzlog---cttb:", tb)
  if not tb[self.def_cfgKey] then
    return
  end
  tb = copy_table(tb[self.def_cfgKey])
  self.configData = tb
  self.isOpen = tb.InspireSwitch and tb.InspireSwitch.switch or false
end

function InspireDataService:GetInspireIsOpen()
  if not self.configData then
    local function fun()
      return self.isOpen
    end
    
    self:ReqCreatorCenterCfg(fun)
  else
    return self.isOpen
  end
end

function InspireDataService:GetInitOrign()
  local data = {}
  for key, value in pairs(self.InspireVar) do
    data[value] = 0
  end
  return data
end

function InspireDataService:ReqStatisticsData(callback, param)
  local act = "all"
  local gid = gen_gid()
  local loopTag = "file:InspireDataService - func:ReqStatisticsData " .. gid
  ShowLoadLoopFrame(true, loopTag)
  
  local function reqResultCallback(retstr)
    local ret = safe_string2table(retstr)
    print("file:InspireDataService - func:ReqStatisticsData - reqResultCallback--", ret)
    local data
    if ret and ret.ret == ErrorCode.OK then
      data = ret.msg
    end
    if callback then
      callback(data)
    end
    HideLoadLoopFrameByTag(loopTag)
  end
  
  ns_http.func.rpc_string_raw_ex(self:getRequireUrl(act, param), reqResultCallback, nil, nil, false)
end

function InspireDataService:ReqAMapInspireData(callback, param)
  local act = "single"
  local gid = gen_gid()
  local loopTag = "file:InspireDataService - func:ReqAMapInspireData " .. gid
  ShowLoadLoopFrame(true, loopTag)
  
  local function reqResultCallback(retstr)
    local ret = safe_string2table(retstr)
    print("file:InspireDataService - func:ReqAMapInspireData - reqResultCallback--", ret)
    local data
    if ret and ret.ret == ErrorCode.OK then
      data = ret.msg
    end
    if callback then
      callback(data)
    end
    HideLoadLoopFrameByTag(loopTag)
  end
  
  ns_http.func.rpc_string_raw_ex(self:getRequireUrl(act, param), reqResultCallback, nil, nil, false)
end

function InspireDataService:getRequireUrl(act, param)
  if not act then
    return
  end
  local web = mapservice.getserver() .. "/miniw/encourage"
  local url = string.format("%s?act=%s", web, act)
  local uin_ = AccountManager:getUin() or get_default_uin()
  url = url .. "&uin=" .. uin_
  if param then
    for key, value in pairs(param) do
      url = url .. "&" .. key .. "=" .. value
    end
  end
  url = UrlAddAuth(url)
  print("[InspireDataService:getRequireUrl] url:", url)
  return url
end

function InspireDataService:GetInspireData(callback, userData)
  if not userData.isPureInspire and (not userData.changData or not userData.changVarName) then
    if callback then
      callback()
    end
    return
  end
  
  local function reqResultCallback(data)
    print("---\230\191\128\229\138\177\230\149\176\230\141\174---->", data)
    local v = self:GetInitOrign()
    if not userData.isPureInspire then
      v = userData.changData or {}
    end
    if data then
      if not userData.isPureInspire then
        for key, value in pairs(userData.changVarName) do
          if v[value[1]] then
            v[value[1]] = v[value[1]] + data[value[2]]
          else
            v[value[1]] = data[value[2]] or 0
          end
        end
      else
        for key, value in pairs(self.InspireVar) do
          v[value] = data[value] or 0
        end
      end
    end
    if callback then
      callback(v)
    end
  end
  
  local param = {
    range = userData.staticType
  }
  if userData.mapId then
    param.id = userData.mapId
    self:ReqAMapInspireData(reqResultCallback, param)
  else
    self:ReqStatisticsData(reqResultCallback, param)
  end
end

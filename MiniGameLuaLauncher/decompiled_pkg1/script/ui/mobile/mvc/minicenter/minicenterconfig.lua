local type = _G.type
local MiniCenterConfig = Class("MiniCenterConfig")
local instance
local ActivityTag = {
  [1] = 4,
  [2] = 3,
  [3] = 2,
  [4] = 1,
  [5] = 5,
  [6] = 6
}
local ActivityReddot = {}
local ActivityBtnsTag = {}
local activityConfig
local isReq = false
local ReqNum = 0

function MiniCenterConfig:GetInst()
  if instance == nil then
    instance = ClassList.MiniCenterConfig.instance()
  end
  return instance
end

function MiniCenterConfig:RequestConfig()
  if not isReq then
    isReq = true
  end
  if activityConfig then
    local miniCenterCtr = GetInst("UIManager"):GetCtrl("MiniCenter")
    if miniCenterCtr then
      miniCenterCtr:RefreshActivityBtns(ActivityBtnsTag)
      miniCenterCtr:SetActivityBtnsReddotConfig(ActivityReddot)
    end
    return
  end
  local file_name_, download_ = GetLuaConfigFileInfo("contentpage_second")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.contentpage_second, ConfigCallBack, "cdn")
end

function MiniCenterConfig:CheckActivityBtnsTag(config)
  if config and type(config) == "table" then
    activityConfig = config
    ActivityBtnsTag = {}
    for k, v in ipairs(config) do
      if v and check_apiid_ver_conditions(v) and v.id and ActivityTag[v.id] then
        local btnTag = ActivityTag[v.id]
        if v.id == 2 then
          if GetInst("FPADataManager") and GetInst("FPADataManager"):isOpen() then
            table.insert(ActivityBtnsTag, btnTag)
            if v.redpot then
              ActivityReddot[btnTag] = v.redpot
            end
          end
        elseif v.id == 6 then
          if self:IsMatchShow() then
            table.insert(ActivityBtnsTag, btnTag)
            if v.redpot then
              ActivityReddot[btnTag] = v.redpot
            end
          end
        else
          table.insert(ActivityBtnsTag, btnTag)
          if v.redpot then
            ActivityReddot[btnTag] = v.redpot
          end
        end
      end
    end
    local miniCenterCtr = GetInst("UIManager"):GetCtrl("MiniCenter")
    if miniCenterCtr then
      miniCenterCtr:RefreshActivityBtns(ActivityBtnsTag)
      miniCenterCtr:SetActivityBtnsReddotConfig(ActivityReddot)
    end
  end
end

function MiniCenterConfig:IsMatchShow()
  if ns_version.match and ns_version.match.url then
    return true
  end
  if check_apiid_ver_conditions(ns_version.match) then
    local apiId = GetClientInfo():getApiId()
    if apiId == 999 or 100 < apiId and apiId < 200 or 400 < apiId and apiId < 500 then
      if ns_version.match and ns_version.match.url_pc then
        ns_version.match.url = ns_version.match.url_pc
        return true
      else
        Log("pc not open")
        return false
      end
    elseif ns_version.match and ns_version.match.url_mb then
      ns_version.match.url = ns_version.match.url_mb
      return true
    else
      Log("mb not open")
      return false
    end
  else
    return false
  end
end

function GetLuaConfigFileInfo(name_)
  Log("call getLuaConfigFileInfo=" .. name_)
  local httpRoot = g_http_root
  local env_ = get_game_env()
  if env_ == 1 then
    httpRoot = "http://164.52.98.29:8080/"
  end
  local file_name_ = httpRoot .. "miniw/foreign/ma/" .. getLuaConfigName(name_)
  local download_ = g_download_root .. getLuaConfigName(name_)
  print("getLuaConfigFileInfo(): name_ = ", name_)
  print("getLuaConfigFileInfo(): file_name_ = ", file_name_)
  print("getLuaConfigFileInfo(): download_ = ", download_)
  return file_name_, download_
end

function ConfigCallBack(ret)
  print("ConfigCallBack:", ret)
  if ret and type(ret) == "table" then
    if ret.action_conf then
      GetInst("MiniCenterConfig"):CheckActivityBtnsTag(ret.action_conf)
    end
  else
    threadpool:work(function()
      threadpool:wait(3)
      if ReqNum < 3 then
        GetInst("MiniCenterConfig"):RequestConfig()
        ReqNum = ReqNum + 1
      end
    end)
  end
end

function IsOpenMiniCenter()
  return true
end

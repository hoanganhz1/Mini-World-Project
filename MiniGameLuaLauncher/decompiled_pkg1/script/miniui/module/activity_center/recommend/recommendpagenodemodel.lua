local RecommendPageNodeModel = Class("RecommendPageNodeModel", ClassList.activityMainPageNodeModel)
local instance

function RecommendPageNodeModel:GetInst()
  if instance == nil then
    instance = ClassList.RecommendPageNodeModel.instance()
  end
  return instance
end

function RecommendPageNodeModel:CreateDefineData()
  local define = {}
  define.ShowBtnInfo = self:FilterShowBtn()
  return define
end

function RecommendPageNodeModel:FilterShowBtn()
  local config = ConfigLoaderMgr:GetConfig(DynamicConfigName.activity_center_json)
  if not config then
    return {}
  end
  local eventCenter = config.eventcenter
  local showCfg = {}
  for i, v in ipairs(eventCenter) do
    if self:CheckCfg(v) then
      table.insert(showCfg, v)
    end
  end
  table.sort(showCfg, function(cfgA, cfgB)
    if cfgA.order ~= cfgB.order then
      return cfgA.order > cfgB.order
    end
    return cfgA.id > cfgB.id
  end)
  return showCfg
end

function RecommendPageNodeModel:CheckCfg(cfg)
  if not self:CheckLang(cfg) then
    return false
  end
  if not self:CheckTime(cfg) then
    return false
  end
  if not self:CheckVersion(cfg) then
    return false
  end
  if not self:CheckApiids(cfg) then
    return false
  end
  if not self:CheckCountry(cfg) then
    return false
  end
  if not self:CheckRegDay(cfg) then
    return false
  end
  if not self:CheckData(cfg) then
    return false
  end
  return true
end

function RecommendPageNodeModel:CheckData(cfg)
  if not cfg.order then
    return false
  end
  if not cfg.id then
    return false
  end
  if not cfg.finish_time then
    return false
  end
  return true
end

function RecommendPageNodeModel:CheckVersion(cfg)
  if cfg.version_min and type(cfg.version_min) == "string" and GetClientInfo():GetClientVersion() < GetClientInfo():clientVersionFromStr(cfg.version_min) then
    return false
  end
  if cfg.version_max and type(cfg.version_max) == "string" and GetClientInfo():GetClientVersion() > GetClientInfo():clientVersionFromStr(cfg.version_max) then
    return false
  end
  return true
end

function RecommendPageNodeModel:CheckApiids(cfg)
  if not cfg.apiids or not cfg.apiids.list then
    return true
  end
  local channel = tostring(GetClientInfo():getApiId() or "nil")
  for i, v in ipairs(cfg.apiids.list) do
    if tostring(v) == channel then
      return true
    end
  end
  return false
end

function RecommendPageNodeModel:CheckCountry(cfg)
  if not cfg.countrys or not cfg.countrys.list then
    return true
  end
  local country = get_game_country()
  for i, v in ipairs(cfg.countrys.list) do
    if tostring(v) == country then
      return true
    end
  end
  return false
end

function RecommendPageNodeModel:CheckRegDay(cfg)
  if not cfg.register_day then
    return true
  end
  if cfg.register_day.min and cfg.register_day.max then
    local afkDay = (getServerNow() - AccountManager:get_account_create_time() or 0) / 86400
    if afkDay >= tonumber(cfg.register_day.min) and afkDay <= tonumber(cfg.register_day.max) then
      return true
    end
    return false
  end
  return true
end

function RecommendPageNodeModel:CheckLang(cfg)
  if not cfg.langs or not cfg.langs.list then
    return true
  end
  local gameLang = get_game_lang()
  for i, v in ipairs(cfg.langs.list) do
    if tonumber(v) == gameLang then
      return true
    end
  end
  return false
end

function RecommendPageNodeModel:CheckTime(cfg)
  local startTime = tonumber(cfg.show_start)
  local endTime = tonumber(cfg.show_end)
  local currentTime = getServerNow()
  return startTime <= currentTime and endTime >= currentTime
end

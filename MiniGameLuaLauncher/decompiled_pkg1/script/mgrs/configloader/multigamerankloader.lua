local loader = Class("MultiGameRankLoader")

function loader:GetMapFilterData()
  local config = ConfigLoaderMgr:GetConfig(DynamicConfigName.multigame_rank_lua)
  if not config or not config.MapFilter then
    return {}
  end
  return config.MapFilter
end

function loader:GetBaseSettingData()
  local config = ConfigLoaderMgr:GetConfig(DynamicConfigName.multigame_rank_lua)
  if not config or not config.BaseSetting then
    return {}
  end
  return config.BaseSetting
end

function loader:GetMapSettingData()
  local config = ConfigLoaderMgr:GetConfig(DynamicConfigName.multigame_rank_lua)
  if not config or not config.MapSetting then
    return {}
  end
  return config.MapSetting
end

if not _G.MultiGameRankLoader then
  _G.MultiGameRankLoader = loader.new()
end

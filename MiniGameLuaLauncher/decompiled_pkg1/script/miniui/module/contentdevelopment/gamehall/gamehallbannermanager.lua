local GameHallBannerManager = ClassEx("GameHallBannerManager")
local instance

function GameHallBannerManager:GetInst()
  if instance == nil then
    instance = ClassList.GameHallBannerManager.instance()
  end
  return instance
end

function GameHallBannerManager:Init()
  self.bannerCfg = {}
end

function GameHallBannerManager:InitCfg(cfg)
  self.bannerCfg = {}
  if "table" ~= type(cfg) then
    print("GameHallBannerManager:InitCfg cfg is not a table ")
    return
  end
  if "table" == type(cfg) and "table" == type(cfg.groupList) then
    for index, group in ipairs(cfg.groupList) do
      if "table" == type(group) and group.groupId and group.enable then
        self.bannerCfg[group.groupId] = group.banners or {}
        self.bannerCfg[group.groupId].turnSeq = tonumber(group.turnSeq) or 0
      end
    end
  end
  for groupId, banners in pairs(self.bannerCfg) do
    for index = #banners, 1, -1 do
      local markRemove = false
      if not banners[index].imgUrl then
        markRemove = true
      end
      local isintime, iswait = self:_CheckTimeValidity(banners[index].timeRange)
      if not (isintime or iswait) or not banners[index].enable then
        markRemove = true
      end
      if "string" == type(banners[index].apiids) then
        local str = banners[index].apiids
        str = string.gsub(str, "%s+", "")
        str = string.gsub(str, "\239\188\140", ",")
        if str and "" ~= str then
          local finder_ = "," .. GetClientInfo():getApiId() .. ","
          local ret = string.find("," .. str .. ",", finder_)
          if not ret then
            markRemove = true
          end
        end
      end
      if "string" == type(banners[index].version_min) then
        local str = banners[index].version_min
        str = string.gsub(str, "%s+", "")
        str = string.gsub(str, "\239\188\140", ",")
        if str and "" ~= str then
          local version_min_ = GetClientInfo():clientVersionFromStr(str)
          local version_now_ = GetClientInfo():clientVersion()
          if version_min_ > version_now_ then
            markRemove = true
          end
        end
      end
      if markRemove then
        table.remove(banners, index)
      end
    end
  end
end

function GameHallBannerManager:_CheckTimeValidity(timeRange)
  return GetInst("GameHallToolInterface"):CheckTimeValidity(timeRange)
end

function GameHallBannerManager:GetBanners(groupId)
  local ret = {}
  local turnSeq = 0
  if self.bannerCfg[groupId] then
    turnSeq = self.bannerCfg[groupId].turnSeq
    for index, banner in ipairs(self.bannerCfg[groupId]) do
      local isintime, iswait = self:_CheckTimeValidity(banner.timeRange)
      if isintime and banner.enable then
        table.insert(ret, banner)
      end
    end
  end
  return ret, tonumber(turnSeq) or 0
end

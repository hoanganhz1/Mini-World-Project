local GameHallSpreadManager = ClassEx("GameHallSpreadManager")
local instance

function GameHallSpreadManager:GetInst()
  if instance == nil then
    instance = ClassList.GameHallSpreadManager.instance()
  end
  return instance
end

function GameHallSpreadManager:Init()
  self.spreadCfg = {}
end

function GameHallSpreadManager:InitCfg(cfg)
  self.spreadCfg = {}
  if "table" ~= type(cfg) then
    print("GameHallSpreadManager:InitCfg cfg is not a table ")
    return
  end
  local tagTypeDef = {
    [1] = GetS(28934),
    [2] = GetS(28935),
    [3] = GetS(28936),
    [4] = GetS(28937),
    [5] = GetS(28938)
  }
  if "table" == type(cfg) and "table" == type(cfg.groupList) then
    for index, group in ipairs(cfg.groupList) do
      if "table" == type(group) and group.groupId and group.enable then
        self.spreadCfg[group.groupId] = group.spreads or {}
      end
    end
  end
  for groupId, spreads in pairs(self.spreadCfg) do
    for index = #spreads, 1, -1 do
      local tagType = tonumber(spreads[index].tagType)
      if tagType then
        spreads[index].tagTitle = tagTypeDef[tagType] or ""
      else
        spreads[index].tagTitle = ""
      end
      local markRemove = false
      local isintime, iswait = self:_CheckTimeValidity(spreads[index].timeRange)
      if not (isintime or iswait) or not spreads[index].enable then
        markRemove = true
      end
      if "string" == type(spreads[index].apiids) then
        local str = spreads[index].apiids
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
      if "string" == type(spreads[index].version_min) then
        local str = spreads[index].version_min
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
        table.remove(spreads, index)
      end
    end
  end
end

function GameHallSpreadManager:_CheckTimeValidity(timeRange)
  if "table" == type(timeRange) then
    local beginTime = timeRange[1]
    local endTime = timeRange[2]
    if not tonumber(beginTime) or not tonumber(endTime) then
      return false, false
    end
    local curTime = getServerTime() * 1000
    beginTime = tonumber(beginTime)
    endTime = tonumber(endTime)
    if beginTime >= endTime then
      return false, false
    end
    local isInTime = curTime >= beginTime and curTime < endTime
    if isInTime then
      return true, true
    else
      return false, curTime < beginTime and curTime < endTime
    end
  end
  return false, false
end

function GameHallSpreadManager:_CheckIsInCD(spreadId, cd)
  cd = tonumber(cd)
  if spreadId and cd then
    local showedCaches = getkv("Showed", "Spread_CH") or {}
    local oneCache = showedCaches[spreadId] or {}
    local preTime = tonumber(oneCache.preShowt) or 0
    local cdSec = math.floor(cd * 60 * 60)
    return preTime + cdSec > getServerTime()
  end
  return false
end

function GameHallSpreadManager:SaveSpreadShowTime(spreadId)
  if spreadId then
    local showedCaches = getkv("Showed", "Spread_CH") or {}
    if not showedCaches[spreadId] then
      showedCaches[spreadId] = {}
    end
    showedCaches[spreadId].preShowt = getServerTime()
    setkv("Showed", showedCaches, "Spread_CH")
  end
end

function GameHallSpreadManager:GetNextSpread(groupId, preIdx)
  preIdx = preIdx or 0
  repeat
    local spreads = self.spreadCfg[groupId]
    if not spreads then
    elseif #spreads == 0 then
    else
      local newidx = preIdx
      for index = 1, #spreads do
        newidx = newidx % #spreads + 1
        if spreads[newidx] and self:_CheckTimeValidity(spreads[newidx].timeRange) and not self:_CheckIsInCD(spreads[newidx].id, spreads[newidx].cd) then
          return spreads[newidx], newidx
        end
      end
      break -- pseudo-goto
    end
  until true
  return nil, 0
end

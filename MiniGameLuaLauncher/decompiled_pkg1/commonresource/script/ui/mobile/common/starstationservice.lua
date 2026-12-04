function GetMapLevelByMapId(mapID)
  if not StarInfoList then
    return 0
  end
  for i = 1, #StarInfoList do
    if mapID == StarInfoList[i].id then
      return StarInfoList[i].level
    end
  end
  return 0
end

function GetStarStationName(mapID, starStationID, biomeName)
  if not StarInfoList then
    return ""
  end
  local strStarStationName
  local strMapName = ""
  for i = 1, #StarInfoList do
    if mapID == StarInfoList[i].id then
      strMapName = GetS(StarInfoList[i].name)
      break
    end
  end
  local starStationNum_ID = 0
  if isAbroadEvn() then
    local num = StarStationTransferMgr:getStarStationDefNum()
    for i = 1, num do
      local transferDef = StarStationTransferMgr:getStarStationDefByIndex(i - 1)
      local len = #transferDef.starStationName
      if transferDef.mapID == mapID and 5 < len then
        starStationNum_ID = starStationNum_ID + 1
        if transferDef.starStationID == starStationID then
          break
        end
      end
    end
  end
  if starStationID == 0 or biomeName == nil then
    strStarStationName = GetS(80013, strMapName, GetS(80037), "")
  elseif isAbroadEvn() then
    strStarStationName = GetS(80013, strMapName, biomeName, starStationNum_ID)
  else
    strStarStationName = GetS(80013, strMapName, biomeName, starStationID)
  end
  return strStarStationName
end

function GetMapNameByMapId(mapID)
  local strMapName = ""
  for i = 1, #StarInfoList do
    if mapID == StarInfoList[i].id then
      strMapName = GetS(StarInfoList[i].name)
      break
    end
  end
  return strMapName
end

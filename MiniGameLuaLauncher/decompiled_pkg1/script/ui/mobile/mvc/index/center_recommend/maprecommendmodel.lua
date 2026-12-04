local MapRecommendModel = Class("MapRecommendModel", ClassList.UIBaseModel)

function MapRecommendModel:Create(param)
  return ClassList.MapRecommendModel.new(param)
end

function MapRecommendModel:Init()
  self.modesttings = {}
  self.moreMaps = {}
  self.MapRecommendCacheKey = "MapRecommendCache"
  self.MapRecommendCacheFileName = "MapRecommendCache"
  self.mapTypeIcon = {
    {
      idx = 1,
      picName = "icon_label_hot"
    },
    {
      idx = 2,
      picName = "icon_label_new"
    },
    {
      idx = 3,
      picName = "icon_label_parkour"
    },
    {
      idx = 4,
      picName = "icon_label_fight"
    },
    {
      idx = 5,
      picName = "icon_label_puzzle02"
    },
    {
      idx = 6,
      picName = "icon_label_puzzle01"
    },
    {
      idx = 7,
      picName = "icon_label_travel01"
    },
    {
      idx = 8,
      picName = "icon_label_travel02"
    },
    {
      idx = 9,
      picName = "icon_label_playing"
    },
    {
      idx = 10,
      picName = "icon_label_friendsplaying"
    },
    {
      idx = 11,
      picName = "icon_label_social"
    },
    {
      idx = 12,
      picName = "icon_label_circuit"
    },
    {
      idx = 13,
      picName = "icon_label_other"
    }
  }
end

function MapRecommendModel:SetModestting(modesttings)
  self.modesttings = modesttings
end

function MapRecommendModel:GetModestting()
  return self.modesttings
end

function MapRecommendModel:GetMoreMapsByLabel(label)
  if self.moreMaps[label] ~= nil then
    return self.moreMaps[label].maps, self.moreMaps[label].isNew
  end
  return {}, false
end

function MapRecommendModel:SetMoreMapsByLabel(label, maps, isNew)
  if not self.moreMaps[label] then
    self.moreMaps[label] = {}
  end
  local splitMaps = self:SplitMaps(maps, 8)
  self.moreMaps[label].maps = splitMaps
  self.moreMaps[label].isNew = isNew
end

function MapRecommendModel:SplitMaps(maps, count)
  if not maps or not count then
    return
  end
  local allMaps = {}
  local temp = {}
  for i = 1, #maps do
    temp[#temp + 1] = maps[i]
    if i % count == 0 or i == #maps then
      allMaps[#allMaps + 1] = temp
      temp = {}
    end
  end
  return allMaps
end

function MapRecommendModel:UpdateMap(map, info)
  if info and (not map.Cover_1 or map.Cover_1 == "") then
    local server_url = mapservice.thumbnailServers[1]
    if not server_url then
      return
    end
    local url = ServerUrlReplaceNode(server_url, info.download_node) .. tostring(info.download_node) .. "/" .. info.download_dir .. "/" .. info.download_thumb_md5 .. ".png"
    map.Cover_1 = url
  end
  if info and (not map.Name or map.Name == "") then
    map.Name = info.name
  end
end

function MapRecommendModel:SortMap(maps)
  function sortMap(mapA, mapB)
    if not mapA.Hot_p or mapA.Hot_p == "" then
      mapA.Hot_p = 0
    end
    if not mapB.Hot_p or mapB.Hot_p == "" then
      mapB.Hot_p = 0
    end
    if mapA.Hot_p == mapB.Hot_p then
      if not mapA.Mode_p or mapA.Mode_p == "" then
        mapA.Mode_p = 0
      end
      if not mapB.Mode_p or mapB.Mode_p == "" then
        mapB.Mode_p = 0
      end
      return mapA.Mode_p > mapB.Mode_p
    end
    return mapA.Hot_p > mapB.Hot_p
  end
  
  table.sort(maps, sortMap)
end

function MapRecommendModel:SortModels(modestting)
  function sortFunction(modeA, modeB)
    local orderA = 0
    
    if not (modeA and modeA.order) or modeA.order == "" then
      orderA = 0
    elseif type(modeA.order) == "number" then
      orderA = modeA.order
    elseif type(modeA.order) == "string" then
      orderA = tonumber(modeA.order)
    end
    local orderB = 0
    if not (modeB and modeB.order) or modeB.order == "" then
      orderB = 0
    elseif type(modeB.order) == "number" then
      orderB = modeB.order
    elseif type(modeB.order) == "string" then
      orderB = tonumber(modeB.order)
    end
    return orderA > orderB
  end
  
  table.sort(modestting, sortFunction)
end

function MapRecommendModel:FilterMode(modestting)
  for i, v in ipairs(modestting) do
    if not #v.maps or 0 == #v.maps then
      table.remove(modestting, i)
      return self:FilterMode(modestting)
    end
  end
  return modestting
end

function MapRecommendModel:FilterMap(maps)
  for i, map in ipairs(maps) do
    if map.version_min == "" then
      map.version_min = "0.0.0"
    end
    if map.version_max == "" then
      map.version_max = "99.99.99"
    end
    if not check_apiid_ver_conditions(map) then
      table.remove(maps, i)
      return self:FilterMap(maps)
    end
    local ageRand = map.Age or "[0,0]"
    ageRand = utils.split(ageRand, ",")
    if not self:IsIncludeAge(tonumber(ageRand[1]), tonumber(ageRand[2])) then
      table.remove(maps, i)
      return self:FilterMap(maps)
    end
  end
  return maps
end

function MapRecommendModel:IsIncludeAge(ageMin, ageMax)
  local age = self:GetAge()
  if ageMin and ageMin > age then
    return false
  end
  if ageMax and ageMax < age then
    return false
  end
  return true
end

function MapRecommendModel:GetAge()
  return GetAge()
end

function MapRecommendModel:GetRecommendsInfo(needHistory, recommendsCallback)
  GetRecommendsInfo(needHistory, recommendsCallback)
end

function MapRecommendModel:EqualsMode(modelsA, modelsB)
  local typeAStr = type(modelsA)
  local typeBStr = type(modelsB)
  if typeAStr ~= typeBStr then
    return false
  end
  if #modelsA ~= #modelsB then
    return false
  end
  for k, modelA in pairs(modelsA) do
    local modelB = modelsB[k]
    if modelB == nil then
      return false
    end
    if modelA.ID ~= modelB.ID or #modelA.maps ~= #modelB.maps then
      return false
    end
    for i, mapA in ipairs(modelA.maps) do
      local aWid = mapA.WID or mapA.wid
      local bWid = modelB.maps[i].WID or modelB.maps[i].wid
      if not modelB.maps[i] or aWid ~= bWid then
        return false
      end
    end
  end
  return true
end

function MapRecommendModel:RequestRecommend(recommendsCallback)
  RequestRecommend(recommendsCallback)
end

function MapRecommendModel:GetMoreMapsByMode(mode, callback)
  ShowLoadLoopFrame(true)
  if not CheckUin() then
    self:SetMoreMapsByLabel(mode.button_more, mode.maps)
    callback(mode.maps)
    return
  end
  if not mapservice.pullingPlayerMaps then
    local function parser(ret)
      ShowLoadLoopFrame(true)
      
      local maps = {}
      for i, v in ipairs(mode.maps) do
        table.insert(maps, v)
      end
      local bAlreadyGetMaps = true
      if not CheckHttpRpcRet(ret) then
        self:SetMoreMapsByLabel(mode.button_more, maps)
        callback(maps)
        bAlreadyGetMaps = ret ~= nil
        mapservice.pullingPlayerMaps = false
        return
      end
      ShowLoadLoopFrame(true)
      if ret.urls then
        SetMapServers(ret.urls)
      end
      for i = 1, #ret do
        ShowLoadLoopFrame(true)
        local src = ret[i]
        local map = {}
        local info = CreateMapInfoFromHttpResp(src)
        map.WID = info.owid
        map.info = info
        map.Mode_ID = mode.ID
        self:UpdateMap(map, info)
        table.insert(maps, map)
      end
      self:SetMoreMapsByLabel(mode.button_more, maps, bAlreadyGetMaps)
      mapservice.pullingPlayerMaps = false
      callback(maps)
    end
    
    mapservice.pullingPlayerMaps = true
    mapservice.playerMapsOffset = 0
    mapservice.playerMaps = {}
    local url = mapservice.getserver() .. "/miniw/map/?act=get_rank_normal_list_oversea"
    local tbInfo = {}
    tbInfo.age = tostring(self:GetAge())
    tbInfo.section = getSection()
    local request_id = generateRequestID()
    if request_id then
      tbInfo.requestid = request_id
    end
    local label = mode.button_more
    if label ~= nil and label ~= 1 then
      tbInfo.label = tostring(label)
    end
    for key, value in pairs(tbInfo) do
      url = url .. "&" .. key .. "=" .. value
    end
    url = url .. "&order=5"
    url = UrlAddAuth(url)
    if label == 1 then
      url = url .. get_map_prefs_string()
    end
    ShowLoadLoopFrame(true)
    ns_http.func.rpc(url, parser, nil, nil, true)
  else
    self:SetMoreMapsByLabel(mode.button_more, mode.maps)
    callback(mode.maps)
  end
end

function MapRecommendModel:GetMapInfoByMap(mapData, callback)
  ReqMapInfo({
    mapData.WID or mapData.wid
  }, function(infos)
    if infos and 0 < #infos then
      mapData.info = infos[1]
      callback(mapData)
    end
  end)
end

function MapRecommendModel:ChangeModesttingByDeepLink(mapId)
  local isMapInRecommend = false
  local temp
  for k, v in pairs(self.modesttings) do
    for m, n in pairs(v.maps) do
      local wid = n.WID or n.wid
      if wid == mapId then
        temp = n
        table.remove(v.maps, m)
        break
      end
    end
  end
  if temp then
    for k, v in ipairs(self.modesttings) do
      if v.AI ~= 3 then
        table.insert(v.maps, 1, temp)
        break
      end
    end
  end
  isMapInRecommend = temp ~= nil
  local target = self.modesttings
  print(self.modesttings)
  return isMapInRecommend
end

function MapRecommendModel:SaveDeepLinkMapToModesetting(mapData)
  if not mapData and type(mapData) ~= "table" then
    return
  end
  print("SaveDeepLinkMapToModesetting-modesettings:", self.modesttings)
  for k, v in ipairs(self.modesttings) do
    if v.AI ~= 3 then
      table.insert(v.maps, 1, mapData)
      break
    end
  end
end

function MapRecommendModel:UpdateDeepLinkMapModesetting(mapInfo)
  if not mapInfo and type(mapInfo) ~= "table" then
    return
  end
  for k, v in ipairs(self.modesttings) do
    if v.AI ~= 3 then
      v.maps[1] = mapInfo
      break
    end
  end
  print("UpdateDeepLinkMapModesetting-modesettings:", self.modesttings)
end

function MapRecommendModel:GetTypeIconNameByModeIcon(id)
  if not id then
    return
  end
  if type(id) == "string" then
    id = tonumber(id)
  end
  for k, icons in pairs(self.mapTypeIcon) do
    if id == icons.idx then
      return icons.picName
    end
  end
end

function MapRecommendModel:GetModeIconByMapId(mapId)
  if not mapId then
    return
  end
  if self.modesttings then
    for k, v in pairs(self.modesttings) do
      if v.maps then
        for m, map in pairs(v.maps) do
          local wid = map.WID or map.wid
          if tonumber(wid) == tonumber(mapId) then
            return v.mode_icon
          end
        end
      end
    end
  end
  return nil
end

function MapRecommendModel:FindMapsPlayToday()
  if not self.modesttings then
    return
  end
  local mapsPlayToday = {}
  for _, mapData in pairs(self.modesttings) do
    if tonumber(mapData.AI) == 2 then
      for _, map in pairs(mapData.maps) do
        local hot_p = map.Hot_p
        print("map last play time:", os.date("%Y-%m-%d %H:%M", hot_p))
        if self:IsTimeToday(hot_p) then
          table.insert(mapsPlayToday, map)
        end
      end
    end
  end
  print("maps play today:", #mapsPlayToday, mapsPlayToday)
  return mapsPlayToday
end

function MapRecommendModel:IsTimeToday(time)
  if not time then
    return
  end
  local timeZeroZone = os.date("!*t", time)
  local curTimeZeroZone = os.date("!*t", os.time())
  if timeZeroZone.year == curTimeZeroZone.year and timeZeroZone.month == curTimeZeroZone.month and timeZeroZone.day == curTimeZeroZone.day then
    return true
  end
  return false
end

function MapRecommendModel:GetDeveloperProfileByUin(uin, callback)
  if not uin then
    return false
  end
  uin = getLongUin(uin)
  ns_playercenter.uin = AccountManager:getUin()
  ns_playercenter.func.WWW_get_player_profile(uin, function(result)
    print("WWW_get_player_profile: ret is ", result)
    callback(result)
  end)
  return true
end

function MapRecommendModel:GetDeveloper()
  return self.developer
end

function MapRecommendModel:SetDeveloper(developer)
  self.developer = developer
end

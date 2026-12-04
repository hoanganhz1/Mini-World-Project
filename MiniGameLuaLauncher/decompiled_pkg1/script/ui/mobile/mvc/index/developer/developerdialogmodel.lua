local DeveloperDialogModel = Class("DeveloperDialogModel", ClassList.UIBaseModel)

function DeveloperDialogModel:Create(param)
  return ClassList.DeveloperDialogModel.new(param)
end

function DeveloperDialogModel:Init(param)
  self.levelMap = {
    [1] = "icon_stardust",
    [2] = "icon_nebula",
    [3] = "icon_star",
    [4] = "icon_giant",
    [5] = "icon_superstar",
    [6] = "icon_supernova",
    [7] = "icon_blackhole"
  }
end

function DeveloperDialogModel:GetDeveloperLevelByUin(uin, callback)
  print("DeveloperDialogModel:GetDeveloperLevelByUin")
  local url_ = g_http_root_map .. "miniw/profile?act=getCreatorInfo&op_uin=" .. uin .. "&" .. http_getS1Map()
  ns_http.func.rpc(url_, function(result)
    print("DeveloperDialogModel:GetDeveloperLevelByUin, result ", result)
    if self.lastUin ~= uin then
      return
    end
    local level = 1
    if result and result.ret == 0 and result.data and result.data.creator then
      level = result.data.creator.level or 1
    end
    local levelStart = self:GetStartLevelNameByLevel(level)
    callback(levelStart)
  end, nil, nil, true)
end

function DeveloperDialogModel:GetStartLevelNameByLevel(level)
  print("DeveloperDialogModel:GetStartLevelNameByLevel")
  if 0 < level and level < 8 then
    return self.levelMap[level]
  end
end

function DeveloperDialogModel:GetDeveloperProfileByUin(uin, callback)
  GetDeveloperProfileByUin(uin, callback)
end

function GetDeveloperProfileByUin(uin, callback)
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

function DeveloperDialogModel:GetMapsByUin(uin, callback, notuse_cache)
  print("DeveloperDialogModel:GetMapsByUin()")
  self.lastUin = uin
  
  local function call_back(result, targetuin, usecache)
    print("DeveloperDialogModel:GetMapsByUin() result", result)
    if not result then
      self.maps = {}
      callback({})
      return
    end
    if not usecache then
      if not g_HttpMergeData.search_user_maps then
        g_HttpMergeData.search_user_maps = {}
      end
      if not g_HttpMergeData.search_user_maps[targetuin] then
        g_HttpMergeData.search_user_maps[targetuin] = {}
      end
      g_HttpMergeData.search_user_maps[targetuin].data = result
      g_HttpMergeData.search_user_maps[targetuin].time = os.time()
    end
    local ids = {}
    
    local function addId(_owid)
      if 20 <= #ids then
        return false
      end
      _owid = tonumber(_owid)
      local verify = BreakLawMapControl:VerifyMapID(_owid)
      if verify == 0 then
        table.insert(ids, _owid)
      end
      return true
    end
    
    if result.map_info_list then
      for _owid, _ in pairs(result.map_info_list) do
        if not addId(_owid) then
          break
        end
      end
    end
    if result.collect_list then
      for _, v in pairs(result.collect_list) do
        local _owid = string.gsub(v.fn, "w", "")
        if not addId(_owid) then
          break
        end
      end
    end
    self:LoadMapsByList(ids, uin, callback)
  end
  
  if g_HttpMergeData.search_user_maps and g_HttpMergeData.search_user_maps[uin] and g_HttpMergeData.search_user_maps[uin].data and not notuse_cache then
    if type(g_HttpMergeData.search_user_maps[uin].data) == "string" then
      g_HttpMergeData.search_user_maps[uin].data = safe_string2table(g_HttpMergeData.search_user_maps[uin].data)
    end
    call_back(g_HttpMergeData.search_user_maps[uin].data, uin, true)
  else
    local url = mapservice.getserver() .. "/miniw/map/?act=search_user_maps&op_uin=" .. uin
    url = UrlAddAuth(url)
    ns_http.func.rpc(url, call_back, targetuin, nil, true)
  end
end

function DeveloperDialogModel:LoadMapsByList(ids, uin, callback)
  print("DeveloperDialogModel:LoadMapsByList()")
  if not ids or self.lastUin ~= uin then
    return
  end
  print("DeveloperDialogModel:LoadMapsByList() ids", ids)
  ReqMapInfo(ids, function(result)
    print("DeveloperDialogModel:LoadMapsByList() result", result)
    if self.lastUin ~= uin then
      return
    end
    if not result or #result == 0 then
      self.maps = {}
      callback({})
      return
    end
    local _maps = {}
    for _, v in pairs(result) do
      local _map = {}
      _map.wid = v.owid
      _map.info = v
      table.insert(_maps, _map)
    end
    self.maps = _maps
    callback(_maps)
  end)
end

function DeveloperDialogModel:GetMaps()
  return self.maps or {}
end

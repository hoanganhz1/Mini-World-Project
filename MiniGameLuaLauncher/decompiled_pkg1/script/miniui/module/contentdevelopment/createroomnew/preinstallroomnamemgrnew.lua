local PreinstallRoomNameMgrNew = ClassEx("PreinstallRoomNameMgrNew")
local instance

function PreinstallRoomNameMgrNew:GetInst()
  if instance == nil then
    instance = ClassList.PreinstallRoomNameMgrNew:instance()
    instance:AfterInit()
  end
  return instance
end

function PreinstallRoomNameMgrNew:AfterInit()
  self.roomNames = nil
  self.roomNamesIdMap = {}
  self.popCache = {
    cache = {},
    poped = {}
  }
  self._base_roomNames = nil
  self._base_roomNamesIdMap = {}
  self._base_popCache = {
    cache = {},
    poped = {}
  }
  self.__base_cfg = {
    {
      id = 1,
      name = GetS(28600)
    },
    {
      id = 2,
      name = GetS(28601)
    },
    {
      id = 3,
      name = GetS(28602)
    }
  }
end

function PreinstallRoomNameMgrNew:__FormatCfg(oriList)
  local ret = {}
  local idMap = {}
  local popCache = {
    cache = {},
    poped = {}
  }
  for index, value in ipairs(oriList) do
    if "string" == type(value.name) and "" ~= value.name and DefMgr:filterString(value.name) == value.name and value.id and not idMap[value.id] then
      table.insert(ret, value)
      table.insert(popCache.cache, value)
      idMap[value.id] = value
    end
  end
  return ret, idMap, popCache
end

function PreinstallRoomNameMgrNew:__GetBaseNameCfg()
  if not self._base_roomNames then
    self._base_roomNames, self._base_roomNamesIdMap, self._base_popCache = self:__FormatCfg(self.__base_cfg)
  end
  return self._base_roomNames, self._base_roomNamesIdMap, self._base_popCache
end

function PreinstallRoomNameMgrNew:GetPreinstallRoomNameForTest()
  local tab = {
    list = {
      {
        id = 4,
        name = "\230\178\137\230\181\184\229\188\143\230\148\182\229\190\146"
      },
      {
        id = 5,
        name = "\230\172\162\232\191\142\228\189\155\231\179\187\231\142\169\229\174\182"
      },
      {
        id = 6,
        name = "\232\144\140\230\150\176\230\138\177\229\155\162\229\143\150\230\154\150"
      },
      {
        id = 7,
        name = "\232\191\183\228\189\160\228\186\186\231\139\130\230\172\162"
      },
      {
        id = 8,
        name = "\230\157\165\231\154\132\233\131\189\230\152\175\229\164\167\231\165\158"
      },
      {
        id = 9,
        name = "\231\164\190\231\137\155\229\191\171\230\157\165"
      },
      {
        id = 10,
        name = "\230\136\152\231\165\158\229\135\186\229\135\187"
      },
      {
        id = 11,
        name = "\232\144\140\230\150\176\228\184\138\231\186\191"
      },
      {
        id = 12,
        name = "\230\136\152\231\165\158\229\188\186\229\138\191\230\157\165\232\162\173"
      },
      {
        id = 13,
        name = "\229\134\146\233\153\169\229\174\182\228\185\139\230\151\133"
      },
      {
        id = 14,
        name = "\233\162\156\229\128\188\231\136\134\232\161\168\228\184\147\229\140\186"
      },
      {
        id = 15,
        name = "\229\164\167\231\165\158\231\142\169\229\174\182\229\156\168\231\186\191\231\173\137\228\189\160"
      },
      {
        id = 16,
        name = "\232\182\133\231\186\167\231\142\169\229\174\182\229\183\178\228\184\138\231\186\191"
      },
      {
        id = 17,
        name = "\229\164\169\233\128\137\228\185\139\229\173\144"
      },
      {
        id = 18,
        name = "\230\150\176\228\186\186\230\138\165\233\129\147"
      },
      {
        id = 19,
        name = "\230\149\162\232\191\155\230\157\165\230\140\145\230\136\152\229\144\151"
      },
      {
        id = 20,
        name = "\232\182\133\233\154\190\233\128\154\232\191\135\230\136\191\239\188\140\228\184\141\228\191\161\228\189\160\232\175\149\232\175\149"
      },
      {id = 21, name = "\231\165\158\231\167\152\230\136\191"},
      {
        id = 22,
        name = "\229\137\141\230\150\185\233\171\152\232\131\189\230\136\191"
      },
      {
        id = 23,
        name = "\229\152\191\239\188\140\232\191\155\230\157\165\228\184\128\232\181\183\231\142\169\229\144\167"
      },
      {
        id = 24,
        name = "\229\191\171\230\157\165\230\137\190\230\136\145\231\142\169"
      },
      {
        id = 25,
        name = "\232\191\155\230\157\165\231\142\169\228\188\154\229\132\191"
      },
      {
        id = 26,
        name = "\230\136\145\231\154\132\230\136\191\233\151\180\230\172\162\232\191\142\228\189\160\229\133\137\228\184\180"
      },
      {
        id = 27,
        name = "\231\173\137\228\184\170\231\188\152\229\136\134\229\145\162"
      },
      {
        id = 28,
        name = "\232\174\164\232\175\134\228\184\128\228\184\139\229\144\167"
      },
      {
        id = 29,
        name = "\229\191\171\230\157\165\230\136\145\231\154\132\230\136\191\233\151\180\229\188\128\229\191\131\228\184\128\228\184\139"
      },
      {
        id = 30,
        name = "\229\176\143\228\188\153\228\188\180\230\136\145\229\156\168\231\173\137\228\189\160"
      },
      {id = 31, name = "come\231\154\132\229\150\130"},
      {
        id = 32,
        name = "\228\186\164\228\184\170\230\156\139\229\143\139\229\144\167"
      },
      {
        id = 33,
        name = "\228\187\138\229\164\169\229\141\135\231\186\167\228\186\134\229\144\151"
      },
      {
        id = 34,
        name = "\231\167\128\228\184\128\228\184\139\228\189\160\231\154\132\230\138\128\230\156\175"
      },
      {
        id = 35,
        name = "\229\136\171\230\137\190\228\186\134\229\176\177\230\157\165\232\191\153\228\184\170\230\136\191"
      },
      {
        id = 36,
        name = "\230\136\191\233\151\180\229\164\169\232\138\177\230\157\191"
      },
      {
        id = 37,
        name = "\230\136\191\233\151\180\230\156\137\229\164\167\231\165\158\233\128\159\232\191\155"
      },
      {
        id = 38,
        name = "\228\184\128\232\181\183\230\137\147\230\137\174\230\188\130\228\186\174\229\144\167"
      },
      {
        id = 39,
        name = "\233\151\186\232\156\156\228\184\139\229\141\136\232\140\182\230\136\191\233\151\180"
      },
      {
        id = 40,
        name = "\232\135\170\231\148\177\231\142\169\232\128\141\230\136\191"
      },
      {
        id = 41,
        name = "\230\148\190\229\129\135\229\165\189\229\188\128\229\191\131"
      },
      {
        id = 42,
        name = "\229\145\168\230\156\171\230\180\190\229\175\185\230\136\191"
      },
      {
        id = 43,
        name = "\230\172\162\228\185\144\228\184\141\229\129\156"
      },
      {
        id = 45,
        name = "\229\165\189\229\165\189\231\148\159\230\180\187\230\133\162\230\133\162\231\155\184\233\129\135"
      },
      {
        id = 46,
        name = "\230\184\169\233\166\168\229\176\143\229\177\139"
      },
      {
        id = 47,
        name = "\229\188\128\229\191\131\230\178\187\230\132\136\230\136\191"
      },
      {
        id = 48,
        name = "\229\156\168\232\191\153\233\135\140\231\155\184\233\129\135"
      },
      {
        id = 49,
        name = "\230\153\146\230\153\146\228\189\160\231\154\132\231\154\174\232\130\164"
      },
      {
        id = 50,
        name = "\231\180\175\228\186\134\229\176\177\229\136\176\232\191\153\233\135\140\230\157\165\228\188\145\230\129\175\228\184\128\228\184\139"
      },
      {
        id = 51,
        name = "\228\184\128\228\184\170\230\156\137\232\182\163\231\154\132\230\136\191\233\151\180"
      },
      {
        id = 52,
        name = "\233\133\183\231\130\171\232\189\176\232\182\180\233\166\134"
      },
      {
        id = 53,
        name = "\231\165\158\228\187\153\230\136\191\233\151\180"
      },
      {
        id = 54,
        name = "\229\134\146\233\153\169\231\148\159\229\173\152\232\130\157\229\184\157\230\136\191"
      },
      {
        id = 55,
        name = "\228\184\135\232\131\189\229\156\159\229\157\151\231\148\159\229\173\152"
      },
      {
        id = 56,
        name = "\233\149\191\230\156\159\229\156\168\231\186\191\231\148\159\229\173\152"
      },
      {
        id = 57,
        name = "\231\148\159\229\173\152\231\136\134\230\152\159\229\191\171\230\157\165\228\184\128\232\181\183\231\142\169"
      },
      {
        id = 58,
        name = "\228\184\128\232\181\183\233\128\160\230\136\191\229\173\144"
      },
      {
        id = 59,
        name = "\230\175\148\232\181\155\229\187\186\230\136\191\229\173\144"
      },
      {
        id = 60,
        name = "\229\191\171\232\191\155\230\157\165\230\156\137\229\187\186\231\173\145\229\164\167\231\165\158"
      }
    }
  }
  return tab
end

function PreinstallRoomNameMgrNew:GetRoomNameCfg()
  if self.roomNames then
    return self.roomNames, self.roomNamesIdMap, self.popCache
  end
  local PreinstallRoomName = self:GetPreinstallRoomNameForTest()
  local oriList = PreinstallRoomName.list or {}
  if #oriList == 0 then
    return self:__GetBaseNameCfg()
  end
  oriList = copy_table(oriList)
  for index, value in ipairs(self.__base_cfg) do
    table.insert(oriList, index, value)
  end
  self.roomNames, self.roomNamesIdMap, self.popCache = self:__FormatCfg(oriList)
  return self.roomNames, self.roomNamesIdMap, self.popCache
end

function PreinstallRoomNameMgrNew:GetRoomNameById(id)
  local _, roomNamesIdMap = self:GetRoomNameCfg()
  return roomNamesIdMap[id]
end

function PreinstallRoomNameMgrNew:PopRandomName(popCnt)
  local roomNames, roomNamesIdMap, popCache = self:GetRoomNameCfg()
  if popCnt >= #roomNames then
    return roomNames
  end
  local names = roomNames
  math.randomseed(tostring(os.time()):reverse():sub(1, 6))
  math.random(#names)
  math.random(#names)
  math.random(#names)
  local ret = {}
  if popCnt >= #popCache.cache then
    for _, value in ipairs(popCache.cache) do
      table.insert(ret, value)
    end
    popCache.cache, popCache.poped = popCache.poped, popCache.cache
    popCnt = popCnt - #ret
  end
  popCnt = math.min(#popCache.cache, math.max(popCnt, 0))
  for index = 1, popCnt do
    local pos = math.random(#popCache.cache)
    table.insert(popCache.poped, popCache.cache[pos])
    table.insert(ret, popCache.cache[pos])
    table.remove(popCache.cache, pos)
  end
  return ret
end

function PreinstallRoomNameMgrNew:TransShowP2PRoomName(hostName, mapName, label, extraData, customRoomName)
  local roomName
  local ok, t_extra = pcall(JSON.decode, JSON, extraData)
  if ok and type(t_extra) == "table" and t_extra.preinstallRnId then
    if t_extra.preinstallRnId < 0 then
      if t_extra.preinstallRnTk and customRoomName and t_extra.preinstallRnTk == string.sub(gFunc_getmd5(customRoomName), 1, 8) then
        roomName = customRoomName
      end
      local preiRoomNameTb = self:GetRoomNameById(t_extra.preinstallRnId)
      if "table" == type(preiRoomNameTb) then
        roomName = preiRoomNameTb.name
      end
    elseif t_extra.preinstallRnId > 0 then
      local preiRoomNameTb = self:GetRoomNameById(t_extra.preinstallRnId)
      if "table" == type(preiRoomNameTb) then
        roomName = preiRoomNameTb.name
      end
    end
  end
  if not roomName or roomName == "" then
    roomName = self:TransShowRoomName(hostName, mapName, label)
  end
  return roomName or ""
end

function PreinstallRoomNameMgrNew:TransShowRoomName(hostName, mapName, label)
  local roomName
  if (not roomName or roomName == "") and hostName then
    local trimStr = string_trim(tostring(hostName))
    roomName = GetS("28838", DefMgr:filterString(trimStr), GetInst("MapKindMgr"):GetKindName(label) or "")
  end
  if not roomName or roomName == "" then
    roomName = mapName
  end
  return roomName or ""
end

function PreinstallRoomNameMgrNew:GetRandomOfficalRole(keyStr)
  local randomSkinIds = {
    21,
    4,
    3,
    63
  }
  keyStr = tostring(keyStr)
  local numStr = string.match(keyStr, "(%d+)")
  local num = tonumber(numStr) or 0
  local randomSkinNum = #randomSkinIds
  if 0 < randomSkinNum then
    local index = num % randomSkinNum + 1
    local skinId = randomSkinIds[index]
    local def = DefMgr:getRoleSkinDef(skinId)
    if def and def.Name and def.Head then
      return def.Name, def.Head
    end
  end
  return GetS(3522), 1
end

function PreinstallRoomNameMgrNew:ParseRoomNameFromDesc(roomDesc)
  local roomType = GetInst("RoomService"):GetRoomType(roomDesc)
  if roomType == AllRoomManager.RoomType.Normal then
    roomDesc = AllRoomManager:TransHttpNormalRoomNotAdd(roomDesc)
    local hostName = roomDesc.ownername or "\231\165\158\231\167\152\231\142\169\229\174\182"
    return self:TransShowP2PRoomName(hostName, nil, roomDesc.gamelabel, roomDesc.extraData, roomDesc.roomname)
  elseif roomType == AllRoomManager.RoomType.CloudServer then
    local hostName = roomDesc.nick_name or "\231\165\158\231\167\152\231\142\169\229\174\182"
    if GetInst("RoomService"):IsOfficialRoomByRoomID(roomDesc._k_) then
      local randomName = self:GetRandomOfficalRole(roomDesc._k_)
      hostName = randomName or hostName
    end
    return self:TransShowRoomName(hostName, roomDesc.map_name, roomDesc.label)
  elseif roomType == AllRoomManager.RoomType.QuickupCloudServer then
    if GetInst("SocialHallDataMgr") and GetInst("SocialHallDataMgr"):IsSocialMap(roomDesc.aid) then
      return GetS(28850)
    end
    local hostName = roomDesc.nick_name or "\231\165\158\231\167\152\231\142\169\229\174\182"
    if GetInst("RoomService"):IsOfficialRoomByRoomID(roomDesc.roomid) then
      local randomName = self:GetRandomOfficalRole(roomDesc.roomid)
      hostName = randomName or hostName
    end
    local label = 0
    if mapservice.map_info_trans_cache[roomDesc.aid] then
      label = mapservice.map_info_trans_cache[roomDesc.aid].label
    end
    return self:TransShowRoomName(hostName, roomDesc.room_name, label)
  end
  return ""
end

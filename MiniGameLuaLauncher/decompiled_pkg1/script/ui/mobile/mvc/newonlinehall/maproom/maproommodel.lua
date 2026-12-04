local MapRoomModel = Class("MapRoomModel", ClassList.UIBaseModel)

function MapRoomModel:Create(param)
  return ClassList.MapRoomModel.new(param)
end

function MapRoomModel:Init()
  self.roomCaches = {}
  self.requestQuickJoinStatus = false
  self.downAutoJumpCreate = false
  self.SortValueArgment = 1 / math.sqrt(2 * math.pi)
end

function MapRoomModel:Reset()
  self:SetRequestQuickJoinStatus(false)
  self:ClearRoomCache()
  self.downAutoJumpCreate = false
end

function MapRoomModel:ClearRoomCache()
  self.roomCaches = {}
  RoomRoomBoxMapRoomUpdateTaskData = {}
end

function MapRoomModel:CreateQuickupRentCache()
  return {
    type = AllRoomManager.RoomType.QuickupCloudServer,
    roomname = "",
    netIconType = 2,
    maintain = 0,
    hasAvatar = 0,
    qxlimit = 0,
    password = "",
    ver = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()),
    platform = 1,
    ownername = GetS(3522),
    nplayers = 1,
    maxplayers = 6,
    gender = 0,
    showuin = "1000_1",
    owneruin = 1000,
    off = false,
    gamelabel = 1,
    isCollect = false,
    ownericon = 1,
    ownericonframe = 1,
    hrl_ori_sort_f = 1,
    hrl_ori_sort_e = 1,
    hrl_ori_sort_v = 0.3520653267643
  }
end

function MapRoomModel:AllCloudABSwitch()
  return IsEnterFromCloudServer()
end

function MapRoomModel:UpdateRoomCache(roomList, prinum)
  self:ClearRoomCache()
  local mapwid = self:GetIncomingParam().mapInfo.owid
  prinum = prinum or 0
  local roomCaches = {}
  local normalRoomCaches = {}
  local cloudRoomCaches = {}
  local allCloudABSwitch = self:AllCloudABSwitch()
  local hasCanUseRoom = false
  for mindex, roomDesc in ipairs(roomList) do
    while true do
      local cacheInfo = {}
      local roomType = GetInst("RoomService"):GetRoomType(roomDesc)
      if roomType == AllRoomManager.RoomType.Normal then
        if roomDesc.map_type == tostring(mapwid) then
          if g_roomFrameNormalRoomState then
            if NormalRoomFilterRuleFunc(roomDesc) >= 6 or not IsNeedInsertRoomShowList(roomDesc, 2) then
              if mindex <= prinum then
                table.insert(roomCaches, cacheInfo)
              else
                table.insert(normalRoomCaches, cacheInfo)
              end
            end
          elseif mindex <= prinum then
            table.insert(roomCaches, cacheInfo)
          else
            table.insert(normalRoomCaches, cacheInfo)
          end
        else
          roomDesc = nil
        end
      elseif roomType == AllRoomManager.RoomType.CloudServer then
        if roomDesc.fromowid == mapwid or roomDesc.wid == mapwid then
          if mindex <= prinum then
            table.insert(roomCaches, cacheInfo)
          else
            table.insert(cloudRoomCaches, cacheInfo)
          end
        else
          roomDesc = nil
        end
      elseif roomType == AllRoomManager.RoomType.QuickupCloudServer then
        repeat
          do break end -- pseudo-goto
          if allCloudABSwitch then
            roomDesc = nil
        until true
        elseif tostring(roomDesc.aid) == tostring(mapwid) then
          cacheInfo = self:CreateQuickupRentCache()
          if mindex <= prinum then
            table.insert(roomCaches, cacheInfo)
          else
            table.insert(cloudRoomCaches, cacheInfo)
          end
        else
          roomDesc = nil
        end
      else
        roomDesc = nil
      end
      if not roomDesc then
        break
      end
      if roomType == AllRoomManager.RoomType.QuickupCloudServer then
        hasCanUseRoom = hasCanUseRoom or AllRoomManager:CheckRoomDescCondition(roomDesc, roomType)
        cacheInfo.roomDesc = roomDesc
        cacheInfo.type = roomType
        cacheInfo.roomname = roomDesc.room_name
        cacheInfo.nplayers = roomDesc.player_num or 0
        cacheInfo.maxplayers = roomDesc.room_cap or 6
        cacheInfo.ver = roomDesc.roomVersion
        cacheInfo.owneruin = roomDesc.uin
        cacheInfo.ownername = roomDesc.nick_name or cacheInfo.ownername
        if roomDesc.is_cloud then
          local list = utils.split(roomDesc.roomId, "_")
          if list and 0 < #list then
            local owneruin = tonumber(list[1])
            cacheInfo.owneruin = owneruin
          end
          if roomDesc.uinList then
            cacheInfo.nplayers = #roomDesc.uinList or 0
          end
          cacheInfo.ver = roomDesc.roomVersion
          cacheInfo.maxplayers = roomDesc.cap
        end
        do
          local f, v, e = self:CalculateSortValue(cacheInfo)
          cacheInfo.hrl_ori_sort_f = f
          cacheInfo.hrl_ori_sort_v = v
          cacheInfo.hrl_ori_sort_e = e
        end
        break
      end
      hasCanUseRoom = hasCanUseRoom or AllRoomManager:CheckRoomDescCondition(roomDesc, roomType)
      cacheInfo.roomDesc = roomDesc
      cacheInfo.type = roomType
      cacheInfo.roomname = roomDesc.room_name or roomDesc.roomname or ""
      cacheInfo.owneruin = roomDesc.owneruin
      cacheInfo._k_ = roomDesc._k_
      cacheInfo.showuin = ""
      if roomDesc.owneruin then
        cacheInfo.showuin = getShortUin(roomDesc.owneruin)
      elseif roomDesc._k_ then
        local ruin, rid = getRoomUinAndRoomID(roomDesc._k_)
        if ruin then
          cacheInfo.showuin = ruin .. "-" .. rid
        end
      end
      cacheInfo.isnearby = roomDesc.isnearby and 0 < roomDesc.isnearby
      cacheInfo.locked = roomDesc.locked
      cacheInfo.isServer = roomDesc.isServer
      cacheInfo.platform = not (roomDesc.isServer == nil or roomDesc.isServer) and 2 or 1
      cacheInfo.maxplayers = roomDesc.maxplayers or roomDesc.player_max
      cacheInfo.nplayers = roomDesc.nplayers or roomDesc.player_count or 0
      cacheInfo.off = roomDesc.stat and roomDesc.stat == 0
      cacheInfo.netIconType = roomDesc.op_stat and 3 or roomDesc.stat and roomDesc.stat + 1 or 0
      cacheInfo.lastPing = roomDesc.lastPing
      cacheInfo.maintain = roomDesc.maintain or 0
      cacheInfo.password = roomDesc.password or ""
      cacheInfo.qxlimit = 0
      cacheInfo.ver = ""
      if roomDesc.extraData then
        local t_extra = JSON:decode(roomDesc.extraData)
        if t_extra then
          cacheInfo.ver = t_extra.version
          cacheInfo.uniqueCode = t_extra.uniqueCode
          if t_extra.platform then
            if t_extra.platform == 1 then
              cacheInfo.platform = 2
            else
              cacheInfo.platform = 3
            end
          end
          if t_extra.limit == 6 then
            cacheInfo.qxlimit = 6
          elseif t_extra.limit == 7 then
            cacheInfo.qxlimit = 7
          end
          cacheInfo.gender = t_extra.gender
          cacheInfo.style = t_extra.style
        end
      elseif roomDesc.ver then
        cacheInfo.ver = roomDesc.ver
      end
      cacheInfo.gender = cacheInfo.gender or roomDesc.gender or 0
      cacheInfo.isCollect = false
      cacheInfo.gamelabel = roomDesc.gamelabel or roomDesc.label
      cacheInfo.open_svr = roomDesc.open_svr
      cacheInfo.widblocked = roomDesc.widblocked
      cacheInfo.ownername = roomDesc.ownername or roomDesc.nick_name or "\231\165\158\231\167\152\231\142\169\229\174\182"
      cacheInfo.ownericon = roomDesc.ownericon or roomDesc.head_id or 1
      cacheInfo.ownericonframe = roomDesc.ownericonframe or 1
      cacheInfo.hasAvatar = roomDesc.hasAvatar or 0
      cacheInfo.connect_mode = roomDesc.connect_mode
      do
        local f, v, e = self:CalculateSortValue(cacheInfo)
        cacheInfo.hrl_ori_sort_f = f
        cacheInfo.hrl_ori_sort_v = v
        cacheInfo.hrl_ori_sort_e = e
      end
      break
    end
  end
  
  local function sortfunc(a, b)
    if a.hrl_ori_sort_f == b.hrl_ori_sort_f then
      if a.hrl_ori_sort_v == b.hrl_ori_sort_v then
        return a.hrl_ori_sort_e > b.hrl_ori_sort_e
      else
        return a.hrl_ori_sort_v > b.hrl_ori_sort_v
      end
    else
      return a.hrl_ori_sort_f > b.hrl_ori_sort_f
    end
  end
  
  table.sort(normalRoomCaches, sortfunc)
  table.sort(cloudRoomCaches, sortfunc)
  if not GetShowCloudRoomABTest() and (allCloudABSwitch or not hasCanUseRoom and GetInst("RoomService"):CheckMapSupportQuickupRent(mapwid)) then
    local cacheInfo = self:CreateQuickupRentCache()
    cacheInfo.type = AllRoomManager.RoomType.QuickupCloudServer
    cacheInfo.roomDesc = nil
    table.insert(roomCaches, 1, cacheInfo)
  end
  for index, cacheInfo in ipairs(roomCaches) do
    if cacheInfo.type == AllRoomManager.RoomType.QuickupCloudServer then
      if cacheInfo.roomDesc == nil then
        cacheInfo.reportv = {
          oID = "JoinCloudRoom",
          slot = index,
          cid = mapwid
        }
      else
        cacheInfo.reportv = {
          oID = "CloudRoomCard",
          slot = index,
          cid = mapwid
        }
      end
    else
      cacheInfo.reportv = AllRoomManager:CalculateRoomDescReportTb(cacheInfo.roomDesc, index)
    end
  end
  local norIdx, csIdx = 0, 0
  local curOffset = #roomCaches
  local pairnum, panum, pbnum = 6, 4, 2
  while true do
    if panum > curOffset % pairnum then
      if cloudRoomCaches[csIdx + 1] then
        table.insert(roomCaches, cloudRoomCaches[csIdx + 1])
        csIdx = csIdx + 1
      elseif normalRoomCaches[norIdx + 1] then
        table.insert(roomCaches, normalRoomCaches[norIdx + 1])
        norIdx = norIdx + 1
      else
        break
      end
    elseif normalRoomCaches[norIdx + 1] then
      table.insert(roomCaches, normalRoomCaches[norIdx + 1])
      norIdx = norIdx + 1
    elseif cloudRoomCaches[csIdx + 1] then
      table.insert(roomCaches, cloudRoomCaches[csIdx + 1])
      csIdx = csIdx + 1
    else
      break
    end
    curOffset = #roomCaches
    if roomCaches[curOffset] then
      if roomCaches[curOffset].type == AllRoomManager.RoomType.QuickupCloudServer then
        roomCaches[curOffset].reportv = {
          oID = "CloudRoomCard",
          slot = curOffset,
          cid = mapwid
        }
      else
        roomCaches[curOffset].reportv = AllRoomManager:CalculateRoomDescReportTb(roomCaches[curOffset].roomDesc, curOffset)
      end
    end
  end
  if GetShowCloudRoomABTest() then
    local function newSortfunc(a, b)
      if a.nplayers == a.maxplayers and b.nplayers == b.maxplayers then
        return (a.roomDesc.createtime or ConvertTimeToStamp(a.roomDesc.create_time)) > (b.roomDesc.createtime or ConvertTimeToStamp(b.roomDesc.create_time))
      elseif a.nplayers ~= a.maxplayers and b.nplayers ~= b.maxplayers then
        if a.nplayers == b.nplayers then
          return (a.roomDesc.createtime or ConvertTimeToStamp(a.roomDesc.create_time)) > (b.roomDesc.createtime or ConvertTimeToStamp(b.roomDesc.create_time))
        else
          return a.nplayers > b.nplayers
        end
      else
        return a.nplayers ~= a.maxplayers
      end
    end
    
    table.sort(roomCaches, newSortfunc)
  end
  self.roomCaches = roomCaches
end

function MapRoomModel:CalculateSortValue(cacheInfo)
  local f, v, e = 0, 0, 0
  local ping = cacheInfo.lastPing or 50
  local plyScal = cacheInfo.nplayers / (cacheInfo.maxplayers or 6)
  local myVer = math.floor(GetClientInfo():GetClientVersion() / 256)
  local roomVer = math.floor(GetClientInfo():clientVersionFromStr(cacheInfo.ver) / 256)
  local isFailRoom = 1 < plyScal or myVer ~= roomVer or 300 < ping
  if not isFailRoom then
    local em = math.pow(plyScal - 0.5, 2) * -0.5
    local fixArg = 100 <= ping and 100 / ping or 1
    f = 1
    v = fixArg * self.SortValueArgment * math.exp(em)
    e = (cacheInfo.ispreparing and 1 or 0) + (1 - plyScal)
  end
  return f, v, e
end

function MapRoomModel:GetRoomCaches()
  return self.roomCaches or {}
end

function MapRoomModel:GetRoomCacheByIndex(index)
  return self.roomCaches[index]
end

function MapRoomModel:SetRequestQuickJoinStatus(value)
  self.requestQuickJoinStatus = value
end

function MapRoomModel:SetDownAutoJumpCreate(value)
  self.downAutoJumpCreate = value
end

function MapRoomModel:GetDownAutoJumpCreate(value)
  return self.downAutoJumpCreate
end

function MapRoomModel:UpdateRoomCacheByIndex(index, info)
  if 0 < index and index <= #self.roomCaches then
    self.roomCaches[index] = info
  end
end

function MapRoomModel:RemoveRoomCacheByIndex(index)
  debugRoomLog("\230\184\133\231\169\186\230\149\176\230\141\174[RemoveRoomCacheByIndex]index=", index)
  for i, v in ipairs(self.roomCaches) do
    if index == i then
      table.remove(self.roomCaches, i)
      break
    end
  end
end

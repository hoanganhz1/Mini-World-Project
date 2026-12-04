local CloudServerLobbyModel = Class("CloudServerLobbyModel", ClassList.UIBaseModel)

function CloudServerLobbyModel:Create(param)
  return ClassList.CloudServerLobbyModel.new(param)
end

function CloudServerLobbyModel:Init()
  self.data.SubTab = 1
  self.data.MyServerList = {}
  self.data.MyAsHostMapInfos = {}
  self.data.MyLastJoinRoom = 0
  self.data.MyPullRoomNum = 0
  self.data.MyPullRoomFromFlag = "RECENTLY_OPENED_MAP"
  self.data.ResetRoom = ""
  self.data.CurRoomListType = "cloudroom"
  self.data.t_RoomDownThumbnail = nil
  self.data.Room_List_Max_Num = 20
  self.data.RoomListNeedResetPos = true
  self.data.CurRoomListType = "RoomLobby"
  self.data.RoomThumbnailDir = "data/http/thumbs/"
  self.data.curSelectRecentlyMapInfo = {}
  self.data.t_RoomDownThumbnail = {
    beginIndex = 0,
    list = {}
  }
  self.data.RecentCSRoomInfo = {}
  self.data.CSMaxVersion = "0.0.0"
  self.data.ExtraData = {}
  self.data.currFilterIndex = 1
  self.data.showFilterBtns = false
  self.data.indexTab = {}
  self.data.tagIsFinish = false
  self.data.tag_page = 0
  self.data.tag_size = 20
  self.data.tag_count = 0
  self.data.collectTagList = {}
end

function CloudServerLobbyModel:SyncRefreshMyRecentlyOpenedWorldList()
  local MyRecentlyNeedOwids = {}
  local Temps = {}
  local recentlyOpenedWorldList = AccountManager:getMyRecentlyOpenedWorldList()
  if recentlyOpenedWorldList then
    local ret = recentlyOpenedWorldList:loadRecentlyPlayedMaps()
    if ret then
      local num = recentlyOpenedWorldList:GetWorldListRecentlyNum()
      if 0 < num then
        local tmp = {}
        for i = 0, num - 1 do
          local worldInfo = recentlyOpenedWorldList:GetWorldListRecentlyByIndex(i)
          local item = {
            map_type = worldInfo.m_mapType,
            thumbnail_url = worldInfo.m_thumbnailUrl,
            thumbnail_md5 = worldInfo.m_thumbnailMd5,
            map_name = worldInfo.m_mapName,
            room_count = 0,
            time = worldInfo.m_time
          }
          table.insert(Temps, item)
          table.insert(MyRecentlyNeedOwids, tonumber(item.map_type))
        end
      end
    end
  end
  if next(MyRecentlyNeedOwids) then
    local nilIds = {}
    local maps = GetInst("NSearchPlatformService"):SyncReqMapInfo(MyRecentlyNeedOwids, nil, true, true) or {}
    local kva = {}
    for index, value in ipairs(maps) do
      kva[tostring(value.owid)] = value
    end
    local simpleInfo = GetInst("RoomService"):GetRoomMapsByWids(MyRecentlyNeedOwids) or {}
    local kvb = {}
    for index, value in ipairs(simpleInfo) do
      if value.map_type then
        kvb[tostring(value.map_type)] = value
      end
    end
    for index, value in ipairs(Temps) do
      local key = tostring(value.map_type)
      if kva[key] then
        value.map_info = kva[key]
        value.map_name = kva[key].name
      end
      if kvb[key] then
        if value.thumbnail_url == "" then
          value.thumbnail_url = kvb[key].thumbnail or value.thumbnail_url
          value.thumbnail_md5 = ""
        end
        value.room_count = kvb[key].room_count or value.room_count
        if value.map_name == "" then
          value.map_name = kvb[key].map_name
        end
        value.label = kvb[key].label or 1
      end
      if value.map_name == "" then
        value.map_name = "******"
      end
    end
  end
  return Temps
end

function CloudServerLobbyModel:SetHostRecentlyMapinfos(mapinfos)
  self.data.MyAsHostMapInfos = mapinfos
end

function CloudServerLobbyModel:GetHostRecentlyMapinfos()
  return self.data.MyAsHostMapInfos
end

function CloudServerLobbyModel:GetHostRecentlyMapInfoByOwid(owid)
  for i = 1, #self.data.MyAsHostMapInfos do
    local mapinfo = self.data.MyAsHostMapInfos[i]
    if mapinfo.owid == owid then
      return mapinfo
    end
  end
end

function CloudServerLobbyModel:SetPullRoomNum(num)
  self.data.MyPullRoomNum = num
end

function CloudServerLobbyModel:IsRecentlyOpenedMapRoom(maptype)
  local recentlyOpenedWorldList = AccountManager:getMyRecentlyOpenedWorldList()
  if recentlyOpenedWorldList then
    local ret = recentlyOpenedWorldList:loadLastJoinRoomInfo()
    if ret then
      local ret = recentlyOpenedWorldList:GetCacheHostUinRecently()
      if ret and ret.m_mapType == maptype and ret.m_roomid == 0 then
        return true
      end
    end
  end
end

function CloudServerLobbyModel:GetTagIsFinished()
  return self.data.tagIsFinish
end

function CloudServerLobbyModel:GetTagPage()
  return self.data.tag_page
end

function CloudServerLobbyModel:GetTagSize()
  return self.data.tag_size
end

function CloudServerLobbyModel:SetCollectTagsData(data)
  if #data < self.data.tag_size then
    self.data.tagIsFinish = true
  end
  self.data.tag_page = self.data.tag_page + 1
  self.data.tag_count = self.data.tag_count + #data
  for i, v in ipairs(data) do
    table.insert(self.data.collectTagList, v)
  end
end

function CloudServerLobbyModel:GetCollectTagsData()
  return self.data.collectTagList or {}
end

function CloudServerLobbyModel:GetTagDataByTagID(id)
  for i, v in ipairs(self.data.collectTagList) do
    if v.tag_id == id then
      return v
    end
  end
end

function CloudServerLobbyModel:ResetTagInfo()
  self.data.tagIsFinish = false
  self.data.tag_page = 0
  self.data.tag_size = 20
  self.data.tag_count = 0
  self.data.collectTagList = {}
end

function CloudServerLobbyModel:SetTagMapInfo(maps)
  for i, v in ipairs(maps) do
    local owid = v.owid
    for index, value in ipairs(self.data.collectTagList) do
      if owid == value.map_id then
        value.mapInfo = v
      end
    end
  end
end

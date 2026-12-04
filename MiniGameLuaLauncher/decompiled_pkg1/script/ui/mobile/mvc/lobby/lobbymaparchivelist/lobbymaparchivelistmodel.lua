local lobbyMapArchiveListModel = Class("lobbyMapArchiveListModel", ClassList.UIBaseModel)

function lobbyMapArchiveListModel:Create(param)
  return ClassList.lobbyMapArchiveListModel.new(param)
end

function lobbyMapArchiveListModel:Init()
  self.data.SearchSelectedMapOwid = ""
  self.data.SearchSelectedRoomOwUin = 0
  self.data.LobbyFrame_FirstShow = true
  self.data.MainFilterType = self.define.TOP_SELECTED_CLASSIFY.MY_ALL
  self.data.SubFilterType = self.define.SUB_TAB_CLASSIFY.ALL
  self.data.MapArchiveListData = {}
  self.data.reqFavoriousMapList = {}
  self.data.reqHistoryMapList = {}
  self.data.reqPopularMapList = {}
  self.data.MyAllMapArchiveListData = {}
  self.data.NotUpLoadMapArchiveList = {}
  self.data.UpLoadedMapArchiveList = {}
  self.data.DownLoadMapArchiveList = {}
  self.data.PopularMapArchiveList = {}
  self.data.FavoritesMapArchiveList = {}
  self.data.HistoryMapArchiveList = {}
  self.data.AbnormalMapArchiveList = {}
  self.data.GuideStep = 0
  self.data.downloadMapNums = 0
  self.data.recommandMapNums = 0
  self.data.PopularMapArchiveListMaxLength = 200
  self.data.scrollOffset = 0
  self.data.selectCellIdx = 1
  self:initRoleData()
end

function lobbyMapArchiveListModel:MapArchiveListChanged()
  self.data.MapArchiveListData = GetInst("lobbyDataManager"):GetArchiveListData()
end

function lobbyMapArchiveListModel:SetSearchSelectedMapOwid(mapOwid)
  self.data.SearchSelectedMapOwid = mapOwid
end

function lobbyMapArchiveListModel:GetSearchSelectedMapOwid()
  return self.data.SearchSelectedMapOwid
end

function lobbyMapArchiveListModel:SetSearchSelectedRoomOwUin(roomOwUin)
  self.data.SearchSelectedRoomOwUin = roomOwUin
end

function lobbyMapArchiveListModel:GetSearchSelectedRoomOwUin()
  return self.data.SearchSelectedRoomOwUin
end

function lobbyMapArchiveListModel:SetLobbyFrameShowFlag(showFlag)
  self.data.LobbyFrame_FirstShow = showFlag
end

function lobbyMapArchiveListModel:GetLobbyFrameShowFlag()
  return self.data.LobbyFrame_FirstShow
end

function lobbyMapArchiveListModel:SetMainnFilterType(mainFilter)
  self.data.MainFilterType = mainFilter
end

function lobbyMapArchiveListModel:GetMainFilterType()
  return self.data.MainFilterType
end

function lobbyMapArchiveListModel:SetSubFilterType(subFilter)
  self.data.SubFilterType = subFilter
end

function lobbyMapArchiveListModel:GetSubFilterType()
  return self.data.SubFilterType
end

function lobbyMapArchiveListModel:CheckDataIsValid()
  local archdata = self.data.MapArchiveListData
  if not archdata or not next(archdata) then
    self.data.MapArchiveListData = GetInst("lobbyDataManager"):GetArchiveListData()
  end
end

function lobbyMapArchiveListModel:GetArchiveListDataByFilterType(FilterType, bForceRefresh)
  if FilterType == self.define.SUB_TAB_CLASSIFY.ALL then
    if bForceRefresh ~= false then
      self:CheckDataIsValid()
    end
    return self:GetMyAllArchiveMapListData(bForceRefresh)
  elseif FilterType == self.define.SUB_TAB_CLASSIFY.NOT_UPLOAD then
    return self:GetNotUpLoadArchiveMapListData(bForceRefresh)
  elseif FilterType == self.define.SUB_TAB_CLASSIFY.UPLOADED then
    return self:GetUpLoadArchiveMapListData(bForceRefresh)
  elseif FilterType == self.define.SUB_TAB_CLASSIFY.HISTORY then
    return self:GetHistoryArchiveMapListData(bForceRefresh)
  elseif FilterType == self.define.SUB_TAB_CLASSIFY.DOWNLOAD then
    if bForceRefresh ~= false then
      self:CheckDataIsValid()
    end
    return self:GetDownLoadArchiveMapListData(bForceRefresh)
  elseif FilterType == self.define.SUB_TAB_CLASSIFY.POPULAR then
    if bForceRefresh ~= false then
      self:CheckDataIsValid()
    end
    return self:GetPopularArchiveMapListData(bForceRefresh)
  elseif FilterType == self.define.SUB_TAB_CLASSIFY.FAVORITES then
    return self:GetFavoritesArchiveMapListData(bForceRefresh)
  elseif FilterType == self.define.SUB_TAB_CLASSIFY.ABNORMAL then
    return self:GetAbnormalArchiveMapListData(bForceRefresh)
  end
end

function lobbyMapArchiveListModel:GetMyAllArchiveMapListData(bForceRefresh)
  if bForceRefresh == nil or bForceRefresh == true then
    self.data.MyAllMapArchiveListData = {}
    if self.data.MapArchiveListData and next(self.data.MapArchiveListData) then
      local cloudArchiveIsEnable = GetInst("CloudArchiveService"):CheckIsCloudArchiveEnable()
      local archiveMapListNum = #self.data.MapArchiveListData
      local r_index = 1
      for i = 1, archiveMapListNum do
        local mapid = self.data.MapArchiveListData[i].worldid
        if not GetInst("CloudArchiveService"):CheckIsUploadingArchive(mapid) then
          local worldInfo = AccountManager:findWorldDesc(mapid)
          if worldInfo and not self:IsDownLoadMapArchive(worldInfo) and worldInfo._specialType ~= 1 then
            local isCloudArchive = worldInfo.iCloudArchive == 1
            if worldInfo.iCloudArchive == nil or worldInfo.iCloudArchive == 0 or worldInfo.iCloudArchive == 1 and cloudArchiveIsEnable or IsStandAloneMode() then
              local createtime = worldInfo.createtime or 0
              local edittime = GetInst("lobbyDataManager"):GetLastEditTime(mapid)
              table.insert(self.data.MyAllMapArchiveListData, {
                createtime = createtime,
                edittime = edittime,
                index = r_index,
                worldid = mapid,
                isCloudArchive = isCloudArchive
              })
              r_index = r_index + 1
            end
          end
        end
      end
    end
    table.sort(self.data.MyAllMapArchiveListData, function(a, b)
      local timea = math.max(a.createtime, a.edittime)
      local timeb = math.max(b.createtime, b.edittime)
      return timea > timeb
    end)
    for index, item in ipairs(self.data.MyAllMapArchiveListData) do
      item.index = index
      if gCurrentSelectWorldId == item.worldid then
        GetInst("lobbyDataManager"):SetCurSelectedArchiveIndex(index)
      end
    end
  end
  return self.data.MyAllMapArchiveListData
end

function lobbyMapArchiveListModel:GetNotUpLoadArchiveMapListData(bForceRefresh)
  print("====lobbyMapArchiveListModel:GetNotUpLoadArchiveMapListData====")
  if bForceRefresh == nil or bForceRefresh == true then
    self.data.NotUpLoadMapArchiveList = {}
    if self.data.MapArchiveListData and next(self.data.MapArchiveListData) then
      local archiveMapListNum = #self.data.MapArchiveListData
      local r_index = 1
      for i = 1, archiveMapListNum do
        local worldInfo = AccountManager:findWorldDesc(self.data.MapArchiveListData[i].worldid)
        if worldInfo and not self:IsDownLoadMapArchive(worldInfo) and (worldInfo.open == 0 or worldInfo.open ~= 0 and self:isInCheck(worldInfo)) and worldInfo._specialType ~= 1 then
          local createtime = worldInfo.createtime or 0
          table.insert(self.data.NotUpLoadMapArchiveList, {
            index = r_index,
            worldid = self.data.MapArchiveListData[i].worldid,
            createtime = createtime
          })
          r_index = r_index + 1
        end
      end
    end
    table.sort(self.data.NotUpLoadMapArchiveList, function(a, b)
      local timea = a.createtime
      local timeb = b.createtime
      return timea > timeb
    end)
    for index, item in ipairs(self.data.NotUpLoadMapArchiveList) do
      item.index = index
      if gCurrentSelectWorldId == item.worldid then
        GetInst("lobbyDataManager"):SetCurSelectedArchiveIndex(index)
      end
    end
  end
  return self.data.NotUpLoadMapArchiveList
end

function lobbyMapArchiveListModel:GetUpLoadArchiveMapListData(bForceRefresh)
  print("====lobbyMapArchiveListModel:GetUpLoadArchiveMapListData====")
  if bForceRefresh == nil or bForceRefresh == true then
    self.data.UpLoadedMapArchiveList = {}
    if self.data.MapArchiveListData and next(self.data.MapArchiveListData) then
      local archiveMapListNum = #self.data.MapArchiveListData
      local r_index = 1
      for i = 1, archiveMapListNum do
        local worldInfo = AccountManager:findWorldDesc(self.data.MapArchiveListData[i].worldid)
        if worldInfo and not self:IsDownLoadMapArchive(worldInfo) and (worldInfo.open == 1 or worldInfo.open == 2) and worldInfo._specialType ~= 1 and not self:IsAbnormalMap(worldInfo) and not self:isInCheck(worldInfo) then
          local createtime = worldInfo.createtime or 0
          local edittime = GetInst("lobbyDataManager"):GetLastEditTime(self.data.MapArchiveListData[i].worldid)
          table.insert(self.data.UpLoadedMapArchiveList, {
            index = r_index,
            worldid = self.data.MapArchiveListData[i].worldid,
            createtime = createtime,
            edittime = edittime
          })
          r_index = r_index + 1
        end
      end
    end
    table.sort(self.data.UpLoadedMapArchiveList, function(a, b)
      local timea = math.max(a.createtime, a.edittime)
      local timeb = math.max(b.createtime, b.edittime)
      return timea > timeb
    end)
    for index, item in ipairs(self.data.UpLoadedMapArchiveList) do
      item.index = index
      if gCurrentSelectWorldId == item.worldid then
        GetInst("lobbyDataManager"):SetCurSelectedArchiveIndex(index)
      end
    end
  end
  return self.data.UpLoadedMapArchiveList
end

local function FindWorldidInRoomList(cloudArchivePlayedRecently, worldid)
  if cloudArchivePlayedRecently and next(cloudArchivePlayedRecently) then
    local archiveMapListNum = #cloudArchivePlayedRecently
    for i = 1, archiveMapListNum do
      local isHome = false
      local cell = cloudArchivePlayedRecently[i]
      if cell.wid == worldid then
        cell.worldid = cell.wid
        cell.isCloudArchive = true
        local o_uin, roomid = getRoomUinAndRoomID(cell.m_mapType)
        if o_uin ~= AccountManager:getUin() then
          local remoteData = GetInst("CloudArchiveService"):GetOtherPlayerArchiveData(cell.m_mapType, nil, true)
          if remoteData then
            cell.room_name = remoteData.room_name or cell.room_name
          end
        end
        return cell
      end
    end
  end
  return nil
end

local function getWorldDesc(worldId)
  local worldDesc = AccountManager:findWorldDesc(worldId)
  print("get worldDesc is ", worldDesc)
  local serMapInfo
  if not worldDesc then
    serMapInfo = mapservice.mapInfoCache[worldId]
  end
  return serMapInfo
end

function lobbyMapArchiveListModel:GetHistoryArchiveMapListData(bForceRefresh)
  print("====lobbyMapArchiveListModel:GetHistoryArchiveMapListData====")
  if bForceRefresh == nil or bForceRefresh == true then
    self.data.HistoryMapArchiveList = {}
    self.data.reqHistoryMapList = GetInst("lobbyService"):GetMyHistoryMapLists()
    local cloudArchivePlayedRecently = GetInst("CloudArchiveService"):GetPlayedRecently()
    if #self.data.reqHistoryMapList == 0 and #cloudArchivePlayedRecently == 0 then
      return self.data.HistoryMapArchiveList
    end
    local cloudArchiveIsEnable = GetInst("CloudArchiveService"):CheckIsCloudArchiveEnable()
    local r_index = 1
    if self.data.reqHistoryMapList and next(self.data.reqHistoryMapList) then
      local archiveMapListNum = #self.data.reqHistoryMapList
      for i = 1, archiveMapListNum do
        local isHome = false
        local worldid = self.data.reqHistoryMapList[i]
        isHome = HomelandCallModuleScript("HomelandCommonModule", "IsHomeLandWorldById", worldid)
        local IsSocialMap = GetInst("SocialHallDataMgr"):IsSocialMap(worldid)
        local worldDesc = getWorldDesc(worldid)
        local isOpen = true
        if worldDesc and worldDesc.open ~= 1 then
          isOpen = false
        end
        if not IsNewbieWorld(worldid) and not isHome and not IsSocialMap and isOpen then
          local roomData = FindWorldidInRoomList(cloudArchivePlayedRecently, worldid)
          if roomData then
            roomData.index = r_index
            table.insert(self.data.HistoryMapArchiveList, roomData)
            r_index = r_index + 1
          else
            local worldInfo = AccountManager:findWorldDesc(worldid)
            local serMapInfo = mapservice.mapInfoCache and mapservice.mapInfoCache[worldid]
            if not cloudArchiveIsEnable and (worldInfo and worldInfo.iCloudArchive == 1 or serMapInfo and serMapInfo.iCloudArchive ~= 0) then
            else
              table.insert(self.data.HistoryMapArchiveList, {index = r_index, worldid = worldid})
              r_index = r_index + 1
            end
          end
        end
      end
    end
  end
  return self.data.HistoryMapArchiveList
end

function lobbyMapArchiveListModel:GetDownLoadArchiveMapListData(bForceRefresh)
  print("====lobbyMapArchiveListModel:GetHistoryArchiveMapListData====")
  if bForceRefresh == nil or bForceRefresh == true then
    self.data.DownLoadMapArchiveList = {}
    if self.data.MapArchiveListData and next(self.data.MapArchiveListData) then
      local archiveMapListNum = #self.data.MapArchiveListData
      local r_index = 1
      for i = 1, archiveMapListNum do
        local mapid = self.data.MapArchiveListData[i].worldid
        local worldInfo = AccountManager:findWorldDesc(mapid)
        if worldInfo and self:IsDownLoadMapArchive(worldInfo) and worldInfo._specialType ~= 1 then
          local downtime = GetInst("lobbyDataManager"):GetDownloadTime(worldInfo.fromowid)
          local edittime = GetInst("lobbyDataManager"):GetLastEditTime(mapid)
          table.insert(self.data.DownLoadMapArchiveList, {
            downtime = downtime,
            edittime = edittime,
            index = r_index,
            worldid = mapid
          })
          r_index = r_index + 1
        end
      end
    end
  end
  table.sort(self.data.DownLoadMapArchiveList, function(a, b)
    local timea = math.max(a.downtime, a.edittime)
    local timeb = math.max(b.downtime, b.edittime)
    return timea > timeb
  end)
  for index, item in ipairs(self.data.DownLoadMapArchiveList) do
    item.index = index
    if gCurrentSelectWorldId == item.worldid then
      GetInst("lobbyDataManager"):SetCurSelectedArchiveIndex(index)
    end
  end
  print("self.data.DownLoadMapArchiveList:", TableToStr(self.data.DownLoadMapArchiveList))
  return self.data.DownLoadMapArchiveList
end

function lobbyMapArchiveListModel:GetFavoritesArchiveMapListData(bForceRefresh)
  print("====lobbyMapArchiveListModel:GetFavoritesArchiveMapListData====")
  if bForceRefresh == nil or bForceRefresh == true then
    self.data.reqFavoriousMapList = GetInst("lobbyService"):GetMyFavoritesMapLists()
    self.data.FavoritesMapArchiveList = {}
    if #self.data.reqFavoriousMapList == 0 then
      return self.data.FavoritesMapArchiveList
    end
    if self.data.reqFavoriousMapList and next(self.data.reqFavoriousMapList) then
      local archiveMapListNum = #self.data.reqFavoriousMapList
      local r_index = 1
      for i = 1, archiveMapListNum do
        local isHome = false
        if self.data.reqHistoryMapList[i] then
          isHome = HomelandCallModuleScript("HomelandCommonModule", "IsHomeLandWorldById", self.data.reqHistoryMapList[i])
        end
        if not IsNewbieWorld(self.data.reqFavoriousMapList[i]) and not isHome then
          table.insert(self.data.FavoritesMapArchiveList, {
            index = r_index,
            worldid = self.data.reqFavoriousMapList[i]
          })
          r_index = r_index + 1
        end
      end
    end
  end
  return self.data.FavoritesMapArchiveList
end

function lobbyMapArchiveListModel:GetAbnormalArchiveMapListData(bForceRefresh)
  if bForceRefresh == nil or bForceRefresh == true then
    self.data.AbnormalMapArchiveList = {}
    local num = AccountManager:getMyWorldList():getNumWorld()
    local archiveMapListNum = #self.data.MapArchiveListData
    local r_index = 1
    local worldid, edittime, createtime
    for i = 1, archiveMapListNum do
      worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
      worldid = worldInfo.worldid
      if self:IsAbnormalMap(worldInfo) and not self:isInCheck(worldInfo) then
        createtime = worldInfo.createtime or 0
        edittime = GetInst("lobbyDataManager"):GetLastEditTime(worldid)
        table.insert(self.data.AbnormalMapArchiveList, {
          index = r_index,
          worldid = worldid,
          createtime = createtime,
          edittime = edittime
        })
        r_index = r_index + 1
      end
    end
    table.sort(self.data.AbnormalMapArchiveList, function(a, b)
      local timea = math.max(a.createtime, a.edittime)
      local timeb = math.max(b.createtime, b.edittime)
      return timea > timeb
    end)
    for index, item in ipairs(self.data.AbnormalMapArchiveList) do
      item.index = index
      if gCurrentSelectWorldId == item.worldid then
        GetInst("lobbyDataManager"):SetCurSelectedArchiveIndex(index)
      end
    end
  end
  return self.data.AbnormalMapArchiveList
end

function lobbyMapArchiveListModel:IsDownLoadMapArchive(worldInfo)
  return GetInst("lobbyDataManager"):IsDownLoadMapArchive(worldInfo)
end

function lobbyMapArchiveListModel:IsAbnormalMap(worldInfo)
  if not worldInfo then
    return false
  end
  local worldid = worldInfo.worldid
  local fromowid = worldInfo.fromowid
  local checkid = fromowid
  local opensvr = worldInfo.OpenSvr
  local worldopen = worldInfo.open
  local env_ = get_game_env()
  if checkid == 0 then
    checkid = worldid
  end
  if worldInfo and not self:IsDownLoadMapArchive(worldInfo) and worldInfo._specialType ~= 1 and worldopen ~= 0 then
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(checkid)
    local mapAppealStatus = MapAppealStatus(checkid)
    if mapIsBreakLaw == 2 or opensvr == 4 or opensvr == 14 then
      return true
    end
    if env_ < 10 and worldopen == 1 and opensvr == 2 then
      return true
    end
  end
  return false
end

function lobbyMapArchiveListModel:isInCheck(worldInfo)
  if not worldInfo then
    return false
  end
  local worldid = worldInfo.worldid
  local fromowid = worldInfo.fromowid
  local checkid = fromowid
  local opensvr = worldInfo.OpenSvr
  local worldopen = worldInfo.open
  local env_ = get_game_env()
  if checkid == 0 then
    checkid = worldid
  end
  local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(checkid)
  local mapAppealStatus = MapAppealStatus(checkid)
  if not (not (env_ < 10) or worldopen ~= 1 or self:IsDownLoadMapArchive(worldInfo)) and opensvr == 9 or worldopen ~= 0 and (mapIsBreakLaw == 1 or mapAppealStatus == 0) then
    return true
  end
  if env_ < 10 and worldopen == 1 and not self:IsDownLoadMapArchive(worldInfo) and opensvr == 0 then
    return true
  end
  return false
end

function lobbyMapArchiveListModel:IsFavoritesArchiveMap(worldInfo)
  for index = 1, #self.data.reqFavoriousMapList do
    if self.data.reqFavoriousMapList[index] == worldInfo.fromowid then
      return true
    end
  end
  return false
end

function lobbyMapArchiveListModel:IsHistoryArchiveMap(worldInfo)
  for index = 1, #self.data.reqHistoryMapList do
    if self.data.reqHistoryMapList[index] == worldInfo.fromowid then
      return true
    end
  end
  return false
end

function lobbyMapArchiveListModel:initRoleData()
  self.data.enterRandomAnim = {
    {100108},
    {100108, 100140},
    {100108, 100140}
  }
  self.data.clickRandomAnim = {
    {100108},
    {
      100163,
      100140,
      100158,
      100131
    },
    {
      100163,
      100140,
      100158,
      100131,
      100155
    }
  }
  self.data.randomAnim = {
    {},
    {100130, 100163},
    {
      100108,
      100130,
      100163
    }
  }
  self.data.idleTimeMax = 30
  self.data.idleTimeMin = 20
  self.data.initModelViewAngle = 0
  self.data.changeAnimTotalTime = 0
  self.data.changeAnimCountdown = 0
  self.data.changeAnimOffsetTime = 3
  self.data.changeAnimLastClickTime = 0
  self.data.curRoleViewAnimSeqID = nil
end

function lobbyMapArchiveListModel:GetClickRandomAnim(typ)
  if #self.data.clickRandomAnim[typ] == 0 then
    return nil
  end
  local len = #self.data.clickRandomAnim[typ]
  local index = math.random(1, 10000)
  index = index % len + 1
  return self.data.clickRandomAnim[typ][index]
end

function lobbyMapArchiveListModel:GetRandomAnim(typ)
  if #self.data.randomAnim[typ] == 0 then
    return nil
  end
  local len = #self.data.randomAnim[typ]
  local index = math.random(1, 10000)
  index = index % len + 1
  return self.data.randomAnim[typ][index]
end

function lobbyMapArchiveListModel:GetEnterRandomAnim(typ)
  local len = #self.data.enterRandomAnim[typ]
  local index = math.random(1, 10000)
  index = index % len + 1
  return self.data.enterRandomAnim[typ][index]
end

function lobbyMapArchiveListModel:SetEnterAnim(enterAnim)
  self.enterAnim = enterAnim
end

function lobbyMapArchiveListModel:GetEnterAnim()
  return self.enterAnim
end

function lobbyMapArchiveListModel:SetModelViewAngle(angle)
  self.data.initModelViewAngle = angle
end

function lobbyMapArchiveListModel:GetModelViewAngle()
  return self.data.initModelViewAngle
end

function lobbyMapArchiveListModel:ResetChangeAnimTotalTime()
  self.data.changeAnimTotalTime = math.random(self.data.idleTimeMin, self.data.idleTimeMax)
end

function lobbyMapArchiveListModel:GetChangeAnimTotalTime()
  return self.data.changeAnimTotalTime
end

function lobbyMapArchiveListModel:SetChangeAnimCountdown(countDown)
  self.data.changeAnimCountdown = countDown
end

function lobbyMapArchiveListModel:UpdateChangeAnimCountdown(ts)
  self.data.changeAnimCountdown = self.data.changeAnimCountdown + ts
end

function lobbyMapArchiveListModel:GetChangeAnimCountdown()
  return self.data.changeAnimCountdown
end

function lobbyMapArchiveListModel:GetChangeAnimOffsetTime()
  return self.data.changeAnimOffsetTime
end

function lobbyMapArchiveListModel:SetChangeAnimLastClickTime(t)
  self.data.changeAnimLastClickTime = t
end

function lobbyMapArchiveListModel:GetChangeAnimLastClickTime()
  return self.data.changeAnimLastClickTime
end

function lobbyMapArchiveListModel:SetCurRoleViewAnimSeqID(value)
  self.data.curRoleViewAnimSeqID = value
end

function lobbyMapArchiveListModel:GetCurRoleViewAnimSeqID()
  return self.data.curRoleViewAnimSeqID
end

function lobbyMapArchiveListModel:SetGuideStep(step)
  step = step or 0
  self.data.GuideStep = step
end

function lobbyMapArchiveListModel:GetGuideStep()
  return self.data.GuideStep or 0
end

function lobbyMapArchiveListModel:GetPopularArchiveMapListData(bForceRefresh)
  print("====lobbyMapArchiveListModelExt:GetPopularArchiveMapListData====")
  if bForceRefresh == true then
    self.data.PopularMapArchiveList = {}
  end
  if (bForceRefresh == nil or bForceRefresh == true) and #self.data.PopularMapArchiveList <= 0 then
    local mapList = GetInst("lobbyService"):GetPopularMapLists()
    if #mapList == 0 then
      return self.data.PopularMapArchiveList
    end
    if mapList and next(mapList) then
      local archiveMapListNum = #mapList
      local r_index = 1
      for i = 1, archiveMapListNum do
        local isHome = false
        if mapList[i] then
          isHome = HomelandCallModuleScript("HomelandCommonModule", "IsHomeLandWorldById", mapList[i].map_type)
        end
        if not IsNewbieWorld(mapList[i]) and not isHome then
          table.insert(self.data.PopularMapArchiveList, {
            index = r_index,
            worldid = mapList[i].map_type,
            thumbnail = mapList[i].thumbnail,
            downCount = mapList[i].down_count,
            collectCount = mapList[i].collect_count,
            playerCount = mapList[i].play_count
          })
          r_index = r_index + 1
        end
      end
    end
  end
  return self.data.PopularMapArchiveList
end

function lobbyMapArchiveListModel:UpdatePopularArchiveMapListData(mapList)
  local length = #self.data.PopularMapArchiveList
  if length >= self.data.PopularMapArchiveListMaxLength then
    self.data.PopularMapArchiveList = {}
    length = 0
  end
  if mapList and next(mapList) then
    local archiveMapListNum = #mapList
    local r_index = 1
    print("Harkey UpdatePopularArchiveMapListData")
    for i = 1, archiveMapListNum do
      local isHome = false
      if mapList[i] then
        isHome = HomelandCallModuleScript("HomelandCommonModule", "IsHomeLandWorldById", mapList[i].map_type)
      end
      if not IsNewbieWorld(mapList[i]) and not isHome then
        table.insert(self.data.PopularMapArchiveList, {
          index = r_index + length,
          worldid = mapList[i].map_type,
          thumbnail = mapList[i].thumbnail,
          downCount = mapList[i].down_count,
          collectCount = mapList[i].collect_count,
          playerCount = mapList[i].play_count
        })
        r_index = r_index + 1
      end
    end
  end
  return self.data.PopularMapArchiveList
end

function lobbyMapArchiveListModel:AddPopularArchiveMapListData(bForceRefresh)
  local temp = self.data.PopularMapArchiveList
  for i = 1, #temp do
    table.insert(self.data.PopularMapArchiveList, temp[1])
  end
end

function lobbyMapArchiveListModel:GetCanCleanMap()
  self.canCleanMap = {}
  local mapListData = self:GetDownLoadArchiveMapListData()
  for i, v in ipairs(mapListData) do
    local serMapInfo = AccountManager:findWorldDesc(v.worldid)
    if serMapInfo.openpushtype < 3 then
      table.insert(self.canCleanMap, v)
    end
  end
  return self.canCleanMap
end

function lobbyMapArchiveListModel:GetDownloadMapNums()
  return self.data.downloadMapNums
end

function lobbyMapArchiveListModel:AddDownloadMapNums()
  self.data.downloadMapNums = self.data.downloadMapNums + 1
end

function lobbyMapArchiveListModel:ClearDownloadMapNums()
  self.data.downloadMapNums = 0
end

function lobbyMapArchiveListModel:GetMyAllArchiveMapList_NoHalfCloudArchiveNum()
  local fullListData = self:GetMyAllArchiveMapListData(false)
  return #fullListData
end

function lobbyMapArchiveListModel:OnCleanDownloadMap()
  print("invoke OnCleanDownloadMap")
  local archiveMapDataList = self:GetArchiveListDataByFilterType(self.define.SUB_TAB_CLASSIFY.DOWNLOAD)
  local addTable = GetCleanedMapData()
  local worldList = AccountManager:getMyWorldList()
  local worldNum = worldList:getNumWorld()
  for i, v in ipairs(archiveMapDataList) do
    print("find world id is ", v.worldid)
    local worldInfo = AccountManager:findWorldDesc(v.worldid)
    if tonumber(v.worldid) == tonumber(worldInfo.worldid) then
      local saveMapInfo = {
        name = worldInfo.name,
        worldtype = worldInfo.worldtype,
        worldname = worldInfo.worldname,
        multilangname = worldInfo.multilangname,
        mapowneruin = worldInfo.mapowneruin,
        maprealowneruin = worldInfo.maprealowneruin,
        OpenCode = worldInfo.OpenCode,
        cloudServerID = worldInfo.cloudServerID,
        fromowid = worldInfo.fromowid,
        open = worldInfo.open,
        openpushtype = worldInfo.openpushtype,
        gameLabel = worldInfo.gameLabel,
        OpenSvr = worldInfo.OpenSvr,
        fileSize = getMapSizeWithoutZip(v.worldid)
      }
      v.saveMapInfo = table2json(saveMapInfo)
      table.insert(addTable, v)
    end
  end
  SetCleanedMapData(addTable)
end

function lobbyMapArchiveListModel:getSaveCleanData()
  return GetCleanedMapData()
end

function lobbyMapArchiveListModel:setScrollOffset(offset)
  self.data.scrollOffset = offset
end

function lobbyMapArchiveListModel:getScrollOffset()
  return self.data.scrollOffset
end

function lobbyMapArchiveListModel:setSelectCellIdx(idx)
  self.data.selectCellIdx = idx
end

function lobbyMapArchiveListModel:getSelectCellIdx()
  return self.data.selectCellIdx
end

function lobbyMapArchiveListModel:setUpdateMapDetail(isUpdate)
  self.data.isUpdateMapDetail = isUpdate
end

function lobbyMapArchiveListModel:isUpdateMapDetail()
  return self.data.isUpdateMapDetail
end

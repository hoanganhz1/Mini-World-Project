local CreationCenterWorksModel = Class("CreationCenterWorksModel", ClassList.UIBaseModel)

function CreationCenterWorksModel:Create(param)
  return ClassList.CreationCenterWorksModel.new(param)
end

function CreationCenterWorksModel:Init(param)
  self.super:Init(param)
  self.curMapsInfo = {}
  self.data.subFilterType = self.define.SUB_TAB_CLASSIFY.ALL
end

function CreationCenterWorksModel:GetCreatorWorksInfo(callback)
  GetInst("CreationCenterHomeService"):ReqCreatorWorksInfo(function(ret)
    if ret and ret.code == 0 and ret.data then
      callback(ret.data)
    else
      callback(nil)
    end
  end)
end

function CreationCenterWorksModel:SetSubFilterType(subFilter)
  self.data.subFilterType = subFilter
end

function CreationCenterWorksModel:GetSubFilterType()
  return self.data.subFilterType
end

function CreationCenterWorksModel:GetArchiveListDataByFilterType(FilterType, bForceRefresh)
  if FilterType == self.define.SUB_TAB_CLASSIFY.ALL then
    if bForceRefresh ~= false then
      self:CheckDataIsValid()
    end
    return self:GetMyAllArchiveMapListData(bForceRefresh)
  elseif FilterType == self.define.SUB_TAB_CLASSIFY.NOT_UPLOAD then
    return self:GetNotUpLoadArchiveMapListData(bForceRefresh)
  elseif FilterType == self.define.SUB_TAB_CLASSIFY.UPLOADED then
    return self:GetUpLoadArchiveMapListData(bForceRefresh)
  elseif FilterType == self.define.SUB_TAB_CLASSIFY.ABNORMAL then
    return self:GetAbnormalArchiveMapListData(bForceRefresh)
  end
end

function CreationCenterWorksModel:SetCurMapsInfo(mapsInfo)
  self.curMapsInfo = mapsInfo
  return self.curMapsInfo
end

function CreationCenterWorksModel:GetCurMapsInfo()
  return self.curMapsInfo
end

function CreationCenterWorksModel:GetCurMapsInfoByIdx(idx)
  return self.curMapsInfo[idx]
end

function CreationCenterWorksModel:GetMyAllArchiveMapListData(bForceRefresh)
  if bForceRefresh == nil or bForceRefresh == true then
    self.data.MyAllMapArchiveListData = {}
    if self.data.MapArchiveListData and next(self.data.MapArchiveListData) then
      local archiveMapListNum = #self.data.MapArchiveListData
      local r_index = 1
      for i = 1, archiveMapListNum do
        local mapid = self.data.MapArchiveListData[i].worldid
        local worldInfo = AccountManager:findWorldDesc(mapid)
        if worldInfo and not self:IsDownLoadMapArchive(worldInfo) and worldInfo._specialType ~= 1 then
          local createtime = worldInfo.createtime or 0
          local ctime, ltime, msize, pcnt = self:GetWorkInfo(mapid)
          if 0 < ctime then
            createtime = ctime
          end
          local edittime = GetInst("lobbyDataManager"):GetLastEditTime(mapid)
          if edittime <= 0 and 0 < ltime then
            edittime = ltime
          end
          local logintime = worldInfo.logintime
          if createtime == 0 and 0 < logintime then
            createtime = logintime
          end
          table.insert(self.data.MyAllMapArchiveListData, {
            createtime = createtime,
            edittime = edittime,
            logintime = logintime,
            mapsize = msize,
            playcnt = pcnt,
            index = r_index,
            worldid = mapid
          })
          r_index = r_index + 1
        end
      end
    end
    table.sort(self.data.MyAllMapArchiveListData, function(a, b)
      local timea = a.edittime
      local timeb = b.edittime
      return timea > timeb
    end)
    for index, item in ipairs(self.data.MyAllMapArchiveListData) do
      item.index = index
    end
  end
  return self.data.MyAllMapArchiveListData
end

function CreationCenterWorksModel:GetNotUpLoadArchiveMapListData(bForceRefresh)
  print("====lobbyMapArchiveListModel:GetNotUpLoadArchiveMapListData====")
  if bForceRefresh == nil or bForceRefresh == true then
    self.data.NotUpLoadMapArchiveList = {}
    if self.data.MapArchiveListData and next(self.data.MapArchiveListData) then
      local archiveMapListNum = #self.data.MapArchiveListData
      local r_index = 1
      for i = 1, archiveMapListNum do
        local worldInfo = AccountManager:findWorldDesc(self.data.MapArchiveListData[i].worldid)
        if self:IsNotUpload(worldInfo) then
          local createtime = worldInfo.createtime or 0
          local ctime, ltime, msize, pcnt = self:GetWorkInfo(worldInfo.worldid)
          if 0 < ctime then
            createtime = ctime
          end
          local edittime = GetInst("lobbyDataManager"):GetLastEditTime(worldInfo.worldid)
          if edittime <= 0 and 0 < ltime then
            edittime = ltime
          end
          local logintime = worldInfo.logintime
          if createtime == 0 and 0 < logintime then
            createtime = logintime
          end
          table.insert(self.data.NotUpLoadMapArchiveList, {
            index = r_index,
            worldid = self.data.MapArchiveListData[i].worldid,
            createtime = createtime,
            edittime = edittime,
            logintime = logintime,
            mapsize = msize,
            playcnt = pcnt
          })
          r_index = r_index + 1
        end
      end
    end
    table.sort(self.data.NotUpLoadMapArchiveList, function(a, b)
      local timea = a.edittime
      local timeb = b.edittime
      return timea > timeb
    end)
    for index, item in ipairs(self.data.NotUpLoadMapArchiveList) do
      item.index = index
    end
  end
  return self.data.NotUpLoadMapArchiveList
end

function CreationCenterWorksModel:IsNotUpload(worldInfo)
  if worldInfo and not self:IsDownLoadMapArchive(worldInfo) and (worldInfo.open == 0 or worldInfo.open ~= 0 and self:isInCheck(worldInfo)) and worldInfo._specialType ~= 1 then
    return true
  end
  return false
end

function CreationCenterWorksModel:GetUpLoadArchiveMapListData(bForceRefresh)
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
          local ctime, ltime, msize, pcnt = self:GetWorkInfo(worldInfo.worldid)
          if 0 < ctime then
            createtime = ctime
          end
          local edittime = GetInst("lobbyDataManager"):GetLastEditTime(worldInfo.worldid)
          if edittime <= 0 and 0 < ltime then
            edittime = ltime
          end
          local logintime = worldInfo.logintime
          if createtime == 0 and 0 < logintime then
            createtime = logintime
          end
          table.insert(self.data.UpLoadedMapArchiveList, {
            index = r_index,
            worldid = self.data.MapArchiveListData[i].worldid,
            createtime = createtime,
            edittime = edittime,
            logintime = logintime,
            mapsize = msize,
            playcnt = pcnt
          })
          r_index = r_index + 1
        end
      end
    end
    table.sort(self.data.UpLoadedMapArchiveList, function(a, b)
      local timea = a.edittime
      local timeb = b.edittime
      return timea > timeb
    end)
    for index, item in ipairs(self.data.UpLoadedMapArchiveList) do
      item.index = index
    end
  end
  return self.data.UpLoadedMapArchiveList
end

function CreationCenterWorksModel:GetAbnormalArchiveMapListData(bForceRefresh)
  if bForceRefresh == nil or bForceRefresh == true then
    self.data.AbnormalMapArchiveList = {}
    local num = AccountManager:getMyWorldList():getNumWorld()
    local archiveMapListNum = #self.data.MapArchiveListData
    local r_index = 1
    local worldid, edittime, createtime
    for i = 1, num do
      worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
      worldid = worldInfo.worldid
      if self:IsAbnormalMap(worldInfo) and not self:isInCheck(worldInfo) then
        createtime = worldInfo.createtime or 0
        local ctime, ltime, msize, pcnt = self:GetWorkInfo(worldid)
        if createtime == 0 then
          createtime = ctime
        end
        edittime = GetInst("lobbyDataManager"):GetLastEditTime(worldid)
        if edittime <= 0 and 0 < ltime then
          edittime = ltime
        end
        local logintime = worldInfo.logintime
        if createtime == 0 and 0 < logintime then
          createtime = logintime
        end
        table.insert(self.data.AbnormalMapArchiveList, {
          index = r_index,
          worldid = worldid,
          createtime = createtime,
          edittime = edittime,
          logintime = logintime,
          mapsize = msize,
          playcnt = pcnt
        })
        r_index = r_index + 1
      end
    end
    table.sort(self.data.AbnormalMapArchiveList, function(a, b)
      local timea = a.edittime
      local timeb = b.edittime
      return timea > timeb
    end)
    for index, item in ipairs(self.data.AbnormalMapArchiveList) do
      item.index = index
    end
  end
  return self.data.AbnormalMapArchiveList
end

function CreationCenterWorksModel:CheckDataIsValid()
  local archdata = self.data.MapArchiveListData
  if not archdata or not next(archdata) then
    self.data.MapArchiveListData = GetInst("lobbyDataManager"):GetArchiveListData()
  end
end

function CreationCenterWorksModel:IsDownLoadMapArchive(worldInfo)
  return GetInst("lobbyDataManager"):IsDownLoadMapArchive(worldInfo)
end

function CreationCenterWorksModel:isInCheck(worldInfo)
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

function CreationCenterWorksModel:IsAbnormalMap(worldInfo)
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

function CreationCenterWorksModel:GetWorkInfo(mapid)
  if not mapid then
    return 0, 0, 0, 0
  end
  local ctime = 0
  local ltime = 0
  local msize = 0
  local playcnt = 0
  local mapId = tonumber(mapid)
  local sMap = mapservice.mapInfoCache[mapId]
  if sMap then
    msize = sMap.size
  end
  if self.worklistInfo then
    local info = self.worklistInfo[tostring(mapid)]
    if info then
      ctime = info.create_time
      ltime = info.last_time
      playcnt = info.play_count
    end
  end
  return ctime, ltime, msize, playcnt
end

function CreationCenterWorksModel:GetWorkListInfo(callback)
  self.worklistInfo = {}
  
  local function RespCb(ret)
    if callback then
      if ret and ret.code == 0 and ret.data then
        local list = ret.data.list or {}
        for _, info in ipairs(list) do
          self.worklistInfo[info.id] = info
        end
        callback(ret.data)
      else
        callback(nil)
      end
    end
  end
  
  GetInst("CreationCenterHomeService"):ReqWorkListInfo(RespCb)
end

local WorksManageModel = Class("WorksManageModel", ClassList.UIBaseModel)

function WorksManageModel:Create(param)
  return ClassList.WorksManageModel.new(param)
end

function WorksManageModel:Init(param)
  self.super:Init(param)
  self.curMapsInfo = {}
  self.data.subFilterType = self.define.SUB_TAB_CLASSIFY.ALL
end

function WorksManageModel:SetSubFilterType(subFilter)
  self.data.subFilterType = subFilter
end

function WorksManageModel:GetSubFilterType()
  return self.data.subFilterType
end

function WorksManageModel:GetArchiveListDataByFilterType(FilterType, bForceRefresh)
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

function WorksManageModel:SetCurMapsInfo(mapsInfo)
  self.curMapsInfo = mapsInfo
  return self.curMapsInfo
end

function WorksManageModel:GetCurMapsInfoByIdx(idx)
  return self.curMapsInfo[idx]
end

function WorksManageModel:GetMyAllArchiveMapListData(bForceRefresh)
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
          local edittime = GetInst("lobbyDataManager"):GetLastEditTime(mapid)
          local logintime = worldInfo.logintime
          table.insert(self.data.MyAllMapArchiveListData, {
            createtime = createtime,
            edittime = edittime,
            logintime = logintime,
            index = r_index,
            worldid = mapid
          })
          r_index = r_index + 1
        end
      end
    end
    table.sort(self.data.MyAllMapArchiveListData, function(a, b)
      local timea = math.max(a.createtime, a.edittime, a.logintime)
      local timeb = math.max(b.createtime, b.edittime, b.logintime)
      return timea > timeb
    end)
    for index, item in ipairs(self.data.MyAllMapArchiveListData) do
      item.index = index
    end
  end
  return self.data.MyAllMapArchiveListData
end

function WorksManageModel:GetNotUpLoadArchiveMapListData(bForceRefresh)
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
          local logintime = worldInfo.logintime
          table.insert(self.data.NotUpLoadMapArchiveList, {
            index = r_index,
            worldid = self.data.MapArchiveListData[i].worldid,
            createtime = createtime,
            logintime = logintime
          })
          r_index = r_index + 1
        end
      end
    end
    table.sort(self.data.NotUpLoadMapArchiveList, function(a, b)
      local timea = a.logintime
      local timeb = b.logintime
      return timea > timeb
    end)
    for index, item in ipairs(self.data.NotUpLoadMapArchiveList) do
      item.index = index
    end
  end
  return self.data.NotUpLoadMapArchiveList
end

function WorksManageModel:GetUpLoadArchiveMapListData(bForceRefresh)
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
          local logintime = worldInfo.logintime
          table.insert(self.data.UpLoadedMapArchiveList, {
            index = r_index,
            worldid = self.data.MapArchiveListData[i].worldid,
            createtime = createtime,
            edittime = edittime,
            logintime = logintime
          })
          r_index = r_index + 1
        end
      end
    end
    table.sort(self.data.UpLoadedMapArchiveList, function(a, b)
      local timea = math.max(a.createtime, a.edittime, a.logintime)
      local timeb = math.max(b.createtime, b.edittime, b.logintime)
      return timea > timeb
    end)
    for index, item in ipairs(self.data.UpLoadedMapArchiveList) do
      item.index = index
    end
  end
  return self.data.UpLoadedMapArchiveList
end

function WorksManageModel:GetAbnormalArchiveMapListData(bForceRefresh)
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
        local logintime = worldInfo.logintime
        table.insert(self.data.AbnormalMapArchiveList, {
          index = r_index,
          worldid = worldid,
          createtime = createtime,
          edittime = edittime,
          logintime = logintime
        })
        r_index = r_index + 1
      end
    end
    table.sort(self.data.AbnormalMapArchiveList, function(a, b)
      local timea = math.max(a.createtime, a.edittime, a.logintime)
      local timeb = math.max(b.createtime, b.edittime, b.logintime)
      return timea > timeb
    end)
    for index, item in ipairs(self.data.AbnormalMapArchiveList) do
      item.index = index
    end
  end
  return self.data.AbnormalMapArchiveList
end

function WorksManageModel:CheckDataIsValid()
  local archdata = self.data.MapArchiveListData
  if not archdata or not next(archdata) then
    self.data.MapArchiveListData = GetInst("lobbyDataManager"):GetArchiveListData()
  end
end

function WorksManageModel:IsDownLoadMapArchive(worldInfo)
  return GetInst("lobbyDataManager"):IsDownLoadMapArchive(worldInfo)
end

function WorksManageModel:isInCheck(worldInfo)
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

function WorksManageModel:IsAbnormalMap(worldInfo)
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

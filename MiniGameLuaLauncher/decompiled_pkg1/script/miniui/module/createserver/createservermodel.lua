local CreateServerModel = Class("CreateServerModel", ClassList.UIBaseModel)

function CreateServerModel:Create(param)
  return ClassList.CreateServerModel.new(param)
end

function CreateServerModel:Init(param)
  self.super:Init(param)
  self.data.maparchive = {}
  self.data.cur_Selceted_archive = nil
end

function CreateServerModel:IsBlockedMap(worldInfo)
  if worldInfo then
    local worldid = worldInfo.worldid
    local fromowid = worldInfo.fromowid
    local checkid = fromowid
    local opensvr = worldInfo.OpenSvr
    local worldopen = worldInfo.open
    if checkid == 0 then
      checkid = worldid
    end
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(checkid)
    if worldopen ~= 0 then
      if opensvr == 4 or opensvr == 14 then
        return true
      elseif mapIsBreakLaw == 2 then
        return true
      end
    end
  end
  return false
end

function CreateServerModel:SetArchiveListData()
  self.data.maparchive = {}
  local tempArchive = {}
  local num = AccountManager:getMyWorldList():getNumWorld()
  for i = 1, num do
    local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
    if worldInfo and worldInfo._specialType ~= 1 and not self:IsBlockedMap(worldInfo) then
      local mapid = worldInfo.worldid
      local isMyUpload = GetInst("lobbyDataManager"):IsMyOwnUploadedMapArchive(worldInfo)
      if isMyUpload then
        local createtime = worldInfo.createtime or 0
        local edittime = getkv(mapid .. "last_edit_time") or 0
        local time = math.max(createtime, edittime)
        table.insert(tempArchive, {worldInfo = worldInfo, time = time})
      end
      if GetInst("CreateServerManager"):CheckConditions() then
        local isDownLoadMap = GetInst("lobbyDataManager"):IsDownLoadMapArchive(worldInfo)
        if isDownLoadMap then
          local downtime = getkv(mapid .. "map_download_time") or 0
          local edittime = getkv(mapid .. "last_edit_time") or 0
          local time = math.max(downtime, edittime)
          table.insert(tempArchive, {worldInfo = worldInfo, time = time})
        end
      end
    end
  end
  table.sort(tempArchive, function(a, b)
    return a.time > b.time
  end)
  for i = 1, #tempArchive do
    table.insert(self.data.maparchive, tempArchive[i].worldInfo)
  end
end

function CreateServerModel:GetArchiveListData()
  return self.data.maparchive
end

function CreateServerModel:GetArchiveCount()
  return #self.data.maparchive or 0
end

function CreateServerModel:SetCurSelectedArchive(val)
  self.data.cur_Selceted_archive = val
end

function CreateServerModel:GetCurSelectedArchive()
  return self.data.cur_Selceted_archive
end

local UploadMapDataHandler = Class("UploadMapDataHandler")

local function deepCopy(_input)
  if type(_input) == "table" then
    local output = {}
    for i, o in next, _input, nil do
      output[deepCopy(i)] = deepCopy(o)
    end
    return output
  else
    return _input
  end
end

EUploadMapStatus = {
  None = "None",
  Ready = "Ready",
  Upload = "Upload",
  ReadyPause = "ReadyPause",
  Pause = "Pause",
  ReadyCancel = "ReadyCancel",
  Cancel = "Cancel",
  Finish = "Finish",
  Remove = "Remove"
}

local function GenerateUploadInfo(self, worldId, shareParams, worldDesc)
  worldDesc = worldDesc or self:findWorldDesc(worldId)
  local info = {
    worldId = worldId,
    status = EUploadMapStatus.Ready,
    name = worldDesc.worldname,
    mapSize = self:getMapSizeWithoutZip(worldId),
    isPublic = worldDesc.open,
    shareParams = shareParams,
    requestId = gen_gid()
  }
  return info
end

function UploadMapDataHandler:Init()
  self.config = nil
  self.IndexDict = {}
end

function UploadMapDataHandler:SetUploadMapInfo(_worldId, _updateInfo)
  if not _updateInfo then
    DebugUploadMap("[SetUploadMapInfo]_updateInfo is nil", gDebugTraceback())
  end
  local worldId = _worldId
  if not _updateInfo and self.IndexDict[worldId] then
    self.IndexDict[worldId] = nil
    return
  end
  if not self.IndexDict[worldId] then
    self.IndexDict[worldId] = _updateInfo
  end
end

function UploadMapDataHandler:GetUploadMapInfo(_worldId)
  local worldId = _worldId
  return self.IndexDict[worldId]
end

function UploadMapDataHandler:UploadUploadMapInfo(_worldId, _updateInfo)
  local worldId = _worldId
  if not _updateInfo or type(_updateInfo) ~= "table" then
    return
  end
  if not self.IndexDict[worldId] then
    self:SetUploadMapInfo(worldId, _updateInfo)
    return
  end
  for k, v in pairs(_updateInfo) do
    self.IndexDict[worldId][k] = type(v) ~= "table" and deep_copy_table(v) or v
  end
end

function UploadMapDataHandler:LoadData()
  if ns_version.save_upload and check_apiid_ver_conditions(ns_version.save_upload) then
    self.config = ns_version.save_upload
    DebugUploadMap("\229\138\160\232\189\189\229\156\176\229\155\190\232\135\170\229\138\168\228\184\138\228\188\160\233\133\141\231\189\174V2 config=", self.config)
  end
  if not self.config and check_apiid_ver_conditions(ns_version.map_upload) then
    self.config = ns_version.map_upload
    DebugUploadMap("\229\138\160\232\189\189\229\156\176\229\155\190\232\135\170\229\138\168\228\184\138\228\188\160\233\133\141\231\189\174V1 config=", self.config)
  end
  if not self:IsSupportMapUploadV2() then
    DebugUploadMap("\229\138\160\232\189\189\229\156\176\229\155\190\232\135\170\229\138\168\228\184\138\228\188\160\233\133\141\231\189\174V2 \228\184\141\230\148\175\230\140\129")
    return
  end
  if GetClientInfo():getGameData("FirstSetAutoUploadMap") ~= 1 then
    GetClientInfo():setGameData("AutoUploadMap", 1)
  end
end

function UploadMapDataHandler:_LoadNativeSavingMap()
  local data = getkv("ready_upload_map_cache")
  if not data then
    return
  end
end

function UploadMapDataHandler:SetUploadStatus(_worldId, _status, _param)
  local worldId = _worldId
  local uploadInfo = self:GetUploadMapInfo(_worldId)
  if not uploadInfo then
    DebugUploadMap("[SetUploadStatus]uploadInfo is nil")
    return
  end
  local UnUploadCnt = 0
  local ReadyUploadCnt = 0
  local UploadingCnt = 0
  local PauseCnt = 0
  local FinishCnt = 0
  local CancelCnt = 0
  if _status == EUploadMapStatus.Upload and _param and _param.process then
    self:UploadUploadMapInfo(worldId, {
      process = _param.process
    })
  end
  if uploadInfo.status ~= _status then
    DebugUploadMap("[SetUploadStatus]from ", uploadInfo.status, ",to ", _status)
    self:UploadUploadMapInfo(worldId, {status = _status})
    for worldId, updateInfo in pairs(self.IndexDict) do
      local status = self:GetUploadStatus(worldId)
      if status == EUploadMapStatus.None then
        UnUploadCnt = UnUploadCnt + 1
      elseif status == EUploadMapStatus.Ready then
        ReadyUploadCnt = ReadyUploadCnt + 1
      elseif status == EUploadMapStatus.Upload then
        UploadingCnt = UploadingCnt + 1
      elseif status == EUploadMapStatus.Pause then
        PauseCnt = PauseCnt + 1
      elseif status == EUploadMapStatus.Finish then
        FinishCnt = FinishCnt + 1
      elseif status == EUploadMapStatus.Cancel then
        CancelCnt = CancelCnt + 1
      end
    end
    if _status == EUploadMapStatus.Upload then
      self:UploadUploadMapInfo(worldId, {
        uploadTimesamp = socket.gettime()
      })
      DebugUploadMap("Ready>>Finish \229\190\133\228\184\138\228\188\160\229\156\176\229\155\190\230\149\176\233\135\143=", UnUploadCnt)
      DebugUploadMap("Ready>>Finish \229\143\175\228\184\138\228\188\160\229\156\176\229\155\190\230\149\176\233\135\143=", ReadyUploadCnt)
      DebugUploadMap("Ready>>Finish \230\173\163\229\156\168\228\184\138\228\188\160\229\156\176\229\155\190\230\149\176\233\135\143=", UploadingCnt)
    elseif _status == EUploadMapStatus.Finish then
      DebugUploadMap("Upload>>Finish \229\190\133\228\184\138\228\188\160\229\156\176\229\155\190\230\149\176\233\135\143=", UnUploadCnt)
      DebugUploadMap("Upload>>Finish \229\143\175\228\184\138\228\188\160\229\156\176\229\155\190\230\149\176\233\135\143=", ReadyUploadCnt)
      DebugUploadMap("Upload>>Finish \230\173\163\229\156\168\228\184\138\228\188\160\229\156\176\229\155\190\230\149\176\233\135\143=", UploadingCnt)
      DebugUploadMap("Upload>>Finish \229\174\140\230\136\144\228\184\138\228\188\160\229\156\176\229\155\190\230\149\176\233\135\143=", FinishCnt)
      self:UpdateMapSize(worldId)
      self:UploadUploadMapInfo(worldId, {
        costTime = math.ceil(socket.gettime() - uploadInfo.uploadTimesamp)
      })
    elseif _status == EUploadMapStatus.Cancel then
      DebugUploadMap("Any>>Finish \229\190\133\228\184\138\228\188\160\229\156\176\229\155\190\230\149\176\233\135\143=", UnUploadCnt)
      DebugUploadMap("Any>>Cancel \229\143\175\228\184\138\228\188\160\233\152\159\229\136\151\229\156\176\229\155\190\230\149\176\233\135\143=", ReadyUploadCnt)
      DebugUploadMap("Any>>Cancel \228\184\138\228\188\160\228\184\173\229\156\176\229\155\190\230\149\176\233\135\143=", UploadingCnt)
      DebugUploadMap("Any>>Cancel \229\143\150\230\182\136\228\184\138\228\188\160\229\156\176\229\155\190\230\149\176\233\135\143=", CancelCnt)
    elseif _status == EUploadMapStatus.Ready then
      DebugUploadMap("Any>>Ready \229\190\133\228\184\138\228\188\160\229\156\176\229\155\190\230\149\176\233\135\143=", UnUploadCnt)
      DebugUploadMap("Any>>Ready \229\143\175\228\184\138\228\188\160\233\152\159\229\136\151\229\156\176\229\155\190\230\149\176\233\135\143=", ReadyUploadCnt)
      DebugUploadMap("Any>>Ready \228\184\138\228\188\160\228\184\173\229\156\176\229\155\190\230\149\176\233\135\143=", UploadingCnt)
    end
  end
end

function UploadMapDataHandler:GetUploadStatus(_worldId)
  local worldId = _worldId
  local uploadInfo = self:GetUploadMapInfo(_worldId)
  if uploadInfo then
    return uploadInfo.status
  end
  return ""
end

function UploadMapDataHandler:LoadNeedUpLoadMapList()
  local listMapInfo = GetInst("lobbyDataManager"):GetMyAllArchiveMapListData(true, true)
  
  local function isNeedUpdate(self, _worldId)
    local worldId = _worldId
    local worldDesc = self:findWorldDesc(worldId)
    if not worldDesc then
      return false
    elseif worldDesc.openpushtype == 3 then
      return false
    elseif IsNewbieWorld(worldId) then
      return false
    end
    local isNeedUpload = false
    local uploadInfo = self:GetUploadMapInfo(worldId)
    if GetInst("lobbyDataManager"):IsMyOwnUnUploadMapArchive(worldDesc) then
      isNeedUpload = true
      DebugUploadMap("\232\174\176\229\189\149\228\187\142\230\156\170\228\184\138\228\188\160\232\191\135 worldId=", worldId, ",worldName=", worldDesc.worldname)
    elseif self:CheckIsModified(worldDesc, self:GetShareParams(worldDesc)) then
      isNeedUpload = true
      DebugUploadMap("\232\174\176\229\189\149\230\156\137\230\155\180\230\150\176\231\154\132 worldId=", worldId, ",worldName=", worldDesc.worldname)
    else
      local uploadInfo = self:GetUploadMapInfo(worldId)
      if uploadInfo then
        if uploadInfo.status == EUploadMapStatus.Upload or status == EUploadMapStatus.Pause then
          isNeedUpload = false
          DebugUploadMap("\228\184\141\232\174\176\229\189\149\230\173\163\229\156\168\228\184\138\228\188\160\229\136\151\232\161\168\228\184\173\231\154\132 worldId=", worldId, ",worldName=", worldDesc.worldname)
        elseif uploadInfo.mapSize <= self:getMapSizeWithoutZip(worldId) then
          isNeedUpload = status == EUploadMapStatus.Cancel or status == EUploadMapStatus.Remove
          if isNeedUpload then
            DebugUploadMap("\232\174\176\229\189\149\229\156\176\229\155\190\229\164\167\229\176\143\230\156\137\229\143\152\229\138\168\231\154\132 worldId=", worldId, ",worldName=", worldDesc.worldname)
          else
            DebugUploadMap("\228\184\141\232\174\176\229\189\149cancel\231\138\182\230\128\129\229\146\140remove\231\138\182\230\128\129\231\154\132 worldId=", worldId, ",worldName=", worldDesc.worldname)
          end
        end
      end
    end
    return isNeedUpload
  end
  
  for _, mapInfo in ipairs(listMapInfo) do
    local worldId = mapInfo.worldid
    if isNeedUpdate(self, worldId) then
      self:AddUploadMapInfo(worldId)
    end
  end
end

function UploadMapDataHandler:CheckIsMyMap(_worldId)
  local Tag = "[CheckIsMyMap]"
  local worldId = _worldId
  if IsNewbieWorld(worldId) then
    DebugUploadMap(Tag, "IsNewbieWorld(worldId)")
    return false
  end
  local worldDesc = self:findWorldDesc(worldId)
  if not worldDesc then
    DebugUploadMap(Tag, "not worldDesc")
    return false
  end
  if worldDesc.iCloudArchive == 1 then
    DebugUploadMap(Tag, "worldDesc.iCloudArchive == 1")
    return false
  end
  if worldDesc.owneruin ~= worldDesc.realowneruin then
    DebugUploadMap(Tag, "worldDesc.owneruin ~= worldDesc.realowneruin")
    return false
  end
  local isSingle = AccountManager:getMultiPlayer() == 0
  if not isSingle then
    DebugUploadMap(Tag, "not isSingle")
    return false
  end
  if GetInst("lobbyDataManager"):IsDownLoadMapArchive(worldDesc) then
    DebugUploadMap(Tag, "IsDownLoadMapArchive")
    return false
  end
  if worldDesc._specialType == 1 then
    DebugUploadMap(Tag, "_specialType == 1")
    return false
  end
  return true
end

function UploadMapDataHandler:AddUploadMapInfo(_worldId, shareParamsAdjust)
  local worldId = _worldId
  local worldDesc = self:findWorldDesc(worldId)
  if not worldDesc then
    return false
  end
  if not self:CheckIsMyMap(worldId) then
    DebugUploadMap("AddUploadMapInfo \228\184\141\230\152\175\230\136\145\231\154\132\229\156\176\229\155\190 worldId=", worldId)
    return false
  end
  local status = self:GetUploadStatus(worldId)
  if status == EUploadMapStatus.Cancel then
    DebugUploadMap("AddUploadMapInfo \228\184\141\232\174\176\229\189\149\229\143\150\230\182\136\228\184\138\228\188\160\231\154\132\229\156\176\229\155\190 worldId=", worldId)
    return false
  end
  local shareParams = self:GetShareParams(worldDesc)
  local isMyUnUpload = GetInst("lobbyDataManager"):IsMyOwnUnUploadMapArchive(worldDesc)
  local info = GenerateUploadInfo(self, worldId, shareParams)
  if worldDesc.open == 0 then
    info.status = EUploadMapStatus.None
  end
  if self:IsDeveloperMap(worldId) then
    DebugUploadMap("\229\188\128\229\143\145\232\128\133\229\156\176\229\155\190\233\187\152\232\174\164\228\184\141\232\135\170\229\138\168\228\184\138\228\188\160")
    info.status = EUploadMapStatus.None
  end
  local savedMapInfo = self:GetUploadMapInfo(_worldId)
  if not shareParamsAdjust and savedMapInfo and savedMapInfo.shareParams then
    shareParamsAdjust = savedMapInfo.shareParams
  end
  if shareParamsAdjust and type(shareParamsAdjust) == "table" and info.shareParams then
    for key, value in pairs(shareParamsAdjust) do
      info.shareParams[key] = value
    end
  end
  local uploadInfo = self:GetUploadMapInfo(worldId)
  if shareParamsAdjust and type(shareParamsAdjust) == "table" and uploadInfo and uploadInfo.shareParams then
    local tp = uploadInfo.shareParams
    for key, value in pairs(shareParamsAdjust) do
      tp[key] = value
    end
  end
  self:SetUploadMapInfo(worldId, info)
  if self:GetUploadMapInfo(worldId).status ~= EUploadMapStatus.Cancel then
    self:SetUploadStatus(worldId, info.status)
  end
  return true
end

function UploadMapDataHandler:CheckIsModified(_worldDesc, _param)
  if _worldDesc and _param then
    if _worldDesc.logintime > _worldDesc.shareVersion then
      return true
    end
    if _param then
      if _worldDesc.worldname ~= _param.name then
        return true
      end
      if _worldDesc.memo ~= _param.desc then
        return true
      end
      if _worldDesc.gameLabel ~= _param.label then
        return true
      end
      if _worldDesc.open ~= _param.open then
        return true
      end
      if _worldDesc.PriceType ~= _param.priceType then
        return true
      end
      if _worldDesc.TempType ~= _param.templateType then
        return true
      end
      if _worldDesc.Price ~= _param.price then
        return true
      end
      if _worldDesc.canrecord ~= _param.canrecord then
        return true
      end
    end
  end
  return false
end

function UploadMapDataHandler:GetNeedUpLoadMapList()
  local tb = {}
  for worldId, updateInfo in pairs(self.IndexDict) do
    local status = self:GetUploadStatus(worldId)
    if status == EUploadMapStatus.Ready or status == EUploadMapStatus.Upload or status == EUploadMapStatus.Pause then
      table.insert(tb, deep_copy_table(updateInfo))
    end
  end
  DebugUploadMap("[GetNeedUpLoadMapList]tb=", tb)
  return tb
end

function UploadMapDataHandler:GetReadyUpLoadMapList()
  local tb = {}
  for worldId, updateInfo in pairs(self.IndexDict) do
    local status = self:GetUploadStatus(worldId)
    if status ~= EUploadMapStatus.Cancel and status ~= EUploadMapStatus.Remove then
      if status == EUploadMapStatus.None then
        local worldDesc = self:findWorldDesc(worldId)
        if worldDesc.open ~= 0 and self:IsDeveloperMap(worldId) then
          DebugUploadMap("\229\183\178\228\184\138\228\188\160\231\154\132\229\188\128\229\143\145\232\128\133\229\156\176\229\155\190\233\156\128\232\166\129\229\188\186\229\136\182\232\174\190\231\189\174\228\184\186ready")
          self:UploadUploadMapInfo(worldId, {
            status = EUploadMapStatus.Ready
          })
        end
      end
      table.insert(tb, deep_copy_table(updateInfo))
    end
  end
  DebugUploadMap("[GetReadyUpLoadMapList]tb=", tb)
  return tb
end

function UploadMapDataHandler:GetUnUpLoadMapList()
  local tb = {}
  for worldId, updateInfo in pairs(self.IndexDict) do
    local status = self:GetUploadStatus(worldId)
    if status == EUploadMapStatus.None or status == EUploadMapStatus.Ready then
      table.insert(tb, deep_copy_table(updateInfo))
    end
  end
  return tb
end

function UploadMapDataHandler:GetShareParams(_worldDesc)
  local shareParams = {}
  shareParams.name = _worldDesc.worldname
  shareParams.desc = _worldDesc.memo
  shareParams.label = _worldDesc.gameLabel
  shareParams.open = _worldDesc.open > 0 and _worldDesc.open or 2
  shareParams.canrecord = _worldDesc.canrecord
  shareParams.templateType = _worldDesc.TempType
  shareParams.priceType = _worldDesc.PriceType
  shareParams.price = _worldDesc.Price
  
  function shareParams.callback(isSuccessful)
  end
  
  if shareParams.open == 1 then
    if 0 < _worldDesc.pwid then
      if shareParams.templateType ~= _worldDesc.TempType then
        shareParams.templateType = _worldDesc.TempType
      end
    else
      if 0 < shareParams.templateType then
        local curWorldType = _worldDesc.worldtype
        if curWorldType ~= g_WorldType.OWTYPE_GAMEMAKER and curWorldType ~= g_WorldType.OWTYPE_GAMEMAKER_RUN then
          shareParams.templateType = 0
        end
      end
      if 0 < shareParams.templateType then
        local limitType = GetInst("ShareArchiveInterface"):GetUserShareTempType()
        local ServerLimitType = {
          Close = 1,
          Study = 2,
          BuyOut = 3
        }
        if limitType == ServerLimitType.Close then
          shareParams.templateType = 0
        elseif limitType == ServerLimitType.Study and shareParams.templateType > 1 then
          shareParams.templateType = 1
        end
      end
    end
  else
    shareParams.templateType = 0
  end
  local curLabelList = GetLabelListByWorldType(_worldDesc.worldtype)
  local curLabelText, GameLabelState = GetLabelTextByLabelState(curLabelList, GameLabelState, WorldType)
  shareParams.label = GameLabelState
  return shareParams
end

function UploadMapDataHandler:IsUpdateMap(_worldDesc)
  local bupdate = false
  if _worldDesc.openpushtype == 1 then
    bupdate = false
  elseif _worldDesc.openpushtype == 2 then
    bupdate = false
  elseif _worldDesc.open > 0 then
    if _worldDesc.openpushtype >= 4 then
      bupdate = false
    elseif _worldDesc.open == 2 then
      if not if_open_mapupload_autonymcheck() or AccountSafetyCheck:MiniAutonymCheckState() then
        bupdate = true
      end
    elseif _worldDesc.openpushtype == 0 then
      bupdate = true
    end
  end
  return bupdate
end

function UploadMapDataHandler:GetUploadMapSwitch()
  local switch = {
    enableAutoUpload = GetClientInfo():getGameData("AutoUploadMap") > 0 and true or false,
    enableUploadWithWWAN = 0 < GetClientInfo():getGameData("UploadMapWithWWAN") and true or false
  }
  return switch
end

function UploadMapDataHandler:GetUploadMapConfig()
  if IsStandAloneMode() then
    return nil
  end
  return self.config
end

function UploadMapDataHandler:IsSupportAutoUpload()
  return self:IsSupportMapUploadV2() and self:GetUploadMapSwitch().enableAutoUpload
end

function UploadMapDataHandler:IsUploadWithWWNA()
  return self:IsSupportMapUploadV2() and self:GetUploadMapSwitch().enableUploadWithWWAN
end

function UploadMapDataHandler:IsSupportMapUploadV2()
  local config = self:GetUploadMapConfig()
  if not config then
    DebugUploadMap("IsSupportMapUploadV2 error not config")
    return false
  end
  if not config.open or config.open == 0 then
    DebugUploadMap("IsSupportMapUploadV2 not open error ")
    return false
  end
  if not check_apiid_ver_conditions(config) then
    DebugUploadMap("IsSupportMapUploadV2 condition check failed ")
    return false
  end
  return true
end

function UploadMapDataHandler:IsSupportAutoUpdateWhenEnter()
  if not self:IsSupportMapUploadV2() then
    return false
  end
  local config = self:GetUploadMapConfig()
  if not config then
    return false
  end
  if config.auto_update_open then
    return config.auto_update_open == 1 and true or false
  end
  return true
end

function UploadMapDataHandler:IsValidMapSize(_worldId, _config)
  local config = _config or self:GetUploadMapConfig()
  if not config then
    return false
  end
  local mapSize = self:getMapSizeWithoutZip(_worldId)
  mapSize = math.ceil(mapSize * 100 / 1048576) / 100
  DebugUploadMap("size_limited=", config.size_limited)
  if config.size_limited and mapSize >= config.size_limited then
    return false
  end
  return true
end

function UploadMapDataHandler:SetOwner(_owner)
  self.owner = _owner
end

function UploadMapDataHandler:UpdateMapSize(_worldId)
  local worldId = _worldId
  if self:GetUploadMapInfo(worldId) then
    self:UploadUploadMapInfo(worldId, {
      mapSize = self:getMapSizeWithoutZip(worldId)
    })
  end
end

function UploadMapDataHandler:findWorldDesc(worldId)
  local worldDesc = AccountManager:findWorldDesc(worldId)
  if not worldDesc then
    DebugUploadMap("\230\151\160\230\179\149\232\142\183\229\143\150\229\156\176\229\155\190\228\191\161\230\129\175 worldId=", worldId, gDebugTraceback())
  end
  return worldDesc
end

function UploadMapDataHandler:getMapSizeWithoutZip(worldId)
  return OWorldUtils:getMapSizeWithoutZip(worldId)
end

function UploadMapDataHandler:GetAutoUploadMapConfig(isUpdate)
  local config = self:GetUploadMapConfig()
  if not config then
    return nil
  end
  if config.new_map then
    if not isUpdate then
      return config.new_map
    else
      return config.map_update
    end
  else
    return config
  end
end

function UploadMapDataHandler:IsDeveloperMap(worldId)
  local worldDesc = self:findWorldDesc(worldId)
  if not worldDesc then
    return false
  end
  if worldDesc.owneruin == worldDesc.realowneruin then
    if worldDesc.worldtype == 4 then
      return true
    else
      return false
    end
  end
  DebugUploadMap("\228\184\141\230\152\175\232\135\170\229\183\177\231\154\132\229\155\190 worldId=", worldId, ",worldtype", worldDesc.worldtype, ",label=", worldDesc.gameLabel)
  return false
end

function UploadMapDataHandler:GetUploadingList()
  local tb = {}
  for k, uploadInfo in pairs(self.IndexDict) do
    if uploadInfo.status == EUploadMapStatus.Upload or uploadInfo.status == EUploadMapStatus.Pause then
      table.insert(tb, v)
    end
  end
  return tb
end

function UploadMapDataHandler:ClearUploadInfos()
  self.IndexDict = {}
end

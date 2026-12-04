local UploadMapMgr = Class("UploadMapMgr")
local instance

function DebugUploadMap(text, ...)
  print("[mapupload] " .. text, ...)
end

function UploadMapMgr:GetInst()
  if instance == nil then
    instance = ClassList.UploadMapMgr.instance()
  end
  return instance
end

function UploadMapMgr:Init()
  DebugUploadMap("\229\136\157\229\167\139\229\140\150")
  self.mDataHandler = ClassList.UploadMapDataHandler.instance()
  self.mDataHandler:SetOwner(self)
  self.mEnableAutoUploadWhenExit = false
  self.mListenerKey = nil
end

function UploadMapMgr:LoadUnLoadMapList()
  self.mDataHandler:LoadNeedUpLoadMapList()
  if self.mListenerKey then
    return
  end
  self.mListenerKey = SubscribeGameEvent(nil, GameEventType.WorldChange, cc.handler(self, self.OnWorldChangeCallback))
end

function UploadMapMgr:OnWorldChangeCallback(context)
  local event = GameEventQue:getCurEvent()
  if not (event and event.body) or not event.body.worldchange then
    return
  end
  local worldId = event.body.worldchange.owid
  local worldDesc = self.mDataHandler:findWorldDesc(worldId)
  if not worldDesc then
    return
  end
  if worldDesc.openpushtype == 0 then
    DebugUploadMap("WorldChange\228\186\139\228\187\182-OPENPUSH_CLEAR worldId=", worldId)
    local status = self:GetUploadStatus(worldId)
    if status == EUploadMapStatus.Upload then
      local uploadInfo = self.mDataHandler:GetUploadMapInfo(worldId)
      if uploadInfo and uploadInfo.process >= 100 then
        DebugUploadMap("WorldChange\228\186\139\228\187\182-\228\184\138\228\188\160\229\174\140\230\136\144 worldId=", worldId, ",worldname=", worldDesc.worldname)
        self:SetUploadStatus(worldId, EUploadMapStatus.Finish)
      end
    elseif status == EUploadMapStatus.ReadyPause then
      DebugUploadMap("WorldChange\228\186\139\228\187\182-\228\184\138\228\188\160\230\154\130\229\129\156 worldId=", worldId, ",worldname=", worldDesc.worldname)
      self:SetUploadStatus(worldId, EUploadMapStatus.Pause)
    elseif status == EUploadMapStatus.ReadyCancel then
      DebugUploadMap("WorldChange\228\186\139\228\187\182-\228\184\138\228\188\160\229\143\150\230\182\136 worldId=", worldId, ",worldname=", worldDesc.worldname)
      self:SetUploadStatus(worldId, EUploadMapStatus.Cancel)
    else
      DebugUploadMap("WorldChange\228\186\139\228\187\182-\230\156\170\229\164\132\231\144\134 worldId=", worldId, ",worldname=", worldDesc.worldname, ",status=", status)
    end
  elseif worldDesc.openpushtype == 1 then
    local status = self:GetUploadStatus(worldId)
    if status ~= EUploadMapStatus.ReadyPause and status ~= EUploadMapStatus.ReadyCancel and status ~= EUploadMapStatus.Remove then
      self:SetUploadStatus(worldId, EUploadMapStatus.Upload, {
        process = worldDesc.openpushprocess
      })
    end
  elseif worldDesc.openpushtype == 2 then
    DebugUploadMap("WorldChange\228\186\139\228\187\182-\230\154\130\229\129\156\228\184\138\228\188\160 worldId=", worldId, ",worldname=", worldDesc.worldname, ",process=", worldDesc.openpushprocess, ",openpushtype=", worldDesc.openpushtype)
    self:SetUploadStatus(worldId, EUploadMapStatus.Pause, {
      process = worldDesc.openpushprocess
    })
  else
    DebugUploadMap("WorldChange\228\186\139\228\187\182-\229\133\182\228\187\150\231\138\182\230\128\129 openpushtype=", worldDesc.openpushtype, ",worldId=", worldId, ",worldname=", worldDesc.worldname)
  end
end

function UploadMapMgr:AutoUploadMapList(list)
  if not self:IsSupportAutoUpload() then
    DebugUploadMap("[AutoUploadMapList]\228\184\141\230\148\175\230\140\129\232\135\170\229\138\168\228\184\138\228\188\160")
    return
  end
  if not self:IsUseWifi() then
    DebugUploadMap("[AutoUploadMapList]\230\156\170\228\189\191\231\148\168wifi")
    return
  end
  local list = list or self:GetUnUpLoadMapList()
  if list and 0 < #list then
    for i, v in ipairs(list) do
      if v.status ~= EUploadMapStatus.Pause then
        if v.status == EUploadMapStatus.None then
          self:SetUploadStatus(v.worldId, EUploadMapStatus.Ready)
        end
        if self:StartAutoUploadMap(v.worldId, true) then
          self:RecordEvent(v.worldId, 419, "MINI_AUTO_UPLOAD_1", "Start", "click")
        end
      end
    end
  end
end

function UploadMapMgr:StartAutoUploadMap(_worldId, _isForce)
  if not self:IsAutoUploadMap(_worldId) then
    return false
  end
  return self:StartUploadMap(_worldId, _isForce)
end

function UploadMapMgr:StartAutoUploadMapInGame()
  self:StopUpdateMapTimer()
  if not ClientCurGame or not ClientCurGame:isInGame() then
    DebugUploadMap("[StartAutoUploadMapInGame]\228\184\141\229\156\168\230\184\184\230\136\143\228\184\173\228\184\141\228\184\138\228\188\160")
    return
  end
  local worldId = CurWorld:getOWID()
  if not self:CheckIsMyMap(worldId) then
    return
  end
  if self:WhetherUploadMap(worldId) then
    self:StartAutoUploadMap(worldId, true)
  end
end

function UploadMapMgr:StartUploadMap(_worldId, _isForce)
  local worldId = _worldId
  local isForce = _isForce or false
  local status = self:GetUploadStatus(worldId)
  if status == EUploadMapStatus.Ready then
  elseif status == EUploadMapStatus.Pause then
    self:ContinueUploadMap(worldId)
    return true
  else
    DebugUploadMap("[StartUploadMap]\229\143\170\230\156\137\229\135\134\229\164\135\230\136\150\230\154\130\229\129\156\231\138\182\230\128\129\230\137\141\232\131\189\228\184\138\228\188\160 \229\189\147\229\137\141\231\138\182\230\128\129=", status)
    return false
  end
  local info = self:GetUploadMapInfo(worldId)
  DebugUploadMap("[StartUploadMap]\228\184\138\228\188\160\229\156\176\229\155\190 worldId=", info.worldId, ",name=", info.name, gDebugTraceback())
  local worldId = info.worldId
  local worldDesc = self.mDataHandler:findWorldDesc(worldId)
  if not worldDesc then
    return false
  end
  if not CanUseNet() then
    DebugUploadMap("\231\189\145\231\187\156\228\184\141\233\128\154")
    return false
  end
  local standby1 = ""
  if GetInst("ShareArchiveInterface") then
    if GetInst("ShareArchiveInterface"):WDescMusicValue(worldId) then
      standby1 = standby1 .. "1"
    end
    if GetInst("ShareArchiveInterface"):WDescChatBubbleValue(worldId) then
      standby1 = standby1 .. "2"
    end
  end
  local shareParams = info.shareParams
  if isEnableNewLobby and isEnableNewLobby() then
    local worldDesc = self.mDataHandler:findWorldDesc(worldId)
    if not worldDesc then
      return false
    end
    if isForce or self.mDataHandler:CheckIsModified(worldDesc, shareParams) then
    else
      if lobbyIsToModifyMap(worldDesc) then
        ShowGameTips(GetS(111208), 3)
      else
        ShowGameTips(GetS(25799), 3)
      end
      return false
    end
  end
  
  local function callback()
    DebugUploadMap("AccountSafetyCheck:FunCheck callback")
  end
  
  IdentityNameAuthClass.IsShow = true
  if shareParams.open ~= 2 and false == AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.MAP_SHARE, callback) then
    if IsOverseasVer() or isAbroadEvn() then
      ShowGameTips("Share Map error at account safe check", 3)
    end
    return false
  end
  return self:DoUploadMap(info, isForce)
end

function UploadMapMgr:DoUploadMap(_readyUploadWorldInfo, _isForce)
  local worldId = _readyUploadWorldInfo.worldId
  local worldDesc = self.mDataHandler:findWorldDesc(worldId)
  if not worldDesc then
    return false
  end
  local shareParams = _readyUploadWorldInfo.shareParams
  if shareParams then
    local worldName = shareParams.name
    local text = shareParams.desc or ""
    local open = shareParams.open
    local canrecord = shareParams.canrecord
    local ShareArchiveType = shareParams.label
    local templateType = shareParams.templateType
    local priceType = shareParams.priceType
    local price = shareParams.price
    local verifyId = worldDesc.fromowid
    if not verifyId or verifyId == 0 then
      verifyId = worldDesc.worldid
    end
    if open == 1 then
      if 0 < worldDesc.pwid then
        if templateType ~= worldDesc.TempType then
          templateType = worldDesc.TempType
        end
      elseif 0 < templateType and not CanSharedForTemplate(worldDesc) then
        templateType = 0
      end
    else
      templateType = 0
    end
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(verifyId)
    if mapIsBreakLaw == 1 then
      ShowGameTips(GetS(10564), 3)
      return false
    elseif mapIsBreakLaw == 2 then
      ShowGameTips(GetS(3634), 3)
      return false
    end
    if CheckFilterString(worldName .. " " .. text, false) or FilterMgr.GetFilterScore(worldName) or FilterMgr.GetFilterScore(text) then
      ShowGameTips(GetS(10546), 3)
      return false
    end
    if ShareArchiveType ~= 9 and ModMgr and ModMgr.GetTxtDescInModsOfMapAndSave then
      ModMgr:GetTxtDescInModsOfMapAndSave(verifyId, true, worldDesc._specialType)
    end
    if templateType and templateType == 2 and ArchiveMgr:IsUsedDownloadedCM(worldDesc.worldid) then
      ShowGameTips(GetS(34436), 3)
      return false
    end
    if ClientCurGame and ClientCurGame:isInGame() and WorldMgr then
      WorldMgr:SetAutoSaveFlag(false)
    end
    local worldId = worldDesc.worldid
    DebugUploadMap("\232\175\183\230\177\130\228\184\138\228\188\160\230\147\141\228\189\156 worldId=", worldId)
    threadpool:work(function()
      threadpool:wait(0)
      local worldDesc = self.mDataHandler:findWorldDesc(worldId)
      local activity = -1
      local MultiLangName = worldDesc.multilangname
      local MultiLangDesc = worldDesc.multilangdesc
      if GetInst("ShareArchiveInterface"):NewUploadMap(worldId, open, ShareArchiveType, worldName, text, activity, canrecord, MultiLangName, MultiLangDesc, templateType, priceType, price, _isForce and 1 or 0) then
        IsNeedReset = false
        sa_ImagePackerManager:OnUploadMap(worldId)
        B_UploadPicChanged = true
        DebugUploadMap("\228\184\138\228\188\160\230\147\141\228\189\156\229\174\140\230\136\144")
      else
        DebugUploadMap("\228\184\138\228\188\160\230\147\141\228\189\156\229\164\177\232\180\165worldid = ", worldId)
        self:SetUploadStatus(worldId, EUploadMapStatus.Ready, {process = 0})
        if ClientCurGame and ClientCurGame:isInGame() then
        else
          ShowGameTips(GetS(41308))
        end
      end
      if ClientCurGame and ClientCurGame:isInGame() and WorldMgr then
        WorldMgr:SetAutoSaveFlag(true)
      end
    end)
  end
  return true
end

function UploadMapMgr:PauseUploadMap(_worldId)
  local status = self:GetUploadStatus(_worldId)
  local info = self:GetUploadMapInfo(_worldId)
  self:SetUploadStatus(_worldId, EUploadMapStatus.ReadyPause)
  DebugUploadMap("[PauseUploadMap]\230\154\130\229\129\156\228\184\138\228\188\160 worldId=", info.worldId, ",name=", info.name)
  AccountManager:requestPauseOpenWorld(_worldId)
end

function UploadMapMgr:ContinueUploadMap(_worldId)
  local info = self:GetUploadMapInfo(_worldId)
  DebugUploadMap("[ContinueUploadMap]\231\187\167\231\187\173\228\184\138\228\188\160 worldId=", info.worldId, ",name=", info.name)
  AccountManager:requestContinueOpenWorld(_worldId)
end

function UploadMapMgr:CancelUploadMap(_worldId)
  local info = self:GetUploadMapInfo(_worldId)
  if info then
    DebugUploadMap("[CancelUploadMap]\229\143\150\230\182\136\228\184\138\228\188\160 worldId=", info.worldId, ",name=", info.name)
  end
  local status = self:GetUploadStatus(_worldId)
  if status == EUploadMapStatus.Upload or status == EUploadMapStatus.Pause then
    self:SetUploadStatus(_worldId, EUploadMapStatus.ReadyCancel)
    AccountManager:requestAbortOpenWorld(_worldId)
  else
  end
  self:SetUploadStatus(_worldId, EUploadMapStatus.Cancel)
end

function UploadMapMgr:CancelAllUploadMap()
  DebugUploadMap("\229\136\135\230\141\162\232\180\166\229\143\183\229\143\150\230\182\136\229\189\147\229\137\141\232\180\166\229\143\183\230\137\128\230\156\137\228\184\138\228\188\160\231\138\182\230\128\129 uin=", AccountManager:getUin())
  if not self.mDataHandler then
    return
  end
  local tb = self.mDataHandler:GetUploadingList()
  if tb then
    for i, v in ipairs(tb) do
      self:CancelUploadMap(v.worldId)
    end
  end
  if self.mListenerKey then
    UnsubscribeGameEvent(nil, GameEventType.WorldChange, self.mListenerKey)
    self.mListenerKey = nil
  end
  self.mDataHandler:ClearUploadInfos()
end

function UploadMapMgr:LoadData()
  self.mDataHandler:LoadData()
end

function UploadMapMgr:GetDataHandler()
  return self.mDataHandler
end

function UploadMapMgr:GetNeedUpLoadMapList(isIncludeDevelopMap)
  if isIncludeDevelopMap then
    return self.mDataHandler:GetReadyUpLoadMapList()
  else
    return self.mDataHandler:GetNeedUpLoadMapList()
  end
end

function UploadMapMgr:GetUnUpLoadMapList()
  return self.mDataHandler:GetUnUpLoadMapList()
end

function UploadMapMgr:GetUploadStatus(_worldId)
  return self.mDataHandler:GetUploadStatus(_worldId)
end

function UploadMapMgr:SetUploadStatus(_worldId, _status, _param)
  _param = _param or {}
  self.mDataHandler:SetUploadStatus(_worldId, _status, _param)
  local status = self:GetUploadStatus(_worldId)
  self:UpdateUI(_worldId, _status, _param)
  if status == EUploadMapStatus.Finish then
    _param.costTime = self.mDataHandler:GetUploadMapInfo(_worldId).costTime
    self:RecordEvent(_worldId, "419", "MINI_AUTO_UPLOAD_1", "Upload", "success", _param)
    DebugUploadMap("\232\174\190\231\189\174\229\174\140\230\136\144\227\128\139\231\167\187\233\153\164\231\138\182\230\128\129")
    self:SetUploadStatus(_worldId, EUploadMapStatus.Remove)
  end
end

function UploadMapMgr:UpdateUI(_worldId, _status, _param)
  local worldDesc = self.mDataHandler:findWorldDesc(_worldId)
  if not worldDesc then
    return
  end
  if GetInst("MiniUIManager"):IsShown("MiniUIUploadMapPanel") then
    local ui = GetInst("MiniUIManager"):GetUI("MiniUIUploadMapPanel")
    _param = _param or {}
    _param.mapName = worldDesc.worldname
    ui:onUpdateUI(_worldId, _status, _param)
  end
end

function UploadMapMgr:AddUploadMapInfo(_worldId, shareParamsAdjust)
  if not self:IsSupportMapUploadV2() then
    DebugUploadMap("AddUploadMapInfo IsSupportMapUploadV2 error", _worldId)
    return false
  end
  local status = self:GetUploadStatus(_worldId)
  if status == EUploadMapStatus.Upload then
    local updateInfo = self.mDataHandler.IndexDict[_worldId]
    DebugUploadMap("\232\191\155\229\133\165\230\184\184\230\136\143\229\144\142-\229\135\134\229\164\135\230\155\180\230\150\176\229\156\176\229\155\190-\229\156\176\229\155\190\229\183\178\228\184\138\228\188\160\228\184\173 updateInfo=", updateInfo)
    return false
  end
  return self.mDataHandler:AddUploadMapInfo(_worldId, shareParamsAdjust)
end

function UploadMapMgr:GetUploadMapInfo(_worldId)
  return self.mDataHandler:GetUploadMapInfo(_worldId)
end

function UploadMapMgr:AddUnUploadMaps()
  local list = self:GetNeedUpLoadMapList()
  for i, v in ipairs(list) do
    self:UpdateUI(v.worldId, self:GetUploadStatus(v.worldId), {
      mapName = v.name
    })
  end
  self.mDataHandler:AddUnUploadMaps()
end

function UploadMapMgr:OpenUIMapUploadList()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_universe"
  })
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/uploadmapv2"
  })
  GetInst("MiniUIManager"):OpenUI("Uploadmapv2", "miniui/miniworld/uploadmapv2", "MiniUIUploadMapPanel")
end

function UploadMapMgr:WhetherUploadMap(_worldId)
  local netState = GetClientInfo():getNetworkState()
  local isOK = false
  if netState == 0 then
    ShowGameTips(GetS(18), 3)
    isOK = false
  elseif netState == 2 then
    isOK = self:OpenUIAutoUploadTips(_worldId)
  else
    isOK = true
  end
  return isOK
end

function UploadMapMgr:OpenUIAutoUploadTips(_worldId)
  if GetClientInfo():isPC() then
    return true
  end
  if self.mDataHandler:IsUploadWithWWNA() then
    return true
  end
  
  local function callback(type)
    threadpool:notify(self.waitUploadSeq, ErrorCode.OK, type)
  end
  
  if GetClientInfo():isAndroid() then
    local mapInfo = self:GetUploadMapInfo(_worldId)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common_universe"
    })
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/uploadmapv2"
    })
    GetInst("MiniUIManager"):OpenUI("main_android", "miniui/miniworld/uploadmapv2", "MiniUIUploadMapTips", {MapInfo = mapInfo, callback = callback})
  elseif GetClientInfo():isApple() then
    local mapInfo = self:GetUploadMapInfo(_worldId)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common_universe"
    })
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/uploadmapv2"
    })
    GetInst("MiniUIManager"):OpenUI("main_ios", "miniui/miniworld/uploadmapv2", "MiniUIUploadMapTips", {MapInfo = mapInfo, callback = callback})
  end
  self.waitUploadSeq = gen_gid()
  local timeout = 99999999
  local code, ret = threadpool:wait(self.waitUploadSeq, timeout)
  DebugUploadMap("OpenUIAutoUploadTips code = ", code, "ret = ", ret)
  return ret == "OK"
end

function UploadMapMgr:IsAutoUploadMap(_worldId, _config)
  local worldId = _worldId
  if not self:IsSupportMapUploadV2() then
    DebugUploadMap("[IsAutoUploadMap]\229\144\142\229\143\176\233\133\141\231\189\174\228\184\141\231\172\166\229\144\136")
    return false
  end
  if not self:IsSupportAutoUpload() then
    DebugUploadMap("[IsAutoUploadMap]\230\156\170\229\188\128\229\144\175\232\135\170\229\138\168\228\184\138\228\188\160\229\188\128\229\133\179")
    return false
  end
  if self:IsDeveloperMap(worldId) then
    DebugUploadMap("[IsAutoUploadMap]\229\188\128\229\143\145\232\128\133\229\156\176\229\155\190\228\184\141\232\135\170\229\138\168\228\184\138\228\188\160")
    return false
  end
  if not self:CheckIsMyMap(worldId) then
    DebugUploadMap("[IsAutoUploadMap]\228\184\141\230\152\175\230\136\145\231\154\132\229\156\176\229\155\190")
    return false
  end
  if not self:IsValidMapSize(_worldId, _config) then
    DebugUploadMap("[IsAutoUploadMap]\229\156\176\229\155\190\229\164\167\229\176\143\228\184\141\231\172\166\229\144\136")
    return false
  end
  return true
end

function UploadMapMgr:StartUploadMapTimer(_worldId)
  self:StopUpdateMapTimer()
  self.mEnableAutoUploadWhenExit = false
  local worldId = _worldId
  local worldDesc = self.mDataHandler:findWorldDesc(worldId)
  if not worldDesc then
    return
  end
  
  local function callfunc(_worldId, _config, _isNotUpload)
    local worldId = _worldId
    _isNotUpload = _isNotUpload or false
    if not self:IsAutoUploadMap(worldId, _config) then
      return
    end
    self.mEnableAutoUploadWhenExit = true
    DebugUploadMap("\232\191\155\229\133\165\230\184\184\230\136\143\229\144\142-\229\135\134\229\164\135\228\184\138\228\188\160\229\156\176\229\155\190, worldId=", worldId, ",name=", worldDesc.worldname, gDebugTraceback())
    threadpool:work(function()
      threadpool:wait(0)
      if _config.open == 1 and not _isNotUpload then
        self:UploadMapInGame(worldId)
      else
        DebugUploadMap("\230\173\164\230\172\161\228\184\141\228\184\138\228\188\160")
      end
      self:StartUpdateMapTimer(worldId)
    end)
  end
  
  DebugUploadMap("\229\189\147\229\137\141\229\156\176\229\155\190\231\142\169\230\179\149\231\177\187\229\158\139 worldtype=", worldDesc.worldtype, ",worldname=", worldDesc.worldname)
  local config = self:GetAutoUploadMapConfig()
  if not config then
    return
  end
  if worldDesc.open ~= 0 then
    DebugUploadMap("\232\191\153\228\184\170\229\156\176\229\155\190\228\184\138\228\188\160\232\191\135\228\186\134 worldId=", worldId, ",worldname=", worldDesc.worldname)
    callfunc(worldId, config, true)
    return
  end
  if config.open == 0 then
    DebugUploadMap("\228\184\141\230\148\175\230\140\129\230\184\184\230\136\143\229\134\133\233\166\150\230\172\161\232\135\170\229\138\168\228\184\138\228\188\160,\229\176\157\232\175\149\232\135\170\229\138\168\230\155\180\230\150\176 worldId=", worldId, ",worldname=", worldDesc.worldname)
    callfunc(worldId, config)
    return
  end
  local start_uploadTime = config.upload_time
  self.game_uploadMap_timerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    self:StopUpdateMapTimer()
    callfunc(worldId, config)
  end, start_uploadTime, 1, 0, false)
  DebugUploadMap("[StartUploadMapTimer]\229\144\175\229\138\168\233\166\150\230\172\161\228\184\138\228\188\160\229\174\154\230\151\182\229\153\168, worldId=", worldId, ",name=", worldDesc.worldname, ",", start_uploadTime, "\231\167\146\228\185\139\229\144\142\228\184\138\228\188\160\228\184\128\230\172\161")
end

function UploadMapMgr:StartUpdateMapTimer(_worldId)
  self:StopUpdateMapTimer()
  local worldId = _worldId
  local config = self:GetAutoUploadMapConfig(true)
  if not config then
    return
  end
  if not self:IsAutoUploadMap(worldId, config) then
    return
  end
  local worldDesc = self.mDataHandler:findWorldDesc(worldId)
  if not worldDesc then
    return
  end
  if config.open == 0 then
    DebugUploadMap("\228\184\141\230\148\175\230\140\129\230\184\184\230\136\143\229\134\133\229\156\176\229\155\190\232\135\170\229\138\168\230\155\180\230\150\176", ",name=", worldDesc.worldname)
    return
  end
  local start_updateTime = config.update_time
  local worldname = ""
  if worldDesc and worldDesc.worldname then
    worldname = worldDesc.worldname
  end
  self.game_updateMap_timerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    if not self:IsAutoUploadMap(worldId) then
      return
    end
    DebugUploadMap("\232\191\155\229\133\165\230\184\184\230\136\143\229\144\142-\229\135\134\229\164\135\230\155\180\230\150\176\229\156\176\229\155\190, worldId=", worldId, ",worldname=", worldname)
    threadpool:work(function()
      threadpool:wait(0)
      self:UploadMapInGame(worldId)
    end)
  end, start_updateTime, 4294967294, 0, false)
  DebugUploadMap("[StartUpdateMapTimer]\229\144\175\229\138\168\230\155\180\230\150\176\228\184\138\228\188\160\229\174\154\230\151\182\229\153\168, worldId=", worldId, ",worldname=", worldDesc.worldname, ",\230\175\143\233\154\148", start_updateTime, "\231\167\146\228\185\139\229\144\142\228\184\138\228\188\160\228\184\128\230\172\161")
end

function UploadMapMgr:UploadMapInGame(_worldId)
  if not ClientCurGame or not ClientCurGame:isInGame() then
    return
  end
  if self:IsUseWifi() then
    if not self:AddUploadMapInfo(_worldId) then
      return
    end
    self:ForceUpload(_worldId)
    self:StartAutoUploadMap(_worldId, true)
  end
end

function UploadMapMgr:ForceUpload(_worldId)
  local status = self:GetUploadStatus(_worldId)
  if status == EUploadMapStatus.Remove or status == EUploadMapStatus.None then
    self:SetUploadStatus(_worldId, EUploadMapStatus.Ready)
  end
end

function UploadMapMgr:StopUpdateMapTimer()
  DebugUploadMap("\229\129\156\230\173\162\232\135\170\229\138\168\228\184\138\228\188\160\229\174\154\230\151\182\229\153\168", gDebugTraceback())
  if self.game_uploadMap_timerKey then
    GetInst("MiniUIScheduler"):unreg(self.game_uploadMap_timerKey)
    self.game_uploadMap_timerKey = nil
  end
  if self.game_updateMap_timerKey then
    GetInst("MiniUIScheduler"):unreg(self.game_updateMap_timerKey)
    self.game_updateMap_timerKey = nil
  end
end

function UploadMapMgr:IsSupportMapUploadV2()
  return self.mDataHandler:IsSupportMapUploadV2()
end

function UploadMapMgr:IsSupportAutoUpdateWhenEnter()
  return self.mDataHandler:IsSupportAutoUpdateWhenEnter()
end

function UploadMapMgr:IsSupportAutoUpload()
  if not EnableUploadMapV2() then
    return false
  end
  return self.mDataHandler:IsSupportAutoUpload()
end

function UploadMapMgr:IsValidMapSize(_worldId, _config)
  return self.mDataHandler:IsValidMapSize(_worldId, _config)
end

function UploadMapMgr:IsDeveloperMap(_worldId)
  return self.mDataHandler:IsDeveloperMap(_worldId)
end

function UploadMapMgr:RecordEvent(_worldId, _sceneId, _cardId, _compId, _evtCode, _params)
  local networkType = GetClientInfo():getNetworkState() or 1
  local worldDesc = self.mDataHandler:findWorldDesc(_worldId)
  if not worldDesc then
    return
  end
  local mapSize = getMapSizeWithoutZip(_worldId)
  mapSize = math.ceil(mapSize * 100 / 1048576) / 100
  local worldType = self:GetWorldType(worldDesc.worldtype)
  local info = {
    standby1 = networkType .. worldType,
    standby2 = mapSize,
    standby3 = _params and _params.costTime or "",
    cid = _worldId or ""
  }
  DebugUploadMap("\228\184\138\230\138\165\228\186\139\228\187\182-sid=", _sceneId, ",cid=", _cardId, ",compId=", _compId, ",evtCode=", _evtCode, ",info=", info)
  standReportEvent(_sceneId, _cardId, _compId, _evtCode, info)
end

function UploadMapMgr:GetWorldType(worldtype)
  if nil == worldtype then
    DebugUploadMap("invalid worldtype")
    return -1
  end
  local worldType = 0
  if worldtype == 0 then
    DebugUploadMap("\229\134\146\233\153\169###maoxian")
    worldType = 1
  elseif worldtype == 1 then
    DebugUploadMap("\229\136\155\233\128\160###chuangzao")
    worldType = 2
  else
    DebugUploadMap("\229\188\128\229\143\145\232\128\133###kaifazhe")
    worldType = 3
  end
  return worldType
end

function UploadMapMgr:UpdateMapSize(_worldId)
  self.mDataHandler:UpdateMapSize(_worldId)
end

function UploadMapMgr:CheckIsMyMap(_worldId)
  return self.mDataHandler:CheckIsMyMap(_worldId)
end

function UploadMapMgr:EnableAutoUploadWhenExit()
  return self.mEnableAutoUploadWhenExit
end

function UploadMapMgr:GetUploadMapConfig()
  return self.mDataHandler:GetUploadMapConfig()
end

function UploadMapMgr:GetAutoUploadMapConfig(isUpdate)
  return self.mDataHandler:GetAutoUploadMapConfig(isUpdate)
end

function UploadMapMgr:IsUseWifi()
  local networkType = GetClientInfo():getNetworkState()
  if GetClientInfo():isPC() then
    return networkType == 1
  end
  return networkType == 1 or networkType == 2 and self.mDataHandler:IsUploadWithWWNA()
end

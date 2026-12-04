local SocialRoomMatchService = Class("SocialRoomMatchService")
_G.SocialRoomMatchService = nil
local instance, isEnterSocialHallGame
local MatchOperateType = {
  Join = 1,
  Cancel = 2,
  MatchSequence = 3
}

function SocialRoomMatchService:GetInst()
  if not _G.SocialRoomMatchService or not instance then
    instance = ClassList.SocialRoomMatchService.instance()
    _G.SocialRoomMatchService = instance
  end
  return _G.SocialRoomMatchService
end

function SocialRoomMatchService:Log(...)
  if GetClientInfo():isPC() then
    print("SocialRoomMatchService", ...)
  else
    MiniLog("SocialRoomMatchService", ...)
  end
end

function SocialRoomMatchService:GetConfigMapList()
  if ns_data and ns_data.room_topic and ns_data.room_topic.map_match_list then
    self:Log("ns_data.room_topic.map_match_list = ", table2json(ns_data.room_topic.map_match_list))
    return ns_data.room_topic.map_match_list
  end
end

function SocialRoomMatchService:OnReceiveMatchProgress(data)
  self:Log("CloudInterface OnReceiveMatchProgress data = ", table2json(data))
  if GetInst("MiniUIManager"):GetUI("SocialRoomSimpleAutoGen") and next(data or {}) then
    if data.type == "match_update" then
      if next(data.detail or {}) then
        local ctrl = GetInst("MiniUIManager"):GetCtrl("SocialRoomSimple")
        local maxPeople = data.detail.total or 0
        local curPeople = data.detail.current or 0
        local str = string.format("%d/%d", curPeople, maxPeople)
        self:Log("SocialRoomMatchService:OnReceiveMatchProgress str = ", str)
        ctrl:RefreshMatchProgress(curPeople, maxPeople, str)
        self:SetPartyGameMatching(true)
      end
    elseif data.type == "cancel_result" then
      if next(data.detail or {}) and data.detail.code == ErrorCode.OK and data.detail.result == ErrorCode.OK then
        local ctrl = GetInst("MiniUIManager"):GetCtrl("SocialRoomSimple")
        ctrl:RefreshMatchStatus(false)
        self:SetPartyGameMatching(false)
        if self.callFunc then
          self.callFunc()
          self.callFunc = nil
        end
      end
    elseif data.type == "reg_result" then
      if next(data.detail or {}) and data.detail.code == ErrorCode.OK and data.detail.result == ErrorCode.OK then
        local ctrl = GetInst("MiniUIManager"):GetCtrl("SocialRoomSimple")
        ctrl:RefreshMatchStatus(true)
        self:SetPartyGameMatching(true)
      end
    elseif data.type == "query_progress" then
      self:CollectMapSequence(data)
    end
  end
end

function SocialRoomMatchService:CollectMapSequence(data)
  self:Log("CollectMapSequence self.collectMapsSequence", table2json(self.collectMapsSequence))
  if self.collectMapsSequence and next(self.collectMapsSequence) == nil then
    for k, v in pairs(self.configMapList) do
      self.collectMapsSequence[tostring(v)] = {}
    end
  end
  local mapId = data.map_id
  local total = data.room_cap
  local current = data.total_uin_num
  if self.collectMapsSequence[tostring(mapId)] then
    self.collectMapsSequence[tostring(mapId)] = {cur = current, all = total}
  end
  self:CheckGetAllMapsInfo()
end

function SocialRoomMatchService:CheckGetAllMapsInfo()
  for k, v in pairs(self.collectMapsSequence) do
    if not next(v) then
      self:Log("CheckGetAllMapsInfo mapInfo not found. mapId = ", k)
      return
    end
  end
  self:Log("CheckGetAllMapsInfo succ collectMapsSequence = ", self.collectMapsSequence)
  self.isWaittingMapSequence = false
  local selectMapId = self:GenerateRandomMapId()
  if selectMapId then
    self:ReqStartMatch(selectMapId)
  end
end

function SocialRoomMatchService:ReqStartMatch(mapId)
  self:Log("CloudInterface ReqStartMatch mapId:", mapId)
  ReqOperaMatchingTeleport(mapId, MatchOperateType.Join, "match_start", 50, 1000)
end

function SocialRoomMatchService:ReqStopMatch(mapId)
  mapId = mapId or self.saveMapId
  if not mapId then
    if self.callFunc then
      self.callFunc()
    end
    local maplist = self:GetConfigMapList()
    for k, v in pairs(maplist) do
      self:ReqStopMatch(v)
    end
    return
  end
  self:Log("CloudInterface ReqStopMatch mapId = ", mapId)
  self.isWaittingMapSequence = false
  ReqOperaMatchingTeleport(mapId, MatchOperateType.Cancel, "match_cancel", 50, 1000)
end

function SocialRoomMatchService:ReqConfigMapsMatchingProgress()
  if self.isWaittingMapSequence and self:IsPartyGameMatching() then
    self:Log("ReqConfigMapsMatchingProgress isWaittingMapSequence stop request.")
    return
  end
  self.isWaittingMapSequence = true
  self.collectMapsSequence = {}
  for k, v in pairs(self.configMapList) do
    self:Log("CloudInterface ReqConfigMapsMatchingProgress mapID:", v)
    ReqOperaMatchingTeleport(v, MatchOperateType.MatchSequence, "match_progress", 50, 1000)
  end
end

function SocialRoomMatchService:OnReceiveMatchFinish(telContent)
  local function ShowMatchLayer(maplist, selectMapId)
    local param = {maplist = maplist, selectMapId = selectMapId}
    
    self:Log("OnReceiveMatchFinish param = ", param)
    GetInst("MiniUIManager"):OpenUI("SocialRoomMatch", "miniui/miniworld/SocialRoomDetail", "SocialRoomMatchAutoGen", param)
  end
  
  self:Log("CloudInterface OnReceiveMatchFinish", table2json(telContent or {}))
  self.enterGameData = telContent
  local selectMapId = self:GetRandomMapID() or telContent.aid
  local maplist = self:GetAllMapInfo()
  if not maplist then
    local configMapList = self:GetConfigMapList()
    print("GetAllMapInfo is nil,request mapinfo configMapList = ", configMapList)
    ReqMapInfo(configMapList, function(maps)
      self:Log("reconnect ReqMapInfo maps = ", maps)
      self:SetAllMapInfo(maps)
      if maps and 0 < #maps then
        ShowMatchLayer(maps, selectMapId)
      end
    end)
  else
    ShowMatchLayer(maplist, selectMapId)
  end
end

function SocialRoomMatchService:EnterGame()
  if self.enterGameData then
    local playerUin = AccountManager:getUin()
    if AccountManager:getMultiPlayer() > 0 and GetIsHost(playerUin) then
      self:Log("CloudInterface Host StartTransfer", table2json(self.enterGameData or {}))
      ShowLoadLoopFrame2(true, "startMapTeleport", 3, GetS(111717))
      threadpool:delay(2, function()
        ShowLoadLoopFrame2(false, "startMapTeleport")
        AccountManager:sendToClientKickInfo(2)
        GetInst("CloudPortalInterface"):StartTransfer(self.enterGameData)
      end)
    else
      self:Log("CloudInterface StartTransfer", table2json(self.enterGameData or {}))
      GetInst("CloudPortalInterface"):StartTransfer(self.enterGameData)
    end
    self.enterGameData = nil
    self:SetPartyGameMatching(false)
    GetInst("MiniUIManager"):CloseUI("SocialRoomMatchAutoGen")
  end
end

function SocialRoomMatchService:IsHasCahceMapInfo()
  local cacheMapInfo = self:GetAllMapInfo()
  if not cacheMapInfo then
    return false
  end
  for m, cfgMapId in pairs(self.configMapList) do
    local bHasLoad = false
    for k, map in pairs(cacheMapInfo) do
      if cfgMapId == map.owid then
        bHasLoad = true
        break
      end
    end
    if not bHasLoad then
      return false
    end
  end
  return true
end

function SocialRoomMatchService:OnNotifyMatchStart()
  MiniLog("0803 version no support.")
  do return end
  self:Log("OnNotifyMatchStart")
  if self:IsPartyGameMatching() then
    self:Log("already matching! dont need match agin.")
    return
  end
  if GetInst("TeamupService"):IsInTeam(AccountManager:getUin()) then
    ShowGameTips("Unable matching in the team.")
    return
  end
  self.configMapList = self:GetConfigMapList()
  if self:IsHasCahceMapInfo() then
    self:Log("hasCacheMapInfo direct request progress.")
    self:ReqConfigMapsMatchingProgress()
  else
    ReqMapInfo(self.configMapList, function(maps)
      self:Log("ReqMapInfo maps = ", maps)
      self:SetAllMapInfo(maps)
      if maps and 0 < #maps then
        self:ReqConfigMapsMatchingProgress()
      end
    end)
  end
end

function SocialRoomMatchService:GenerateRandomMapId()
  local mapSequence = self.collectMapsSequence
  self:Log("GenerateRandomMapId mapSequence = ", mapSequence)
  self:Log("CloudInterface ns_data.room_topic.map_match_player_min = ", ns_data.room_topic.map_match_player_min)
  local cfgMinPlayerNum = ns_data.room_topic.map_match_player_min or 2
  local matchCid = 0
  for k, v in pairs(mapSequence) do
    if cfgMinPlayerNum <= v.cur then
      matchCid = tonumber(k)
      break
    end
  end
  if matchCid == 0 then
    local index = math.random(self:GetAllMapListLength())
    local curIdx = 1
    for k, v in pairs(self.mapInfoList) do
      if curIdx == index then
        matchCid = v.owid
        break
      end
      curIdx = curIdx + 1
    end
    self:Log("SocialRoomMatchCtrl:RandMatch matchCid = ", index, matchCid)
  end
  self:SaveRandomMapID(matchCid)
  self:Log("RandMatch return cid = ", matchCid)
  return matchCid
end

function SocialRoomMatchService:GetAllMapListLength()
  if self.mapInfoList then
    return #self.mapInfoList
  end
  return 0
end

function SocialRoomMatchService:ActivityEnterGame()
  self:SetPartyGameMatching(false)
  local cacheRoomInfo = getReportRoomDescCache()
  local curMapId = cacheRoomInfo and cacheRoomInfo.cid
  curMapId = curMapId or CurWorld and CurWorld:getOWID()
  self:Log("ActivityEnterGame curMapId = ", curMapId, CurWorld:getOWID())
  if GetInst("SocialHallDataMgr") and GetInst("SocialHallDataMgr"):IsSocialMap(curMapId) and self:GetSocialHallEnterGame() then
    self:OnNotifyMatchStart()
  end
  self:SetSocialHallEnterGame(false)
end

function SocialRoomMatchService:IsPartyGameMatching()
  return self.isMatching
end

function SocialRoomMatchService:SetPartyGameMatching(status)
  self.isMatching = status
end

function SocialRoomMatchService:SaveRandomMapID(mapId)
  self.saveMapId = mapId
end

function SocialRoomMatchService:GetRandomMapID()
  return self.saveMapId
end

function SocialRoomMatchService:SetSocialHallEnterGame(isSocialHallGame)
  isEnterSocialHallGame = isSocialHallGame
end

function SocialRoomMatchService:GetSocialHallEnterGame()
  return isEnterSocialHallGame
end

function SocialRoomMatchService:SetAllMapInfo(mapInfolist)
  self.mapInfoList = mapInfolist
end

function SocialRoomMatchService:GetAllMapInfo()
  return self.mapInfoList
end

function SocialRoomMatchService:GetIsWaittingSequence()
  return self.isWaittingMapSequence
end

function SocialRoomMatchService:SetIsWaittingSequence(isWaitting)
  self.isWaittingMapSequence = isWaitting
end

function SocialRoomMatchService:Reset()
  self.callFunc = nil
  self:SetPartyGameMatching(false)
  self:SetSocialHallEnterGame(false)
  self:SetIsWaittingSequence(false)
  self:Log("Reset clear cache data.")
end

function SocialRoomMatchService:CancelMatch(callFunc)
  self.callFunc = callFunc
  self:ReqStopMatch()
end

SocialRoomMatchService:GetInst()

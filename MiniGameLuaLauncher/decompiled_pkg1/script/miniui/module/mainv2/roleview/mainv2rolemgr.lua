local MainV2RoleMgr = Class("MainV2RoleMgr")
local _instance

function LogRoleView(...)
  print("[\232\167\146\232\137\178\230\168\161\229\158\139]", ...)
end

local _skinNum, _isSameDye
E_RoleModelType = {
  Avatar = "Avatar",
  Skin = "Skin",
  Role = "Role",
  None = "None"
}

function MainV2RoleMgr:GetInst()
  if _instance == nil then
    LogRoleView("\229\174\158\228\190\139\229\140\150 MainV2RoleMgr")
    _instance = ClassList.MainV2RoleMgr.instance()
  end
  return _instance
end

function MainV2RoleMgr:InitMgr()
  self.roleCtrl = nil
  self.tryReloadAvatarCnt = 0
  self.isFirstEnter = true
end

function MainV2RoleMgr:ClearPlayerModelCache()
  self.curPlayerModel.avatarPartsCache = {}
end

function MainV2RoleMgr:CreateRoleView(owner)
  self.roleCtrl = ClassList.MainV2RoleCtrl:new()
  self.roleCtrl:bindRoot(owner)
  self.roleCtrl:init()
end

function MainV2RoleMgr:OnClear()
  if self.roleCtrl then
    self.roleCtrl:onRemove()
    self.roleCtrl = nil
  end
  self.tryReloadAvatarCnt = 0
end

function MainV2RoleMgr:OnEnter(isFirstEnter)
  LogRoleView("OnEnter\229\136\183\230\150\176\232\161\168\231\142\176 isFirstEnter=", isFirstEnter)
  if self.roleCtrl then
    self.roleCtrl:onEnter()
  end
  self.timeoutRefreshKey = nil
  self.curPlayerModel = {
    modelType = -1,
    skinIdx = -1,
    roleIdx = -1,
    avatarPartsCache = {},
    isUseDefaultAvatar = false
  }
  local _eventMgr = GetInst("eventMgr")
  _eventMgr:register(EnumGameEvent.Player_Seat_Info_Refresh, self._OnRefreshSeatDisplay, self)
  threadpool:work(function()
    if not isFirstEnter then
      self:_UpdateSeatDisplay()
    end
    threadpool:wait(0)
    threadpool:wait(1)
    print("[\232\174\190\231\189\174\229\164\180\229\131\143-\233\166\150\233\161\181]\229\188\186\229\136\182\229\136\183\230\150\176")
    gUpdateLobbyHeadIcon()
  end)
end

function MainV2RoleMgr:OnExit()
  if self.roleCtrl then
    self.roleCtrl:onExit()
  end
  local _eventMgr = GetInst("eventMgr")
  _eventMgr:unRegister(EnumGameEvent.Player_Seat_Info_Refresh, self._OnRefreshSeatDisplay, self)
  self:_RemoveTimeoutRefreshAvatar()
end

function MainV2RoleMgr:_AddTimeoutRefreshAvatar()
  self.timeoutRefreshKey = GetInst("MiniUIScheduler"):regGloabel(cc.handler(self, self._OnTimeOutRefresh), 5, 1, 1, false)
  LogRoleView("\230\183\187\229\138\160\228\184\139\232\189\189\232\182\133\230\151\182\229\174\154\230\151\182\229\153\168 key=", self.timeoutRefreshKey)
end

function MainV2RoleMgr:_RemoveTimeoutRefreshAvatar()
  if self.timeoutRefreshKey then
    LogRoleView("\231\167\187\233\153\164\228\184\139\232\189\189\232\182\133\230\151\182\229\174\154\230\151\182\229\153\168 key=", self.timeoutRefreshKey)
    GetInst("MiniUIScheduler"):unreg(self.timeoutRefreshKey)
    self.timeoutRefreshKey = nil
  end
end

function MainV2RoleMgr:GetRoleView()
  return self.roleCtrl
end

function MainV2RoleMgr:_OnTimeOutRefresh()
  LogRoleView("\232\182\133\230\151\182\229\136\183\230\150\176")
  self:ClearPlayerModelCache()
  self:_OnRefreshSeatDisplay(true)
end

function MainV2RoleMgr:_OnRefreshSeatDisplay(isForce)
  threadpool:work(function()
    _G.MainV2RoleMgr:_UpdateSeatDisplay(isForce)
  end)
end

function MainV2RoleMgr:UseDefaultRoleView(_player, _modelType, _extraType, _newSeatInfo)
  LogRoleView("\228\189\191\231\148\168\233\187\152\232\174\164\232\163\133\230\137\174\227\128\129\230\155\180\230\150\176\231\154\174\232\130\164\230\136\150\232\167\146\232\137\178-begin")
  threadpool:work(function()
    LogRoleView("\228\189\191\231\148\168\233\187\152\232\174\164\232\163\133\230\137\174\227\128\129\230\155\180\230\150\176\231\154\174\232\130\164\230\136\150\232\167\146\232\137\178-end")
    self:UpdateRoleView({
      playerModel = _player,
      modelType = _modelType,
      extraType = _extraType,
      newSeatInfo = _newSeatInfo,
      isUpdateModel = true,
      isPlayAnimation = true
    })
  end)
end

function MainV2RoleMgr:_UpdateSeatDisplay(isFroce)
  local _newSeatInfo = GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
  LogRoleView("Player_Seat_Info_Refresh \229\136\183\230\150\176\230\149\176\230\141\174 _newSeatInfo=", _newSeatInfo, gDebugTraceback())
  local _player, _modelType, _errorRet, _extraType = self:_getPlayer2Model(_newSeatInfo)
  if not _player then
    LogRoleView("_player is nil \228\184\154\229\138\161\229\177\130\230\151\160\232\167\163")
    return
  end
  if _modelType == E_RoleModelType.Avatar and _extraType == -1 then
    if self.curPlayerModel.isUseDefaultAvatar then
      LogRoleView("\230\151\160\233\156\128\233\135\141\229\164\141\229\136\183\230\150\176\233\187\152\232\174\164avatar")
      self:ReleaseUnuseActorBody(_player)
      return
    end
    if _errorRet and 3 <= #_errorRet then
      LogRoleView("\229\186\149\229\177\130\233\187\152\232\174\164\232\163\133\230\137\174\230\151\160\230\179\149\229\138\160\232\189\189")
      self:ReleaseUnuseActorBody(_player)
      if not self.tryReloadAvatarCnt then
        self.tryReloadAvatarCnt = 0
      end
      if 3 > self.tryReloadAvatarCnt then
        threadpool:work(function()
          threadpool:wait(0)
          threadpool:wait(1)
          self:_UpdateSeatDisplay()
          self.tryReloadAvatarCnt = self.tryReloadAvatarCnt + 1
        end)
        return
      end
    end
    self.curPlayerModel.isUseDefaultAvatar = true
    self:UseDefaultRoleView(_player, E_RoleModelType.Avatar, -1, _newSeatInfo)
    return
  else
    self.curPlayerModel.isUseDefaultAvatar = false
  end
  local isClearCache = false
  if _modelType == E_RoleModelType.Avatar then
    local _isSame, _diffParts = self:IsSameParts(_newSeatInfo.skin)
    if _isSame then
      LogRoleView("\231\177\187\229\158\139\230\163\128\230\181\139-avatar\232\163\133\230\137\174\228\184\128\230\160\183,\230\151\160\233\156\128\233\135\141\229\164\141\229\136\183\230\150\176")
      self:ReleaseUnuseActorBody(_player)
      return
    else
      LogRoleView("\231\177\187\229\158\139\230\163\128\230\181\139-avatar\232\163\133\230\137\174\228\184\141\228\184\128\230\160\183")
      self.curPlayerModel.avatarPartsCache = _newSeatInfo.skin
      self.curPlayerModel.skinIdx = -1
      self.curPlayerModel.roleIdx = -1
      self:UseAvatarRoleView(_player, _newSeatInfo, _diffParts)
    end
  elseif _modelType == E_RoleModelType.Skin then
    if _extraType ~= self.curPlayerModel.skinIdx then
      LogRoleView("\231\177\187\229\158\139\230\163\128\230\181\139-\231\154\174\232\130\164ID\228\184\141\228\184\128\230\160\183,newSkinIdx=", _extraType, ",curSkinIdx=", self.curPlayerModel.skinIdx)
      isClearCache = true
      self:UseDefaultRoleView(_player, E_RoleModelType.Skin, _extraType)
    else
      LogRoleView("\231\177\187\229\158\139\230\163\128\230\181\139-\231\154\174\232\130\164ID\228\184\128\230\160\183,\230\151\160\233\156\128\233\135\141\229\164\141\229\136\183\230\150\176")
      self:ReleaseUnuseActorBody(_player)
    end
    self.curPlayerModel.skinIdx = _extraType
    self.curPlayerModel.roleIdx = -1
    self.curPlayerModel.avatarPartsCache = {}
  elseif _modelType == E_RoleModelType.Role then
    if _extraType ~= self.curPlayerModel.roleIdx then
      LogRoleView("\231\177\187\229\158\139\230\163\128\230\181\139-\232\167\146\232\137\178ID\228\184\141\228\184\128\230\160\183,newRoleIdx=", _extraType, ",curRoleIdx=", self.curPlayerModel.roleIdx)
      isClearCache = true
      self:UseDefaultRoleView(_player, E_RoleModelType.Role, _extraType)
    else
      LogRoleView("\231\177\187\229\158\139\230\163\128\230\181\139-\232\167\146\232\137\178ID\228\184\128\230\160\183,\230\151\160\233\156\128\233\135\141\229\164\141\229\136\183\230\150\176")
      self:ReleaseUnuseActorBody(_player)
    end
    self.curPlayerModel.roleIdx = _extraType
    self.curPlayerModel.skinIdx = -1
    self.curPlayerModel.avatarPartsCache = {}
  end
  if isClearCache then
    self:ClearPlayerModelCache()
  end
end

function MainV2RoleMgr:UseAvatarRoleView(player, newSeatInfo, diffParts)
  local _newSeatInfo = newSeatInfo
  local _diffParts = diffParts
  LogRoleView("\229\188\128\229\167\139\229\136\183\230\150\176 diffParts=", _diffParts)
  local _modelIdCount = 0
  for partId, partInfo in pairs(_diffParts) do
    if partInfo.modelId then
      _modelIdCount = _modelIdCount + 1
      LogRoleView("\230\159\165\232\175\162\232\163\133\230\137\174\230\152\175\229\144\166\232\166\129\228\184\139\232\189\189 partId=", partId, ",modelId=", partInfo.modelId)
    end
  end
  if _modelIdCount == 0 then
    LogRoleView("\230\139\191\228\184\141\229\136\176\232\163\133\230\137\174\228\191\161\230\129\175 \229\143\170\230\155\180\230\150\176\231\154\174\232\130\164\232\163\133\230\137\174\230\136\150\232\135\170\229\174\154\228\185\137\229\164\180\229\131\143")
    self:UseDefaultRoleView(player, E_RoleModelType.Avatar, nil, -1)
    return
  end
  LogRoleView("\229\190\133\230\159\165\232\175\162 _modelIdCount=", _modelIdCount)
  local _headIconParts = {
    hair = 1,
    face = 2,
    eye = 3
  }
  
  local function _onDownloadCallback(modelId, partId, isNew)
    if _headIconParts.hair == partId or _headIconParts.face == partId or _headIconParts.eye == partId then
      LogRoleView("[\232\174\190\231\189\174\229\164\180\229\131\143-\233\166\150\233\161\181]\228\184\139\232\189\189\230\136\150\231\188\147\229\173\152\229\136\183\230\150\176 partId=", partId, ",modelId=", modelId)
      gUpdateLobbyHeadIcon()
    end
    if _modelIdCount == 0 then
      _player, _modelType, _errorRet, _extraType = self:_getPlayer2Model(_newSeatInfo)
      LogRoleView("\229\189\147\229\137\141\232\163\133\230\137\174\228\184\139\232\189\189\229\174\140\230\136\144")
      self:_RemoveTimeoutRefreshAvatar()
      self:UpdateRoleView({
        playerModel = _player,
        modelType = _modelType,
        errorRet = _errorRet,
        extraType = _extraType,
        newSeatInfo = _newSeatInfo,
        isUpdateModel = true,
        isPlayAnimation = true
      })
    end
  end
  
  self:_AddTimeoutRefreshAvatar()
  local _isReqShopConfigs = false
  for partId, partInfo in pairs(_diffParts) do
    local modelId = partInfo.modelId
    
    local function downloadCallback()
      _modelIdCount = _modelIdCount - 1
      LogRoleView("\228\184\139\232\189\189\229\174\140\230\136\144 partId=", partId, ",modelId=", modelId, ",remainModelIdCnt=", _modelIdCount)
      _onDownloadCallback(modelId, partId, true)
    end
    
    local _code = GetInst("ShopService"):CheckSkinPartRes(modelId, nil, nil, nil, downloadCallback)
    if _code == 0 then
      _modelIdCount = _modelIdCount - 1
      _onDownloadCallback(modelId, partId, false)
    elseif _code == 2 then
      _isReqShopConfigs = true
      LogRoleView("\229\149\134\229\159\142\233\133\141\231\189\174\230\156\170\228\184\139\232\189\189")
    end
  end
  if _isReqShopConfigs then
    _isReqShopConfigs = false
    LogRoleView("\229\149\134\229\159\142\233\133\141\231\189\174\232\175\183\230\177\130")
    GetInst("ShopDataManager"):InitSkinPartDefs()
    GetInst("ShopDataManager"):InitSkinSeatInfos()
  end
  self:ReleaseUnuseActorBody(player)
end

function MainV2RoleMgr:UpdateRoleView(data)
  if self.roleCtrl then
    self.roleCtrl:updateDisplay(data)
    LogRoleView("actorbody\231\148\168\228\190\139 \228\189\191\231\148\168\228\186\134=", data and data.playerModel)
    LogRoleView("actorbody\231\148\168\228\190\139 =======")
  else
    self:ReleaseUnuseActorBody(data and data.playerModel)
  end
  gUpdateLobbyHeadIcon(data)
end

function MainV2RoleMgr:ReleaseUnuseActorBody(playerModel)
  if playerModel then
    LogRoleView("actorbody\231\148\168\228\190\139 \233\135\138\230\148\190=", playerModel)
    LogRoleView("actorbody\231\148\168\228\190\139 =======")
    UIActorBodyManager:RealReleaseActorbody(playerModel)
  end
end

function gUpdateLobbyHeadIcon(data)
  local lobbyUI = MainLobbyMgr:GetLobbyUI()
  if lobbyUI then
    if not data then
      local _newSeatInfo = GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
      if not _newSeatInfo or not _newSeatInfo.using then
        return
      end
      data = {
        modelType = E_RoleModelType.Avatar,
        extraType = _G.MainV2RoleMgr:isUseDefaultAvatar() and -1 or 0,
        newSeatInfo = _newSeatInfo
      }
      print("[\232\174\190\231\189\174\229\164\180\229\131\143-\233\166\150\233\161\181]\228\184\187\229\138\168\229\136\183\230\150\176\229\164\180\229\131\143 data.extraType=", data.extraType)
    end
    lobbyUI:updateHeadIcon(data)
  end
end

function MainV2RoleMgr:IsSameParts(targetParts)
  local _skinInfo1 = self.curPlayerModel.avatarPartsCache or {}
  local _skinInfo2 = targetParts or {}
  local _num1 = _skinNum(_skinInfo1)
  local _num2 = _skinNum(_skinInfo2)
  local _firstCompare = _skinInfo1
  local _nextCompare = _skinInfo2
  if _num1 <= _num2 then
    _firstCompare = _skinInfo2
    _nextCompare = _skinInfo1
  end
  local _diffParts = {}
  for partId1, info1 in pairs(_firstCompare) do
    local _skin1 = info1.skin
    local _modelId1 = _skin1.ModelID
    local _dyeInfos1 = _skin1.Data and _skin1.Data.DyeInfo or {}
    local _diffPart = {}
    local _info2 = _nextCompare[partId1]
    if not _info2 then
      _diffPart.modelId = _modelId1
      _diffPart.dyeInfos = _dyeInfos1
    end
    if _info2 then
      local _skin2 = _info2.skin
      local _modelId2 = _skin2.ModelID
      if _modelId1 ~= _modelId2 then
        LogRoleView("\233\131\168\228\187\182\228\184\141\229\144\140=", _modelId2)
        _diffPart.modelId = _modelId2
      end
      local _dyeInfos2 = _skin2.Data and _skin2.Data.DyeInfo or {}
      if not _isSameDye(_dyeInfos1, _dyeInfos2) then
        LogRoleView("\230\159\147\232\137\178\228\184\141\229\144\140=", _modelId2)
        _diffPart.dyeInfos = _dyeInfos2
      end
    end
    if _diffPart.modelId or _diffPart.dyeInfos then
      _diffParts[partId1] = _diffPart
    end
  end
  return next(_diffParts) == nil, _diffParts
end

function MainV2RoleMgr:isUseDefaultAvatar()
  return self.curPlayerModel.isUseDefaultAvatar
end

function MainV2RoleMgr:_getPlayer2Model(seatInfo)
  local player, status, errorRet
  if seatInfo and seatInfo.using then
    if not threadpool.running then
      print("[\232\167\146\232\137\178\230\168\161\229\158\139]error \233\156\128\232\166\129\230\148\190\229\136\176\229\141\143\231\168\139\228\184\173")
    end
    player, status, errorRet = SeatInfoSetCustomBody(97, seatInfo)
    LogRoleView("actorbody\231\148\168\228\190\139 \229\136\155\229\187\186avatar=", player)
    if status == EAddAvatarPartStatus.OK then
      if seatInfo.isWearing and nil == next(seatInfo.skin) then
        LogRoleView("\232\191\148\229\155\158\232\163\133\230\137\174-\233\187\152\232\174\164")
        return player, E_RoleModelType.Avatar, errorRet, -1
      end
      if seatInfo.scale and player then
        player:setScale(seatInfo.scale)
      end
      local msgStr = ""
      for k, partInfo in pairs(seatInfo.skin) do
        local cfg = partInfo.cfg
        msgStr = msgStr .. "partId=" .. cfg.Part .. ",modelId=" .. cfg.ModelID .. "#"
      end
      LogRoleView("\232\191\148\229\155\158\232\163\133\230\137\174=", msgStr)
      return player, E_RoleModelType.Avatar, nil, 0
    elseif status == EAddAvatarPartStatus.Failed_AddPartId then
      LogRoleView("\233\156\128\232\166\129\231\173\137\229\190\133model\229\138\160\232\189\189\229\174\140\230\136\144 errorRet=", errorRet)
      return player, E_RoleModelType.Avatar, errorRet, -1
    end
  else
    LogRoleView("\230\178\161\230\156\137\229\144\175\231\148\168 avatar seatInfo=", seatInfo, gDebugTraceback())
  end
  local skinModel = AccountManager:getRoleSkinModel()
  local model = AccountManager:getRoleModel()
  if 0 < skinModel then
    LogRoleView("\232\191\148\229\155\158\231\154\174\232\130\164 skinModel=", skinModel)
    player = UIActorBodyManager:getSkinBodyWithoutCache(skinModel)
    LogRoleView("actorbody\231\148\168\228\190\139 \229\136\155\229\187\186skin=", player)
    return player, E_RoleModelType.Skin, nil, skinModel
  else
    LogRoleView("\232\191\148\229\155\158\232\167\146\232\137\178 ", model - 1)
    player = UIActorBodyManager:getRoleBody(model - 1, true)
    LogRoleView("actorbody\231\148\168\228\190\139 \229\136\155\229\187\186role=", player)
    return player, E_RoleModelType.Role, nil, model - 1
  end
  return nil, E_RoleModelType.Avatar, errorRet, -1
end

function _skinNum(skinInfo)
  if not skinInfo then
    return 0
  end
  local _cnt = 0
  for _, _2 in pairs(skinInfo) do
    _cnt = _cnt + 1
  end
  return _cnt
end

function _isSameDye(dyeInfos1, dyeInfos2)
  if #dyeInfos1 ~= #dyeInfos2 then
    return false
  end
  for _idx = 1, #dyeInfos1 do
    local _dyeInfo1 = dyeInfos1[_idx]
    local _dyeInfo2 = dyeInfos2[_idx]
    for i = 1, 4 do
      if math.abs(_dyeInfo1[i] - _dyeInfo2[i]) > 0.01 then
        return false
      end
    end
  end
  return true
end

_G.MainV2RoleMgr = GetInst("MainV2RoleMgr")
MiniLog("MainV2RoleMgr loaded finish")

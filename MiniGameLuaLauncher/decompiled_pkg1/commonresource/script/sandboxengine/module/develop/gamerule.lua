function OnSaveWGlobalEx(owid)
end

function OnLoadWGlobalEx(owid)
  local gameRule
  if WorldMgr then
    gameRule = WorldMgr:getGameMakerManager()
  end
  if gameRule then
    gameRule:loadWGlobalExt(owid)
  end
  if not GetClientInfo():isPureServer() then
    GetInst("AIEditorInterface"):EnterWorld()
  end
end

local MAX_GAME_TEAMS = 7
local WGLOBAL_NAME = SANDBOX_LUAMSG_NAME.UGC.WGLOBAL_EX_TO_CLIENT
local GameRule = SandboxClass:Class("GameRule")

function GameRule:constructor(param)
  self._mgr = GameRule
  self._cptr = param
  setmetatable(self, {
    __index = function(t, k)
      if t._mgr[k] then
        return t._mgr[k]
      end
      local cmgr = param
      local f = cmgr and cmgr[k]
      if type(f) == "function" then
        return function(self, ...)
          return f(cmgr, ...)
        end
      end
    end,
    __newindex = function(t, k, v)
      t._mgr[k] = v
    end
  })
  self.globalEx = {}
  SandboxLuaMsg:SubscibeMsgHandle(WGLOBAL_NAME, function(wglobal)
    self:OnWglobalExClientHandle(wglobal)
  end)
end

function GameRule:InitGlobalSet()
  local owid = G_GetWorldId()
  if CSOWorldMgr and owid then
    if not CSOWorldMgr:findWDescExt(owid) then
      CSOWorldMgr:loadDescExt(owid)
    end
    local value = CSOWorldMgr:GetWDescExtValue(owid, "combo_attack") or 0
    self:setComboAttack(value)
    if value == 1 then
      LuaInterface:get_lua_const().isOpenNewHpdecCalculate = true
    else
      LuaInterface:get_lua_const().isOpenNewHpdecCalculate = false
    end
  end
end

function GameRule:setPlayerBaseModel(modeid, scale, teamid)
  if modeid == nil then
    return
  end
  scale = scale or 1
  teamid = teamid or -1
  local pos = string.find(modeid, "_")
  if not pos then
    return
  end
  local sType = string.sub(modeid, 1, pos - 1)
  local sID = string.sub(modeid, pos + 1)
  local spctype = WorldMgr:getSpecialType()
  if sType and sID then
    local owid = WorldMgr:getWorldId()
    if sType == "custom" then
      ModMgr:copyCustomModelFileByMod(owid, sID, true, CUSTOM_MODEL_TYPE, spctype)
    elseif sType == "fullycustom" then
      ModMgr:copyFullyModelFileByMod(owid, sID, spctype)
    elseif sType == "importmodel" then
      ModMgr:copyImportModelFileByMod(owid, sID, spctype)
    end
  end
  if teamid == -1 then
    local playerSetter = self:getPlayerSetter()
    playerSetter:setBaseModel(modeid, scale)
  elseif 0 <= teamid and teamid < MAX_GAME_TEAMS then
    local teamSetter = self:getTeamSetter(teamid)
    teamSetter:setBaseModel(modeid, scale)
  end
end

function GameRule:doGameEndWithWinner(uin)
  if not WorldMgr then
    return false
  end
  local mPlayer = WorldMgr:getPlayerByUin(uin)
  if mPlayer == nil then
    return false
  end
  local teamid = mPlayer:getTeam()
  local teamnum = self:getNumTeam()
  if 0 < teamnum and 0 < teamid then
    for i = 1, teamnum do
      if teamid == i then
        self:setTeamResults(i, TEAM_RESULTS_WIN)
        self:setPlayersResults(i, TEAM_RESULTS_WIN)
      else
        self:setTeamResults(i, TEAM_RESULTS_LOSE)
        self:setPlayersResults(i, TEAM_RESULTS_LOSE)
      end
    end
  elseif ClientCurGame then
    local size = ClientCurGame:requireArrayOfPlayers(-1, -1)
    for i = 1, size do
      local player = ClientCurGame:getIthPlayerInArray(i - 1)
      if player then
        if player:getUin() == uin then
          player:setGameResults(TEAM_RESULTS_WIN)
        else
          player:setGameResults(TEAM_RESULTS_LOSE)
        end
      end
    end
  end
  self:doGameEnd()
  return true
end

function GameMode:doGamePreStart()
  if self:getRuleOptionVal(GMRULE_STARTMODE) == 2 then
    self:onGameStart()
    return
  end
  local countplayer = ClientCurGame and ClientCurGame:getNumPlayers() or 0
  if WorldMgr and WorldMgr:IsRentServerHost() then
    countplayer = countplayer - 1
  end
  if WorldMgr and WorldMgr:isGameMakerRunMode() and RoomManager.m_CurMultiPlayer and countplayer < self:getRuleOptionVal(GMRULE_STARTPLAYERS) then
    return
  end
  if self:getRuleOptionVal(GMRULE_STARTMODE) == 1 then
    if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
      local stage = self:getGameStage()
      self:setCustomGameStage(stage)
    else
      self:setCustomGameStage(CGAME_STAGE_COUNTDOWN)
    end
  else
    if AccountManager:getMultiPlayer() == GAME_NET_MP_GAME_NOT_INIT then
      if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
        local stage = self:getGameStage()
        self:setCustomGameStage(stage)
      else
        self:setCustomGameStage(CGAME_STAGE_COUNTDOWN)
      end
    end
    if GetClientInfo():isPureServer() and ROOM_SERVER_OFFICIAL == GetGameInfo():GetRoomHostType() then
      GameEventQue:postSimpleEvent(GameEventType.WaitHostStartGame)
    end
  end
end

function GameRule:saveWGlobalExtToFile(owid)
  local localdata = self:loadWGlobalExt(owid)
  localdata:Save()
end

function GameRule:loadWGlobalExt(owid)
  local localdata = GetInst("LocalDataManager"):CreateData("root", "wglobal.ex", owid):SetSerializeFlag("json"):SetEncryptFlag("xxtea_64")
  self.globalEx = localdata:GetDataChunk()
  return localdata
end

function GameRule:UpdateWGlobalExt(key, value)
  if key == nil then
    return
  end
  self.globalEx[key] = value
end

function GameRule:GetWGlobalExtValue(key)
  if key == nil then
    return
  end
  return self.globalEx[key]
end

function GameRule:OnSyncWglobalToClient(uin)
  print("GameRule:OnSyncWglobalToClient", WGLOBAL_NAME)
  SandboxLuaMsg.sendToClient(uin, WGLOBAL_NAME, self.globalEx.__REAL_DATA__ or {})
end

function GameRule:OnWglobalExClientHandle(wglobal)
  print("GameRule:OnWglobalExClientHandle", WGLOBAL_NAME, wglobal)
  if wglobal and wglobal.owid then
    self:loadWGlobalExt(wglobal.owid)
  end
  for key, value in pairs(wglobal) do
    self.globalEx[key] = value
  end
end

function GameRule:InitPlayerBackpack(uin, state)
  local player
  if WorldMgr and WorldMgr.getPlayerByUin then
    player = WorldMgr:getPlayerByUin(uin)
  elseif CurWorld then
    player = CurWorld:getActorMgr():findPlayerByUin(uin)
  end
  if not player then
    print("ERROR GameRule.AnyPlayerEnterGame1  ", uin)
    return
  end
  local playerstart = player:getShortcutStartIndex()
  local teamid = player:getTeam()
  local backpack = player:getBackPack()
  if not backpack then
    return
  end
  local val = self:getRuleOptionVal(GMRULE_SAVEMODE)
  local SaveUserData = false
  local worldid = WorldMgr:getFromWorldID()
  local path = "data/rolearch/u" .. uin .. "/w" .. worldid .. ".p"
  if gFunc_isStdioFileExist(path) then
    SaveUserData = true
  end
  
  local function HasInitialprops(startIndex, teamid)
    local maxGirds = 7
    if startIndex == BACKPACK_START_INDEX then
      maxGirds = 29
    end
    local endIndex = startIndex + maxGirds
    for i = startIndex, endIndex do
      local itemDef = self:getPlayerBaseItem(i, teamid)
      local itemid = itemDef and itemDef:getID() or 0
      local itemnum = itemDef and itemDef:getNum() or 0
      if itemid ~= 0 and 0 < itemnum then
        return true
      end
    end
    return false
  end
  
  local function clearBack()
    if ArchiveMgr and ArchiveMgr:getNeedSyncArchive() and SaveUserData then
      backpack:clearPack("GameRuleInit_1")
      ArchiveMgr:loadRoleArchData(player, worldid)
      for i = SHORTCUT_START_INDEX, SHORTCUT_START_INDEX + 7 do
        backpack:afterChangeGrid(i)
      end
      for i = BACKPACK_START_INDEX, BACKPACK_START_INDEX + 29 do
        backpack:afterChangeGrid(i)
      end
    else
      local startIndex = playerstart
      local hasset = HasInitialprops(startIndex, -1)
      startIndex = BACKPACK_START_INDEX
      if not hasset then
        HasInitialprops(startIndex, -1)
      end
      if 0 <= teamid then
        startIndex = playerstart
        hasset = HasInitialprops(startIndex, teamid)
        startIndex = BACKPACK_START_INDEX
        if not hasset then
          HasInitialprops(startIndex, teamid)
        end
      end
      if not hasset then
        local icount = self:getGameInitItemCount(0)
        if 0 < icount then
          for i = 1, icount do
            local item = self:getGameInitItemByIx(0, i - 1)
            if item and 0 < item.itemid and (not (0 < item.prob) or not (math.random(100) >= item.prob)) then
              hasset = true
            end
          end
        end
      end
      if hasset then
        backpack:clearPack("GameRuleInit_2")
      end
    end
  end
  
  local function isOldRole(playerid)
    if not playerid or playerid == 0 then
      return false
    end
    if ns_SRR and ns_SRR.cloud_mode == 1 then
      if player:isNewPlayer() then
        return false
      else
        return true
      end
    end
    local rolenapsave = player:isHaveRoleFile(WorldMgr:getWorldId(), playerid, WorldMgr:getSpecialType())
    local saveuserdata = false
    if ArchiveMgr:getNeedSyncArchive() and SaveUserData then
      saveuserdata = true
    end
    return rolenapsave or saveuserdata
  end
  
  local hasrole = isOldRole(uin)
  if ns_SRR and ns_SRR.cloud_mode == 1 and hasrole then
    return
  end
  if val == 0 then
    local isFirstSetResetBtn = false
    local m_CurGame = ClientGameMgr:getCurGame()
    if m_CurGame and (m_CurGame:getTypeName() == "MpGameSurvive" or m_CurGame:getTypeName() == "StandaloneServer") then
      isFirstSetResetBtn = IsFirstSetPlayResetBtnMp(val, hasrole)
    else
      isFirstSetResetBtn = IsFirstSetPlayResetBtn(val, hasrole)
    end
    if isFirstSetResetBtn == false then
      return
    end
  elseif SSMainManager:isEditToRun() then
    clearBack()
  end
  
  local function AdditemToBackpack(startIndex, teamid)
    local maxGirds = 7
    if startIndex == BACKPACK_START_INDEX then
      maxGirds = 29
    elseif startIndex == EQUIP_START_INDEX then
      maxGirds = 4
    end
    local endIndex = startIndex + maxGirds
    for i = startIndex, endIndex do
      local itemDef = self:getPlayerBaseItem(i, teamid)
      local itemid = itemDef and itemDef:getID() or 0
      local itemnum = itemDef and itemDef:getNum() or 0
      if itemid ~= 0 and 0 < itemnum then
        backpack:setItem(itemid, i, itemnum)
      end
    end
  end
  
  local function checkFlag(type)
    if not hasrole then
      return true
    end
    if ArchiveMgr:getNeedSyncArchive() then
      if not SaveUserData then
        return true
      elseif type == 0 and ArchiveMgr:getNeedSyncPlayerAttr(PLAYER_ATTR_BAGCONF) then
        return false
      elseif type == 1 and ArchiveMgr:getNeedSyncPlayerAttr(PLAYER_ATTR_SHORTCUT) then
        return false
      elseif type == 2 and ArchiveMgr:getNeedSyncPlayerAttr(PLAYER_ATTR_EQUIPCUT) then
        return false
      elseif ArchiveMgr:getNeedSyncPlayerAttr(PLAYER_ATTR_BAGCONF) or ArchiveMgr:getNeedSyncPlayerAttr(PLAYER_ATTR_SHORTCUT) then
        return false
      end
    end
    return true
  end
  
  local startIndex = playerstart
  if checkFlag(0) then
    AdditemToBackpack(startIndex, -1)
  end
  if checkFlag(1) then
    startIndex = BACKPACK_START_INDEX
    AdditemToBackpack(startIndex, -1)
  end
  if checkFlag(2) then
    startIndex = EQUIP_START_INDEX
    AdditemToBackpack(startIndex, -1)
  end
  local timcount = self:getNumTeam()
  if 0 <= teamid and (self:getTeamAssignMode() ~= TEAM_ASSIGN_BYFREE or self:getTeamAssignMode() == TEAM_ASSIGN_BYFREE and timcount <= 1) then
    if self:getCustomFuncState(CUSTOM_ITEMS_ENABLE, teamid) then
      startIndex = playerstart
      if checkFlag(0) then
        AdditemToBackpack(startIndex, teamid)
      end
      if checkFlag(1) then
        startIndex = BACKPACK_START_INDEX
        AdditemToBackpack(startIndex, teamid)
      end
    end
    if checkFlag(4) then
      local icount = self:getGameInitItemCount(0)
      if 0 < icount then
        for i = 1, icount do
          local item = self:getGameInitItemByIx(0, i - 1)
          if item and 0 < item.itemid and (not (0 < item.prob) or not (math.random(100) >= item.prob)) then
            local num = backpack:addItem_byGameInitItem(item)
            if num < 0 then
              break
            end
          end
        end
      end
    end
  end
end

function GameRule:PlayerSelectTeam(uin, teamid)
  if teamid < 1 and 6 < teamid then
    return
  end
  if self:getTeamAssignMode() ~= TEAM_ASSIGN_BYFREE then
    return
  end
  local player
  if WorldMgr and WorldMgr.getPlayerByUin then
    player = WorldMgr:getPlayerByUin(uin)
  elseif CurWorld then
    player = CurWorld:getActorMgr():findPlayerByUin(uin)
  end
  if not player then
    print("ERROR GameRule.AnyPlayerEnterGame1  ", uin)
    return
  end
  local val = self:getRuleOptionVal(GMRULE_SAVEMODE)
  local SaveUserData = false
  local worldid = WorldMgr:getFromWorldID()
  local path = "data/rolearch/u" .. uin .. "/w" .. worldid .. ".p"
  if gFunc_isStdioFileExist(path) then
    SaveUserData = true
  end
  
  local function isOldRole(playerid)
    if not playerid or playerid == 0 then
      return false
    end
    if ns_SRR and ns_SRR.cloud_mode == 1 then
      if player:isNewPlayer() then
        return false
      else
        return true
      end
    end
    local rolenapsave = player:isHaveRoleFile(WorldMgr:getWorldId(), playerid, WorldMgr:getSpecialType())
    local saveuserdata = false
    if ArchiveMgr:getNeedSyncArchive() and SaveUserData then
      saveuserdata = true
    end
    return rolenapsave or saveuserdata
  end
  
  local hasrole = isOldRole(uin)
  if val == 0 then
    if ns_SRR and ns_SRR.cloud_mode == 1 then
      if hasrole then
        return
      end
    else
      local isFirstSetResetBtn = false
      local m_CurGame = ClientGameMgr:getCurGame()
      if m_CurGame and (m_CurGame:getTypeName() == "MpGameSurvive" or m_CurGame:getTypeName() == "StandaloneServer") then
        isFirstSetResetBtn = IsFirstSetPlayResetBtnMp(val, hasrole)
      else
        isFirstSetResetBtn = IsFirstSetPlayResetBtn(val, hasrole)
      end
      if isFirstSetResetBtn == false then
        return
      end
    end
  end
  local backpack = player:getBackPack()
  if not backpack then
    return
  end
  
  local function AdditemToBackpack(startIndex, teamid)
    local maxGirds = 7
    if startIndex == BACKPACK_START_INDEX then
      maxGirds = 29
    elseif startIndex == EQUIP_START_INDEX then
      maxGirds = 4
    end
    local endIndex = startIndex + maxGirds
    for i = startIndex, endIndex do
      local itemDef = self:getPlayerBaseItem(i, teamid)
      local itemid = itemDef and itemDef:getID() or 0
      local itemnum = itemDef and itemDef:getNum() or 0
      if itemid ~= 0 and 0 < itemnum then
        backpack:setItem(itemid, i, itemnum)
      end
    end
  end
  
  local function checkFlag(type)
    if not hasrole then
      return true
    end
    if ArchiveMgr:getNeedSyncArchive() then
      if not SaveUserData then
        return true
      elseif type == 0 and ArchiveMgr:getNeedSyncPlayerAttr(PLAYER_ATTR_BAGCONF) then
        return false
      elseif type == 1 and ArchiveMgr:getNeedSyncPlayerAttr(PLAYER_ATTR_SHORTCUT) then
        return false
      elseif type == 2 and ArchiveMgr:getNeedSyncPlayerAttr(PLAYER_ATTR_EQUIPCUT) then
        return false
      elseif ArchiveMgr:getNeedSyncPlayerAttr(PLAYER_ATTR_BAGCONF) or ArchiveMgr:getNeedSyncPlayerAttr(PLAYER_ATTR_SHORTCUT) then
        return false
      end
    end
    return true
  end
  
  if 1 <= teamid then
    if self:getCustomFuncState(CUSTOM_ITEMS_ENABLE, teamid) then
      local startIndex = player:getShortcutStartIndex()
      if checkFlag(0) then
        AdditemToBackpack(startIndex, teamid)
      end
      if checkFlag(1) then
        startIndex = BACKPACK_START_INDEX
        AdditemToBackpack(startIndex, teamid)
      end
    end
    if checkFlag(4) then
      local icount = self:getGameInitItemCount(0)
      if 0 < icount then
        for i = 1, icount do
          local item = self:getGameInitItemByIx(0, i - 1)
          if item and 0 < item.itemid and (not (0 < item.prob) or not (math.random(100) >= item.prob)) then
            local num = backpack:addItem_byGameInitItem(item)
            if num < 0 then
              break
            end
          end
        end
      end
    end
  end
end

function GameRule:PlayerRevived(uin)
  local player
  if WorldMgr and WorldMgr.getPlayerByUin then
    player = WorldMgr:getPlayerByUin(uin)
  elseif CurWorld then
    player = CurWorld:getActorMgr():findPlayerByUin(uin)
  end
  if not player then
    print("ERROR GameRule.PlayerRevived  ", uin)
    return
  end
  local backpack = player:getBackPack()
  if not backpack then
    return
  end
  local icount = self:getGameInitItemCount(1)
  if 0 < icount then
    for i = 1, icount do
      local item = self:getGameInitItemByIx(1, i - 1)
      if item and 0 < item.itemid and (not (0 < item.prob) or not (math.random(100) >= item.prob)) then
        local num = backpack:addItem_byGameInitItem(item)
        if num < 0 then
          break
        end
      end
    end
  end
end

function GameRule:NomalToUGCMap()
  if self:getTeamEnable(0) then
    local enable = self:getCustomFuncState(CUSTOM_PERMIT_ENABLE, 0)
    if enable then
      local optionIds = {
        ENABLE_PLACEBLOCK,
        ENABLE_USEITEM,
        ENABLE_DESTROYBLOCK,
        ENABLE_JUMPTWICE,
        ENABLE_MOVE,
        ENABLE_ATTACK,
        ENABLE_BEATTACKED,
        ENABLE_BEKILLED,
        ENABLE_PICKUP,
        ENABLE_DISCARDITEM,
        ENABLE_CALLRINDER
      }
      for i = 1, #optionIds do
        enable = self:getPlayerPermit(optionIds[i], 0)
        self:setPlayerPermit(optionIds[i], enable)
      end
      self:setCustomFuncState(CUSTOM_PERMIT_ENABLE, false, 0)
    end
    enable = self:getCustomFuncState(CUSTOM_ATTRS_ENABLE, 0)
    if enable then
      local options = {
        PATTR_HP,
        PATTR_ATTACKPHY,
        PATTR_ATTACKELEM,
        PATTR_DEFPHY,
        PATTR_DEFELEM,
        PATTR_SPEED
      }
      for i = 1, #options do
        local value = self:getPlayerBaseAttr(options[i], 0)
        self:setPlayerBaseAttr(options[i], value)
      end
      local isstrength = self:getIsStrengthUsed(0)
      self:setStrengthUsed(isstrength)
      local ruleId = isstrength and PATTR_STRENGTH or PATTR_HUNGER
      self:setStrengthFoodShowState(isstrength and 2 or 1)
      local value = self:getPlayerBaseAttr(ruleId, 0)
      self:setPlayerBaseAttr(ruleId, value)
      self:setCustomFuncState(CUSTOM_ATTRS_ENABLE, false, 0)
    end
    enable = self:getCustomFuncState(CUSTOM_MODEL_ENABLE, 0)
    if enable then
      local value = self:getPlayerBaseModelID(0)
      self:setPlayerBaseModel(value, 1)
      self:setCustomFuncState(CUSTOM_MODEL_ENABLE, true)
      self:setCustomFuncState(CUSTOM_MODEL_ENABLE, false, 0)
    end
    enable = self:getCustomFuncState(CUSTOM_ITEMS_ENABLE, 0)
    if enable then
      for i = 0, 7 do
        local itemDef = self:getPlayerBaseItem(i + SHORTCUT_START_INDEX, 0)
        if itemDef and 0 < itemDef:getID() then
          self:setPlayerBaseItem(i + SHORTCUT_START_INDEX, itemDef:getID(), itemDef:getNum())
        end
      end
      for i = 0, 29 do
        local itemDef = self:getPlayerBaseItem(i + BACKPACK_START_INDEX, 0)
        if itemDef and 0 < itemDef:getID() then
          self:setPlayerBaseItem(i + BACKPACK_START_INDEX, itemDef:getID(), itemDef:getNum())
        end
      end
      self:setCustomFuncState(CUSTOM_ITEMS_ENABLE, false, 0)
    end
  end
end

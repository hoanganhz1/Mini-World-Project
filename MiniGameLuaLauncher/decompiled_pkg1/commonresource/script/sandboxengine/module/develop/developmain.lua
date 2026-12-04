require("sandboxengine.common.CoroutinePool")
local AllWorld = {}
local LastWorldId = 0

function initDevWorld(mapid)
  local mapid = mapid + 1
  if AllWorld[mapid] then
    _G.CurWorld = AllWorld[mapid]
  else
    _G.CurWorld = SandboxClass.WorldGen:new(CurWorld)
    AllWorld[mapid] = _G.CurWorld
  end
end

function getLastEnterWorldId()
  return LastWorldId
end

function clearDevWorld()
  if _G.CurWorld then
    _G.CurWorld:onDestructor()
  end
  _G.CurWorld = nil
end

function clearAllworld()
  for k, v in pairs(AllWorld) do
    v:onDestructor()
  end
  AllWorld = {}
  _G.CurWorld = nil
end

function onWorldMgrInit()
  _G.ChangeModelManager = SandboxClass.ChangeModelManager:new()
  _G.GraphicsManager = SandboxClass.GraphicsManager:new()
  _G.TriggerObjLibMgr = SandboxClass.TriggerObjLibMgr:new(WorldMgr._cptr, AccountManager:getMultiPlayer() > 0)
  _G.LivingToolMgr = SandboxClass.LivingToolMgr:new()
  if WorldMgr then
    WorldMgr:addManager("UGCFramework", UGCFramework:GetInst())
    WorldMgr:addManager("UGCRuntime", UGCRuntime:GetInst())
    WorldMgr:addManager("QQMusicPlayer", QQMusicPlayer:getInstance())
    WorldMgr:addManager("QQMusicPlayer4Trigger", QQMusicPlayer4Trigger:GetSingletonPtr())
    WorldMgr:addManager("MiniClubMusicPlayer", MiniClubMusicPlayer:getInstance())
    WorldMgr:addManager("MusicClubSync", MusicClubSync:getInstance())
    WorldMgr:addManager("DealMusicClub", DealMusicClub:getInstance())
    if utils.env >= 10 then
      WorldMgr:addManager("BlockSync", BlockSync:getInstance())
    end
    if TriggerScriptMgr:GetSingletonPtr().GetGlobalDataMgr then
      local mgr = TriggerScriptMgr:GetSingletonPtr():GetGlobalDataMgr()
      if mgr then
        mgr:Init()
      end
    end
  end
  if MusicDanceClubManager then
    MusicDanceClubManager:constructor()
  end
  if GameVmInterface then
    GameVmInterface:OnEnterWorld()
  end
end

function onWorldMgrRelease()
  if ChangeModelManager then
    ChangeModelManager:onDestructor()
  end
  if GraphicsManager then
    GraphicsManager:onDestructor()
  end
  if TriggerObjLibMgr then
    TriggerObjLibMgr:onDestructor()
  end
  if LivingToolMgr then
    LivingToolMgr:onDestructor()
  end
  if WorldMgr then
    WorldMgr:onDestructor()
  end
  if MusicDanceClubManager then
    MusicDanceClubManager:destructor()
  end
  if GameVmInterface then
    GameVmInterface:OnLeaveWorld()
  end
  if TriggerScriptMgr then
    local mgr = TriggerScriptMgr:GetSingletonPtr():GetGlobalDataMgr()
    if mgr then
      mgr:Clear()
    end
  end
  _G.gCoroutinePool:Clear()
end

function initWorldMgr()
  _G.WorldMgr = SandboxClass.WorldManager:new(WorldMgr)
  if ScriptSupportDebug and ScriptSupportDebug.setCloudClientDebug then
    ScriptSupportDebug:setCloudClientDebug(false)
  end
end

function clearWorldMgr()
  if _G.WorldMgr then
    _G.WorldMgr:destructor()
  end
  _G.WorldMgr = nil
end

local function createGlobalModule()
  _G.MapConvertManager = SandboxClass.MapConvertManager:new()
  _G.WorldStringTranslateMgr = SandboxClass.WorldStringTranslateManager:new()
  _G.TranslateMgr = ClassList.TranslateMgr:new()
end

createGlobalModule()
if GetClientInfo() then
  GetClientInfo().GetAllModFileSumSize = function(self)
    return ModFileMgr:GetAllModFileSumSize()
  end
  GetClientInfo().IsAllFileDownloadComplete = function(self)
    return ModFileMgr:IsAllFileDownloadComplete()
  end
end
if CustomModelMgr then
  function CustomModelMgr:copyModelFileByMod(owid, modelfilename, isactor, reType, specialType)
    if isactor == nil then
      isactor = false
    end
    reType = reType or CUSTOM_MODEL_TYPE
    specialType = specialType or NORMAL_WORLD
    ModMgr:copyCustomModelFileByMod(owid, modelfilename, isactor, reType, specialType)
  end
  
  function CustomModelMgr:copyModelFileByModDir(dir, modelfilename, isactor, reType, mod, owid)
    if isactor == nil then
      isactor = false
    end
    reType = reType or CUSTOM_MODEL_TYPE
    ModMgr:copyCustomModelFileByModDir(dir, modelfilename, isactor, reType, mod, owid)
  end
end
if FullyCustomModelMgr then
  function FullyCustomModelMgr:copyModelFileByMod(owid, modelfilename, specialType)
    if specialType == nil then
      specialType = NORMAL_WORLD
    end
    ModMgr:copyFullyModelFileByMod(owid, modelfilename, specialType)
  end
  
  function FullyCustomModelMgr:copyModelFileByModDir(dir, modelfilename, mod, owid)
    ModMgr:copyFullyModelFileByModDir(dir, modelfilename, mod, owid)
  end
end
if ImportCustomModelMgr then
  function ImportCustomModelMgr:copyModelFileByMod(owid, modelfilename, specialType)
    if specialType == nil then
      specialType = NORMAL_WORLD
    end
    ModMgr:copyImportModelFileByMod(owid, modelfilename, specialType)
  end
  
  function ImportCustomModelMgr:copyModelFileByModDir(dir, modelfilename, mod, owid)
    ModMgr:copyImportModelFileByModDir(dir, modelfilename, mod, owid)
  end
end
if AccountManager then
  function AccountManager:isExistMod(...)
    ModMgr:isExistMod(...)
  end
  
  function AccountManager:GetNotDefaultModMaterialUUID(...)
    return ModMgr:GetNotDefaultModMaterialUUID(...)
  end
  
  function AccountManager:getModDescByUUID(...)
    return ModMgr:getModDescByUUID(...)
  end
  
  function AccountManager:getCurWorldId(...)
    return WorldArchiveMgr:getCurWorldId(...)
  end
  
  function AccountManager:setCurWorldId(...)
    return WorldArchiveMgr:setCurWorldId(...)
  end
  
  function AccountManager:getEducationDefaultWorldId(...)
    return WorldArchiveMgr:getEducationDefaultWorldId(...)
  end
  
  function AccountManager:updateMyWorld(...)
    return WorldArchiveMgr:updateMyWorld(...)
  end
  
  function AccountManager:updateMyWorldList(...)
    return WorldArchiveMgr:updateMyWorldList(...)
  end
  
  function AccountManager:updateHGWorld(...)
    return WorldArchiveMgr:updateHGWorld(...)
  end
  
  function AccountManager:updateHGWorldList(...)
    return WorldArchiveMgr:updateHGWorldList(...)
  end
  
  function AccountManager:performResumeUpdateMyWorldList(...)
    return WorldArchiveMgr:performResumeUpdateMyWorldList(...)
  end
  
  function AccountManager:getOpenWorldList(...)
    return WorldArchiveMgr:getOpenWorldList(...)
  end
  
  function AccountManager:getHGWorldList(...)
    return WorldArchiveMgr:getHGWorldList(...)
  end
  
  function AccountManager:findWorldDesc(...)
    if IsOverseasVer() or isAbroadEvn() then
      if WorldArchiveMgr.findWorldDescIncludeFromowid then
        return WorldArchiveMgr:findWorldDescIncludeFromowid(...)
      else
        return WorldArchiveMgr:findWorldDesc(...)
      end
    else
      return WorldArchiveMgr:findWorldDesc(...)
    end
  end
  
  function AccountManager:findWorldDescIncludeFromowid(...)
    local worldInfo = WorldArchiveMgr:findWorldDesc(...)
    if not worldInfo and WorldArchiveMgr.findWorldDescIncludeFromowid then
      return WorldArchiveMgr:findWorldDescIncludeFromowid(...)
    end
    return worldInfo
  end
  
  function AccountManager:syncWorldDesc(...)
    return WorldArchiveMgr:syncWorldDesc(...)
  end
  
  function AccountManager:requestCreateWorldMap(...)
    return WorldArchiveMgr:requestCreateWorldMap(...)
  end
  
  function AccountManager:doCreateWorldForEducation(...)
    return WorldArchiveMgr:doCreateWorldForEducation(...)
  end
  
  function AccountManager:requestCreateWorld(...)
    local params = {
      ...
    }
    local ret = WorldArchiveMgr:requestCreateWorld(...)
    local traceback = gDebugTraceback and gDebugTraceback() or ""
    print("\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>AccountManager.requestCreateWorld ret=", ret, params, traceback)
    if ret and ReportGameActive then
      ReportGameActive({roomType = "single", params = params})
    end
    return ret
  end
  
  function AccountManager:requestCreateWorldNotEnter(...)
    return WorldArchiveMgr:requestCreateWorldNotEnter(...)
  end
  
  function AccountManager:requestCopyExistWorld(...)
    return WorldArchiveMgr:requestCopyExistWorld(...)
  end
  
  function AccountManager:preCreateWorldByTemp(...)
    return WorldArchiveMgr:preCreateWorldByTemp(...)
  end
  
  function AccountManager:requestCreateWorldByTemp(...)
    return WorldArchiveMgr:requestCreateWorldByTemp(...)
  end
  
  function AccountManager:requestCreateWorldByTempAsync(...)
    return WorldArchiveMgr:requestCreateWorldByTempAsync(...)
  end
  
  function AccountManager:requestDeleteWorld(...)
    return WorldArchiveMgr:requestDeleteWorld(...)
  end
  
  function AccountManager:requestEnterWorld(...)
    if ReqDownloadArchiveFile then
      ReqDownloadArchiveFile(...)
    end
    TranslateMgr:downloadWorldTranslate(...)
    local params = {
      ...
    }
    LastWorldId = params[1] or 0
    local ret = WorldArchiveMgr:requestEnterWorld(...)
    local traceback = gDebugTraceback and gDebugTraceback() or ""
    print("\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>AccountManager.requestJoinRentWorld ret=", ret, params, traceback)
    if ret then
      local roomType = params[2] and "multi_host" or "single"
      local worldId = params[1] or 0
      if ReportGameActive then
        ReportGameActive({worldId = worldId, roomType = roomType})
      end
    end
    return ret
  end
  
  function AccountManager:ChangeWorldToEditorSceneWorld(...)
    return WorldArchiveMgr:ChangeWorldToEditorSceneWorld(...)
  end
  
  function AccountManager:setCurWorldRecordButton(...)
    return WorldArchiveMgr:setCurWorldRecordButton(...)
  end
  
  function AccountManager:getCurWorldRecordButton(...)
    return WorldArchiveMgr:getCurWorldRecordButton(...)
  end
  
  function AccountManager:setSupportLang(...)
    return WorldArchiveMgr:setSupportLang(...)
  end
  
  function AccountManager:getWorldSupportLang(...)
    return WorldArchiveMgr:getWorldSupportLang(...)
  end
  
  function AccountManager:setArchiveLang(...)
    return WorldArchiveMgr:setArchiveLang(...)
  end
  
  function AccountManager:getArchiveLang(...)
    return WorldArchiveMgr:getArchiveLang(...)
  end
  
  function AccountManager:setMultiLangName(...)
    return WorldArchiveMgr:setMultiLangName(...)
  end
  
  function AccountManager:UpdateLastBlockChangeTime(...)
    return WorldArchiveMgr:UpdateLastBlockChangeTime(...)
  end
  
  function AccountManager:requestCreateWorldByTempAsync(...)
    return WorldArchiveMgr:requestCreateWorldByTempAsync(...)
  end
  
  function AccountManager:createWorldTools(...)
    return MapConvertManager:createWorldTools(...)
  end
  
  function AccountManager:SaveWorldToolsInfoFile(...)
    return MapConvertManager:SaveWorldToolsInfoFile(...)
  end
  
  function AccountManager:GetUinFromWorldToolsInfoFile(...)
    return MapConvertManager:GetUinFromWorldToolsInfoFile(...)
  end
  
  function AccountManager:CanOpenContainerForCopiedMap(...)
    return MapConvertManager:CanOpenContainerForCopiedMap(...)
  end
  
  function AccountManager:requestLockOWorld(...)
    return WorldArchiveMgr:requestLockOWorld(...)
  end
  
  function AccountManager:requestOpenOWorld(...)
    return WorldArchiveMgr:requestOpenOWorld(...)
  end
  
  function AccountManager:requestBanOWorld(...)
    return WorldArchiveMgr:requestBanWorld(...)
  end
  
  function AccountManager:requestPauseOpenWorld(...)
    return WorldArchiveMgr:requestPauseOpenWorld(...)
  end
  
  function AccountManager:requestContinueOpenWorld(...)
    return WorldArchiveMgr:requestContinueOpenWorld(...)
  end
  
  function AccountManager:requestAbortOpenWorld(...)
    return WorldArchiveMgr:requestAbortOpenWorld(...)
  end
  
  function AccountManager:requestMemoOWorld(...)
    return WorldArchiveMgr:requestMemoOWorld(...)
  end
  
  function AccountManager:requestChangeOWorldCloudArchive(...)
    return WorldArchiveMgr:requestChangeOWorldCloudArchive(...)
  end
  
  function AccountManager:requestChangeOWorldRemoveAudit(...)
    return WorldArchiveMgr:requestChangeOWorldRemoveAudit(...)
  end
  
  function AccountManager:requestChangeOWorldName(...)
    return WorldArchiveMgr:requestChangeOWorldName(...)
  end
  
  function AccountManager:requestDownWorld(...)
    return WorldArchiveMgr:requestDownWorld(...)
  end
  
  function AccountManager:requestLoadWorld(...)
    return WorldArchiveMgr:requestLoadWorld(...)
  end
  
  function AccountManager:checkLoadWorld(...)
    return WorldArchiveMgr:checkLoadWorld(...)
  end
  
  function AccountManager:pauseDownloadWorld(...)
    return WorldArchiveMgr:pauseDownloadWorld(...)
  end
  
  function AccountManager:continueDownloadWorld(...)
    return WorldArchiveMgr:continueDownloadWorld(...)
  end
  
  function AccountManager:addLoadWorldData(...)
    return WorldArchiveMgr:addLoadWorldData(...)
  end
  
  function AccountManager:delLoadWorldData(...)
    return WorldArchiveMgr:delLoadWorldData(...)
  end
  
  function AccountManager:isInMyWorld(...)
    return WorldArchiveMgr:isInMyWorld(...)
  end
  
  function AccountManager:clearWatchOW(...)
    return WorldArchiveMgr:clearWatchOW(...)
  end
  
  function AccountManager:getWatchOwNum(...)
    return WorldArchiveMgr:getWatchOwNum(...)
  end
  
  function AccountManager:getWatchOWOffset(...)
    return WorldArchiveMgr:getWatchOWOffset(...)
  end
  
  function AccountManager:getWarchOwDesc(...)
    return WorldArchiveMgr:getWarchOwDesc(...)
  end
  
  function AccountManager:clearExceptOW(...)
    return WorldArchiveMgr:clearExceptOW(...)
  end
  
  function AccountManager:clearAttentionOW(...)
    return WorldArchiveMgr:clearAttentionOW(...)
  end
  
  function AccountManager:initAttentionIds(...)
    return WorldArchiveMgr:initAttentionIds(...)
  end
  
  function AccountManager:addAttentionIds(...)
    return WorldArchiveMgr:addAttentionIds(...)
  end
  
  function AccountManager:removeAttentionIds(...)
    return WorldArchiveMgr:removeAttentionIds(...)
  end
  
  function AccountManager:isAttentionWorld(...)
    return WorldArchiveMgr:isAttentionWorld(...)
  end
  
  function AccountManager:getAttentionOwNum(...)
    return WorldArchiveMgr:getAttentionOwNum(...)
  end
  
  function AccountManager:getAttentionWorldDesc(...)
    return WorldArchiveMgr:getAttentionWorldDesc(...)
  end
  
  function AccountManager:getCurWorldSeed(...)
    return WorldArchiveMgr:getCurWorldSeed(...)
  end
  
  function AccountManager:getCurWorldDesc(...)
    return WorldArchiveMgr:getCurWorldDesc(...)
  end
  
  function AccountManager:getNumOwCommentList(...)
    return WorldArchiveMgr:getNumOwCommentList(...)
  end
  
  function AccountManager:delOwComment(...)
    return WorldArchiveMgr:delOwComment(...)
  end
  
  function AccountManager:getOffsetOwComment(...)
    return WorldArchiveMgr:getOffsetOwComment(...)
  end
  
  function AccountManager:updateOwCommentList(...)
    return WorldArchiveMgr:updateOwCommentList(...)
  end
  
  function AccountManager:respSearchMap(...)
    return WorldArchiveMgr:respSearchMap(...)
  end
  
  function AccountManager:isSearchMapFinished(...)
    return WorldArchiveMgr:isSearchMapFinished(...)
  end
  
  function AccountManager:getSearchedMapNum(...)
    return WorldArchiveMgr:getSearchedMapNum(...)
  end
  
  function AccountManager:getSearchMapResult(...)
    return WorldArchiveMgr:getSearchMapResult(...)
  end
  
  function AccountManager:createSelectRoleWorld(...)
    return WorldArchiveMgr:createSelectRoleWorld(...)
  end
  
  function AccountManager:createNewbieWorld(...)
  end
  
  function AccountManager:createWorldByDocument(...)
    return WorldArchiveMgr:createWorldByDocument(...)
  end
  
  function AccountManager:toggleWorldType(...)
    return WorldArchiveMgr:toggleWorldType(...)
  end
  
  function AccountManager:getOneMapPath(...)
    return WorldArchiveMgr:getOneMapPath(...)
  end
  
  function AccountManager:getMapPath(...)
    return WorldArchiveMgr:getMapPath(...)
  end
  
  function AccountManager:saveWorldForNewMap(...)
    return WorldArchiveMgr:saveWorldForNewMap(...)
  end
  
  function AccountManager:setCurWorldName(...)
    return WorldArchiveMgr:setCurWorldName(...)
  end
  
  function AccountManager:getCurWorldPassPortEndTime(...)
    return -2
  end
  
  function AccountManager:setCurWorldPassPortEndTime(...)
    return WorldArchiveMgr:setCurWorldPassPortEndTime(...)
  end
  
  function AccountManager:resetCurWorldPassPortEndTime(...)
    return WorldArchiveMgr:resetCurWorldPassPortEndTime(...)
  end
  
  function AccountManager:setForceOpenWorldType(...)
    return WorldArchiveMgr:setForceOpenWorldType(...)
  end
  
  function AccountManager:getHGWorld(...)
    return WorldArchiveMgr:getHGWorld(...)
  end
  
  function AccountManager:OnBlockChangedByManual(...)
    return WorldArchiveMgr:OnBlockChangedByManual(...)
  end
  
  function AccountManager:loginRoomServer(...)
    return RoomManager:loginRoomServer(...)
  end
  
  function AccountManager:logoutRoomServer(...)
    return RoomManager:logoutRoomServer(...)
  end
  
  function AccountManager:requestRoomList(...)
    return RoomManager:requestRoomList(...)
  end
  
  function AccountManager:requestRoomListByUin(...)
    local params = {
      ...
    }
    local ret = RoomManager:requestRoomListByUin(...)
    return ret
  end
  
  function AccountManager:getRoomServerUrl(...)
    return RoomManager:getRoomServerUrl(...)
  end
  
  function AccountManager:requestRoomListByCollect(...)
    return RoomManager:requestRoomListByCollect(...)
  end
  
  function AccountManager:requestHotRoomList(...)
    return RoomManager:requestHotRoomList(...)
  end
  
  function AccountManager:requestManorRoomInfoByUin(...)
    return RoomManager:requestManorRoomInfoByUin(...)
  end
  
  function AccountManager:addRoomDesc(...)
    return RoomManager:addRoomDesc(...)
  end
  
  function AccountManager:parseHttpNormalRoomDesc(...)
    return RoomManager:parseHttpNormalRoomDesc(...)
  end
  
  function AccountManager:addHttpNormalRoomDesc(...)
    return RoomManager:addHttpNormalRoomDesc(...)
  end
  
  function AccountManager:getNumRoom(...)
    return RoomManager:getNumRoom(...)
  end
  
  function AccountManager:getIthRoom(...)
    return RoomManager:getIthRoom(...)
  end
  
  function AccountManager:findRoom(...)
    return RoomManager:findRoom(...)
  end
  
  function AccountManager:updateRoomDesc(...)
    return RoomManager:updateRoomDesc(...)
  end
  
  function AccountManager:removeRoomDesc(...)
    return RoomManager:removeRoomDesc(...)
  end
  
  function AccountManager:getNumHotRoom(...)
    return RoomManager:getNumHotRoom(...)
  end
  
  function AccountManager:getHotRoomDesc(...)
    return RoomManager:getHotRoomDesc(...)
  end
  
  function AccountManager:clearRoomList(...)
    return RoomManager:clearRoomList(...)
  end
  
  function AccountManager:clearHotRoomList(...)
    return RoomManager:clearHotRoomList(...)
  end
  
  function AccountManager:clearRecentlyOpenedOwnerRoomList(...)
    return RoomManager:clearRecentlyOpenedOwnerRoomList(...)
  end
  
  function AccountManager:createRoom(...)
    return RoomManager:createRoom(...)
  end
  
  function AccountManager:uploadRoomThumbnail(...)
    return RoomManager:uploadRoomThumbnail(...)
  end
  
  function AccountManager:uploadRoomMods(...)
    return RoomManager:uploadRoomMods(...)
  end
  
  function AccountManager:uploadRoomIntros(...)
    return RoomManager:uploadRoomIntros(...)
  end
  
  function AccountManager:uploadRoomUILibs(...)
    return RoomManager:uploadRoomUILibs(...)
  end
  
  function AccountManager:uploadRoomAudioConfig(...)
    return RoomManager:uploadRoomAudioConfig(...)
  end
  
  function AccountManager:getRoomListEarliestCreateTime(...)
    return RoomManager:getRoomListEarliestCreateTime(...)
  end
  
  function AccountManager:sendToClientKickInfo(...)
    return RoomManager:sendToClientKickInfo(...)
  end
  
  function AccountManager:getNumRecentlyOpendOwnerRoom(...)
    return RoomManager:getNumRecentlyOpendOwnerRoom(...)
  end
  
  function AccountManager:findRecentlyOpendOwnerRoom(...)
    return RoomManager:findRecentlyOpendOwnerRoom(...)
  end
  
  function AccountManager:getRecentlyOpendOwnerIthRoom(...)
    return RoomManager:getRecentlyOpendOwnerIthRoom(...)
  end
  
  function AccountManager:InsertRoomDescToRoomList(...)
    return RoomManager:InsertRoomDescToRoomList(...)
  end
  
  function AccountManager:sendToRentClientKickInfo(...)
    return RoomManager:sendToRentClientKickInfo(...)
  end
  
  function AccountManager:requestRoomKickPlayer(...)
    return RoomManager:requestRoomKickPlayer(...)
  end
  
  function AccountManager:ReqReEnterRoom(...)
    return RoomManager:ReqReEnterRoom(...)
  end
  
  function AccountManager:getMultiPlayer(...)
    return RoomManager:getMultiPlayer(...)
  end
  
  function AccountManager:setMultiPlayer(...)
    return RoomManager:setMultiPlayer(...)
  end
  
  function AccountManager:requestConnectWorld(...)
    TranslateMgr:downTranslateForEnterRoom()
    return RoomManager:requestConnectWorld(...)
  end
  
  function AccountManager:requestConnectWorldByDesc(...)
    if ReqDownloadArchiveFile then
      local arg = {
        ...
      }
      local roomdesc = arg[1]
      if roomdesc then
        local worldid = roomdesc.map_type
        ReqDownloadArchiveFile(worldid)
      end
    end
    TranslateMgr:downTranslateForEnterRoom()
    return RoomManager:requestConnectWorldByDesc(...)
  end
  
  function AccountManager:requestJoinWorld(...)
    local ret = RoomManager:requestJoinWorld(...)
    local params = {
      ...
    }
    if ret then
      local traceback = gDebugTraceback and gDebugTraceback() or ""
      print("\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>AccountManager.requestJoinWorld", params, traceback)
      if ReportGameActive then
        ReportGameActive({
          roomType = "multi_client"
        })
      end
    end
    return ret
  end
  
  function AccountManager:getCurConnectWorldHostUin(...)
    return RoomManager:getCurConnectWorldHostUin(...)
  end
  
  function AccountManager:requestConnectRentWorld(...)
    TranslateMgr:downRoomTranslate()
    return RoomManager:requestConnectRentWorld(...)
  end
  
  function AccountManager:requestJoinRentWorld(...)
    local params = {
      ...
    }
    local roomId = #params == 2 and params[2] or 0
    local ret = RoomManager:requestJoinRentWorld(...)
    if ret then
      local traceback = gDebugTraceback and gDebugTraceback() or ""
      print("\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>AccountManager.requestJoinRentWorld ret=", ret, params, traceback)
      if ReportGameActive then
        ReportGameActive({
          worldId = worldId,
          roomType = "multi_cloud"
        })
      end
    end
    return ret
  end
  
  function AccountManager:addRentHostAddress(...)
    return RoomManager:addRentHostAddress(...)
  end
  
  function AccountManager:getRSLatestVersion(...)
    return RoomManager:getRSLatestVersion(...)
  end
  
  function AccountManager:getRSMaxVersion(...)
    return RoomManager:getRSMaxVersion(...)
  end
  
  function AccountManager:getRSMinVersion(...)
    return RoomManager:getRSMinVersion(...)
  end
  
  function AccountManager:getNetProvince(...)
    return RoomManager:getNetProvince(...)
  end
  
  function AccountManager:getNetIsp(...)
    return RoomManager:getNetIsp(...)
  end
  
  function AccountManager:setForeRoomUin(...)
    return RoomManager:setForeRoomUin(...)
  end
  
  function AccountManager:getForeRoomUin(...)
    return RoomManager:getForeRoomUin(...)
  end
  
  function AccountManager:needGetRoomPic(...)
    return RoomManager:needGetRoomPic(...)
  end
  
  function AccountManager:getSelfPing(...)
    return RoomManager:getSelfPing(...)
  end
  
  function AccountManager:tryRoomServerLoginHttp(...)
    return RoomManager:tryRoomServerLoginHttp(...)
  end
  
  function AccountManager:checkRoomServerLogin(...)
    return RoomManager:checkRoomServerLogin(...)
  end
  
  function AccountManager:getCurHostRoom(...)
    return RoomManager:getCurHostRoom(...)
  end
  
  function AccountManager:setCloudServerRoomExtraData(...)
    return RoomManager:setCloudServerRoomExtraData(...)
  end
  
  function AccountManager:clearNearbyRoomList(...)
    return RoomManager:clearNearbyRoomList(...)
  end
  
  function AccountManager:setNearbySwitch(...)
    return RoomManager:setNearbySwitch(...)
  end
  
  function AccountManager:getNearbySwitch(...)
    return RoomManager:getNearbySwitch(...)
  end
  
  function AccountManager:getCurGameType(...)
    return RoomManager:getCurGameType(...)
  end
  
  function AccountManager:requestRoomKickAll(...)
    return RoomManager:requestRoomKickAll(...)
  end
  
  function AccountManager:setCloudServerAuth(...)
    return RoomManager:setCloudServerAuth(...)
  end
  
  function AccountManager:resetConfigPulled(...)
    return RoomManager:ResetConfigPulled(...)
  end
  
  function AccountManager:getSpecialType(...)
    if WorldMgr and WorldMgr.getSpecialType then
      return WorldMgr:getSpecialType(...)
    end
  end
  
  function AccountManager:getRoomClient(...)
    if GameNetManager and GameNetManager.getRoomClient then
      return GameNetManager:getRoomClient(...)
    end
    return nil
  end
  
  function AccountManager:setIsDangerNight(...)
    if RoomManager.setIsDangerNight then
      RoomManager:setIsDangerNight(...)
    end
  end
end

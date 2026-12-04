function GetHomelandSandboxSwitch()
  return false
end

function HomelandCallModuleScript(modulename, functionname, ...)
  if _G.HomeLandMgr then
    modulename = "HomeLandMgr"
  end
  if not modulename or not functionname then
    print("modulename is nil or functionname is nil. HomelandCallModuleScript failed")
    assert(0)
    return
  end
  local module = _G[modulename]
  local method = module and module[functionname]
  if not method then
    print("method is nil. HomelandCallModuleScript failed")
    assert(0)
    return
  end
  local ret = {
    method(module, ...)
  }
  return ret[1]
end

function HomeLandTestLog(...)
  local params = {
    ...
  }
  print("[\229\174\182\229\155\173]", params)
  if EnterHomeLandInfo then
    for key, value in pairs(EnterHomeLandInfo) do
      print(key .. " = " .. tostring(value))
    end
  end
end

function HomeLandShowBreedGameTips(stringid, toolid, itemid)
  ShowGameTipsWithoutFilter(GetS(stringid))
end

local FirstTimeCtreateOwnHomeLandMap = false
local chunkInitFinish = false

local function SomeStepsBeforeEnterOwnHomeLand(ret)
  HomelandCallModuleScript("HomelandCommonModule", "setRegionConfig", HOMELAND_REGION_TYPE_SELF_BUILD, ret.build_level and ret.build_level or 1)
  HomelandCallModuleScript("HomelandCommonModule", "setRegionConfig", HOMELAND_REGION_TYPE_SELF_BUILD_STYLE, 1)
  HomelandCallModuleScript("HomelandCommonModule", "setRegionConfig", HOMELAND_REGION_TYPE_ACTIVITY, 1)
  HomelandCallModuleScript("HomelandCommonModule", "setRegionConfig", HOMELAND_REGION_TYPE_STYLE, 1)
  HomelandCallModuleScript("HomelandCommonModule", "setRegionConfig", HOMELAND_REGION_TYPE_SCENE, 1)
  HomelandCallModuleScript("HomelandCommonModule", "setRegionConfig", HOMELAND_REGION_TYPE_BIRTH, 1)
  HomelandCallModuleScript("HomelandCommonModule", "setRegionConfig", HOMELAND_REGION_TYPE_ENTER_SELF, 1)
  HomelandCallModuleScript("HomelandCommonModule", "setRegionConfig", HOMELAND_REGION_TYPE_ENTER_OTHER, 1)
  HomelandCallModuleScript("HomelandCommonModule", "setRegionConfig", HOMELAND_REGION_TYPE_STREET, 1)
  HomelandCallModuleScript("HomelandCommonModule", "setRegionConfig", HOMELAND_CHUNK_TYPE_RANK, ret.breed_data and ret.breed_data.pastureLv or 1)
  HomelandCallModuleScript("HomelandCommonModule", "setRegionConfig", HOMELAND_CHUNK_TYPE_FARM, ret.farm_data and ret.farm_data.level or 1)
end

function EnterOwnHomeLandSingleMode()
  local homegarden = AccountManager:getHGWorld()
  if not homegarden then
    EnterHomeLandInfo = {}
    HideHomeLandLoading(true)
    return
  end
  HomelandCallModuleScript("HomelandCommonModule", "setTranverseChunkSwitch", false)
  setReportParamsCache("6", "MINI_MY_HOMELAND_CONTAINER", "EditingMap", g_stat_game_src.home_edit)
  if AccountManager:requestEnterWorld(homegarden.worldid, false, homegarden._specialType) then
    UIActorBodyManager:releaseAvatarIcon()
    ShowLoadingFrame()
    if IsMiniLobbyShown() then
      HideMiniLobby()
    end
    HideHomeLandLoading()
    EnterHomeLandInfo.step = HomeLandInterativeStep.DONE
  else
    EnterHomeLandInfo = {}
    HideHomeLandLoading(true)
    ShowGameTipsWithoutFilter("@error at enter garden single!", 3)
  end
end

function ExitHomeLand()
  if IsInHomeLandMap() then
    local ctrl = GetInst("UIManager"):GetCtrl("HomeMain")
    if ctrl and ctrl.QuitHomeLand then
      ctrl:QuitHomeLand()
    end
  end
end

function ExitHomeLandAndTurnToNextOperate()
  SetEnterMainMenuBy("HomeLand")
  ShowHomeLandLoading()
  ExitHomeLand()
end

function IsEnableHomeLand()
  local config
  if manor_config and manor_config.manor_client then
    config = manor_config.manor_client.manor_ver
  end
  if config and check_apiid_ver_conditions(config, false) then
    return true
  end
  return false
end

function GetHomeLandMode()
  if CurWorld then
    if CurWorld:isGameMakerMode() then
      return GetInst("HomeLandDataManager").define.backpackType.CreateType
    elseif CurWorld:isGameMakerRunMode() then
      return GetInst("HomeLandDataManager").define.backpackType.PlayType
    end
  end
  return GetInst("HomeLandDataManager").define.backpackType.PlayType
end

HomeLandInterativeStep = {
  GET_BASIC_INFO = 1,
  GET_BAG_PACKAGE = 2,
  GET_UPLOADED_MAP_DESC = 3,
  GET_ROOM_SERVER_CONFIG = 4,
  CREATE_ROOM = 5,
  DOWNLOAD_MAP = 6,
  UPLOAD_MAP = 7,
  ENTER_WORLD_SINGLE = 8,
  TRANVERSE_CHUNK = 9,
  GET_ROOM_DESC = 10,
  CREATE_NEW_MAP = 11,
  DOWNLOAD_DONE_MAP = 12,
  CONNECT_WORLD = 13,
  ENTER_COMMON_WORLD = 14,
  ENTER_COMMON_WORLD_SINGLE = 15,
  CREATE_COMMON_NEW_MAP = 16,
  ENTER_OTHER_WORLD_SINGLE = 17,
  CHECK_FOR_ROOM_CLIENT = 18,
  RELOAD_OWN_HOME_LAND = 19,
  RE_ENTER_HOMELAND = 20,
  WAIT_FOR_CHUNK_INIT = 21,
  DONE = 999
}
EnterHomeLandInfo = {}

function EnterOwnHomeLand()
  InsertStandReportGameOpenParamArg({
    sceneid = "9999",
    cardid = "MINI_HOMEPAGE_MAINFUNCTION_1",
    compid = "MyHomeland",
    isReportAppsFlyer = true
  })
  CheckLoadingHomeLandToc()
  if IsStandAloneMode() then
    return
  end
  local uin = AccountManager:getUin()
  local teamupSer = GetInst("TeamupService")
  if teamupSer and teamupSer:IsInTeam(uin) then
    ShowGameTips(GetS(26045))
    return
  end
  local owid = gFunc_GetHomeGardenWorldIDByUin(uin)
  EnterHomeLandInfo = {
    uin = uin,
    owid = owid,
    step = HomeLandInterativeStep.GET_BASIC_INFO
  }
  if IsInHomeLandMap() and IsRoomOwner() and AccountManager:getMultiPlayer() > 0 then
    HomeLandTestLog("hfb test -- \229\183\178\231\187\143\229\156\168\232\135\170\229\183\177\231\154\132\229\174\182\229\155\173\228\184\173")
    return
  end
  if IsInHomeLandMap() and AccountManager:getMultiPlayer() > 0 then
    HomeLandTestLog("hfb test -- \229\133\136\233\128\128\229\135\186\232\129\148\230\156\186\229\134\141\232\191\155\229\174\182\229\155\173")
    EnterHomeLandInfo.step = HomeLandInterativeStep.RE_ENTER_HOMELAND
    ExitHomeLandAndTurnToNextOperate()
    return
  end
  ReqHomelandServerTableByCDN()
  
  local function respBackpackDataCallback(ret, userdata)
    if not EnterHomeLandInfo or EnterHomeLandInfo.step ~= HomeLandInterativeStep.GET_BAG_PACKAGE then
      HomeLandTestLog("hfb test -- \230\137\167\232\161\140\230\173\165\233\170\164\228\184\141\229\175\185--\232\142\183\229\143\150\232\131\140\229\140\133\230\149\176\230\141\174")
      EnterHomeLandInfo = {}
      HideHomeLandLoading(true)
      return
    end
    if not ret or ret.ret ~= 0 then
      HomeLandTestLog("hfb test -- \229\174\182\229\155\173\232\131\140\229\140\133\228\191\161\230\129\175\230\139\137\229\143\150\229\164\177\232\180\165")
      EnterHomeLandInfo = {}
      HideHomeLandLoading(true)
      return
    end
    local uin = AccountManager:getUin()
    GetInst("HomeLandDataManager"):GetProfileByUin(uin)
    local owid = gFunc_GetHomeGardenWorldIDByUin(uin)
    EnterHomeLandInfo.step = HomeLandInterativeStep.GET_UPLOADED_MAP_DESC
    ShowHomeLandLoading()
    ReqMapInfo({owid}, function(maps)
      if not EnterHomeLandInfo or EnterHomeLandInfo.step ~= HomeLandInterativeStep.GET_UPLOADED_MAP_DESC then
        HomeLandTestLog("hfb test -- \230\137\167\232\161\140\230\173\165\233\170\164\228\184\141\229\175\185--\232\142\183\229\143\150\229\156\176\229\155\190\228\191\161\230\129\175")
        HideHomeLandLoading(true)
        EnterHomeLandInfo = {}
        return
      end
      local homegarden = AccountManager:getHGWorld()
      if maps == nil or table.getn(maps) == 0 then
        HomeLandTestLog("hfb test -- \230\178\161\230\156\137\230\139\191\229\136\176\229\156\176\229\155\190\231\154\132\228\184\138\228\188\160\228\191\161\230\129\175")
        if homegarden then
          if homegarden.worldtype == 4 then
            HomeLandTestLog("hfb test -- \229\141\149\230\156\186\232\191\155\229\133\165\239\188\140\231\188\150\232\190\145\230\168\161\229\188\143")
            EnterHomeLandInfo.step = HomeLandInterativeStep.ENTER_WORLD_SINGLE
            if IsInHomeLandMap() then
              ExitHomeLandAndTurnToNextOperate()
            else
              EnterOwnHomeLandSingleMode()
            end
          elseif homegarden.worldtype == 5 then
            HomeLandTestLog("hfb test --\230\156\170\228\184\138\228\188\160\229\156\176\229\155\190\239\188\140\228\185\159\230\173\163\229\184\184\232\129\148\230\156\186")
            EnterHomeLandInfo.step = HomeLandInterativeStep.GET_ROOM_SERVER_CONFIG
            EnterOwnHomeLandMultiMode()
          end
        else
          EnterHomeLandInfo.step = HomeLandInterativeStep.CREATE_NEW_MAP
          if IsInHomeLandMap() then
            ExitHomeLandAndTurnToNextOperate()
          else
            CreateAndEnterOwnHomeLand()
          end
        end
        return
      end
      local map = maps[1]
      if homegarden then
        HomeLandTestLog("hfb test -- \230\156\128\230\150\176\231\137\136\230\156\172" .. map.share_version)
        HomeLandTestLog("hfb test -- \230\156\172\229\156\176\231\137\136\230\156\172" .. homegarden.shareVersion)
        if tonumber(map.share_version) > homegarden.shareVersion then
          HomeLandTestLog("hfb test -- \230\155\180\230\150\176\229\174\182\229\155\173\229\156\176\229\155\190\239\188\140 \231\168\141\229\144\142\229\134\141\232\191\155\229\174\182\229\155\173")
          EnterHomeLandInfo.step = HomeLandInterativeStep.DOWNLOAD_MAP
          ShowHomeLandLoading()
          CSOWorld:DownloadMap(map, false, false)
        elseif homegarden.worldtype == 4 then
          HomeLandTestLog("hfb test -- \229\141\149\230\156\186\232\191\155\229\133\165\239\188\140\231\188\150\232\190\145\230\168\161\229\188\143")
          EnterHomeLandInfo.step = HomeLandInterativeStep.ENTER_WORLD_SINGLE
          if IsInHomeLandMap() then
            ExitHomeLandAndTurnToNextOperate()
          else
            EnterOwnHomeLandSingleMode()
          end
        elseif homegarden.worldtype == 5 then
          HomeLandTestLog("hfb test -- \230\173\163\229\184\184\232\129\148\230\156\186")
          EnterHomeLandInfo.step = HomeLandInterativeStep.GET_ROOM_SERVER_CONFIG
          EnterOwnHomeLandMultiMode()
        end
      else
        HomeLandTestLog("hfb test -- \228\184\139\232\189\189\229\174\182\229\155\173\229\156\176\229\155\190\239\188\140\231\168\141\229\144\142\229\134\141\232\191\155\229\174\182\229\155\173\229\156\176\229\155\190")
        EnterHomeLandInfo.step = HomeLandInterativeStep.DOWNLOAD_MAP
        ShowHomeLandLoading()
        CSOWorld:DownloadMap(map, false, false)
      end
    end)
  end
  
  local function callback(ret, transdata)
    if not EnterHomeLandInfo or EnterHomeLandInfo.step ~= HomeLandInterativeStep.GET_BASIC_INFO then
      HomeLandTestLog("hfb test -- \230\137\167\232\161\140\230\173\165\233\170\164\228\184\141\229\175\185\239\188\140\230\139\137\229\143\150\229\174\182\229\155\173\229\159\186\231\161\128\228\191\161\230\129\175")
      EnterHomeLandInfo = {}
      HideHomeLandLoading(true)
      return
    end
    if not ret or ret.ret ~= 0 then
      HomeLandTestLog("hfb test -- \229\174\182\229\155\173\228\191\161\230\129\175\230\139\137\229\143\150\229\164\177\232\180\165")
      EnterHomeLandInfo = {}
      HideHomeLandLoading(true)
      return
    end
    GetInst("HomeLandDataManager"):SetCurVisiteHomeMapUin(nil)
    GetInst("HomeLandDataManager"):SetCurVisiteHomeMapData(nil)
    GetInst("HomeLandDataManager"):SetMasterHomeMapData(ret)
    SomeStepsBeforeEnterOwnHomeLand(ret)
    EnterHomeLandInfo.step = HomeLandInterativeStep.GET_BAG_PACKAGE
    ShowHomeLandLoading()
    GetInst("HomeLandService"):ReqAllBackpackData(respBackpackDataCallback)
  end
  
  ShowHomeLandLoading()
  GetInst("HomeLandService"):ReqManorData("all", callback)
end

function CreateAndEnterOwnHomeLand()
  HomelandCallModuleScript("HomelandCommonModule", "setTranverseChunkSwitch", false)
  HomeLandTestLog("hfb test -- \229\136\155\229\187\186\229\174\182\229\155\173\229\156\176\229\155\190")
  local worldName = "\230\136\145\231\154\132\229\174\182\229\155\173"
  local landformsBit = 0
  local monBit = 0
  local mapSeed = ""
  local m_WorldTerrainType = 13
  local worldType = 4
  FirstTimeCtreateOwnHomeLandMap = true
  chunkInitFinish = false
  local specialType = 1
  if AccountManager:requestCreateWorld(worldType, worldName, m_WorldTerrainType, mapSeed, AccountManager:getRoleModel(), 9, 11, landformsBit, monBit, false, specialType) then
    ShowLoadingFrame()
    if IsMiniLobbyShown() then
      HideMiniLobby()
    end
    HideHomeLandLoading()
    EnterHomeLandInfo.step = HomeLandInterativeStep.DONE
  else
    HomeLandTestLog("hfb test -- \229\136\155\229\187\186\229\174\182\229\155\173\229\156\176\229\155\190\229\164\177\232\180\165")
    EnterHomeLandInfo = {}
    HideHomeLandLoading(true)
    ShowGameTipsWithoutFilter("@error at create garden map!", 3)
  end
end

function EnterOwnHomeLandMultiMode()
  HomelandCallModuleScript("HomelandCommonModule", "setTranverseChunkSwitch", false)
  getglobal("RoomFrame")
  GetInst("HomeLandDataManager"):ResetAllBackpackDataFromCache()
  if not AccountManager:loginRoomServer(false) then
    HomeLandTestLog("hfb test -- \231\153\187\229\189\149\230\136\191\233\151\180\230\156\141\229\135\186\233\148\153")
    EnterHomeLandInfo = {}
    ShowGameTipsWithoutFilter("@error at connect room server!", 3)
    HideHomeLandLoading(true)
    return
  end
  HomeLandTestLog("hfb test -- \231\153\187\229\189\149\230\136\191\233\151\180\230\156\141")
end

function HomeLandCreateRoom()
  HomeLandTestLog("hfb test -- \228\184\187\230\156\186\229\136\155\229\187\186\230\136\191\233\151\180")
  local homegarden = AccountManager:getHGWorld()
  if not homegarden then
    return
  end
  local worldInfo = homegarden
  local CreateRoomLimit = 6
  local RoomDescTex = ""
  local CreateRoomNum = 40
  local CreateType = GetLabel2Owtype(worldInfo.worldtype)
  local roomName = GetS(42002, DefMgr:filterString(worldInfo.realNickName))
  local curVersion = GetClientInfo():GetClientVersion()
  local IsLanRoom = false
  local password = ""
  local masterData = GetInst("HomeLandDataManager"):GetMasterHomeMapData()
  if masterData and masterData.comm_data and masterData.comm_data.operation and type(masterData.comm_data.operation.online_access) == "string" and #masterData.comm_data.operation.online_access > 1 then
    password = masterData.comm_data.operation.online_access
  end
  local t_extra = {}
  t_extra.autoTag = GetS(3027)
  t_extra.version = GetClientInfo():clientVersionToStr(curVersion)
  t_extra.gender = ns_playercenter.gender or 0
  local vipinfo = AccountManager:getAccountData():getVipInfo()
  if vipinfo then
    t_extra.vipType = vipinfo.vipType
    t_extra.vipLevel = vipinfo.vipLevel
    t_extra.vipExp = vipinfo.vipExp
  end
  t_extra.modUuids = {}
  t_extra.limit = CreateRoomLimit
  t_extra.platform = GetClientInfo():isPC() and 1 or 2
  if 0 < homegarden.translate_supportlang - math.pow(2, get_game_lang()) then
    t_extra.translate_supportlang = homegarden.translate_supportlang
  end
  t_extra.translate_sourcelang = homegarden.translate_sourcelang
  local text = JSON:encode(t_extra)
  local cantrace = 0
  AccountManager:createRoom(homegarden.worldtype, roomName, CreateRoomNum, password, RoomDescTex, text, CreateType, CreateRoomLimit, IsLanRoom, cantrace, homegarden.shareVersion)
  if AccountManager:requestEnterWorld(homegarden.worldid, true, homegarden._specialType) then
    UIActorBodyManager:releaseAvatarIcon()
    ShowLoadingFrame()
    if IsMiniLobbyShown() then
      HideMiniLobby()
    end
    HideHomeLandLoading()
    EnterHomeLandInfo.step = HomeLandInterativeStep.DONE
    RoomInteractiveData.curInRoomName = roomName
    RoomInteractiveData.curRoomName = roomName
    RoomInteractiveData.curRoomPW = password
    RoomInteractiveData.cur_gameLabel = CreateType
    local staticsRoomType = 5
    local isPassword = true
    if password == nil or password == "" then
      isPassword = false
    else
      isPassword = true
    end
    StatisticsTools:createRoom(IsLanRoom, CreateType, isPassword, CreateRoomLimit, SAID_CreateRoomEx, "", tostring(staticsRoomType))
  else
    ShowGameTipsWithoutFilter("@error at create room")
    EnterHomeLandInfo = {}
    HideHomeLandLoading(true)
  end
end

function UploadHomeLandMap()
  local homegarden = AccountManager:getHGWorld()
  if homegarden then
    local open = 1
    local ShareArchiveType = GetLabel2Owtype(homegarden.worldtype)
    local worldName = "my_homegarden"
    local text = "my homegarden desc"
    local activity = -1
    local canrecord = 0
    local MultiLangName = ""
    local MultiLangDesc = ""
    if UploadMap(homegarden.worldid, open, ShareArchiveType, worldName, text, activity, canrecord, MultiLangName, MultiLangDesc) then
      HomeLandTestLog("hfb test -- \229\174\182\229\155\173\229\156\176\229\155\190\228\184\138\228\188\160\228\184\173")
      local diff = GetInst("HomeLandDataManager"):GetEnterGameMakerRunModeTime()
      local leaveHome = GetInst("HomeLandDataManager"):GetLeaveHomeClick()
      print("success report stayInHomeLandMapTime = " .. diff .. ", leaveHome = " .. leaveHome)
      if diff then
        if leaveHome == "save" then
          standReportEvent("601", "MINI_MY_HOMELAND_EDIT_MAP", "Save", "click", {standby1 = diff})
        elseif leaveHome == "quit" then
          StopCalcStayInHomeLandMapTime()
          StopCalcHomelandTotalTime()
          StopCalcHomelandGameMakerModeTime()
          StopCalcFriendHomelandTime()
          GetInst("HomeLandDataManager"):SetNeedReportMainUIEvent(true)
          GetInst("HomeLandDataManager"):setReEnterHomeland(true)
          standReportEvent("601", "MINI_MY_HOMELAND_EDIT_SETTING", "SignOut", "click", {
            standby1 = "1",
            standby2 = tostring(GetInst("HomeLandDataManager"):GetEnterHomelandTime()),
            standby3 = tostring(GetInst("HomeLandDataManager"):GetEnterGameMakerModeTime())
          })
          GetInst("HomeLandDataManager"):SetEnterGameMakerModeTime(0)
        end
      end
    else
      local diff = GetInst("HomeLandDataManager"):GetEnterGameMakerRunModeTime()
      local leaveHome = GetInst("HomeLandDataManager"):GetLeaveHomeClick()
      print("fail report stayInHomeLandMapTime = " .. diff .. ", leaveHome = " .. leaveHome)
      if diff then
        if leaveHome == "save" then
          standReportEvent("601", "MINI_MY_HOMELAND_EDIT_MAP", "Save", "click", {standby1 = diff})
        elseif leaveHome == "quit" then
          standReportEvent("601", "MINI_MY_HOMELAND_EDIT_SETTING", "SignOut", "click", {
            standby1 = "0",
            standby2 = tostring(GetInst("HomeLandDataManager"):GetEnterHomelandTime()),
            standby3 = tostring(GetInst("HomeLandDataManager"):GetEnterGameMakerModeTime())
          })
        end
      end
      HomeLandTestLog("hfb test -- \229\174\182\229\155\173\229\156\176\229\155\190\228\184\138\228\188\160\229\135\186\233\148\153")
      HomeLandMapUpdateSuccessful(EnterHomeLandInfo.owid)
    end
  else
    EnterHomeLandInfo = {}
    HideHomeLandLoading(true)
    HomeLandTestLog("hfb test -- \230\178\161\230\137\190\229\136\176\229\174\182\229\155\173\229\156\176\229\155\190")
  end
end

function HomeLandMapUpdateSuccessful(owid)
  HomeLandTestLog("hfb test -- \229\174\182\229\155\173\229\156\176\229\155\190\229\144\140\230\173\165\230\136\144\229\138\159\239\188\154" .. owid)
  if EnterHomeLandInfo and EnterHomeLandInfo.owid == tonumber(owid) then
    if EnterHomeLandInfo.step == HomeLandInterativeStep.UPLOAD_MAP and EnterHomeLandInfo.justSave == true then
      EnterHomeLandInfo = {}
      HideHomeLandLoading(true)
      ShowGameTips(GetS(33208), 3)
      SetEnterMainMenuBy("")
      return
    end
    threadpool:delay(0.5, function()
      if IsInHomeLandMap() then
        if EnterHomeLandInfo.step == HomeLandInterativeStep.DOWNLOAD_MAP then
          EnterHomeLandInfo.step = HomeLandInterativeStep.DOWNLOAD_DONE_MAP
        end
        ExitHomeLandAndTurnToNextOperate()
      else
        local ownuin = AccountManager:getUin()
        local targetUin = EnterHomeLandInfo.uin or ownuin
        EnterHomeLandAfterMapUpdate(targetUin)
      end
    end)
  end
end

function EnterHomeLandAfterMapUpdate(targetUin)
  if not targetUin then
    return
  end
  local ownuin = AccountManager:getUin()
  if targetUin == ownuin then
    EnterHomeLandInfo.step = HomeLandInterativeStep.GET_ROOM_SERVER_CONFIG
    EnterOwnHomeLandMultiMode()
  else
    EnterHomeLandInfo.step = HomeLandInterativeStep.ENTER_OTHER_WORLD_SINGLE
    EnterOthersHomeLandSingleMode(targetUin)
  end
end

function OpenHomeLandByUin(targetUin, invitepassword)
  if not targetUin then
    return
  end
  local ownuin = AccountManager:getUin()
  if targetUin == ownuin then
    EnterOwnHomeLand()
  else
    EnterFriendHomeMap(targetUin, invitepassword)
  end
  CleanPrayInfo()
end

function ResetHomelandMapParam()
  if CurWorld and CurWorld:isGameMakerRunMode() and IsInHomeLandMap and IsInHomeLandMap() then
    print("lwtaoP isGameMakerRunMode IsInHomeLandMap reset GMRULE_STARTMODE")
    CurWorld:setGameRule(GMRULE_STARTMODE, 70)
  end
end

function InitOwnHomeLandMap()
  if CurWorld then
    CurWorld:setGameRule(GMRULE_CURTIME, 8, 9)
    CurWorld:setGameRule(GMRULE_TIMELOCKED, 1)
    CurWorld:setGameRule(GMRULE_MOBGEN, 2)
    CurWorld:setGameRule(GMRULE_VEHICLE_HURT, 2)
    local baseSetterMgr
    if WorldMgr then
      baseSetterMgr = WorldMgr:getBaseSettingManager()
    end
    if baseSetterMgr then
      baseSetterMgr:setMapIntroEnable(false)
    end
    CurWorld:setGameRule(GMRULE_STARTMODE, 70)
    CurWorld:setGameRule(GMRULE_ALLOW_MIDWAYJOIN, 1)
    CurWorld:setGameRule(GMRULE_COUNTDOWN, 8, 1)
    CurWorld:setGameRule(GMRULE_STARTPLAYERS, 8, 1)
    CurWorld:setGameRule(GMRULE_ENDTIME, 2)
    CurWorld:setGameRule(GMRULE_SCORE_KILLPLAYER, 8, 0)
    CurWorld:setGameRule(GMRULE_SCORE_KILLMOB, 8, 0)
    CurWorld:setGameRule(GMRULE_SCORE_COLLECTSTAR, 8, 0)
    CurWorld:setGameRule(GMRULE_SCORE_COLORCHANGE, 8, 0)
    CurWorld:setGameRule(GMRULE_ENDSCORE, 2)
    CurWorld:setGameRule(GMRULE_SAVEMODE, 2)
    CurWorld:setGameRule(GMRULE_SCORERESETROUND, 2)
    CurWorld:setGameRule(GMRULE_GPOISON_SWITCH, 2)
    if baseSetterMgr then
      for i = 1, 6 do
        baseSetterMgr:setTeamEnable(i, false)
      end
      baseSetterMgr:setTeamEnable(0, true)
    end
    if baseSetterMgr then
      baseSetterMgr:setPlayerPermit(2, false, -1)
      baseSetterMgr:setPlayerPermit(8, false, -1)
      baseSetterMgr:setPlayerPermit(2048, false, -1)
      baseSetterMgr:setPlayerPermit(64, true, -1)
      baseSetterMgr:setPlayerPermit(16384, true, -1)
      baseSetterMgr:setPlayerPermit(32768, true, -1)
    end
    CurWorld:setGameRule(GMRULE_ATTACKPLAYER, 57, 0)
    CurWorld:setGameRule(GMRULE_REVIVE_MODE, 44, 0)
    CurWorld:setGameRule(GMRULE_PLAYER_REBIRTH, 71)
    CurWorld:setGameRule(GMRULE_REVIVE_INVULNERABLE, 44, 5)
    CurWorld:setGameRule(GMRULE_SPAWNPTMODE, 64)
    CurWorld:setGameRule(GMRULE_PLAYERDIE_DROPS, 69)
    CurWorld:setGameRule(GMRULE_LIFE_NUM, 2)
    CurWorld:setGameRule(GMRULE_MINIMAP_TEAMS, 65)
    CurWorld:setGameRule(GMRULE_DISPLAY_NAME, 71)
    CurWorld:setGameRule(GMRULE_SHOW_SIGHT, 1)
    CurWorld:setGameRule(GMRULE_DISPLAY_SCORE, 2)
    CurWorld:setGameRule(GMRULE_KILLNOTIFY, 2)
  end
  if FirstTimeCtreateOwnHomeLandMap then
    FirstTimeCtreateOwnHomeLandMap = false
    if CurWorld then
      CurWorld:setGameRule(GMRULE_WEATHER, 10)
      CurWorld:setGameRule(GMRULE_GRAVITYFACTOR, 8, 1)
      CurWorld:setGameRule(GMRULE_BGMUSICMODE, 9)
      CurWorld:setGameRule(GMRULE_CAMERA, 25, 0)
      if CurWorld:isGameMakerMode() then
        ShowHomeLandLoading()
        EnterHomeLandInfo.step = HomeLandInterativeStep.WAIT_FOR_CHUNK_INIT
        threadpool:delay(1, function()
          chunkInitFinish = true
        end)
      end
    end
  else
    local friendUin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
    if friendUin and 0 < friendUin and CurWorld and CurWorld:isGameMakerMode() and AccountManager:getMultiPlayer() == 0 then
      ChangeGameModeBtn_OnClick()
    end
  end
end

function IsHomeLandChunkInitFinish()
  local loadfinish = HomelandCallModuleScript("HomelandCommonModule", "isLv1SelfBuildLoadFinish")
  return chunkInitFinish and loadfinish
end

function IsInHomeLandMap()
  if not CurWorld then
    return false
  end
  return HomelandCallModuleScript("HomelandCommonModule", "IsHomeLandWorld")
end

function MasterHomeAddExp(exp)
  GetInst("UIManager"):GetCtrl("HomeMain"):UpdateHomeExpAndLevel(exp)
end

function ShowHomeLandLoading()
  local ctrl = GetInst("UIManager"):GetCtrl("HomeLandLoading", "uiCtrlOpenList")
  if ctrl then
    ctrl:Refresh()
  else
    GetInst("UIManager"):Open("HomeLandLoading", {disableOperateUI = true})
  end
end

function HideHomeLandLoading(showMinilobby)
  GetInst("UIManager"):Close("HomeLandLoading")
  if not IsInHomeLandMap() and showMinilobby and not IsMiniLobbyShown() then
    ShowMiniLobby()
  end
  ShowHomeMainUI()
end

function OnEnterHomeLandProcess()
  if EnterHomeLandInfo then
    ShowHomeLandLoading()
    if EnterHomeLandInfo.step == HomeLandInterativeStep.ENTER_WORLD_SINGLE then
      EnterOwnHomeLandSingleMode()
    elseif EnterHomeLandInfo.step == HomeLandInterativeStep.UPLOAD_MAP then
      UploadHomeLandMap()
    elseif EnterHomeLandInfo.step == HomeLandInterativeStep.CREATE_NEW_MAP then
      CreateAndEnterOwnHomeLand()
    elseif EnterHomeLandInfo.step == HomeLandInterativeStep.CREATE_ROOM then
      HomeLandCreateRoom()
    elseif EnterHomeLandInfo.step == HomeLandInterativeStep.DOWNLOAD_DONE_MAP then
      local uin = EnterHomeLandInfo.uin or AccountManager:getUin()
      EnterHomeLandAfterMapUpdate(uin)
    elseif EnterHomeLandInfo.step == HomeLandInterativeStep.CONNECT_WORLD then
      HomeLandJoinWorld()
    elseif EnterHomeLandInfo.step == HomeLandInterativeStep.ENTER_COMMON_WORLD then
      EnterLocalHomeLandMap()
    elseif EnterHomeLandInfo.step == HomeLandInterativeStep.ENTER_OTHER_WORLD_SINGLE then
      EnterOthersHomeLandSingleMode(EnterHomeLandInfo.uin)
    elseif EnterHomeLandInfo.step == HomeLandInterativeStep.RELOAD_OWN_HOME_LAND then
      EnterOwnHomeLand()
    elseif EnterHomeLandInfo.step == HomeLandInterativeStep.RE_ENTER_HOMELAND then
      local uin = EnterHomeLandInfo.uin or AccountManager:getUin()
      local pw = EnterHomeLandInfo.invitepassword or ""
      OpenHomeLandByUin(uin, pw)
    else
      HideHomeLandLoading(true)
      HomeLandTestLog("hfb test -- \230\178\161\230\156\137\229\175\185\229\186\148\231\154\132\230\147\141\228\189\156\231\177\187\229\158\139")
    end
  end
end

function EnterFriendHomeMap(friendUin, invitepassword)
  CheckLoadingHomeLandToc()
  print("EnterFriendHomeMapEnterFriendHomeMapEnterFriendHomeMap")
  if IsStandAloneMode() then
    return
  end
  if friendUin == nil or friendUin <= 0 then
    return
  end
  if IsInHomeLandMap() and friendUin == GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin() then
    HomeLandTestLog("hfb test -- \229\183\178\231\187\143\229\156\168\229\165\189\229\143\139\229\174\182\229\155\173\228\184\173")
    return
  end
  HomelandCallModuleScript("HomelandCommonModule", "setTranverseChunkSwitch", false)
  ReqHomelandServerTableByCDN()
  
  local function callback(ret, transdata)
    if not EnterHomeLandInfo or EnterHomeLandInfo.step ~= HomeLandInterativeStep.GET_BASIC_INFO then
      HomeLandTestLog("hfb test -- \230\137\167\232\161\140\230\173\165\233\170\164\228\184\141\229\175\185--\232\142\183\229\143\150\228\187\150\228\186\186\229\174\182\229\155\173\229\159\186\231\161\128\228\191\161\230\129\175")
      EnterHomeLandInfo = {}
      HideHomeLandLoading(true)
      return
    end
    if not ret or ret.ret ~= 0 then
      HomeLandTestLog("hfb test -- \229\136\171\228\186\186\229\174\182\229\155\173\228\191\161\230\129\175\230\139\137\229\143\150\229\164\177\232\180\165")
      EnterHomeLandInfo = {}
      HideHomeLandLoading(true)
      ns_error_msg.show(ret, 3)
      return
    end
    threadpool:work(function()
      HomeChestMgr:requestChestTreeReq(friendUin)
    end)
    GetInst("HomeLandService"):ReqFriendAllPetInfo(nil, friendUin)
    GetInst("HomeLandDataManager"):SetCurVisiteHomeMapUin(friendUin)
    GetInst("HomeLandDataManager"):GetProfileByUin(friendUin)
    GetInst("HomeLandDataManager"):SetCurVisiteHomeMapData(ret)
    HomeLandTestLog("hfb test -- \229\176\157\232\175\149\232\191\155\229\133\165\229\165\189\229\143\139\239\188\154" .. friendUin .. "\231\154\132\229\156\176\229\155\190")
    if not AccountManager.requestManorRoomInfoByUin then
      HomeLandTestLog("hfb test -- C++\230\142\165\229\143\163AccountManager.requestManorRoomInfoByUin \230\156\170\229\175\188\229\135\186")
      EnterHomeLandInfo = {}
      HideHomeLandLoading(true)
      ShowGameTips("@error at code interface!", 3)
      return
    end
    ShowHomeLandLoading()
    getglobal("RoomFrame")
    getglobal("MultiplayerLobbyFrame")
    if not AccountManager:checkRoomServerLogin() then
      EnterHomeLandInfo.step = HomeLandInterativeStep.CHECK_FOR_ROOM_CLIENT
      if not AccountManager:loginRoomServer(false) then
        HomeLandTestLog("hfb test -- \229\136\157\229\167\139\229\140\150\232\129\148\230\156\186\231\189\145\231\187\156\229\135\186\233\148\153")
        EnterHomeLandInfo = {}
        ShowGameTips("@error at connect room server for check!", 3)
        HideHomeLandLoading(true)
      end
    else
      EnterHomeLandInfo.step = HomeLandInterativeStep.GET_ROOM_DESC
      AccountManager:requestManorRoomInfoByUin(friendUin)
    end
    GetInst("HomeLandDataManager"):UpdateHomeLandRankInfo(ret)
    GetInst("HomeLandGuideTaskManager"):CheckEnterFriendHome()
    GetInst("HomeLandGuideTaskManager"):CheckPetEnterFriendHome()
  end
  
  local owid = gFunc_GetHomeGardenWorldIDByUin(friendUin)
  EnterHomeLandInfo = {
    uin = friendUin,
    owid = owid,
    step = HomeLandInterativeStep.GET_BASIC_INFO,
    invitepassword = invitepassword
  }
  if IsInHomeLandMap() and 0 < AccountManager:getMultiPlayer() then
    HomeLandTestLog("hfb test -- \229\133\136\233\128\128\229\135\186\232\129\148\230\156\186\229\134\141\232\191\155\229\174\182\229\155\173")
    EnterHomeLandInfo.step = HomeLandInterativeStep.RE_ENTER_HOMELAND
    ExitHomeLandAndTurnToNextOperate()
    return
  end
  ShowHomeLandLoading()
  GetInst("HomeLandService"):ReqManorData("all", callback, friendUin)
end

function HomeLandRespManorRoom(err, roomDesc)
  HomeLandTestLog("hfb test -- \232\142\183\229\143\150\229\174\182\229\155\173\230\136\191\233\151\180\228\191\161\230\129\175\231\154\132\229\155\158\232\176\131:" .. err, ",roomDesc=", roomDesc)
  if not EnterHomeLandInfo or EnterHomeLandInfo.step ~= HomeLandInterativeStep.GET_ROOM_DESC then
    HomeLandTestLog("hfb test -- \230\137\167\232\161\140\230\173\165\233\170\164\228\184\141\229\175\185--\232\142\183\229\143\150\229\174\182\229\155\173\228\184\187\230\136\191\233\151\180\228\191\161\230\129\175")
    EnterHomeLandInfo = {}
    HideHomeLandLoading(true)
    return
  end
  EnterHomeLandInfo.roomDesc = {
    map_type = roomDesc.map_type,
    owneruin = roomDesc.owneruin,
    regionIp = roomDesc.regionIp,
    maxplayers = roomDesc.maxplayers,
    password = roomDesc.password,
    nplayers = roomDesc.nplayers,
    gametype = roomDesc.gametype,
    public_type = roomDesc.public_type,
    connect_mode = roomDesc.connect_mode,
    gamelabel = roomDesc.gamelabel
  }
  local friendUin = EnterHomeLandInfo.uin
  local owneruin = roomDesc.owneruin
  HomeLandTestLog("hfb test -- \232\142\183\229\143\150\229\174\182\229\155\173\230\136\191\233\151\180\228\191\161\230\129\175\231\154\132\229\155\158\232\176\131 uin:" .. friendUin)
  HomeLandTestLog("hfb test -- \232\142\183\229\143\150\229\174\182\229\155\173\230\136\191\233\151\180\228\191\161\230\129\175\231\154\132\229\155\158\232\176\131 \230\136\191\228\184\187uin:" .. owneruin)
  if err == 0 and owneruin == friendUin then
    local password = ""
    local access_password = roomDesc.password or ""
    if EnterHomeLandInfo.invitepassword and EnterHomeLandInfo.invitepassword ~= "" then
      password = EnterHomeLandInfo.invitepassword
    elseif access_password ~= "" then
      HomeLandTestLog("hfb test -- \232\129\148\230\156\186\233\156\128\232\166\129\229\175\134\231\160\129")
      getglobal("LinkRoomPassWordFrame"):Show()
      HideHomeLandLoading()
      return
    end
    local manorData = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapData()
    if manorData and manorData.comm_data and manorData.comm_data.operation and tonumber(manorData.comm_data.operation.online_access) == 1 and not IsMyFriend(friendUin) then
      HomeLandTestLog("hfb test -- \233\157\158\229\165\189\229\143\139\239\188\140\229\141\149\230\156\186\232\191\155\229\133\165")
      RequestEnterOthersHomeLandSingleMode(friendUin)
      return
    end
    getglobal("RoomFrame")
    LinkHomeLandRoomStartGame(password)
  else
    HomeLandTestLog("hfb test -- \230\178\161\230\156\137\230\139\191\229\136\176\229\174\182\229\155\173\230\136\191\233\151\180\228\191\161\230\129\175\239\188\140\229\141\149\230\156\186\232\191\155\229\174\182\229\155\173\229\156\176\229\155\190")
    RequestEnterOthersHomeLandSingleMode(friendUin)
  end
end

function LinkHomeLandRoomStartGame(password)
  HomeLandTestLog("hfb test -- \232\191\158\230\142\165\228\184\187\230\156\186" .. password)
  local roomDesc = EnterHomeLandInfo.roomDesc
  if not roomDesc then
    HomeLandTestLog("hfb test -- \230\136\191\233\151\180\228\191\161\230\129\175\228\184\162\229\164\177")
    EnterHomeLandInfo = {}
    HideHomeLandLoading(true)
    ShowGameTips("room info miss.", 3)
    return
  end
  ShowHomeLandLoading()
  local password = password or ""
  local owneruin = roomDesc.owneruin
  local regionIp = roomDesc.regionIp
  local maxplayers = roomDesc.maxplayers
  local cantrace = 0
  if AccountManager:requestConnectWorld(owneruin, password, regionIp, maxplayers, cantrace) then
    HomeLandTestLog("hfb test -- \229\188\128\229\167\139\232\129\148\230\156\186")
    EnterHomeLandInfo.step = HomeLandInterativeStep.CONNECT_WORLD
  else
    HomeLandTestLog("hfb test -- \232\129\148\230\156\186\229\164\177\232\180\165\239\188\140\229\141\149\230\156\186\232\191\155")
    ShowGameTips("@error at connect garden world", 3)
    local friendUin = EnterHomeLandInfo.uin
    if friendUin then
      RequestEnterOthersHomeLandSingleMode(friendUin)
    end
  end
end

function HomeLandJoinWorld()
  HideHomeLandLoading()
  EnterHomeLandInfo.step = HomeLandInterativeStep.DONE
  if not AccountManager:requestJoinWorld() then
    ShowGameTips("@error after connect garden world", 3)
    local friendUin = EnterHomeLandInfo.uin
    if friendUin then
      RequestEnterOthersHomeLandSingleMode(friendUin)
    end
  else
    ShowLoadingFrame()
    StatisticsTools:joinRoom(false, 8, SAID_JoinRoomEx, "", "5", tostring(EnterHomeLandInfo.uin))
  end
end

function RequestEnterOthersHomeLandSingleMode(friendUin)
  HomeLandTestLog("hfb test -- \229\141\149\230\156\186\229\176\157\232\175\149\232\191\155\229\133\165\229\165\189\229\143\139\239\188\154" .. friendUin .. "\231\154\132\229\156\176\229\155\190")
  local owid = gFunc_GetHomeGardenWorldIDByUin(friendUin)
  local homegarden = AccountManager:findWorldDesc(owid)
  EnterHomeLandInfo.step = HomeLandInterativeStep.GET_UPLOADED_MAP_DESC
  ShowHomeLandLoading()
  ReqMapInfo({owid}, function(maps)
    if not EnterHomeLandInfo or EnterHomeLandInfo.step ~= HomeLandInterativeStep.GET_UPLOADED_MAP_DESC then
      HomeLandTestLog("hfb test -- \230\137\167\232\161\140\230\173\165\233\170\164\228\184\141\229\175\185\239\188\140\232\142\183\229\143\150\229\174\182\229\155\173\229\156\176\229\155\190\228\191\161\230\129\175")
      EnterHomeLandInfo = {}
      HideHomeLandLoading(true)
      return
    end
    if maps == nil or table.getn(maps) == 0 then
      HomeLandTestLog("hfb test -- \230\178\161\230\156\137\230\139\191\229\136\176\229\156\176\229\155\190\231\154\132\228\184\138\228\188\160\228\191\161\230\129\175,\232\191\155\230\156\172\229\156\176\233\187\152\232\174\164\229\156\176\229\155\190")
      EnterHomeLandInfo.step = HomeLandInterativeStep.ENTER_COMMON_WORLD
      if IsInHomeLandMap() then
        ExitHomeLandAndTurnToNextOperate()
      else
        EnterLocalHomeLandMap(friendUin)
      end
      return
    end
    local map = maps[1]
    if homegarden then
      HomeLandTestLog("hfb test -- \230\156\128\230\150\176\231\137\136\230\156\172" .. map.share_version)
      HomeLandTestLog("hfb test -- \230\156\172\229\156\176\231\137\136\230\156\172" .. homegarden.shareVersion)
      if tonumber(map.share_version) > homegarden.shareVersion then
        HomeLandTestLog("hfb test -- \230\155\180\230\150\176\229\174\182\229\155\173\229\156\176\229\155\190\239\188\140 \231\168\141\229\144\142\229\134\141\232\191\155\229\174\182\229\155\173")
        EnterHomeLandInfo.step = HomeLandInterativeStep.DOWNLOAD_MAP
        ShowHomeLandLoading()
        CSOWorld:DownloadMap(map, false, false)
      else
        HomeLandTestLog("hfb test -- \229\141\149\230\156\186\230\159\165\231\156\139\231\142\169\229\174\182\229\174\182\229\155\173")
        EnterHomeLandInfo.step = HomeLandInterativeStep.ENTER_OTHER_WORLD_SINGLE
        if IsInHomeLandMap() then
          ExitHomeLandAndTurnToNextOperate()
        else
          EnterOthersHomeLandSingleMode(friendUin)
        end
      end
    else
      HomeLandTestLog("hfb test -- \228\184\139\232\189\189\229\174\182\229\155\173\229\156\176\229\155\190\239\188\140\231\168\141\229\144\142\229\134\141\232\191\155\229\174\182\229\155\173\229\156\176\229\155\190")
      EnterHomeLandInfo.step = HomeLandInterativeStep.DOWNLOAD_MAP
      CSOWorld:DownloadMap(map, false, false)
    end
  end)
end

function EnterOthersHomeLandSingleMode(friendUin)
  local function callback(ret, transdata)
    if not ret or ret.ret ~= 0 then
      HomeLandTestLog("hfb test -- \230\139\137\229\143\150\228\187\150\228\186\186\229\174\182\229\155\173\232\131\140\229\140\133\230\149\176\230\141\174\229\135\186\233\148\153")
      
      EnterHomeLandInfo = {}
      HideHomeLandLoading(true)
      return
    end
    local owid = gFunc_GetHomeGardenWorldIDByUin(friendUin)
    local homegarden = AccountManager:findWorldDesc(owid)
    if homegarden then
      local homedata = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapData()
      if homedata then
        SomeStepsBeforeEnterOwnHomeLand(homedata)
      else
        SomeStepsBeforeEnterOwnHomeLand({})
      end
      if AccountManager:requestEnterWorld(homegarden.worldid, false, homegarden._specialType) then
        UIActorBodyManager:releaseAvatarIcon()
        ShowLoadingFrame()
        HideMiniLobby()
        HideHomeLandLoading()
        EnterHomeLandInfo.step = HomeLandInterativeStep.DONE
      end
    end
  end
  
  GetInst("HomeLandService"):ReqBuildingBagInfoOpp(friendUin, callback)
end

function SpecialHomeLandWorldID()
  return "88888888"
end

function EnterLocalHomeLandMap(targetUin)
  local sowid = tonumber(SpecialHomeLandWorldID())
  local wdesc = AccountManager:findWorldDesc(sowid)
  SomeStepsBeforeEnterOwnHomeLand({})
  if wdesc then
    HomeLandTestLog("hfb test -- \229\141\149\230\156\186\232\191\155\233\187\152\232\174\164\229\174\182\229\155\173\229\156\176\229\155\190 targetUin=", targetUin)
    setSingleRoomRule({targetUin = targetUin})
    EnterHomeLandInfo.step = HomeLandInterativeStep.ENTER_COMMON_WORLD_SINGLE
    if AccountManager:requestEnterWorld(wdesc.worldid, false, wdesc._specialType) then
      UIActorBodyManager:releaseAvatarIcon()
      ShowLoadingFrame()
      HideMiniLobby()
      HideHomeLandLoading()
      EnterHomeLandInfo.step = HomeLandInterativeStep.DONE
    else
      HomeLandTestLog("hfb test -- \229\136\155\229\187\186\230\156\172\229\156\176\229\174\182\229\155\173\229\156\176\229\155\190\229\164\177\232\180\165")
      EnterHomeLandInfo = {}
      HideHomeLandLoading(true)
      ShowGameTips("@error at enter local world", 3)
    end
  else
    HomeLandTestLog("hfb test -- \229\136\155\229\187\186\233\187\152\232\174\164\229\174\182\229\155\173\229\156\176\229\155\190 targetUin=", targetUin)
    local worldName = SpecialHomeLandWorldID()
    local landformsBit = 0
    local monBit = 0
    local mapSeed = ""
    local m_WorldTerrainType = 13
    local worldType = 4
    EnterHomeLandInfo.step = HomeLandInterativeStep.CREATE_COMMON_NEW_MAP
    FirstTimeCtreateOwnHomeLandMap = true
    chunkInitFinish = false
    setSingleRoomRule({targetUin = targetUin})
    if AccountManager:requestCreateWorld(worldType, worldName, m_WorldTerrainType, mapSeed, AccountManager:getRoleModel(), 9, 11, landformsBit, monBit, false, 1) then
      ShowLoadingFrame()
      HideMiniLobby()
      HideHomeLandLoading()
      EnterHomeLandInfo.step = HomeLandInterativeStep.DONE
    else
      FirstTimeCtreateOwnHomeLandMap = false
      chunkInitFinish = true
      HomeLandTestLog("hfb test -- \229\136\155\229\187\186\230\156\172\229\156\176\229\174\182\229\155\173\229\156\176\229\155\190\229\164\177\232\180\165")
      HideHomeLandLoading(true)
      EnterHomeLandInfo = {}
      ShowGameTips("@error at create local world", 3)
    end
  end
end

function getHomeLandRelTexturePath(path)
  local relPath = "ui/" .. path
  relPath = string.gsub(relPath, "%.", "/")
  return relPath .. ".png"
end

function homelandFrameCostIconDeal(costIcon, costType, costItemID, costID)
  if not costIcon or not costType and not costID then
    ShowGameTips("\228\188\160\229\133\165\229\143\130\230\149\176\230\156\137\232\175\175")
    return
  end
  local costTypeCfg = GetInst("HomeLandConfig").define.costTypeCfg
  costType = costType or costID and GetInst("HomeLandConfig"):GetCostTypeByCostId(costID)
  if costType == costTypeCfg.MiniCoin then
    costIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
    costIcon:SetTexUV("icon_coin")
  elseif costType == costTypeCfg.ManorCoin then
    costIcon:SetTexture("items/minihomecoin.png", true)
  elseif costType == costTypeCfg.MiniBean then
    costIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
    costIcon:SetTexUV("icon_bean")
  elseif costType == costTypeCfg.MiniDian then
    costIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
    costIcon:SetTexUV("icon10009")
  elseif costType == costTypeCfg.Tool and costItemID then
    local def = ItemDefCsv:get(costItemID)
    if def and def.Icon then
      SetItemIcon(costIcon, costItemID)
    end
  end
end

function Homeland_StandReport_MainUIView(reportName, eventTyp)
  local cid
  if not IsMyHomeMap() then
    cid = "CONTAINER"
  elseif CurWorld then
    if CurWorld:isGameMakerMode() then
      cid = "MAP"
    elseif CurWorld:isGameMakerRunMode() then
      cid = "CONTAINER"
    end
  end
  Homeland_StandReportSingleEvent(cid, reportName, eventTyp)
end

function Homeland_StandReportSingleEvent(cID, oID, event, eventTb, isFullCID)
  if not IsInHomeLandMap or not IsInHomeLandMap() then
    return
  end
  local sID
  if not IsMyHomeMap() then
    sID = "602"
    cID = isFullCID and cID or "MINI_MY_HOMELAND_FRIEND_HOMELAND_" .. cID
    standReportEvent(sID, cID, oID, event, eventTb)
  elseif CurWorld then
    if CurWorld:isGameMakerMode() then
      sID = "601"
      cID = isFullCID and cID or "MINI_MY_HOMELAND_EDIT_" .. cID
    elseif CurWorld:isGameMakerRunMode() then
      sID = "6"
      cID = isFullCID and cID or "MINI_MY_HOMELAND_" .. cID
    end
    standReportEvent(sID, cID, oID, event, eventTb)
  end
end

function StartCalcStayInHomeLandMapTime()
  print("StartCalcStayInHomeLandMapTime")
  GetInst("HomeLandDataManager"):SetEnterGameMakerRunModeTime(0)
  threadpool:work(function()
    while true do
      local code = threadpool:wait("InHomeLandMap", 10)
      if code == ErrorCode.TIMEOUT then
        local interval = GetInst("HomeLandDataManager"):GetEnterGameMakerRunModeTime()
        interval = interval + 10
        local now = os.date("%H:%M:%S")
        Log("CalcStayInHomeLandMapTime " .. interval .. ", now " .. now)
        GetInst("HomeLandDataManager"):SetEnterGameMakerRunModeTime(interval)
      else
        break
      end
    end
  end)
end

function StopCalcStayInHomeLandMapTime()
  if threadpool:notify("InHomeLandMap", ErrorCode.FAILED) == false then
    print("StopCalcStayInHomeLandMapTime fail")
  else
    print("StopCalcStayInHomeLandMapTime success")
  end
end

function StartCalcHomelandGameMakerModeTime()
  threadpool:work(function()
    while true do
      local code = threadpool:wait("InHomeLandGameMakerModeMap", 10)
      if code == ErrorCode.TIMEOUT then
        local interval = GetInst("HomeLandDataManager"):GetEnterGameMakerModeTime()
        interval = interval + 10
        local now = os.date("%H:%M:%S")
        Log("CalcHomelandGameMakerModeTime " .. interval .. ", now " .. now)
        GetInst("HomeLandDataManager"):SetEnterGameMakerModeTime(interval)
      else
        break
      end
    end
  end)
end

function StopCalcHomelandGameMakerModeTime()
  if threadpool:notify("InHomeLandGameMakerModeMap", ErrorCode.FAILED) == false then
    print("StopCalcHomelandGameMakerModeTime fail")
  else
    print("StopCalcHomelandGameMakerModeTime success")
  end
end

function StartCalcHomelandTotalTime()
  GetInst("HomeLandDataManager"):SetEnterHomelandTime(0)
  threadpool:work(function()
    while true do
      local code = threadpool:wait("InHomeLandMapTotal", 10)
      if code == ErrorCode.TIMEOUT then
        local interval = GetInst("HomeLandDataManager"):GetEnterHomelandTime()
        interval = interval + 10
        local now = os.date("%H:%M:%S")
        Log("CalcHomelandTotalTime " .. interval .. ", now " .. now)
        GetInst("HomeLandDataManager"):SetEnterHomelandTime(interval)
      else
        break
      end
    end
  end)
end

function StopCalcHomelandTotalTime()
  if threadpool:notify("InHomeLandMapTotal", ErrorCode.FAILED) == false then
    print("StopCalcHomelandTotalTime fail")
  else
    print("StopCalcHomelandTotalTime success")
  end
end

function StartCalcFriendHomelandTime()
  local friendUin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
  if AccountManager:getMultiPlayer() > 0 then
    local roomOwner = WorldMgr:getRealOwnerUin()
    if IsRoomOwner() then
      friendUin = 0
    elseif not friendUin or friendUin == 0 or friendUin ~= roomOwner then
      friendUin = roomOwner
    end
  end
  GetInst("HomeLandDataManager"):SetEnterFriendHomelandTime(friendUin, 0)
  threadpool:work(function()
    while true do
      local code = threadpool:wait("InHomeLandMapFriend", 10)
      if code == ErrorCode.TIMEOUT then
        GetInst("HomeLandDataManager"):SetEnterFriendHomelandTime(friendUin, 10)
      else
        break
      end
    end
  end)
end

function StopCalcFriendHomelandTime()
  if threadpool:notify("InHomeLandMapFriend", ErrorCode.FAILED) == false then
    print("StopCalcFriendHomelandTime fail")
  else
    print("StopCalcFriendHomelandTime success")
  end
end

function AfterChunkLoaded(chunkx, chunkz)
  local signCfg = GetInst("HomeLandConfig"):GetSignCfg()
  if signCfg and #signCfg then
    for _, cfg in ipairs(signCfg) do
      if cfg and cfg.chunkx == chunkx and cfg.chunkz == chunkz and cfg.x and cfg.y and cfg.z and cfg.id then
        local lang_now = get_game_lang()
        local signText
        if cfg.typ == 1 then
          signText = ItemDefCsv:get(cfg.id).Name
        elseif cfg.typ == 2 then
          signText = GetS(cfg.id)
        end
        if signText then
          local dataStruct = SignManagerGetInstance():DataStruct_Init(signText, lang_now)
          local jsonstr = JSON:encode(dataStruct)
          HomelandCallModuleScript("HomelandCommonModule", "initHomelandSign", cfg.x, cfg.y, cfg.z, jsonstr)
        end
      end
    end
  end
end

function HomeLandRanchOpen()
  if not IsMyHomeMap() then
    return ShowGameTipsWithoutFilter(GetS(41512))
  end
  local params = {}
  SetOpenDialogueByItemID(39218)
  GetInst("UIManager"):Open("HomelandRankUpgrade", params)
end

function HomelandItem_OnUse(itemid, x, y, z)
  if not IsMyHomeMap() then
    return ShowGameTipsWithoutFilter(GetS(41435))
  end
  local current_rank_info = GetInst("HomeLandDataManager"):getCurrentRankInfo()
  local AnimalNum = current_rank_info.AnimalNum or 0
  if AnimalNum >= current_rank_info.AnimalMaxNum then
    return ShowGameTipsWithoutFilter(GetS(41310))
  end
  local ok, bgdata = GetInst("HomeLandDataManager"):GetBackpackCostList(itemid, 1)
  if not ok then
    return ShowGameTipsWithoutFilter("\232\131\140\229\140\133\230\149\176\230\141\174\228\184\141\229\175\185")
  end
  local itemdef = DefMgr:getHomeAnimalDef(itemid)
  if itemdef then
    local params = {
      act = "breed_animal_seed",
      animal_seed_num = 1,
      animal_seed_id = bgdata[1].sid
    }
    local userdata = {
      posX = x,
      posY = y,
      posZ = z,
      EggItemID = itemid
    }
    GetInst("HomeLandService"):RequestHomeNetwork(params, "Homeland_MobEgg_OnUse", userdata)
  end
end

function pickUpHomeLandDropItem(itemserverid, itemid, objid)
  if not IsMyHomeMap() then
    return
  end
  local params = {
    act = "breed_pickup_manure",
    animal_server_id = itemserverid,
    manure_id = itemid,
    manure_num = 1
  }
  local userdata = {AnimalServerID = itemserverid, ActorID = objid}
  print("pickUpHomeLandDropItem", itemserverid, itemid, objid)
  GetInst("HomeLandService"):RequestHomeNetwork(params, "Homeland_DropItem_Pickup", userdata)
end

function RequestHomelandRankInfo(isMyHomeland)
  print("RequestHomelandRankInfo")
  if not isMyHomeland then
    if AccountManager:getMultiPlayer() == 0 then
      local current_rank_info = GetInst("HomeLandDataManager"):getCurrentRankInfo()
      HomelandCallModuleScript("HomelandRanchModule", "ClearHomeLandRanch")
      GetInst("HomeLandService"):UpdateRankAnimalsInScene(current_rank_info.AnimalLists, current_rank_info.Level)
    end
    return
  end
  local isUpdated = HomelandCallModuleScript("HomelandRanchModule", "getIsUpdatedByServer")
  if isUpdated then
    HomelandCallModuleScript("HomelandRanchModule", "setIsUpdatedByServer", true)
    return
  end
  if AccountManager:getMultiPlayer() > 0 or AccountManager:getMultiPlayer() == 0 then
    local isHomeland = HomelandCallModuleScript("HomelandCommonModule", "IsHomeLandWorld")
    if isHomeland then
      local params = {act = "breed_info"}
      GetInst("HomeLandService"):RequestHomeNetwork(params, "Homeland_Rank_Info", {})
    end
  end
end

function RequestHomelandPetExploreInfo()
  if not IsMyHomeMap() then
    return
  end
  
  local function callback(data, explore_list)
    HomelandCallModuleScript("HomelandPetModule", "ClearHomeLandPetExplore")
    for i, v in ipairs(data) do
      local exploredata = PetExploreData()
      exploredata.PetServerID = v.pet_server_id
      exploredata.TotalExploreTime = v.total_explore_time
      exploredata.ExploreTime = v.explore_time
      HomelandCallModuleScript("HomelandPetModule", "updateHomeLandPetExploreList", v.pet_server_id, exploredata)
    end
  end
  
  GetInst("HomeLandService"):ReqAllPetExploreInfo(callback)
end

function FeedFodderHomeLandAnimal(serverid, foodid, actorid, posX, posY, posZ)
  local foodnum = 1
  if HomelandCallModuleScript("HomelandCommonModule", "IsHomeLandWorld") then
    local ok, bgdata = GetInst("HomeLandDataManager"):GetBackpackCostList(foodid, foodnum)
    if not ok then
      return ShowGameTipsWithoutFilter("\232\131\140\229\140\133\230\149\176\230\141\174\228\184\141\229\175\185")
    end
    local params = {
      act = "breed_feed_fodder",
      animal_server_id = serverid,
      food_id = bgdata[1].sid,
      food_num = foodnum
    }
    local userdata = {
      AnimalServerID = serverid,
      FoodID = foodid,
      FoodSid = bgdata[1].sid,
      FoodNum = foodnum,
      ClientID = actorid,
      posX = posX,
      posY = posY,
      posZ = posZ
    }
    GetInst("HomeLandService"):RequestHomeNetwork(params, "breed_feed_fodder", userdata)
  end
end

function HomeLivingEnterMatureState(serverid, actorid, posX, posY, posZ)
  if not IsMyHomeMap() then
    return
  end
  print("HomeLivingEnterMatureState", serverid, actorid, posX, posY, posZ)
  if HomelandCallModuleScript("HomelandCommonModule", "IsHomeLandWorld") then
    local params = {
      act = "breed_animal_growing",
      animal_server_id = serverid
    }
    local userdata = {
      AnimalServerID = serverid,
      ClientID = actorid,
      posX = posX,
      posY = posY,
      posZ = posZ
    }
    GetInst("HomeLandService"):RequestHomeNetwork(params, "Homeland_Rank_Breed_EnterMature", userdata)
  end
end

function HomeLivesMatureHarvest(serverid, actorid)
  if not IsMyHomeMap() then
    return ShowGameTipsWithoutFilter(GetS(41435))
  end
  print("HomeLivesMatureHarvest", serverid, actorid)
  if HomelandCallModuleScript("HomelandCommonModule", "IsHomeLandWorld") then
    local params = {
      act = "breed_harvest",
      animal_server_id = serverid
    }
    local userdata = {AnimalServerID = serverid, ActorID = actorid}
    GetInst("HomeLandService"):RequestHomeNetwork(params, "Homeland_Rank_Breed_Harvest", userdata)
  end
end

function traverseSelfBuildChunk(blockid, blocknum, subType, isMine)
  local ok = GetInst("HomeLandDataManager"):TraverseBuildChunk(blockid, blocknum, subType, isMine)
  return ok and 1 or -1
end

function traverseChunkEndShortcutUpdate()
  for i = 1, MAX_SHORTCUT do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if itemId ~= 0 then
      if itemId == ITEM_BLUEPRINT then
        itemId = ClientBackpack:getGridUserdata(grid_index)
      end
      local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemId, true)
      if not homeItemDef then
        CurMainPlayer:setItem(0, grid_index, 0, "")
      else
        local count = ClientBackpack:getGridNum(grid_index)
        local hasNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(itemId)
        if count ~= hasNum then
          if hasNum == 0 then
            CurMainPlayer:setItem(0, grid_index, 0, "")
          else
            local curSid = ClientBackpack:getGridSidStr(grid_index) or ""
            local itemList = GetInst("HomeLandDataManager"):GetBackpackItemData(itemId) or {}
            local doUpdate = true
            for k, v in pairs(itemList) do
              local tmpSid = v.sid or v.goods_id
              if tmpSid == curSid then
                doUpdate = false
                break
              end
            end
            if doUpdate then
              local firstItem = itemList[1] or {}
              local sid = firstItem.sid or firstItem.goods_id or ""
              CurMainPlayer:setItem(itemId, grid_index, hasNum, sid)
            else
              CurMainPlayer:setItem(itemId, grid_index, hasNum, curSid)
            end
          end
        end
      end
    end
  end
end

function traverseSelfBuildChunkEnd()
  if EnterHomeLandInfo and EnterHomeLandInfo.step == HomeLandInterativeStep.TRANVERSE_CHUNK then
    HomeLandTestLog("hfb test -- \229\174\182\229\155\173\230\137\171trunk\231\187\147\230\157\159\239\188\140\229\135\134\229\164\135\228\184\138\228\188\160")
    if IsInHomeLandMap() then
      ChangeGameModeBtn_OnClick()
      threadpool:work(function()
        threadpool:wait(0.5)
        EnterHomeLandInfo.step = HomeLandInterativeStep.UPLOAD_MAP
        ExitHomeLandAndTurnToNextOperate()
      end)
    end
  end
  traverseChunkEndShortcutUpdate()
  GetInst("HomeLandDataManager"):ResetCreateBagDatasForShowAfterTraverseChunkEnd()
  local localversion = GetClientInfo():clientVersionFromStr(GetClientInfo():GetClientVersion())
  if IsInHomeLandMap() and IsMyHomeMap() and 66048 <= localversion then
    local farmTipCfg = GetInst("HomeLandConfig").define.farmTipCfg
    local clientString = getglobal("HomelandFarmTipFrame"):GetClientString()
    clientString = clientString or ""
    if HomeLand_getFarmLandStageCount(HOMELAND_CROPSSTAGE_HARVEST) > 0 and HomeLand_getRanchStageCount(2) == 0 then
      getglobal("HomelandFarmTipFrame"):SetClientString(clientString + ":" + TableToStr(farmTipCfg.CropHarvest))
    end
    if 0 < HomeLand_getRanchStageCount(2) and HomeLand_getFarmLandStageCount(HOMELAND_CROPSSTAGE_HARVEST) == 0 then
      getglobal("HomelandFarmTipFrame"):SetClientString(clientString + ":" + TableToStr(farmTipCfg.LivingMature))
    end
    if HomeLand_getFarmLandStageCount(HOMELAND_CROPSSTAGE_HARVEST) > 0 and 0 < HomeLand_getRanchStageCount(2) then
      getglobal("HomelandFarmTipFrame"):SetClientString(clientString + ":" + TableToStr(farmTipCfg.CropAndLiving))
    end
  end
end

function RequestHomeLandInfoAfterEnter()
  if IsInHomeLandMap() and not FirstTimeCtreateOwnHomeLandMap then
    threadpool:work(function()
      local owid = CurWorld:getOWID()
      if owid == tonumber(SpecialHomeLandWorldID()) then
        HomelandCallModuleScript("HomelandCommonModule", "setTranverseChunkSwitch", false)
      else
        HomelandCallModuleScript("HomelandCommonModule", "setTranverseChunkSwitch", true)
      end
    end)
  end
  if IsEnableHomeLand and IsEnableHomeLand() then
    GetInst("HomeLandService"):ReqAllPetInfo()
    if IsMyHomeMap() then
      GetInst("UIManager"):Close("HomeLandGuideTask")
      GetInst("HomeLandService"):ReqTaskInfo()
      threadpool:delay(6, function()
        GetInst("HomeLandGuideTaskManager"):CheckEnterTimeHome()
      end)
    end
  end
  if HasAnyRideOrPet() and not isEducationalVersion then
    print("HasAnyRideOrPetHasAnyRideOrPet")
    if CurWorld:isGameMakerMode() then
      Homeland_StandReportSingleEvent("MAP", "Mount", "view")
    elseif CurWorld:isGameMakerRunMode() then
      Homeland_StandReportSingleEvent("CONTAINER", "Mount", "view")
    end
  end
end

function CostBackpackItemInHomeLand(id, num)
  local isUnlimit = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(id, GetInst("HomeLandConfig").define.functionIdCfg.UnLimitUse)
  if isUnlimit then
    return
  end
  GetInst("HomeLandDataManager"):CostBackpackItemInHomeLand(id, num)
end

function AddBackpackItemInHomeLand(id, num, realBlueprintItemId)
  if not IsInHomeLandMap or not IsInHomeLandMap() then
    return
  end
  GetInst("HomeLandDataManager"):AddBackpackItemInHomeLand(id, num, realBlueprintItemId)
end

function RequestHomeLandFeedPet(pet_server_id, itemid)
end

function GetHomeChestNpcId()
  local level = 0
  local friendUin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
  if friendUin and 0 < friendUin then
    level = HomeChestMgr:getBuddyChestTreeLevel()
  else
    level = HomeChestMgr:getSelfChestTreeLevel()
  end
  local npcType = 5
  local deltaTab = {
    4,
    5,
    5,
    5,
    6
  }
  local limitLevel = 0
  for i = 1, #deltaTab do
    if level > limitLevel and level <= limitLevel + deltaTab[i] then
      local pNpcDef = DefMgr:getHomeNpcDefByIndex(npcType, i - 1)
      if pNpcDef then
        return pNpcDef.NpcID
      end
    end
    limitLevel = limitLevel + deltaTab[i]
  end
  return 0
end

function RefreshHomeChestFruitWater()
  local npcActor = HomelandCallModuleScript("HomelandNpcModule", "getNpcActor", HOMELAND_NPC_HOMECHEST)
  if npcActor and npcActor.refreshHomeFruitEffect then
    local uin_ = AccountManager:getUin()
    if not IsMyHomeMap() then
      uin_ = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
    end
    if AccountManager:can_water(uin_) or AccountManager:can_bug(uin_) then
      local waterNum = 0
      local wormsNum = 0
      if not IsMyHomeMap() then
        waterNum = AccountManager:getWater(uin_)
        wormsNum = AccountManager:getWorms(uin_)
      else
        local chestTreeInfo = HomeChestMgr:getSelfChestTreeInfo()
        if chestTreeInfo == nil then
          return
        end
        local water = chestTreeInfo.water
        if water < 20 then
          waterNum = 3
        elseif water < 40 then
          waterNum = 2
        elseif water < 60 then
          waterNum = 1
        end
      end
      npcActor:refreshHomeFruitEffect(waterNum, wormsNum)
    else
      npcActor:refreshHomeFruitEffect(0, 0)
    end
  end
end

function GetBusinessManInfoNpcId()
  local info = GetInst("HomeLandDataManager"):GetBusinessManInfo()
  if info then
    return info.NpcID or 0
  end
  return 0
end

function IsMyHomeMap()
  if IsInHomeLandMap() then
    if GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin() ~= nil then
      return false
    end
    return true
  end
  return false
end

function OtherHomeMapBanFun()
  if not IsMyHomeMap() then
    ShowGameTipsWithoutFilter(GetS(41435))
    return true
  end
  return false
end

function HomelandFarm_GetFarmlandCfg()
  local cfg = GetInst("HomeLandConfig"):GetFarmlandCfg()
  return cfg.startx, cfg.startz, cfg.starty, cfg.limit, cfg.clickinterval, cfg.networkwait, cfg.treespace
end

function HomelandFarm_FarmInit(isMyHomeland)
  if isMyHomeland then
    HomelandFarm_requestFarmInfo()
  else
    HomelandFarm_updateFarm(GetInst("HomeLandDataManager"):GetFarmData())
  end
end

function HomelandFarm_requestFarmInfo()
  local function callback(data)
    HomelandFarm_updateFarm(data)
    
    if IsInHomeLandMap() and IsMyHomeMap() and data.newest_flag then
      local count = 0
      for k, v in pairs(data.unlock_grid_list) do
        count = count + 1
      end
      local addlandcount = data.land_max_num - count
      if addlandcount <= 0 then
        addlandcount = 3
      end
      local farmTipCfg = GetInst("HomeLandConfig").define.farmTipCfg
      farmTipCfg.IncreaseFarmLand.addlandcount = addlandcount
      getglobal("HomelandFarmTipFrame"):SetClientString(TableToStr(farmTipCfg.IncreaseFarmLand))
    end
  end
  
  GetInst("HomeLandService"):ReqFarmInfo(callback)
end

function HomelandFarm_updateFarm(farmData)
  local farmNum = DefMgr and DefMgr:getFamrInfoDefNum() or 0
  local nextUnlockFarmland = 0
  local remainNum = 0
  if farmData and farmData.unlock_grid_list then
    HomelandCallModuleScript("HomelandFarmModule", "updateFarmReclaMationNum", farmData.land_max_num or 0)
    if farmData.unlock_grid_list and next(farmData.unlock_grid_list) ~= nil and farmNum and 0 < farmNum then
      for farmlandID, def in pairs(farmData.unlock_grid_list) do
        remainNum = remainNum + 1
        if def.unlock and not def.use then
          local farmLandData = FarmLandData()
          farmLandData.FarmLandID = farmlandID
          HomelandCallModuleScript("HomelandFarmModule", "updateFarmLand", farmLandData)
        end
      end
    end
    local isSelfFarmlandFlag = 1
    if not IsMyHomeMap() then
      isSelfFarmlandFlag = 0
    else
      HomelandCallModuleScript("HomelandFarmModule", "initFarmlandUnlockSign", GetS(41509, math.max(farmData.land_max_num - remainNum, 0)))
    end
    if farmData.grid_list and 0 < #farmData.grid_list then
      for _, def in ipairs(farmData.grid_list) do
        if def and next(def) ~= nil then
          local farmLandData = FarmLandData()
          farmLandData.FarmLandID = def.farm_id
          farmLandData.SeedServerID = def.seed_server_id
          farmLandData.SeedID = def.seedID
          farmLandData.SowTime = def.sow_time
          farmLandData.GrowthTime = def.GrowthTime
          farmLandData.Stage = def.stage
          farmLandData.ManureNumFlag = def.manure_num
          farmLandData.VariationFlag = def.variation_flag and 1 or 0
          farmLandData.ManureTime = def.manure_time
          farmLandData.IsSelfFarmlandFlag = isSelfFarmlandFlag
          farmLandData.ManuretimeStart = def.manure_time_start
          if def.manure_item_id then
            local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", def.manure_item_id)
            if homeItemDef then
              farmLandData.ManureDesc = homeItemDef.Function1_val1 or 0
              farmLandData.ManureLevel = homeItemDef.Function1_val4 or 0
              farmLandData.ManureInterval = homeItemDef.Function1_val2 or 0
            end
          end
          HomelandCallModuleScript("HomelandFarmModule", "updateFarmLand", farmLandData)
        end
      end
    end
  end
end

function HomeLandFarmOpen()
  if not IsMyHomeMap() then
    return ShowGameTipsWithoutFilter(GetS(41512))
  end
  GetInst("UIManager"):Open("FarmlandUnlock")
end

function HomelandFarm_openFarmland(farmlandId)
  if not IsMyHomeMap() then
    return
  end
  local goodsID = 0
  if CurMainPlayer and ClientBackpack then
    local grid = CurMainPlayer:getBackPack():index2Grid(CurMainPlayer:getCurShortcut() + ClientBackpack:getShortcutStartIndex())
    goodsID = grid:getSidStr()
  end
  GetInst("HomeLandService"):ReqFarmOpen(farmlandId, goodsID)
end

function HomelandFarm_requestUnlock()
  if not IsMyHomeMap() then
    return
  end
  GetInst("HomeLandService"):ReqNewFarmUnlock()
end

function HomelandFarm_resetFarmland(farmlandId)
  if not IsMyHomeMap() then
    return
  end
  local farmDef = DefMgr:getFarmInfoDef(farmlandId)
  if not farmDef then
    return
  end
  local goodsID = 0
  if CurMainPlayer and ClientBackpack then
    local grid = CurMainPlayer:getBackPack():index2Grid(CurMainPlayer:getCurShortcut() + ClientBackpack:getShortcutStartIndex())
    goodsID = grid:getSidStr()
  end
  GetInst("HomeLandService"):ReqFarmReset(farmlandId, goodsID)
end

function HomelandFarm_plant(farmlandId, itemid)
  if not IsMyHomeMap() then
    return
  end
  local ret, costItemList = GetInst("HomeLandDataManager"):GetBackpackCostList(itemid, 1)
  if ret then
    local function callback(data)
      if data and next(data) ~= nil then
        local farmLandData = FarmLandData()
        
        farmLandData.FarmLandID = data.farm_id
        farmLandData.SeedServerID = data.seed_server_id
        farmLandData.SeedID = data.seedID
        farmLandData.SowTime = data.sow_time
        farmLandData.GrowthTime = data.GrowthTime
        farmLandData.Stage = data.stage
        farmLandData.ManureNumFlag = data.manure_num
        farmLandData.VariationFlag = data.variation_flag and 1 or 0
        farmLandData.ManureTime = data.manure_time
        HomelandCallModuleScript("HomelandFarmModule", "updateFarmLand", farmLandData)
        NewBattlePassEventOnTrigger("homelandplant", data.seedID)
      end
    end
    
    GetInst("HomeLandService"):ReqFarmPlant(farmlandId, costItemList[1].sid, itemid, callback)
  end
end

function HomelandFarm_manure(itemid, seedServerId)
  if not IsMyHomeMap() then
    return
  end
  local homeItemDef = DefMgr:getHomeItemDef(itemid)
  if not homeItemDef or homeItemDef.Function1_ID ~= 3 then
    return
  end
  local ret, costItemList = GetInst("HomeLandDataManager"):GetBackpackCostList(itemid, 1)
  if ret then
    local function callback(data)
      if data and next(data) ~= nil then
        local farmLandData = FarmLandData()
        
        farmLandData.FarmLandID = data.farm_id
        farmLandData.SeedServerID = data.seed_server_id
        farmLandData.SeedID = data.seedID
        farmLandData.SowTime = data.sow_time
        farmLandData.GrowthTime = data.GrowthTime
        farmLandData.Stage = data.stage
        farmLandData.ManureNumFlag = data.manure_num
        farmLandData.VariationFlag = data.variation_flag and 1 or 0
        farmLandData.ManureTime = data.manure_time
        farmLandData.ManuretimeStart = data.manure_time_start
        farmLandData.ManureDesc = homeItemDef.Function1_val1 or 0
        farmLandData.ManureLevel = homeItemDef.Function1_val4 or 0
        farmLandData.ManureInterval = homeItemDef.Function1_val2 or 0
        HomelandCallModuleScript("HomelandFarmModule", "updateFarmLand", farmLandData)
        ShowGameTips(GetS(41511), 3)
      end
    end
    
    GetInst("HomeLandService"):ReqFarmFertilize(seedServerId, costItemList[1].sid, itemid, 1, callback)
  end
end

function HomelandFarm_harvest(farmlandId, seedServerId)
  if not IsMyHomeMap() then
    return
  end
  
  local function callback(data, farmlandId)
    local itemList = {}
    if data.playing_bag_items and #data.playing_bag_items > 0 then
      for i = 1, #data.playing_bag_items do
        local itemData = {}
        itemData.itemID = data.playing_bag_items[i].item_id
        itemData.num = data.playing_bag_items[i].goods_num
        table.insert(itemList, itemData)
      end
    end
    if data.building_bag_items and 0 < #data.building_bag_items then
      for i = 1, #data.building_bag_items do
        local itemData = {}
        itemData.itemID = data.building_bag_items[i].id
        itemData.num = data.building_bag_items[i].num
        table.insert(itemList, itemData)
      end
    end
    GetInst("UIManager"):GetCtrl("HomeMain"):StartPlayHarvestAnim(itemList)
    for _, v in ipairs(itemList) do
      local itemdef = ItemDefCsv:get(v.itemID)
      if itemdef then
        ShowGameTipsWithoutFilter(GetS(41319, itemdef.Name, v.num))
      end
    end
    local farmLandData = FarmLandData()
    farmLandData.FarmLandID = farmlandId
    HomelandCallModuleScript("HomelandFarmModule", "updateFarmLand", farmLandData)
  end
  
  GetInst("HomeLandService"):ReqFarmHarvest(farmlandId, seedServerId, callback)
end

function HomelandFarm_requestFarmlandChangeState(farmlandId, seedServerId)
  if not IsMyHomeMap() then
    return
  end
  
  local function callback(data)
    if data and next(data) ~= nil then
      for _, def in pairs(data) do
        if def and next(def) ~= nil then
          local farmLandData = FarmLandData()
          farmLandData.FarmLandID = def.farm_id
          farmLandData.SeedServerID = def.seed_server_id
          farmLandData.SeedID = def.seedID
          farmLandData.SowTime = def.sow_time
          farmLandData.GrowthTime = def.GrowthTime
          farmLandData.Stage = def.stage
          farmLandData.ManureNumFlag = def.manure_num
          farmLandData.VariationFlag = def.variation_flag and 1 or 0
          farmLandData.ManureTime = def.manure_time
          farmLandData.ManuretimeStart = def.manure_time_start
          if def.manure_item_id then
            local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", def.manure_item_id)
            if homeItemDef then
              farmLandData.ManureDesc = homeItemDef.Function1_val1 or 0
              farmLandData.ManureLevel = homeItemDef.Function1_val4 or 0
              farmLandData.ManureInterval = homeItemDef.Function1_val2 or 0
            end
          end
          HomelandCallModuleScript("HomelandFarmModule", "updateFarmLand", farmLandData)
        end
      end
    end
  end
  
  GetInst("HomeLandService"):ReqFarmlandChangeState(farmlandId, seedServerId, callback)
end

function HomelandFarm_autoChangeFarmlandState(farmlandId, stage)
  if IsMyHomeMap() then
    return
  end
  local farmData = GetInst("HomeLandDataManager"):GetFarmData()
  if farmData and farmData.grid_list and #farmData.grid_list > 0 then
    for _, def in ipairs(farmData.grid_list) do
      if def and next(def) ~= nil and def.farm_id == farmlandId then
        local farmLandData = FarmLandData()
        farmLandData.FarmLandID = def.farm_id
        farmLandData.SeedServerID = def.seed_server_id
        farmLandData.SeedID = def.seedID
        farmLandData.SowTime = def.sow_time
        farmLandData.GrowthTime = def.GrowthTime
        farmLandData.Stage = stage
        farmLandData.ManureNumFlag = def.manure_num
        farmLandData.VariationFlag = def.variation_flag and 1 or 0
        farmLandData.ManureTime = def.manure_time
        farmLandData.IsSelfFarmlandFlag = 0
        farmLandData.ManuretimeStart = def.manure_time_start
        if def.manure_item_id then
          local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", def.manure_item_id)
          if homeItemDef then
            farmLandData.ManureDesc = homeItemDef.Function1_val1 or 0
            farmLandData.ManureLevel = homeItemDef.Function1_val4 or 0
            farmLandData.ManureInterval = homeItemDef.Function1_val2 or 0
          end
        end
        HomelandCallModuleScript("HomelandFarmModule", "updateFarmLand", farmLandData)
      end
    end
  end
end

function Homeland_ReqGetDrawNotice(gradeNum, pos, callback)
  local params = {
    act = "get_draw_notice",
    grade = gradeNum,
    pos = pos
  }
  local userdata = {callback = callback}
  GetInst("HomeLandService"):RequestHomeNetwork(params, params.act, userdata)
end

function Homeland_GetReqGetDrawNoticeIntervalList()
  return {32, 64}
end

function callHomeBlcok(id, isOpen)
  if not isOpen and id == BLOCK_PET_NEST then
    ShowGameTipsWithoutFilter(GetS(41505))
    return
  end
  if id == BLOCK_PRODUCER then
    GetInst("UIManager"):Open("HomeProducer")
    if IsMyHomeMap() then
      if CurWorld:isGameMakerMode() then
        standReportEvent("601", "MINI_MY_HOMELAND_EDIT_MAP", "ProductionStage", "click")
      elseif CurWorld:isGameMakerRunMode() then
        standReportEvent("6", "MINI_MY_HOMELAND_CONTAINER", "ProductionStage", "click")
      end
    else
      standReportEvent("602", "MINI_MY_HOMELAND_FRIEND_HOMELAND_CONTAINER", "ProductionStage", "click")
    end
  elseif id == BLOCK_PET_NEST then
    if IsMyHomeMap() then
      local count = GetInst("HomeLandDataManager"):GetPetCount()
      if count == 0 then
        ShowGameTipsWithoutFilter(GetS(41562))
      else
        if not ifNetworkStateOK() then
          ShowGameTips(GetS(146), 3)
          return
        end
        
        local function callback()
          GetInst("UIManager"):Open("PetNest", {})
        end
        
        GetInst("HomeLandService"):ReqAllPetInfo(callback)
      end
      if CurWorld:isGameMakerMode() then
        standReportEvent("601", "MINI_MY_HOMELAND_EDIT_MAP", "PetNest", "click")
      elseif CurWorld:isGameMakerRunMode() then
        standReportEvent("6", "MINI_MY_HOMELAND_CONTAINER", "PetNest", "click")
      end
    else
      local count = GetInst("HomeLandDataManager"):GetFriendPetCount()
      if count == 0 then
        ShowGameTipsWithoutFilter(GetS(42011))
      else
        GetInst("UIManager"):Open("PetNest", {isClientOpenHost = true})
      end
    end
  end
end

function callHomelandHearth(blockId, blockPosX, blockPosY, blockPosZ)
  threadpool:delay(1, function()
    GetInst("UIManager"):Open("HomelandStove", {
      blockId = blockId,
      blockPos = {
        x = blockPosX,
        y = blockPosY,
        z = blockPosZ
      }
    })
  end)
  if IsMyHomeMap() then
    if CurWorld:isGameMakerMode() then
      standReportEvent("601", "MINI_MY_HOMELAND_EDIT_MAP", "CookingBench", "click")
    elseif CurWorld:isGameMakerRunMode() then
      standReportEvent("6", "MINI_MY_HOMELAND_CONTAINER", "CookingBench", "click")
    end
  else
    standReportEvent("602", "MINI_MY_HOMELAND_FRIEND_HOMELAND_CONTAINER", "CookingBench", "click")
  end
end

function InteractBlockCloset(player)
  return true
end

function InteractBlockHonorFrame(x, y, z)
  local params = {
    posX = x,
    posY = y,
    posZ = z
  }
  GetInst("UIManager"):Open("BlockSetHonorFrame", params)
end

function OpenHomeCloset(skins, skinParts)
end

function OpenBGMusicSelect()
  GetInst("UIManager"):Open("BGMusic")
end

function OpenGravitySet()
  GetInst("UIManager"):Open("BlockSetGravity")
end

function OpenWeatherSelect(x, y, z)
  local params = {
    posX = x,
    posY = y,
    posZ = z
  }
  GetInst("UIManager"):Open("BlockSetWeather", params)
end

function UseItemByHomeLand(player, itemid, itemnum)
  if IsInHomeLandMap and IsInHomeLandMap() then
    GetInst("HomeLandService"):UseItemByNotHomeLandFunc(player, itemid, itemnum)
  end
end

function RoomProcessErrorLog(strErr)
  ShowGameTipsWithoutFilter(strErr, 3)
  Log(strErr)
end

function ShowHomeLandFirstGift()
  if true == FirstTimeCtreateOwnHomeLandMap then
    return
  end
  local isFirst = GetInst("HomeLandDataManager"):IsFirstEntryHomeLand()
  if not isFirst then
    return
  end
  if not IsInHomeLandMap() then
    return
  end
  GetInst("HomeLandDataManager"):setFirstEntry(true)
end

function Homeland_OpenUpgradeGarden()
  GetInst("UIManager"):Open("HomelandShop", {selectType = 3})
end

function Homeland_GetExpeditionDesc(itemDef)
  if not itemDef or not itemDef.Desc then
    local defaultDef = ItemDefCsv:get(11328)
    return defaultDef.Desc
  end
  if not IsInHomeLandMap or not IsInHomeLandMap() then
    return itemDef.Desc
  end
  local ret = itemDef.Desc
  local m = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemDef.ID)
  local expeditionDesc
  if m and m.Function1_ID == 20 and m.Function1_val1 and m.Function1_val2 then
    expeditionDesc = GetS(41695, tonumber(m.Function1_val1), tonumber(m.Function1_val2))
  end
  if ret and expeditionDesc then
    ret = ret .. "\n" .. expeditionDesc
  end
  return ret
end

function Homeland_GetQualityDesc(itemDef)
  local qualityText = ""
  if itemDef and IsInHomeLandMap and IsInHomeLandMap() then
    local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemDef.ID)
    if homeItemDef then
      local text = GetS(41083)
      local HomeLandConfig = GetInst("HomeLandConfig")
      local qualityColor = "#cE0DCCA"
      if homeItemDef.Quality ~= HomeLandConfig.define.QualityCfg.Normal then
        qualityColor = HomeLandConfig:GetQualityColor(homeItemDef.Quality)
      end
      local qualityName = HomeLandConfig:GetQualityName(homeItemDef.Quality)
      qualityText = "#cE0DCCA" .. text .. "#n" .. qualityColor .. qualityName .. "#n"
    end
  end
  return qualityText
end

function isClickHomeChestRange(x, y, z)
  local range = GetInst("HomeLandConfig"):GetHomeChestRangeCfg()
  if range then
    for k, v in ipairs(range) do
      if x == v.x and y == v.y and z == v.z then
        return true
      end
    end
  end
  return false
end

function GetStateByServerId(pet_server_id, petdata)
  local pet_state = 0
  local exploreData = GetInst("HomeLandDataManager"):GetExploreMapDataByServerid(pet_server_id)
  print(exploreData)
  print("PetNestView:UpdatePetState")
  local curPetData = petdata == nil and GetInst("HomeLandDataManager"):GetPetDataByServerID(pet_server_id) or petdata
  print(curPetData)
  if exploreData then
    local curTime = AccountManager:getSvrTime()
    local leftTime = exploreData.explore_time + exploreData.total_explore_time - curTime
    if leftTime <= 0 then
      pet_state = 2
    else
      pet_state = 1
    end
  elseif curPetData.pet_play_state == 2 then
    pet_state = 0
  else
    pet_state = curPetData.pet_play_state
  end
  return pet_state
end

function ShowHomeMainUI()
  if not IsInHomeLandMap() then
    return
  end
  if IsUIFrameShown("HomeMain") then
    return
  end
  HomeLandGuideTaskCall("ShowUi", true)
  GetInst("UIManager"):Open("HomeMain", {disableOperateUI = true})
end

function GetHomeLandHttpPri()
  return 4
end

function CheckAndUpdateMasterHomeMapData()
  local data = GetInst("HomeLandDataManager"):GetMasterHomeMapData()
  if data then
    return
  end
  
  local function callback(ret, transdata)
    if not ret or ret.ret ~= 0 then
      return
    end
    GetInst("HomeLandDataManager"):SetMasterHomeMapData(ret)
  end
  
  GetInst("HomeLandService"):ReqManorData("all", callback)
end

function HomeLandOnSwitchAccountSuccess()
  GetInst("HomeLandDataManager"):ResetMasterHomeMapData()
  GetInst("HomeLandDataManager"):CleanAllBackpackCacheData()
end

function CheckAndUpdateMyBackpackData()
  local backpackTypeEnum = GetInst("HomeLandDataManager").define.backpackType
  local createData = GetInst("HomeLandDataManager"):GetBackpackDataByBackpackType(backpackTypeEnum.CreateType, true)
  local playData = GetInst("HomeLandDataManager"):GetBackpackDataByBackpackType(backpackTypeEnum.PlayType, true)
  if createData and next(createData) or playData and next(playData) then
    return
  end
  GetInst("HomeLandService"):ReqAllBackpackData()
end

function RevoverHomelandCropOrAnimal(itemID, serverID, toolID, objID, farmID)
  local goodsID = ""
  if CurMainPlayer and ClientBackpack then
    local grid = CurMainPlayer:getBackPack():index2Grid(CurMainPlayer:getCurShortcut() + ClientBackpack:getShortcutStartIndex())
    goodsID = grid:getSidStr()
  end
  GetInst("HomeLandService"):ReqRecoverCropOrAnimal(itemID, serverID, toolID, goodsID, objID, farmID ~= -1 and farmID or "", function(data, tool, userdata)
    local id = 0
    if data.building_bag_items then
      for k, v in ipairs(data.building_bag_items) do
        if v.id then
          id = v.id
        end
      end
    end
    if data.playing_bag_items then
      for k, v in ipairs(data.playing_bag_items) do
        if v.item_id then
          id = v.item_id
        end
      end
    end
    if farmID < 0 then
      HomelandCallModuleScript("HomelandRanchModule", "destroyHomeLandLives", serverID, objID)
      local current_rank_info = GetInst("HomeLandDataManager"):getCurrentRankInfo()
      current_rank_info.AnimalNum = current_rank_info.AnimalNum - 1
    else
      local farmLandData = FarmLandData()
      farmLandData.FarmLandID = farmID
      farmLandData.SeedID = 0
      HomelandCallModuleScript("HomelandFarmModule", "updateFarmLand", farmLandData)
    end
    GetInst("HomeLandDataManager"):UpdatePlayBagItemPropetry(tool)
    local itemDef = ItemDefCsv:get(id)
    if itemDef then
      ShowGameTipsWithoutFilter(GetS(41507, itemDef.Name))
    end
  end)
end

function FreshHomelandMenuData()
  GetInst("MiniUIManager"):GetUI("MiniUIHomelandMenuMain"):FreshData()
end

function FreshHomelandSpecialFurnitureData()
  GetInst("MiniUIManager"):GetUI("MiniUISpecialFurnitureMain"):FreshData()
end

function FreshHomelandFarmshopSellData(uin, itemid, num)
  local ctrl = GetInst("UIManager"):GetCtrl("FarmShop")
  ctrl:FreshShopListData(uin, itemid, num)
end

function ShowMyHomeGardenWorldTip()
  if not IsMyHomeMap() then
    ShowGameTipsWithoutFilter(GetS(41435))
  end
end

function isRightRecoverTool(curScene, curToolID)
  if not IsMyHomeMap() then
    return false
  end
  local isFind, SellVal1, _, _, _ = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(curToolID, GetInst("HomeLandConfig").define.functionIdCfg.ToolRecycle)
  if isFind then
    local t = tonumber(SellVal1) or -1
    if curScene == 0 and t == 1 then
      return true
    elseif curScene == 1 and t == 2 then
      return true
    end
  end
  return false
end

function HomeLandToolUsed(id, num)
  if IsMyHomeMap() and id ~= ITEM_BLUEPRINT and 0 < id then
    GetInst("HomeLandGuideTaskManager"):CheckBuildingMapEdit()
  end
end

function HomeLand_getRanchStageCount(nState)
  if not IsMyHomeMap() then
    return 0
  end
  return HomelandCallModuleScript("HomelandRanchModule", "getRanchStageCount", nState)
end

function HomeLand_getFarmLandStageCount(nState)
  if not IsMyHomeMap() then
    return 0
  end
  return HomelandCallModuleScript("HomelandFarmModule", "getFarmLandStageCount", nState)
end

function ReqHomelandServerTableByCDN()
  local defList = GetInst("HomeLandConfig"):GetCdnDownloadHomelandDefList()
  threadpool:work(function()
    for _, defName in ipairs(defList) do
      threadpool:wait(0.5)
      ReqHomelandServerTable(defName)
    end
  end)
end

function ReqHomelandServerTable(tablename)
  local file_name_, download_ = getLuaConfigFileInfo(tablename)
  print("ReqHomelandServerTable", tablename, file_name_, download_)
  print(ns_data.cf_md5s[tablename])
  
  local function callback(data)
    RespHomelandServerTable(file_name_, data)
  end
  
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s[tablename], callback, "cdn")
end

function RespHomelandServerTable(file_name_, data)
  if not data then
    print("RespHomelandServerTable no data")
    return
  end
  print("RespHomelandServerTable", file_name_)
  local defList = GetInst("HomeLandConfig"):GetCdnDownloadHomelandDefList()
  for _, defName in ipairs(defList) do
    if string.find(file_name_, defName) then
      local callback = GetInst("HomeLandConfig"):GetCdnDownloadHomelandDefCallback(defName)
      if callback and type(callback) == "function" then
        callback(data)
      end
    end
  end
end

function RespHomelandServerTable_HomeItemDef(data)
  for i, v in pairs(data) do
    local homeitemdef = HomeItemDef()
    for key, val in pairs(v) do
      if key == "Function" then
        for sec_key, sec_val in ipairs(val) do
          local func_key = "Function" .. sec_key
          homeitemdef[func_key .. "_ID"] = sec_val.ID
          homeitemdef[func_key .. "_val1"] = sec_val.val1
          homeitemdef[func_key .. "_val2"] = sec_val.val2
          homeitemdef[func_key .. "_val3"] = sec_val.val3
          homeitemdef[func_key .. "_val4"] = sec_val.val4
        end
      else
        homeitemdef[key] = val
      end
    end
    GetInst("HomeLandDataManager"):SetHomeLandDefinition("HomeItemDef", i, homeitemdef)
  end
end

function RespHomelandServerTable_HomeCropsSeedDef(data)
  for i, v in pairs(data) do
    local homeCropsDef = HomeCropsSeedDef()
    for key, val in pairs(v) do
      if key == "HarvestItem" then
        for _, value in ipairs(val) do
          for sec_key, sec_value in pairs(value) do
            homeCropsDef[key .. sec_key] = sec_value
          end
        end
      else
        homeCropsDef[key] = val
      end
    end
    GetInst("HomeLandDataManager"):SetHomeLandDefinition("HomeCropsSeedDef", i, homeCropsDef)
  end
end

function RespHomelandServerTable_HomeAnimalDef(data)
  for i, v in pairs(data) do
    local homeAnimalDef = HomeAnimalDef()
    for key, val in pairs(v) do
      if key == "HarvestItem" then
        for index, value in ipairs(val) do
          for sec_key, sec_value in pairs(value) do
            homeAnimalDef[key .. index .. "_" .. sec_key] = sec_value
          end
        end
      elseif homeAnimalDef[key] then
        homeAnimalDef[key] = val
      end
    end
    GetInst("HomeLandDataManager"):SetHomeLandDefinition("HomeAnimalDef", i, homeAnimalDef)
  end
end

function RespHomelandServerTable_HomeTraderDef(data)
  for _, v in pairs(data) do
    local homeTraderDef = HomeTraderDef()
    for key, val in pairs(v) do
      homeTraderDef[key] = val
    end
    homeTraderDef.ItemType = homeTraderDef.Type or 0
    GetInst("HomeLandDataManager"):SetHomeLandDefinition("HomeTraderDef", v.ItemID, homeTraderDef)
  end
end

function RespHomelandServerTable_HomeBuildDef(data)
  for i, v in pairs(data) do
    local homeBuildDef = HomeBuildDef()
    for key, val in pairs(v) do
      homeBuildDef[key] = val
    end
    GetInst("HomeLandDataManager"):SetHomeLandDefinition("HomeBuildDef", i, homeBuildDef)
  end
end

function RespHomelandServerTable_HomeDrawDef(data)
  for i, v in pairs(data) do
    local homeDrawDef = HomeDrawDef()
    for key, val in pairs(v) do
      if key == "Type" then
        homeDrawDef.DType = val
      elseif key == "Grade" or key == "Seat" then
        for index, value in ipairs(val) do
          for sec_key, sec_value in pairs(value) do
            homeDrawDef[key .. index .. "_" .. sec_key] = sec_value
          end
        end
      else
        homeDrawDef[key] = val
      end
    end
    GetInst("HomeLandDataManager"):SetHomeLandDefinition("HomeDrawDef", i, homeDrawDef)
  end
end

function RespHomelandServerTable_HomeProducerDef(data)
  for i, v in pairs(data) do
    local homeproducerdef = HomeProducerDef()
    for key, val in pairs(v) do
      if key == "Material" then
        for sec_key, sec_val in ipairs(val) do
          local material_key = "Material" .. sec_key
          homeproducerdef[material_key .. "_ID"] = sec_val.ID
          homeproducerdef[material_key .. "_NUM"] = sec_val.Num
        end
      else
        homeproducerdef[key] = val
      end
    end
    GetInst("HomeLandDataManager"):SetHomeLandDefinition("HomeProducerDef", i, homeproducerdef)
  end
end

function RespHomelandServerTable_HomeItemUnlockDef(data)
  for i, v in pairs(data or {}) do
    local def = HomeItemUnlockDef()
    print("RespHomelandServerTable_HomeItemUnlockDef = ", v)
    for key, val in pairs(v) do
      def[key] = val
    end
    GetInst("HomeLandDataManager"):SetHomeLandDefinition("HomeItemUnlockDef", i, def)
  end
end

function RespHomelandServerTable_PetExploreDef(data)
  for i, v in pairs(data or {}) do
    local def = PetExploreDef()
    for key, val in pairs(v) do
      if key == "Luck" then
        for sec_key, sec_val in ipairs(val) do
          local func_key = "Luck" .. sec_key
          def[func_key .. "_Num"] = sec_val.Num
          def[func_key .. "_AwardPackID"] = sec_val.AwardPackID
        end
      elseif key == "Milepost" then
        for sec_key, sec_val in ipairs(val) do
          local func_key = "Milepost" .. sec_key
          def[func_key .. "_Distance"] = sec_val.Distance
          def[func_key .. "_AwardPackID"] = sec_val.AwardPackID
          def[func_key .. "_PowerValue"] = sec_val.PowerValue
          def[func_key .. "_SpecialEventOdds"] = sec_val.SpecialEventOdds
          def[func_key .. "_EventPackID"] = sec_val.EventPackID
        end
      else
        def[key] = val
      end
    end
    GetInst("HomeLandDataManager"):SetHomeLandDefinition("PetExploreDef", i, def)
  end
end

function RespHomelandServerTable_HomeTaskDef(data)
  for i, v in pairs(data or {}) do
    local def = HomeTaskDef()
    for key, val in pairs(v) do
      if key == "reward" then
        for sec_key, sec_val in ipairs(val) do
          local func_key = "reward" .. sec_key
          def[func_key .. "_id"] = sec_val.id
          def[func_key .. "_num"] = sec_val.num
          def[func_key .. "_type"] = sec_val.type
        end
      else
        def[key] = val
      end
    end
    GetInst("HomeLandDataManager"):SetHomeLandDefinition("HomeTaskDef", i, def)
  end
end

function HomelandFarm_manureInterval(time, id)
  print("HomelandFarm_manureInterval", time, id)
  if id == 1 then
    ShowGameTips(GetS(41500), 3)
  else
    ShowGameTips(GetS(41510, time), 3)
  end
end

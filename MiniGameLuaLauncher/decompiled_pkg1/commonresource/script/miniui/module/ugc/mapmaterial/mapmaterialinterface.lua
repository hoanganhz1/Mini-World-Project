local allMatModDescs = {}
local defaultMatModDesc, curWorldOwid, originWorldMatModDesc, curWorldMatModDesc

function MapMaterialFrame_BeginEdit(owid)
  Log("MapMaterialFrame_BeginEdit " .. owid)
  ModMgr:updateModList(false)
  curWorldOwid = owid
  if not defaultMatModDesc then
    MapMaterialFrame_OnLoad()
  end
  allMatModDescs = {}
  table.insert(allMatModDescs, defaultMatModDesc)
  for i = 0, ModMgr:getAllModCount() - 1 do
    local moddesc = ModMgr:getModDesc(i)
    if moddesc.modtype == ModType_MaterialNonFree then
      table.insert(allMatModDescs, moddesc)
    end
  end
  print("allMatModDescs = ", allMatModDescs)
  local loadmodflags = LuaInterface:band(LMF_Default, LuaInterface:bnot(LMF_ParseComponents))
  ModMgr:loadWorldMods(curWorldOwid, loadmodflags)
  originWorldMatModDesc = nil
  for i = 0, ModMgr:getMapModCount() - 1 do
    local mapmoddesc = ModMgr:getMapModDescByIndex(i)
    if mapmoddesc.modtype == ModType_MaterialNonFree then
      originWorldMatModDesc = mapmoddesc
    end
  end
  if originWorldMatModDesc then
    print("originWorldMatModDesc = ", originWorldMatModDesc.uuid)
  else
    print("originWorldMatModDesc = ", nil)
  end
  curWorldMatModDesc = originWorldMatModDesc
  GetInst("MiniUIManager"):CloseUI("MapMaterialAutoGen")
  local frameParam = {}
  frameParam.allMatModDescs = allMatModDescs
  frameParam.curWorldMatModDesc = curWorldMatModDesc
  frameParam.originWorldMatModDesc = originWorldMatModDesc
  frameParam.defaultMatModDesc = defaultMatModDesc
  frameParam.curWorldOwid = curWorldOwid
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/ugc_mapmaterial"
  })
  GetInst("MiniUIManager"):OpenUI("MapMaterialMainFrame", "miniui/miniworld/ugc_mapmaterial", "MapMaterialAutoGen", frameParam)
end

function MapMaterialFrame_EndEdit()
  Log("MapMaterialFrame_EndEdit")
  GetInst("MiniUIManager"):CloseUI("MapMaterialAutoGen")
  curWorldOwid = nil
  curWorldMatModDesc = nil
  originWorldMatModDesc = nil
  ModMgr:unLoadCurMods(false)
end

function MapMaterialFrame_OnLoad()
  defaultMatModDesc = GameModDesc()
  defaultMatModDesc.uuid = "(defaultMatMod)"
  defaultMatModDesc.name = GetS(4779)
  defaultMatModDesc.author = GetS(4780)
  if isAbroadEvn() then
    defaultMatModDesc.authorUin = 1000001000
  else
    defaultMatModDesc.authorUin = 1000
  end
  defaultMatModDesc.modetype = 1
end

function MapMaterialFrame_StartGame(worldId)
  if worldId == 0 then
    ShowGameTips(GetS(13), 3)
    return false
  end
  if worldId == ShareingMapIndex and GetClientInfo():isSharingOWorld() then
    ShowGameTips(GetS(14), 3)
    return false
  end
  local worldInfo = AccountManager:findWorldDesc(worldId)
  if not worldInfo then
    ShowGameTips(GetS(13), 3)
    return false
  end
  local checkwid = worldInfo.fromowid
  if checkwid == 0 then
    checkwid = worldInfo.worldid
  end
  local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(checkwid)
  if mapIsBreakLaw == 1 then
    ShowGameTips(GetS(10561), 3)
    return false
  elseif mapIsBreakLaw == 2 then
    ShowGameTips(GetS(3632), 3)
    return false
  end
  if worldInfo.openpushtype == 1 or worldInfo.openpushtype == 2 then
    ShowGameTips(GetS(14), 3)
    return false
  end
  if 3 <= worldInfo.openpushtype then
    ShowGameTips(GetS(15), 3)
    return false
  end
  if AccountManager:getUin() ~= worldInfo.realowneruin and GetInst("mainDataMgr"):AB_singleP2P() then
    GetInst("lobbyInterface"):CreateP2PSingleRoom(worldInfo.worldid, nil, {})
  else
    RequestEnterWorld(worldInfo.worldid, false, function(succeed)
      if succeed then
        if worldInfo then
          GetInst("lobbyDataManager"):AddLastEditTime(worldInfo.worldid, os.time())
        end
        EnterWorld_ExtraSet("", 1)
        HideLobby()
        ShowLoadingFrame()
        ns_ma.ma_play_map_set_enter({where = "single"})
      end
    end)
  end
  return true
end

function MapMaterialFrameStartGameBtn_OnClick()
  local owid = curWorldOwid
  if originWorldMatModDesc ~= curWorldMatModDesc then
    Log("applying material mod, owid=" .. curWorldOwid)
    if originWorldMatModDesc then
      ModMgr:deleteMapMaterialModByUUID(originWorldMatModDesc.uuid, curWorldOwid)
    end
    if curWorldMatModDesc then
      ModMgr:copyModFromLibraryToWorld(curWorldMatModDesc.uuid, curWorldOwid)
    end
    Log("applying succeed")
  end
  MapMaterialFrame_EndEdit()
  if isEnableNewLobby and isEnableNewLobby() then
    if GetInst("mainDataMgr"):AB_NewArchiveLobbyMain() then
      MapMaterialFrame_StartGame(owid)
    elseif GetInst("UIManager"):GetCtrl("MapDetailInfo") then
      GetInst("UIManager"):GetCtrl("MapDetailInfo"):IntroduceStarGameBtn_OnClick("material")
    end
  else
    ArchiveInfoFrameIntroduceStarGameBtn_OnClick()
  end
end

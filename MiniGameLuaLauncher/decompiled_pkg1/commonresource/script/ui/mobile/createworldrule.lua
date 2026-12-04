local NeedInit = true
local WorldTerrainType = 1
local Landforms_Max_Num = 12
local SpecialType = 0
local creatingWorldModInfo, CreateWorldRule_TerrainParam
local OnlyCreateUserDataIdx = 1
local CreateWorldRule_IsModifyTerrain = false
local CreateWorldSID = "402"
local CreateWorldDevCID = "MINI_CREATEWORLD__DEVELOPERMODE_1"
local CreateWorldDevOID = {
  Default = "-",
  ModChos = "Modechoose",
  StartGame = "Startgame",
  SetDefault = "Default"
}
local CreateWorldDevEID = {View = "view", Click = "click"}
local CreateUGCMode = false
local fromCreatorTemplate = false

local function CreateWorldRuleGetComponentCount()
  local componentCount = creatingWorldModInfo and creatingWorldModInfo.componentCount
  componentCount = componentCount or 0
  return componentCount
end

local function CreateWorldRuleGetModCount()
  local modCount = creatingWorldModInfo and creatingWorldModInfo.modCount
  modCount = modCount or 0
  return modCount
end

function CreateWorldRuleFrameAdvancedSetBtn_OnClick()
  CurNewWorldType = 4
  local nickName = ReplaceFilterString(AccountManager:getNickName())
  getglobal("WorldRuleBoxMapNameEdit"):SetDefaultText(nickName .. GetS(674))
  UpdateMapModInfo()
  local CreateWorldData = GetCreateWorldData()
  if CreateWorldData then
    OpenCreateWorldRuleFrame(CreateWorldData.onlyCreate, CreateWorldData.onlyCreateEvt, false, true)
  end
end

function CreateWorldRuleFrameUGCAdvancedSetBtn_OnClick()
  CurNewWorldType = 4
  local nickName = ReplaceFilterString(AccountManager:getNickName())
  getglobal("WorldRuleBoxMapNameEdit"):SetDefaultText(nickName .. GetS(674))
  UpdateMapModInfo()
  GetInst("UGCCommon"):UGCStandReportEvent("402", "MINI_CREATEWORLD_EXPERTCREATE", "ExpertCreateTag", "click")
  local CreateWorldData = GetCreateWorldData()
  if CreateWorldData then
    OpenCreateWorldRuleFrame(CreateWorldData.onlyCreate, CreateWorldData.onlyCreateEvt, true, true)
  end
end

local m_CreateWorldRuleTabBtnInfo = {
  normalColor = {
    186,
    210,
    210
  },
  checkedColor = {
    76,
    76,
    76
  },
  {
    nameID = 6303,
    uiName = "CreateWorldRuleFrameAdvancedSet",
    OnClick = CreateWorldRuleFrameAdvancedSetBtn_OnClick
  },
  {
    nameID = 300361,
    uiName = "CreateWorldRuleFrameUGCAdvancedSet",
    OnClick = CreateWorldRuleFrameUGCAdvancedSetBtn_OnClick
  }
}

function CreateWorldRuleTabBtnTemplate_OnClick(id)
  if id then
  else
    id = this:GetClientID()
  end
  print("CreateWorldRuleTabBtnTemplate_OnClick, id = ", id)
  TemplateTabBtn2_SetState(m_CreateWorldRuleTabBtnInfo, id)
  if id == 0 then
    return
  end
  if m_CreateWorldRuleTabBtnInfo[id] and m_CreateWorldRuleTabBtnInfo[id].OnClick then
    m_CreateWorldRuleTabBtnInfo[id].OnClick()
  end
end

function IsOneChooseLandforms()
  local num = 0
  for i = 1, Landforms_Max_Num do
    local tick = getglobal("WorldRuleBoxLandforms" .. i .. "Tick")
    if tick:IsShown() then
      num = num + 1
    end
  end
  if 1 < num then
    return false
  else
    return true
  end
end

function OpenCreateWorldRuleFrame(onlyCreate, onlyCreateEvt, isUGCMode, isFromCreatorTemplate)
  CloseCreateWorldRuleFrame()
  local createFrame = getglobal("CreateWorldRuleFrame")
  if onlyCreate then
    createFrame:SetClientUserData(OnlyCreateUserDataIdx, 1)
    if "string" == type(onlyCreateEvt) and onlyCreateEvt ~= "" then
      createFrame:SetClientString(onlyCreateEvt)
    end
  end
  CreateUGCMode = isUGCMode
  fromCreatorTemplate = isFromCreatorTemplate
  createFrame:Show()
  ResetFromCreateWorldTemplete()
end

function CloseCreateWorldRuleFrame()
  local createFrame = getglobal("CreateWorldRuleFrame")
  createFrame:SetClientUserData(OnlyCreateUserDataIdx, 0)
  createFrame:SetClientString("")
  createFrame:Hide()
  if getglobal("CreateWorldRuleFrameBgMask") then
    getglobal("CreateWorldRuleFrameBgMask"):Hide()
  end
  if getglobal("CreateWorldRuleFrameClickIntercept") then
    getglobal("CreateWorldRuleFrameClickIntercept"):Hide()
  end
  GetInst("UIManager"):Close("createWorldTemplete")
  GetInst("UIManager"):Close("createWorldTempDetail")
end

function WorldRuleCheckBtnTemplate_OnClick()
  local btnName = this:GetName()
  local tick = getglobal(this:GetName() .. "Tick")
  if string.find(btnName, "Landforms") then
    local optional = this:GetClientUserData(0)
    if optional == 1 then
      ShowGameTips(GetS(698), 3)
      return
    elseif IsOneChooseLandforms() and tick:IsShown() then
      ShowGameTips(GetS(740), 3)
      return
    end
  elseif string.find(btnName, "FlatTerrain") then
    local id = this:GetClientID()
    Log("FlatTerrain: id = " .. id)
    CreateWorldRule_FlatTerrainCheckBtnState(id)
    return
  elseif string.find(btnName, "Monster") then
    local id = this:GetClientID()
    if tick:IsShown() then
      SetMonsterStatus(id, false)
    else
      SetMonsterStatus(id, true)
    end
  end
  if tick:IsShown() then
    tick:Hide()
  else
    tick:Show()
  end
  SetTempleteTerrainData()
end

function CreateWorldRuleFrameResetBtn_OnClick()
  standReportEvent(CreateWorldSID, CreateWorldDevCID, CreateWorldDevOID.SetDefault, CreateWorldDevEID.Click)
  SetDefaultRule()
end

function WorldRuleBoxMapSizeLongEdit_OnFocusLost()
  local edit = getglobal("WorldRuleBoxMapSizeLongEdit")
  local text = edit:GetText()
  if text ~= "" then
    local num = tonumber(text)
    if not num then
      ShowGameTips(GetS(699), 3)
      edit:Clear()
    elseif num == 0 then
      edit:Clear()
    end
  end
  SetTempleteTerrainData()
end

function WorldRuleBoxMapSizeWidthEdit_OnFocusLost()
  local edit = getglobal("WorldRuleBoxMapSizeWidthEdit")
  local text = edit:GetText()
  if text ~= "" then
    local num = tonumber(text)
    if not num then
      ShowGameTips(GetS(699), 3)
      edit:Clear()
    elseif num == 0 then
      edit:Clear()
    end
  end
  SetTempleteTerrainData()
end

function WorldRuleBoxTerrain1_OnClick()
  if WorldTerrainType ~= 1 then
    SetWorldTerrain(1, 1)
    standReportEvent(CreateWorldSID, CreateWorldDevCID, CreateWorldDevOID.ModChos, CreateWorldDevEID.Click)
  end
end

function WorldRuleBoxTerrain2_OnClick()
  if true then
    repeat
      do break end -- pseudo-goto
      getglobal("ChooseFlatTypeFrame"):Show()
    until true
  else
    SetWorldTerrain(0, 2)
    standReportEvent(CreateWorldSID, CreateWorldDevCID, CreateWorldDevOID.ModChos, CreateWorldDevEID.Click)
  end
end

function WorldRuleBoxTerrain3_OnClick()
  if WorldTerrainType ~= 4 then
    SetWorldTerrain(4, 3)
    standReportEvent(CreateWorldSID, CreateWorldDevCID, CreateWorldDevOID.ModChos, CreateWorldDevEID.Click)
  end
end

function WorldRuleBoxTerrain4_OnClick()
  if WorldTerrainType ~= 5 then
    SetWorldTerrain(5, 4)
    standReportEvent(CreateWorldSID, CreateWorldDevCID, CreateWorldDevOID.ModChos, CreateWorldDevEID.Click)
  end
end

function CreateWorldRuleFrameNameEdit_OnFocusLost()
  local nameEdit = getglobal("WorldRuleBoxMapNameEdit")
  if nameEdit:GetText() ~= "" and nameEdit:GetText() ~= nameEdit:GetDefaultText() then
    StatisticsTools:gameEvent("ModifyWorldName")
  end
  SetTempleteTerrainData()
end

function CreateWorldRuleFrameNameEdit_OnEnterPressed()
  CreateWorldRuleFrameCreateBtn_OnClick()
end

function CreateWorldRuleFrameNameEdit_OnClick()
  if FunctionLimitCtrl:IsNormalBtnClick(FunctionType.RSET_MAPNAME) then
  else
    this:enableEdit(false)
    return
  end
end

local t_LandformsBit = {
  BIOME_PLAINS,
  BIOME_DESERT,
  BIOME_FOREST,
  BIOME_SWAMPLAND,
  BIOME_OCEAN,
  BIOME_EXTREMEHILLS,
  BIOME_TAIGA,
  BIOME_JUNGLE,
  BIOME_BASIN,
  BIOME_RAINFOREST,
  BIOME_AIR_PLAINS,
  BIOME_ICE_PLAINS
}

function GetWorldRuleLandformsBit()
  local landformsBit = 0
  for i = 1, Landforms_Max_Num do
    local tick = getglobal("WorldRuleBoxLandforms" .. i .. "Tick")
    if not tick:IsShown() then
      landformsBit = landformsBit + 2 ^ t_LandformsBit[i]
    end
  end
  return landformsBit
end

local isHomeGardonCustomize = false

function HomeLandTerrianBtn_Layout()
  if LuaInterface and LuaInterface:isdebug() and isHomeGardonCustomize then
    getglobal("WorldRuleBoxTerrain5"):Show()
    getglobal("WorldRuleBoxTerrain5Name"):SetText("\229\174\182\229\155\173\229\174\154\229\136\182\229\156\176\229\155\190")
  end
end

function createHomeGardenWorld()
  local worldName = getglobal("WorldRuleBoxMapNameEdit"):GetText()
  if CheckFilterString(worldName) then
    return
  end
  if worldName == "" then
    if 2 == SpecialType then
      worldName = "\229\174\182\229\155\173\229\174\154\229\136\182\229\156\176\229\155\190"
    else
      worldName = "\230\136\145\231\154\132\229\174\182\229\155\173"
    end
  end
  local landformsBit = GetWorldRuleLandformsBit()
  local monBit = 0
  if not getglobal("WorldRuleBoxMonster1Tick"):IsShown() then
    monBit = monBit + 2
  end
  if not getglobal("WorldRuleBoxMonster2Tick"):IsShown() then
    monBit = monBit + 1
  end
  local modUUids = GetSelectedModTable()
  Log("CreateWorldRuleFrameCreateBtn_OnClick")
  Log("modUUids = ")
  for i = 1, #modUUids do
    local uuid = modUUids[i]
    ModMgr:markForAddMod(uuid)
  end
  local seedEditUI = "WorldRuleBoxTerrainRandomTerrainParamFrameSeedEditFrameEdit"
  local seedEditObj = getglobal(seedEditUI)
  local mapSeed = ""
  WorldTerrainType = 13
  local m_WorldTerrainType = WorldTerrainType
  if AccountManager:requestCreateWorld(4, worldName, m_WorldTerrainType, mapSeed, AccountManager:getRoleModel(), 9, 11, landformsBit, monBit, false, SpecialType) then
    if not AccountManager:getNoviceGuideState("createworld") then
      AccountManager:setNoviceGuideState("createworld", true)
    end
    CloseCreateWorldFrame()
    CloseCreateWorldRuleFrame()
    ShowLoadingFrame()
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc and (wdesc.worldtype == 4 or wdesc.worldtype == 5) then
      local code = AccountManager:dev_developer_info(AccountManager:getUin())
      if code == ErrorCode.OK then
        AccountManager:syncWorldDesc(wdesc.worldid, 2)
      end
    end
  end
end

function WorldRuleBoxTerrain5_OnClick()
  SpecialType = 6
  createHomeGardenWorld()
end

function CreateWorldUGCSelectBtnTemplate_OnClick()
end

function CreateWorldRuleFrameCreateBtn_OnClick(noClick, callback)
  if isAbroadEvn() then
    local eventTb = {}
    eventTb.standby1 = "114"
    standReportEvent(CreateWorldSID, CreateWorldDevCID, CreateWorldDevOID.StartGame, CreateWorldDevEID.Click, eventTb)
  end
  if CreateUGCMode then
    CreateWorldRuleFrameCreateNewUGCBtn_OnClick(noClick)
    return
  end
  
  local function enterGameCb()
    if not CreateWorldRule_TerrainParam.onlyCreate then
      local teamupSer = GetInst("TeamupService")
      if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
        ShowGameTips(GetS(26045))
        return
      end
    end
    if not noClick then
      standReportEvent(CreateWorldSID, CreateWorldDevCID, CreateWorldDevOID.StartGame, CreateWorldDevEID.Click)
      if IsShowFguiStartMain() then
        standReportEvent("15", "XSELECT_GAME", "XCWOpengame", "click", {standby1 = "2"})
      end
    end
    standReportGameOpenParam = {
      sceneid = CreateWorldSID,
      cardid = CreateWorldDevCID,
      compid = CreateWorldDevOID.StartGame,
      standby1 = "114"
    }
    if GetInst("ReportGameDataManager") then
      GetInst("ReportGameDataManager"):NewGameLoadParam(CreateWorldSID, CreateWorldDevCID, CreateWorldDevOID.StartGame)
      GetInst("ReportGameDataManager"):SetGameMapOwn(GetInst("ReportGameDataManager"):GetGameMapOwnDefine().myMap)
      GetInst("ReportGameDataManager"):SetGameNetType(GetInst("ReportGameDataManager"):GetGameNetTypeDefine().singleMode)
      GetInst("ReportGameDataManager"):SetGameMapMode(GetInst("ReportGameDataManager"):GetDefineGameModeType().developEdit)
    end
    if setReportParamsCache then
      setReportParamsCache("402", "MINI_CREATEWORLD__DEVELOPERMODE_1", "Startgame", g_stat_game_src.archive_edit_to_single)
    end
    local worldName = getglobal("WorldRuleBoxMapNameEdit"):GetText()
    if CheckFilterString(worldName) then
      return
    end
    if worldName == "" then
      worldName = getglobal("WorldRuleBoxMapNameEdit"):GetDefaultText()
    end
    local long = getglobal("WorldRuleBoxMapSizeLongEdit"):GetText()
    if long == "" then
      long = 0
    end
    local width = getglobal("WorldRuleBoxMapSizeWidthEdit"):GetText()
    if width == "" then
      width = 0
    end
    local landformsBit = GetWorldRuleLandformsBit()
    local monBit = 0
    if not getglobal("WorldRuleBoxMonster1Tick"):IsShown() then
      monBit = monBit + 2
    end
    if not getglobal("WorldRuleBoxMonster2Tick"):IsShown() then
      monBit = monBit + 1
    end
    local modUUids = GetSelectedModTable()
    Log("CreateWorldRuleFrameCreateBtn_OnClick")
    Log("modUUids = ")
    for i = 1, #modUUids do
      local uuid = modUUids[i]
      ModMgr:markForAddMod(uuid)
    end
    local seedEditUI = "WorldRuleBoxTerrainRandomTerrainParamFrameSeedEditFrameEdit"
    local seedEditObj = getglobal(seedEditUI)
    local mapSeed = ""
    if WorldTerrainType == 1 then
      if CreateWorldRule_TerrainParam.IsUseRandomTerrainSeed then
        mapSeed = seedEditObj:GetText() or ""
        seedEditObj:Clear()
      end
    else
      seedEditObj:Clear()
    end
    local m_WorldTerrainType = WorldTerrainType
    if WorldTerrainType == 5 then
      m_WorldTerrainType = 1
    end
    GetInst("MiniUIManager"):CloseUI("GameTemplatePanelAutoGen")
    GetInst("MiniUIManager"):CloseUI("CreatorTemplateAutoGen")
    local cInterface = GetInst("CreationCenterInterface")
    if cInterface and cInterface.EnterGameCloseCreationCenterFrames then
      cInterface:EnterGameCloseCreationCenterFrames()
    end
    if CreateWorldRule_TerrainParam.onlyCreate then
      local worldid = AccountManager:requestCreateWorldNotEnter(4, worldName, m_WorldTerrainType, mapSeed, AccountManager:getRoleModel(), long, width, landformsBit, monBit, false, SpecialType, 0)
      if worldid and 0 < worldid then
        CloseCreateWorldFrame()
        CloseCreateWorldRuleFrame()
        local wdesc = AccountManager:findWorldDesc(worldid)
        if wdesc and (wdesc.worldtype == 4 or wdesc.worldtype == 5) then
          local code = AccountManager:dev_developer_info(AccountManager:getUin())
          if code == ErrorCode.OK then
            AccountManager:syncWorldDesc(wdesc.worldid, 2)
          end
        end
        if CreateWorldRule_TerrainParam.onlyCreateEvt then
          LuaGameEventTb.event(CreateWorldRule_TerrainParam.onlyCreateEvt, {worldid = worldid})
        end
      end
    elseif AccountManager:requestCreateWorld(4, worldName, m_WorldTerrainType, mapSeed, AccountManager:getRoleModel(), long, width, landformsBit, monBit, false, SpecialType, 0) then
      if not AccountManager:getNoviceGuideState("createworld") then
        AccountManager:setNoviceGuideState("createworld", true)
      end
      StatisticsWorldCreationEvent(4)
      CloseCreateWorldFrame()
      CloseCreateWorldRuleFrame()
      ShowLoadingFrame()
      local wdesc = AccountManager:getCurWorldDesc()
      if wdesc and (wdesc.worldtype == 4 or wdesc.worldtype == 5) then
        local code = AccountManager:dev_developer_info(AccountManager:getUin())
        if code == ErrorCode.OK then
          AccountManager:syncWorldDesc(wdesc.worldid, 2)
        end
        if SetCurEnteredParams then
          SetCurEnteredParams(wdesc.worldid, "startgame_page", "newworld_pop", "play")
        end
      end
      if callback then
        callback(true)
      end
    elseif callback then
      callback(false)
    end
    local param = {}
    if WorldTerrainType == 10 or WorldTerrainType == 11 or WorldTerrainType == 0 or WorldTerrainType == 12 then
      param.terrainType = WorldTerrainType
      param.terrainModeType = 0
    else
      param.terrainType = 0
      param.terrainModeType = WorldTerrainType
    end
    param.haveComponent = 0 < CreateWorldRuleGetComponentCount() and 1 or 0
    param.haveMod = 0 < CreateWorldRuleGetModCount() and 1 or 0
    param.haveSet = 0
    param.haveCode = CreateWorldRule_TerrainParam.IsUseRandomTerrainSeed and 1 or 0
    param.haveModify = CreateWorldRuleSetIsModifyTerrain and 1 or 0
    CreateWorldStatistics(param)
    if isAbroadEvn() then
      GetInst("MiniUIManager"):CloseUI("MapArchiveListAutoGen")
    end
  end
  
  MinieduRemind_OnStartClick(enterGameCb)
end

function CreateWorldRuleFrameCreateNewUGCBtn_OnClick(noClick, CreateCallback)
  local function enterGameCb()
    if not CreateWorldRule_TerrainParam.onlyCreate then
      local teamupSer = GetInst("TeamupService")
      
      if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
        ShowGameTips(GetS(26045))
        return
      end
    end
    if not noClick then
      standReportEvent(CreateWorldSID, CreateWorldDevCID, CreateWorldDevOID.StartGame, CreateWorldDevEID.Click)
      if IsShowFguiStartMain() then
        standReportEvent("15", "XSELECT_GAME", "XCWOpengame", "click", {standby1 = "2"})
      end
    end
    standReportGameOpenParam = {
      sceneid = CreateWorldSID,
      cardid = CreateWorldDevCID,
      compid = CreateWorldDevOID.StartGame,
      standby1 = "114"
    }
    local worldName = getglobal("WorldRuleBoxMapNameEdit"):GetText()
    if worldName == "" then
      worldName = getglobal("WorldRuleBoxMapNameEdit"):GetDefaultText()
    end
    if CheckFilterString(worldName, true) then
      return
    end
    local long = getglobal("WorldRuleBoxMapSizeLongEdit"):GetText()
    if long == "" then
      long = 0
    end
    local width = getglobal("WorldRuleBoxMapSizeWidthEdit"):GetText()
    if width == "" then
      width = 0
    end
    local landformsBit = GetWorldRuleLandformsBit()
    if CreateCallback then
      landformsBit = 0
    end
    local monBit = 0
    if not GetMonsterStatus(1) then
      monBit = monBit + 2
    end
    if not GetMonsterStatus(2) then
      monBit = monBit + 1
    end
    local modUUids = GetSelectedModTable()
    for i = 1, #modUUids do
      local uuid = modUUids[i]
      ModMgr:markForAddMod(uuid)
    end
    local seedEditUI = "WorldRuleBoxTerrainRandomTerrainParamFrameSeedEditFrameEdit"
    local seedEditObj = getglobal(seedEditUI)
    local mapSeed = ""
    if WorldTerrainType == 1 then
      if CreateWorldRule_TerrainParam.IsUseRandomTerrainSeed then
        mapSeed = seedEditObj:GetText() or ""
        seedEditObj:Clear()
      end
    else
      seedEditObj:Clear()
    end
    local m_WorldTerrainType = WorldTerrainType
    if WorldTerrainType == 5 then
      m_WorldTerrainType = 1
    end
    GetInst("MiniUIManager"):CloseUI("GameTemplatePanelAutoGen")
    GetInst("MiniUIManager"):CloseUI("CreatorTemplateAutoGen")
    local cInterface = GetInst("CreationCenterInterface")
    if cInterface and cInterface.EnterGameCloseCreationCenterFrames then
      cInterface:EnterGameCloseCreationCenterFrames()
    end
    if CreateWorldRule_TerrainParam.onlyCreate then
      local worldid = AccountManager:requestCreateWorldNotEnter(4, worldName, m_WorldTerrainType, mapSeed, AccountManager:getRoleModel(), long, width, landformsBit, monBit, false, SpecialType, 1)
      if worldid and 0 < worldid then
        CloseCreateWorldFrame()
        CloseCreateWorldRuleFrame()
        local wdesc = AccountManager:findWorldDesc(worldid)
        if wdesc and (wdesc.worldtype == 4 or wdesc.worldtype == 5) then
          local code = AccountManager:dev_developer_info(AccountManager:getUin())
          if code == ErrorCode.OK then
            AccountManager:syncWorldDesc(wdesc.worldid, 2)
          end
        end
        if CreateWorldRule_TerrainParam.onlyCreateEvt then
          LuaGameEventTb.event(CreateWorldRule_TerrainParam.onlyCreateEvt, {worldid = worldid})
        end
        if CreateCallback then
          CreateCallback(worldid)
        end
      end
    elseif AccountManager:requestCreateWorld(4, worldName, m_WorldTerrainType, mapSeed, AccountManager:getRoleModel(), long, width, landformsBit, monBit, false, SpecialType, 1) then
      if not AccountManager:getNoviceGuideState("createworld") then
        AccountManager:setNoviceGuideState("createworld", true)
      end
      StatisticsWorldCreationEvent(4)
      CloseCreateWorldFrame()
      CloseCreateWorldRuleFrame()
      ShowLoadingFrame()
      local wdesc = AccountManager:getCurWorldDesc()
      if wdesc then
        if type(UGCToolModeUpdateLoadingTexture) == "function" then
          UGCToolModeUpdateLoadingTexture(wdesc)
        end
        if wdesc.worldtype == 4 or wdesc.worldtype == 5 then
          local code = AccountManager:dev_developer_info(AccountManager:getUin())
          if code == ErrorCode.OK then
            AccountManager:syncWorldDesc(wdesc.worldid, 2)
          end
        end
        if CreateCallback then
          CreateCallback(wdesc.worldid)
        end
      end
    end
    local param = {}
    if WorldTerrainType == 10 or WorldTerrainType == 11 or WorldTerrainType == 0 or WorldTerrainType == 12 then
      param.terrainType = WorldTerrainType
      param.terrainModeType = 0
    else
      param.terrainType = 0
      param.terrainModeType = WorldTerrainType
    end
    param.haveComponent = 0 < CreateWorldRuleGetComponentCount() and 1 or 0
    param.haveMod = 0 < CreateWorldRuleGetModCount() and 1 or 0
    param.haveSet = 0
    param.haveCode = CreateWorldRule_TerrainParam.IsUseRandomTerrainSeed and 1 or 0
    param.haveModify = CreateWorldRuleSetIsModifyTerrain and 1 or 0
    CreateWorldStatistics(param)
  end
  
  MinieduRemind_OnStartClick(enterGameCb)
  if not CreateCallback then
    GetInst("UGCCommon"):UGCStandReportEvent("402", "MINI_CREATEWORLD_EXPERTCREATE", "ExpertCreate", "click")
  end
end

function CreateWorldRuleSetIsModifyTerrain(isModifyTerrain)
  CreateWorldRule_IsModifyTerrain = isModifyTerrain
end

local changeSpeed = 4
local changeOffset = changeSpeed
local curOffset = 0

function CreateWorldRuleFrameGuideArrow_OnUpdate()
  local arrow = getglobal("CreateWorldRuleFrameGuideArrow")
  curOffset = curOffset + changeOffset
  if 20 < curOffset then
    curOffset = 15
    changeOffset = -changeSpeed
  elseif curOffset <= 0 then
    curOffset = 0
    changeOffset = changeSpeed * 0.5
  end
  arrow:SetPoint("bottomright", "WorldRuleBox", "bottomright", 0, -(curOffset + 2))
  if getglobal("WorldRuleBox"):getCurOffsetY() < -190 then
    getglobal("CreateWorldRuleFrameGuideArrow"):Hide()
    AccountManager:setNoviceGuideState("guidechoosemod", true)
  end
end

function CreateWorldRuleFrameCloseBtn_OnClick()
  local CreateWorldData = GetCreateWorldData()
  if CreateWorldData.UgcEnterRule then
    GetInst("UIManager"):GetCtrl("createWorldTemplete"):leaveWorldRule()
    return
  elseif CreateWorldData.UgcEnterOldRule then
    CreateWorldData.UgcEnterOldRule = false
    CreateWorldFrameUGCAdvancedSetBtn_OnClick()
    return
  end
  CloseCreateWorldRuleFrame()
  CloseCreateWorldFrame()
  JsBridge:PopFunction()
  SandboxLua.eventDispatcher:Emit(nil, "MiniBase_LeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 0))
  if GetInst("MiniUIManager"):GetUI("GameTemplatePanelAutoGen") then
    return
  end
  if (not CreateWorldRule_TerrainParam or not CreateWorldRule_TerrainParam.onlyCreate) and g_lobbyShowParam then
    EnterMainMenuInfo.EnterWorldId = nil
    EnterMainMenuInfo.MainFilter = nil
    EnterMainMenuInfo.SubFilter = nil
    EnterMainMenuInfo.NotRefreshSetting = nil
    EnterMainMenuInfo.MaterialOpen = nil
    EnterMainMenuInfo.MapDetailOpen = nil
    ShowLobby({
      notRefresh = true,
      selectOwid = g_lobbyShowParam.EnterWorldId,
      mapDetailOpen = g_lobbyShowParam.MapDetailOpen
    })
  end
end

function CreateWorldRuleFrameUGCCloseBtn_OnClick()
  getglobal("CreateWorldRuleFrameUGCModeSelectFrame"):Hide()
end

local t_LandformsSetSid = {
  687,
  688,
  689,
  730,
  691,
  692,
  693,
  694,
  1243,
  2075,
  86005,
  690
}
local t_MosterSetSid = {696, 697}
local t_TerrainStringSid = {
  682,
  683,
  684,
  4544
}

function CreateWorldRuleFrame_OnLoad()
  local rows = math.ceil(Landforms_Max_Num / 4)
  for i = 1, rows do
    for j = 1, 4 do
      local index = (i - 1) * 4 + j
      if index <= Landforms_Max_Num then
        local landforms = getglobal("WorldRuleBoxLandforms" .. index)
        local name = getglobal("WorldRuleBoxLandforms" .. index .. "Name")
        landforms:SetPoint("topleft", "WorldRuleBoxLandforms", "topleft", (j - 1) * 200 + 125, (i - 1) * 41 + 13)
        name:SetText(GetS(t_LandformsSetSid[index]))
      end
    end
  end
  for i = 1, 2 do
    local moster = getglobal("WorldRuleBoxMonster" .. i)
    local name = getglobal("WorldRuleBoxMonster" .. i .. "Name")
    moster:SetPoint("topleft", "WorldRuleBoxMonster", "topleft", (i - 1) * 200 + 125, 13)
    name:SetText(GetS(t_MosterSetSid[i]))
  end
  for i = 1, #t_TerrainStringSid do
    local name = getglobal("WorldRuleBoxTerrain" .. i .. "Name")
    name:SetText(GetS(t_TerrainStringSid[i]))
  end
  getglobal("CreateWorldRuleFrameGuideArrow"):setUpdateTime(0.05)
  if GetClientInfo():GetAppId() ~= 999 then
    getglobal("WorldRuleBoxAdvancedPhysics"):Hide()
    getglobal("WorldRuleBoxPlane"):SetHeight(852)
  end
end

function CreateWorldRuleFrame_OnShow()
  CreateWorldRule_IsModifyTerrain = false
  getglobal("WorldRuleBox"):resetOffsetPos()
  local createFrame = getglobal("CreateWorldRuleFrame")
  CreateWorldRuleFrameTerrainReset(createFrame:GetClientUserData(OnlyCreateUserDataIdx) == 1, createFrame:GetClientString())
  createFrame:SetClientUserData(OnlyCreateUserDataIdx, 0)
  createFrame:SetClientString("")
  local createBtnTxt = getglobal("CreateWorldRuleFrameCreateBtnText")
  if createBtnTxt then
    if CreateUGCMode then
      createBtnTxt:SetText(GetS(300361))
    else
      createBtnTxt:SetText(GetS(1000708))
    end
  end
  local CreateWorldFrameAdvancedSetBtn = getglobal("CreateWorldRuleFrameAdvancedSet")
  local CreateWorldFrameUGCAdvancedSetBtn = getglobal("CreateWorldRuleFrameUGCAdvancedSet")
  if fromCreatorTemplate then
    getglobal("CreateWorldRuleFrameBgMask"):Show()
    getglobal("CreateWorldRuleFrameClickIntercept"):Show()
    if CreateWorldFrameAdvancedSetBtn and CreateWorldFrameUGCAdvancedSetBtn then
      CreateWorldFrameAdvancedSetBtn:Show()
      CreateWorldFrameUGCAdvancedSetBtn:Show()
      local id = CreateUGCMode and 2 or 1
      TemplateTabBtn2_SetState(m_CreateWorldRuleTabBtnInfo, id)
      if ns_version and ns_version.showUGCSelector and check_apiid_ver_conditions(ns_version.showUGCSelector, false) then
        getglobal("CreateWorldFrameUGCAdvancedSet"):Show()
      else
        getglobal("CreateWorldFrameUGCAdvancedSet"):Hide()
      end
    end
  else
    getglobal("CreateWorldRuleFrameBgMask"):Hide()
    getglobal("CreateWorldRuleFrameClickIntercept"):Hide()
    if CreateWorldFrameAdvancedSetBtn and CreateWorldFrameUGCAdvancedSetBtn then
      CreateWorldFrameAdvancedSetBtn:Hide()
      CreateWorldFrameUGCAdvancedSetBtn:Hide()
    end
  end
  getglobal("CreateWorldRuleFrameTitleName"):SetText(GetS(1000708))
  SetDefaultRule()
  getglobal("WorldRuleBoxTerrain2Tips"):Hide()
  local nickName = ReplaceFilterString(AccountManager:getNickName())
  getglobal("WorldRuleBoxMapNameEdit"):SetDefaultText(nickName .. GetS(755))
  UpdateMapModInfo()
  if IsShowRegulationsTips then
    getglobal("RegulationsTipsFrame"):Show()
    IsShowRegulationsTips = false
  end
  HomeLandTerrianBtn_Layout()
  standReportEvent(CreateWorldSID, CreateWorldDevCID, CreateWorldDevOID.Default, CreateWorldDevEID.View)
  standReportEvent(CreateWorldSID, CreateWorldDevCID, CreateWorldDevOID.StartGame, CreateWorldDevEID.View)
  standReportEvent(CreateWorldSID, CreateWorldDevCID, CreateWorldDevOID.SetDefault, CreateWorldDevEID.View)
  if MiniBaseManager and MiniBaseManager:isMiniBaseGame() then
    getglobal("CreateWorldRuleFrameTitleName"):SetText(GetS(6303))
  end
  SandboxLua.eventDispatcher:Emit(nil, "MiniBase_NewDeveloperGame", MNSandbox.SandboxContext():SetData_Number("code", 0))
end

function CreateWorldRuleFrame_OnHide()
  local tips = getglobal("RegulationsTipsFrame")
  if tips:IsShown() then
    tips:Hide()
  end
end

function SetWorldTerrain(type, index)
  getglobal("WorldRuleBoxTerrain2Tips"):Hide()
  WorldTerrainType = type
  for i = 1, 4 do
    local name = getglobal("WorldRuleBoxTerrain" .. i .. "Name")
    local check = getglobal("WorldRuleBoxTerrain" .. i .. "Check")
    if i == index then
      check:Show()
    else
      check:Hide()
    end
  end
  SetLandformsOptional(type)
  CreateWorldRule_UpdateTerrainSet(index)
end

function ResetCreateWorldMods()
  Log("ResetCreateWorldMods")
  creatingWorldModInfo = nil
  if creatingWorldModInfo == nil then
    Log("requestCreateMod...")
    if ModEditorMgr:requestCreateTempMapMod() == true then
      creatingWorldModInfo = {}
      local uuid = ModEditorMgr:getCurrentEditModUuid()
      creatingWorldModInfo.defaultMapModUuid = uuid
      creatingWorldModInfo.componentCount = 0
      creatingWorldModInfo.modCount = 0
      Log("uuid = " .. uuid)
      ClearSelectedMods()
      table.insert(MapLoadedMods, uuid)
    end
  end
end

function CreateWorldChooseModBtn_OnClick()
  FrameStack.reset()
  local args = {
    editmode = 3,
    uuid = creatingWorldModInfo and creatingWorldModInfo.defaultMapModUuid
  }
  getglobal("MyModsEditorFrame"):SetFrameLevel(2260)
  args.isnew = true
  args.enterType = 3
  args.frameLevel = 2260
  args.callback = OnEditNewMapModFinished
  ModsLib_Open(args)
end

function OnEditNewMapModFinished(leavingframe, userdata)
  Log("OnEditNewMapModFinished")
  if creatingWorldModInfo and leavingframe then
    local duration = 0.3
    local interval = 0.15
    if creatingWorldModInfo.componentCount ~= leavingframe.componentCount then
      creatingWorldModInfo.componentCount = leavingframe.componentCount
      AnimMgr:playBlink("WorldRuleBoxModDesc1", duration, interval)
    end
    if creatingWorldModInfo.modCount ~= leavingframe.modCount then
      creatingWorldModInfo.modCount = leavingframe.modCount
      AnimMgr:playBlink("WorldRuleBoxModDesc2", duration, interval)
    end
  end
  UpdateMapModInfo()
  getglobal("MyModsEditorFrame"):SetFrameLevel(2200)
end

function UpdateMapModInfo()
  if creatingWorldModInfo then
    getglobal("WorldRuleBoxModDesc1"):SetText(GetS(4099, creatingWorldModInfo.componentCount))
    getglobal("WorldRuleBoxModDesc2"):SetText(GetS(4100, creatingWorldModInfo.modCount))
  else
    getglobal("WorldRuleBoxModDesc1"):SetText(GetS(4099, 0))
    getglobal("WorldRuleBoxModDesc2"):SetText(GetS(4100, 0))
  end
end

function IsLandformsOptional(type, index)
  if type == 1 then
    return true
  elseif type == 0 then
    return false
  elseif type == 4 then
    if index == 3 then
      return true
    else
      return false
    end
  elseif type == 5 then
    Log("LLDO: Custom!")
    return true
  end
end

function SetLandformsOptional(type)
  for i = 1, Landforms_Max_Num do
    local landforms = getglobal("WorldRuleBoxLandforms" .. i)
    local tick = getglobal("WorldRuleBoxLandforms" .. i .. "Tick")
    if IsLandformsOptional(type, i) then
      landforms:SetClientUserData(0, 0)
      tick:Show()
    else
      landforms:SetClientUserData(0, 1)
      tick:Hide()
    end
  end
end

function SetDefaultRule()
  getglobal("WorldRuleBoxMapSizeLongEdit"):Clear()
  getglobal("WorldRuleBoxMapSizeWidthEdit"):Clear()
  if isAbroadEvn() then
    SetWorldTerrain(1, 1)
    for i = 1, Landforms_Max_Num do
      local tick = getglobal("WorldRuleBoxLandforms" .. i .. "Tick")
      if not tick:IsShown() then
        tick:Show()
      end
    end
  else
    SetWorldTerrain(0, 2)
  end
  for i = 1, 2 do
    local tick = getglobal("WorldRuleBoxMonster" .. i .. "Tick")
    if not tick:IsShown() then
      tick:Show()
    end
    SetMonsterStatus(i, true)
  end
end

function CJSJRule_TerrainBtnLayout()
  getglobal("WorldRuleBoxTerrain2DownIcon"):Show()
end

m_bCJSJRuleTerrain2_IsDropFrameShown = false

function CJSJRule_IsShowTerrainDropFrame(bIsSelectFlat)
  Log("CJSJRule_IsShowTerrainDropFrame:")
  local dropFrame = getglobal("WorldRuleBoxTerrain2DropFrame")
  local downIcon = getglobal("WorldRuleBoxTerrain2DownIcon")
  local upIcon = getglobal("WorldRuleBoxTerrain2UpIcon")
  if bIsSelectFlat then
    if m_bCJSJRuleTerrain2_IsDropFrameShown then
      dropFrame:Hide()
      downIcon:Show()
      upIcon:Hide()
      m_bCJSJRuleTerrain2_IsDropFrameShown = false
    else
      dropFrame:Show()
      downIcon:Hide()
      upIcon:Show()
      m_bCJSJRuleTerrain2_IsDropFrameShown = true
    end
  elseif dropFrame:IsShown() then
    dropFrame:Hide()
    downIcon:Show()
    upIcon:Hide()
    m_bCJSJRuleTerrain2_IsDropFrameShown = false
  end
end

function WorldRuleBoxTerrain2DropFrame_OnShow()
  Log("WorldRuleBoxTerrain2DropFrame_OnShow:")
  WorldRuleBoxTerrain2DropFrameBtnsLayout()
  local descObj = getglobal("WorldRuleBoxTerrain2Tips")
  descObj:Hide()
end

function WorldRuleBoxTerrain2DropFrame_OnHide()
  Log("WorldRuleBoxTerrain2DropFrame_OnHide:")
  CJSJRule_IsShowFlatTerrainDesc()
end

function WorldRuleBoxTerrain2DropFrameBtnsLayout()
  Log("WorldRuleBoxTerrain2DropFrameBtnsLayout:")
  local offsetTop = 40
  local offsetY = 2
  local height = 31
  local y = offsetTop
  local frameName = "WorldRuleBoxTerrain2DropFrame"
  local btnTextList = {
    1144,
    1145,
    1146
  }
  for i = 1, #btnTextList do
    local btnName = frameName .. "Btn" .. i
    local btnObj = getglobal(btnName)
    local btnText = GetS(btnTextList[i])
    getglobal(btnName .. "Name"):SetText(btnText)
    btnObj:SetPoint("top", frameName, "top", 0, y)
    y = y + height + offsetY
  end
end

function CJSJRule_IsShowFlatTerrainDesc()
  Log("CJSJRule_IsShowFlatTerrainDesc:")
  local descObj = getglobal("WorldRuleBoxTerrain2Tips")
  local terrainTypeList = {
    10,
    11,
    0
  }
  local terrainType = WorldTerrainType
  Log("terrainType = " .. terrainType)
  descObj:Hide()
  for i = 1, #terrainTypeList do
    if terrainType == terrainTypeList[i] then
      descObj:Show()
    end
  end
end

function CJSJRule_XLKBtnTemplate(id)
  Log("CJSJRule_XLKBtnTemplate: id = " .. id)
  local btnID = id
  local frameName = "WorldRuleBoxTerrain2DropFrame"
  local frameDescObj = getglobal("WorldRuleBoxTerrain2Tips")
  local terrainTypeList = {
    10,
    11,
    0
  }
  local btnTextList = {
    1144,
    1145,
    1146
  }
  WorldTerrainType = terrainTypeList[btnID]
  local descText = "(" .. GetS(btnTextList[btnID]) .. ")"
  frameDescObj:SetText(descText)
  frameDescObj:Show()
  CJSJRule_IsShowTerrainDropFrame(true)
end

local m_CJSJRule_IsSeedBtnSelected = false

function CJSJRule_SetSeedBtnState(bPushed)
  Log("CJSJ_SetSeedBtnState:")
  m_CJSJRule_IsSeedBtnSelected = bPushed
  local seedFrame = getglobal("WorldRuleBoxTerrainSeedFrame")
  local name = getglobal("WorldRuleBoxTerrain4Name")
  local check = getglobal("WorldRuleBoxTerrain4Check")
  if bPushed then
    seedFrame:Show()
    name:SetTextColor(254, 249, 209)
    check:Show()
  else
    seedFrame:Hide()
    name:SetTextColor(137, 93, 58)
    check:Hide()
  end
end

function CJSJRule_IsShowSeedBtn(bIsShow)
  Log("CJSJRule_IsShowSeedBtn:")
  local allControl = {
    "WorldRuleBoxTerrain4",
    "WorldRuleBoxTerrainSeedFrame"
  }
  for i = 1, #allControl do
    obj = getglobal(allControl[i])
    if bIsShow then
      if i == 1 then
        obj:Show()
        CJSJRule_SetSeedBtnState(false)
      else
        obj:Hide()
      end
    else
      obj:Hide()
    end
  end
end

function CJSJ_SetBtnState(btnName, bPushed)
  local btn = getglobal(btnName)
  local text = getglobal(btnName .. "Name")
  local normal = getglobal(btnName .. "Normal")
  local pushed = getglobal(btnName .. "Pushed")
  Log("CJSJ_SetBtnState: btnName = " .. btnName)
  if bPushed then
    text:SetTextColor(254, 249, 209)
    normal:Hide()
    pushed:Show()
  else
    text:SetTextColor(137, 93, 58)
    normal:Show()
    pushed:Hide()
  end
end

function CreateWorldRuleFrameTerrainReset(onlyCreate, onlyCreateEvt)
  Log("CreateWorldRuleFrameTerrainReset:")
  onlyCreate = onlyCreate or false
  onlyCreateEvt = onlyCreate and onlyCreateEvt or nil
  CreateWorldRule_TerrainParam = {
    onlyCreate = onlyCreate,
    onlyCreateEvt = onlyCreateEvt,
    curTerrainIndex = 1,
    FlatTerrainIndex = 1,
    paramFrames = {
      "WorldRuleBoxTerrainRandomTerrainParamFrame",
      "WorldRuleBoxTerrainFlatTerrainParamFrame",
      "",
      "WorldRuleBoxTerrainTerrainEditTerrainParamFrame"
    }
  }
end

function CreateWorldRule_UpdateTerrainSet(curTerrainIndex)
  Log("CreateWorldRule_UpdateTerrainSet: curTerrainIndex = " .. curTerrainIndex)
  local parentUI = "WorldRuleBoxTerrain"
  CreateWorldRule_TerrainParam.curTerrainIndex = curTerrainIndex
  for i = 1, 4 do
    local btnUI = parentUI .. i
    local btn = getglobal(btnUI)
    local btnPushedTexture = getglobal(btnUI .. "Check")
    local paramFrameUI = CreateWorldRule_TerrainParam.paramFrames[i]
    if curTerrainIndex == i then
      btnPushedTexture:Show()
      if 3 ~= i then
        getglobal(paramFrameUI):Show()
      end
    else
      btnPushedTexture:Hide()
      if 3 ~= i then
        getglobal(paramFrameUI):Hide()
      end
    end
  end
  if curTerrainIndex == 1 then
  elseif curTerrainIndex == 2 then
    local FlatTerrainIndex = CreateWorldRule_TerrainParam.FlatTerrainIndex
    CreateWorldRule_FlatTerrainCheckBtnState(FlatTerrainIndex)
  end
  local IsUseSeed = CreateWorldRule_TerrainParam.IsUseRandomTerrainSeed
  print("111:IsUseSeed = ", IsUseSeed)
  CreateWorldRuleFrameSeedSwitchBtnState(IsUseSeed)
end

function CreateWorldRuleFrameSeedSwitchBtn_OnClick()
  local switchName = this:GetName()
  local state = false
  local retState = TemplateSwitchBtn_OnClick(switchName, true)
  if retState == 0 then
    state = false
  else
    state = true
  end
  CreateWorldRuleFrameSeedSwitchBtnState(state)
end

function CreateWorldRuleFrameSeedSwitchBtnState(bIsOpen)
  Log("CreateWorldRuleFrameSeedSwitchBtnState:")
  local seedFrame = getglobal("WorldRuleBoxTerrainRandomTerrainParamFrameSeedEditFrame")
  local switchName = "CreateWorldFrameParamFrame1RandomTerrainParamFrameSeedSwitch"
  if bIsOpen then
    seedFrame:Show()
    TemplateSwitchBtn_SetState(switchName, 1, true)
  else
    seedFrame:Hide()
    TemplateSwitchBtn_SetState(switchName, 0, true)
  end
  CreateWorldRule_TerrainParam.IsUseRandomTerrainSeed = bIsOpen
end

function CreateWorldRule_FlatTerrainCheckBtnState(id)
  Log("CreateWorldRule_FlatTerrainCheckBtnState: id = " .. id)
  local FlatTerrainTable = {
    1144,
    1145,
    1146,
    1154
  }
  local terrainTypeList = {
    10,
    11,
    0,
    12
  }
  for i = 1, 4 do
    local btnUI = "WorldRuleBoxTerrainFlatTerrainParamFrameCheckbox" .. i
    local tick = getglobal(btnUI .. "Tick")
    local name = getglobal(btnUI .. "Name")
    name:SetText(GetS(FlatTerrainTable[i]))
    if i == id then
      tick:Show()
      CreateWorldRule_TerrainParam.FlatTerrainIndex = id
      WorldTerrainType = terrainTypeList[id]
    else
      tick:Hide()
    end
  end
end

function CreateWorldruleAdvancedPhysicsSwitchBtn_OnClick(...)
  local switchName = this:GetName()
  local state = false
  local bkg = getglobal(this:GetName() .. "Bkg")
  local point = getglobal(switchName .. "Point")
  if point:GetRealLeft() - bkg:GetRealLeft() > 20 then
    point:SetPoint("left", this:GetName(), "left", 4, -3)
    state = false
  else
    point:SetPoint("right", this:GetName(), "right", -6, -3)
    state = true
  end
  Log("_G.physx_config.enable" .. tostring(_G.physx_config.enable))
  _G.physx_config.enable = true
  Log("_G.physx_config.enable111" .. tostring(_G.physx_config.enable))
end

function SetRainForestRule()
  getglobal("WorldRuleBoxMapSizeLongEdit"):Clear()
  getglobal("WorldRuleBoxMapSizeWidthEdit"):Clear()
  SetWorldTerrain(1, 1)
  standReportEvent(CreateWorldSID, CreateWorldDevCID, CreateWorldDevOID.ModChos, CreateWorldDevEID.Click)
  for i = 1, Landforms_Max_Num do
    local tick = getglobal("WorldRuleBoxLandforms" .. i .. "Tick")
    if i < Landforms_Max_Num then
      tick:Hide()
    else
      tick:Show()
    end
  end
  for i = 1, 2 do
    local tick = getglobal("WorldRuleBoxMonster" .. i .. "Tick")
    if not tick:IsShown() then
      tick:Show()
    end
    SetMonsterStatus(i, true)
  end
end

function GetCreateWorldRule_TerrainParam()
  return CreateWorldRule_TerrainParam
end

function SetCreateWorldRule_TerrainParam(value)
  CreateWorldRule_TerrainParam = value
end

function GetcreatingWorldModInfo()
  return creatingWorldModInfo
end

function SetcreatingWorldModInfo(value)
  creatingWorldModInfo = value
end

function GetWorldTerrainType()
  return WorldTerrainType
end

function SetWorldTerrainType(value)
  WorldTerrainType = value
end

local monsertChecked = {}

function SetMonsterStatus(id, flg)
  monsertChecked[id] = flg
end

function GetMonsterStatus(id)
  return monsertChecked[id]
end

CurNewWorldType = -1
local creatingWorldModInfo
local isLoadedDefaultMod = false
local CreateWorldParamTable = {
  {StringId = 6311, Value = 0},
  {StringId = 6312, Value = 2},
  {StringId = 6572, Value = 6},
  {StringId = 6313, Value = 1},
  {StringId = 6315, Value = 0},
  {StringId = 4544, Value = 1}
}
local FlatTerrainTypeList = {
  10,
  11,
  0,
  12
}
local FlatTerrainTable = {
  1144,
  1145,
  1146,
  1154
}
local PromptTable = {
  6573,
  6574,
  6575,
  6576,
  6577,
  9095
}
local CreateWorldData
local CreateWorld_IsModifyTerrain = false
local OnlyCreateUserDataIdx = 1
local CreateWorldSID = "402"
local CreateWorldCID = {
  ModSel = "MINI_CREATEWORLD__MODESELECTION_1",
  NorMod = "MINI_CREATEWORLD__NORMALMODE_1",
  AdvenModSet = "MINI_CREATEWORLD__MODESET_1",
  CreateModSet = "MINI_CREATEWORLD__MODESET_2"
}
local CreateWorldOID = {
  Default = "-",
  Close = "Close",
  Return = "Return",
  ModChos = "Modechoose",
  StartGame = "Startgame",
  SetDefault = "Default"
}
local CreateWorldEID = {View = "view", Click = "click"}

function OpenCreateWorldFrame(onlyCreate, onlyCreateEvt)
  CloseCreateWorldFrame()
  local createFrame = getglobal("CreateWorldFrame")
  if onlyCreate then
    createFrame:SetClientUserData(OnlyCreateUserDataIdx, 1)
    if "string" == type(onlyCreateEvt) and onlyCreateEvt ~= "" then
      createFrame:SetClientString(onlyCreateEvt)
    end
  end
  createFrame:Show()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("CreateWorldFrame", {enableEscapeClose = true, onAccelKey_Escape = CreateWorldFrameBackBtn_OnClick}, true, true)
  end
end

function CloseCreateWorldFrame()
  local createFrame = getglobal("CreateWorldFrame")
  createFrame:SetClientUserData(OnlyCreateUserDataIdx, 0)
  createFrame:SetClientString("")
  createFrame:Hide()
end

function CreateWorldFrameReset(onlyCreate, onlyCreateEvt, isUpdate)
  onlyCreate = onlyCreate or false
  onlyCreateEvt = onlyCreate and onlyCreateEvt or nil
  local tCreateWorldData = GetCreateWorldData()
  if not tCreateWorldData or isUpdate then
    tCreateWorldData = {
      onlyCreate = onlyCreate,
      onlyCreateEvt = onlyCreateEvt,
      CurGameMode = 1,
      ShowConfig = false,
      SurvivalMode = {
        DifficultyModeIndex = 1,
        TerrainModeIndex = 4,
        IsUseRandomTerrainSeed = false,
        FlatTerrainIndex = 3,
        AdvancedPhysics = true
      },
      CreateMode = {
        TerrainModeIndex = 5,
        IsUseRandomTerrainSeed = false,
        FlatTerrainIndex = 1,
        AdvancedPhysics = true
      }
    }
    SetCreateWorldData(tCreateWorldData)
  else
  end
end

function CreateWorldFrameUpdate()
  local curParamFrame
  for i = 1, 2 do
    local modeBtn = getglobal("CreateWorldFrameModeBtn" .. i)
    local checkBtn = getglobal(modeBtn:GetName() .. "CheckBkg")
    local name = getglobal(modeBtn:GetName() .. "Name")
    local desc = getglobal(modeBtn:GetName() .. "Desc")
    local setbtn = getglobal(modeBtn:GetName() .. "SetBtn")
    local paramFrame = getglobal("CreateWorldFrameParamFrame" .. i)
    if i == CreateWorldData.CurGameMode then
      if isAbroadEvn() then
        local eventTb = {}
        eventTb.standby1 = "11" .. i
        standReportEvent("402", "MINI_CREATEWORLD__NORMALMODE_1", "Startgame", "view", eventTb)
      end
      checkBtn:Show()
      name:SetTextColor(255, 109, 37)
      desc:SetTextColor(255, 109, 37)
      setbtn:Show()
      if CreateWorldData.ShowConfig then
        paramFrame:Show()
        curParamFrame = paramFrame
        local CreateWorldTempCID = i == 1 and CreateWorldCID.AdvenModSet or CreateWorldCID.CreateModSet
        standReportEvent(CreateWorldSID, CreateWorldTempCID, CreateWorldOID.Default, CreateWorldEID.View)
        standReportEvent(CreateWorldSID, CreateWorldTempCID, CreateWorldOID.Return, CreateWorldEID.View)
        standReportEvent(CreateWorldSID, CreateWorldTempCID, CreateWorldOID.StartGame, CreateWorldEID.View)
        if MiniBaseManager and MiniBaseManager:isMiniBaseGame() then
          getglobal(paramFrame:GetName() .. "BigPicSetBtn"):Hide()
        end
      else
        paramFrame:Hide()
      end
    else
      name:SetTextColor(61, 69, 70)
      desc:SetTextColor(61, 69, 70)
      setbtn:Hide()
      checkBtn:Hide()
      paramFrame:Hide()
    end
    Log("CreateWorldFrameUpdate" .. i)
  end
  if CreateWorldData.ShowConfig then
    local curDifficultyIndex = -1
    local curTerrainIndex = -1
    local minBtnNum = 1
    local maxBtnNum = 6
    local docName, flatTerrainIndex, IsUseSeed, IsRandomTerrain, IsFlatTerrain, IsTerrainEdit, IsFreeDifficultyMode, IsUsePhysx
    if CreateWorldData.CurGameMode == 2 then
      minBtnNum = 4
      maxBtnNum = 5
    end
    if CreateWorldData.CurGameMode == 1 then
      curDifficultyIndex = CreateWorldData.SurvivalMode.DifficultyModeIndex
      curTerrainIndex = CreateWorldData.SurvivalMode.TerrainModeIndex
      docName = AccountManager:getNickName() .. GetS(59)
      IsUseSeed = CreateWorldData.SurvivalMode.IsUseRandomTerrainSeed
      IsUsePhysx = CreateWorldData.SurvivalMode.AdvancedPhysics
      if CreateWorldData.SurvivalMode.DifficultyModeIndex == 3 then
        IsFreeDifficultyMode = true
        getglobal("CreateWorldFrameParamFrame1Btn6"):Show()
      else
        IsFreeDifficultyMode = false
        getglobal("CreateWorldFrameParamFrame1Btn6"):Hide()
      end
      if CreateWorldData.SurvivalMode.TerrainModeIndex == 4 then
        IsRandomTerrain = true
        IsFlatTerrain = false
        IsTerrainEdit = false
      elseif CreateWorldData.SurvivalMode.TerrainModeIndex == 5 then
        IsRandomTerrain = false
        IsFlatTerrain = true
        IsTerrainEdit = false
      elseif CreateWorldData.SurvivalMode.TerrainModeIndex == 6 then
        IsRandomTerrain = false
        IsFlatTerrain = false
        IsTerrainEdit = true
      end
      flatTerrainIndex = CreateWorldData.SurvivalMode.FlatTerrainIndex
      if LuaConstants:get().forceGuideOpen and CreateWorldData.SurvivalMode.DifficultyModeIndex == 1 then
        getglobal("CreateWorldFrameParamFrame1ForceGuideFrame"):Show()
        local guideControl = GetInst("ForceGuideStepControl")
        if guideControl then
          TemplateSwitchBtn_SetState("CreateWorldFrameParamFrame1ForceGuideFrameSeedSwitch", guideControl:GetOpenForceGuide() and 1 or 0, true)
        end
      else
        getglobal("CreateWorldFrameParamFrame1ForceGuideFrame"):Hide()
      end
    else
      curTerrainIndex = CreateWorldData.CreateMode.TerrainModeIndex
      docName = AccountManager:getNickName() .. GetS(60)
      IsUseSeed = CreateWorldData.CreateMode.IsUseRandomTerrainSeed
      IsUsePhysx = CreateWorldData.CreateMode.AdvancedPhysics
      IsFreeDifficultyMode = false
      if CreateWorldData.CreateMode.TerrainModeIndex == 4 then
        IsRandomTerrain = true
        IsFlatTerrain = false
        IsTerrainEdit = false
      elseif CreateWorldData.CreateMode.TerrainModeIndex == 5 then
        IsRandomTerrain = false
        IsFlatTerrain = true
        IsTerrainEdit = false
      end
      flatTerrainIndex = CreateWorldData.CreateMode.FlatTerrainIndex
    end
    for i = minBtnNum, maxBtnNum do
      local btn = getglobal(curParamFrame:GetName() .. "Btn" .. i)
      local btnPushedTexture = getglobal(btn:GetName() .. "Pushed")
      local btnNormalTexture = getglobal(btn:GetName() .. "Normal")
      local name = getglobal(btn:GetName() .. "Name")
      name:SetText(GetS(CreateWorldParamTable[i].StringId))
      if curDifficultyIndex ~= -1 and 1 <= i and i <= 3 then
        if curDifficultyIndex == i then
          local desc = getglobal(curParamFrame:GetName() .. "DifficultyDesc")
          desc:SetText(GetS(PromptTable[curDifficultyIndex]))
          btnPushedTexture:Show()
          btnNormalTexture:Hide()
        else
          btnPushedTexture:Hide()
          btnNormalTexture:Show()
        end
      elseif curTerrainIndex ~= -1 and 4 <= i and i <= 6 then
        if curTerrainIndex == i then
          local desc = getglobal(curParamFrame:GetName() .. "TerrainDesc")
          desc:SetText(GetS(PromptTable[curTerrainIndex]))
          btnPushedTexture:Show()
          btnNormalTexture:Hide()
        else
          btnPushedTexture:Hide()
          btnNormalTexture:Show()
        end
      end
      if i == 3 then
        local retTag = getglobal(btn:GetName() .. "RedTag")
        if not AccountManager:getNoviceGuideState("createmapHighMode") then
          retTag:Show()
        else
          retTag:Hide()
        end
      end
    end
    getglobal(curParamFrame:GetName() .. "NameEdit"):SetDefaultText(docName)
    local randomFrame = getglobal(curParamFrame:GetName() .. "RandomTerrainParamFrame")
    if IsRandomTerrain then
      local seedFrame = getglobal(curParamFrame:GetName() .. "RandomTerrainParamFrameSeedEditFrame")
      local switchName = getglobal(curParamFrame:GetName() .. "RandomTerrainParamFrameSeedSwitch")
      if not IsUseSeed then
        TemplateSwitchBtn_SetState(switchName:GetName(), 0, true)
        seedFrame:Hide()
      else
        TemplateSwitchBtn_SetState(switchName:GetName(), 1, true)
        seedFrame:Show()
      end
      randomFrame:Show()
    else
      randomFrame:Hide()
    end
    local flatFrame = getglobal(curParamFrame:GetName() .. "FlatTerrainParamFrame")
    if IsFlatTerrain then
      for i = 1, 4 do
        local check = getglobal(curParamFrame:GetName() .. "FlatTerrainParamFrameCheckbox" .. i .. "Tick")
        local name = getglobal(curParamFrame:GetName() .. "FlatTerrainParamFrameCheckbox" .. i .. "Name")
        if i == 4 then
          if CreateWorldData.CurGameMode == 2 then
            getglobal(curParamFrame:GetName() .. "FlatTerrainParamFrameCheckbox" .. i):Show()
          else
            getglobal(curParamFrame:GetName() .. "FlatTerrainParamFrameCheckbox" .. i):Hide()
          end
        else
          getglobal(curParamFrame:GetName() .. "FlatTerrainParamFrameCheckbox" .. i):Show()
        end
        name:SetText(GetS(FlatTerrainTable[i]))
        if flatTerrainIndex == i then
          check:Show()
        else
          check:Hide()
        end
      end
      flatFrame:Show()
    else
      flatFrame:Hide()
    end
    local terraineditFrame = getglobal(curParamFrame:GetName() .. "TerrainEditTerrainParamFrame")
    if IsTerrainEdit then
      terraineditFrame:Show()
    else
      terraineditFrame:Hide()
    end
    local freeModeFrame = getglobal(curParamFrame:GetName() .. "FreeModeParamFrame")
    if IsFreeDifficultyMode then
      freeModeFrame:Show()
      if creatingWorldModInfo then
        getglobal(freeModeFrame:GetName() .. "Desc1"):SetText(GetS(4099, creatingWorldModInfo.componentCount))
        getglobal(freeModeFrame:GetName() .. "Desc2"):SetText(GetS(4100, creatingWorldModInfo.modCount))
      else
        getglobal(freeModeFrame:GetName() .. "Desc1"):SetText(GetS(4099, 0))
        getglobal(freeModeFrame:GetName() .. "Desc2"):SetText(GetS(4100, 0))
      end
    else
      freeModeFrame:Hide()
    end
    local switchName1 = getglobal(curParamFrame:GetName() .. "AdvancedPhysicsFrameSwitch")
    local switchBkg1 = getglobal(switchName1:GetName() .. "Bkg")
    local switchPoint1 = getglobal(switchName1:GetName() .. "Point")
    if not IsUsePhysx then
      switchPoint1:SetPoint("left", switchName1:GetName(), "left", 4, -3)
    else
      switchPoint1:SetPoint("right", switchName1:GetName(), "right", -6, -3)
    end
    _G.physx_config.enable = IsUsePhysx
    Log("physxconfig.enable:" .. tostring(_G.physx_config.enable))
    getglobal("CreateWorldFrameCloseBtn"):SetSize(48, 44)
    getglobal("CreateWorldFrameCloseBtnNormal"):SetTexUV("btn_return")
    getglobal("CreateWorldFrameCloseBtnPushedBG"):SetTexUV("btn_return")
    if MiniBaseManager and MiniBaseManager:isMiniBaseGame() then
      getglobal("CreateWorldFrameCloseBtn"):SetSize(36, 46)
      getglobal("CreateWorldFrameCloseBtnNormal"):SetTexUV("btn_close")
      getglobal("CreateWorldFrameCloseBtnPushedBG"):SetTexUV("btn_close")
    end
  else
    getglobal("CreateWorldFrameCloseBtn"):SetSize(36, 46)
    getglobal("CreateWorldFrameCloseBtnNormal"):SetTexUV("btn_close")
    getglobal("CreateWorldFrameCloseBtnPushedBG"):SetTexUV("btn_close")
    standReportEvent(CreateWorldSID, CreateWorldCID.ModSel, CreateWorldOID.Close, CreateWorldEID.View)
  end
end

function OnCreateWorldChooseModFinished(leavingframe, userdata)
  Log("OnCreateWorldChooseModFinished")
  if creatingWorldModInfo and leavingframe then
    if creatingWorldModInfo.componentCount ~= leavingframe.componentCount then
      creatingWorldModInfo.componentCount = leavingframe.componentCount
    end
    if creatingWorldModInfo.modCount ~= leavingframe.modCount then
      creatingWorldModInfo.modCount = leavingframe.modCount
    end
  end
  CreateWorldFrameUpdate()
  getglobal("MyModsEditorFrame"):SetFrameLevel(2200)
end

function CJSJ_CreateSurvival()
  Log("CJSJ_CreateSurvival:")
  if ClientCurGame and ClientCurGame:getName() == "MainMenuStage" then
    UIFrameMgr:hideAllFrame()
    CreateWorldFrameReset()
    OpenCreateWorldFrame()
    if not CreateWorldData then
      CreateWorldData = {}
    end
    CreateWorldData.CurGameMode = 1
    CurNewWorldType = 0
    CreateWorldData.ShowConfig = true
    CreateWorldFrameUpdate()
    if MiniBaseManager and MiniBaseManager:isMiniBaseGame() then
      if CreateWorldData.CurGameMode == 1 then
        SandboxLua.eventDispatcher:Emit(nil, "MiniBase_NewAdventureGame", MNSandbox.SandboxContext():SetData_Number("code", 0))
        getglobal("CreateWorldFrameTitleName"):SetText(GetS(3005))
      else
        SandboxLua.eventDispatcher:Emit(nil, "MiniBase_NewCreatorGame", MNSandbox.SandboxContext():SetData_Number("code", 0))
        getglobal("CreateWorldFrameTitleName"):SetText(GetS(3006))
      end
    end
  end
end

function CJSJ_CreateCreator()
  Log("CJSJ_CreateSurvival:")
  if ClientCurGame and ClientCurGame:getName() == "MainMenuStage" then
    UIFrameMgr:hideAllFrame()
    CreateWorldFrameReset()
    OpenCreateWorldFrame()
    if not CreateWorldData then
      CreateWorldData = {}
    end
    CreateWorldData.CurGameMode = 2
    CurNewWorldType = 0
    CreateWorldData.ShowConfig = true
    CreateWorldFrameUpdate()
    if MiniBaseManager and MiniBaseManager:isMiniBaseGame() then
      if CreateWorldData.CurGameMode == 1 then
        SandboxLua.eventDispatcher:Emit(nil, "MiniBase_NewAdventureGame", MNSandbox.SandboxContext():SetData_Number("code", 0))
        getglobal("CreateWorldFrameTitleName"):SetText(GetS(3005))
      else
        SandboxLua.eventDispatcher:Emit(nil, "MiniBase_NewCreatorGame", MNSandbox.SandboxContext():SetData_Number("code", 0))
        getglobal("CreateWorldFrameTitleName"):SetText(GetS(3006))
      end
    end
  end
end

function CJSJ_CreateDeveloper()
  if ClientCurGame and ClientCurGame:getName() == "MainMenuStage" then
    UIFrameMgr:hideAllFrame()
    ResetCreateWorldMods()
    if not CreateWorldData then
      CreateWorldData = {}
    end
    CreateWorldData.onlyCreate = false
    CreateWorldData.onlyCreateEvt = false
    CreateWorldData.ShowConfig = false
    CreateWorldFrameAdvancedSetBtn_OnClick()
  end
end

function CJSJ_CheateWorld(callback, userData)
  Log("CJSJ_CheateWorld:")
  if not CreateWorldData.onlyCreate then
    local teamupSer = GetInst("TeamupService")
    if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
      ShowGameTips(GetS(26045))
      return
    end
  end
  local worldType, worldName, terraitType, seedName
  local needCopyMod = false
  if 1 == CreateWorldData.CurGameMode then
    if isAbroadEvn() then
      local guide_condition = GetInst("GuideCondition")
      local guide_config = GetInst("GuideConfig")
      if guide_condition and guide_config and not guide_config:IsUseOldConfig() then
        guide_condition:SetCreateSurvivalTimes()
      end
    end
    worldType = CreateWorldParamTable[CreateWorldData.SurvivalMode.DifficultyModeIndex].Value
    terraitType = CreateWorldParamTable[CreateWorldData.SurvivalMode.TerrainModeIndex].Value
    if CreateWorldData.SurvivalMode.DifficultyModeIndex == 3 then
      local modUUids = GetSelectedModTable()
      Log("modUUids = ")
      for i = 1, #modUUids do
        local uuid = modUUids[i]
        ModMgr:markForAddMod(uuid)
      end
    end
    if terraitType == 0 and CreateWorldData.SurvivalMode.FlatTerrainIndex ~= -1 then
      terraitType = FlatTerrainTypeList[CreateWorldData.SurvivalMode.FlatTerrainIndex]
    end
    local edit = getglobal("CreateWorldFrameParamFrame1NameEdit")
    worldName = edit:GetText()
    if CheckFilterString(worldName) then
      return
    end
    if string.len(worldName) == 0 then
      worldName = AccountManager:getNickName() .. GetS(59)
    end
    if CreateWorldData.SurvivalMode.IsUseRandomTerrainSeed then
      seedName = getglobal("CreateWorldFrameParamFrame1RandomTerrainParamFrameSeedEditFrameEdit"):GetText()
    else
      seedName = ""
    end
  elseif 2 == CreateWorldData.CurGameMode then
    worldType = 1
    terraitType = CreateWorldParamTable[CreateWorldData.CreateMode.TerrainModeIndex].Value
    if terraitType == 0 and CreateWorldData.CreateMode.FlatTerrainIndex ~= -1 then
      terraitType = FlatTerrainTypeList[CreateWorldData.CreateMode.FlatTerrainIndex]
    end
    local edit = getglobal("CreateWorldFrameParamFrame2NameEdit")
    worldName = edit:GetText()
    if CheckFilterString(worldName) then
      return
    end
    if string.len(worldName) == 0 then
      worldName = AccountManager:getNickName() .. GetS(60)
    end
    if isAbroadEvn() and CreateWorldData.worldName then
      worldName = CreateWorldData.worldName
    end
    if CreateWorldData.CreateMode.IsUseRandomTerrainSeed then
      seedName = getglobal("CreateWorldFrameParamFrame2RandomTerrainParamFrameSeedEditFrameEdit"):GetText()
    else
      seedName = ""
    end
  end
  if worldType == 6 and getglobal("CreateWorldFrameParamFrame1FreeModeParamFrameCheckboxAddDefaultModTick"):IsShown() then
    needCopyMod = true
  end
  print("requestCreateWorld param: ", worldType, worldName, terraitType, seedName, AccountManager:getRoleModel())
  if CreateWorldData.onlyCreate then
    local worldid = AccountManager:requestCreateWorldNotEnter(worldType, worldName, terraitType, seedName, AccountManager:getRoleModel(), 0, 0, 0, 0, needCopyMod)
    if worldid and 0 < worldid then
      CloseCreateWorldFrame()
      if CreateMapGuideStep == 4 then
        CreateMapGuideStep = 0
      end
      if needCopyMod then
        ModMgr:copyMods2Map(ModMgr:getSurvivalMapDefaultModUUID(), worldid, 0)
      end
      if CreateWorldData.onlyCreateEvt then
        local context = MNSandbox.SandboxContext():SetData_Number("worldid", worldid)
        SandboxLua.eventDispatcher:Emit(nil, CreateWorldData.onlyCreateEvt, context)
      end
    end
  elseif AccountManager:requestCreateWorld(worldType, worldName, terraitType, seedName, AccountManager:getRoleModel(), 0, 0, 0, 0, needCopyMod) then
    if callback then
      callback(true, userData)
    end
    CloseCreateWorldFrame()
    ShowLoadingFrame()
    if not AccountManager:getNoviceGuideState("createworld") then
      AccountManager:setNoviceGuideState("createworld", true)
    end
    StatisticsWorldCreationEvent(worldType)
    if CreateMapGuideStep == 4 then
      CreateMapGuideStep = 0
    end
    if isAbroadEvn() and IsFirstEnterNoviceGuide then
      local id = 0
      for i = AccountManager:getMyWorldList():getNumWorld(), 1, -1 do
        local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
        if not IsNewbieWorld(worldInfo.worldid) then
          setkv("firstMapId", worldInfo.worldid, "statisticsDataFile")
          id = worldInfo.worldid
          print("444444444", id)
          break
        end
      end
      statisticsGameEventNew(962, GetClientInfo():getDeviceID(), 3, id, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
      IsFirstEnterNoviceGuide = false
    end
    local NoviceTaskInterface = GetInst("NoviceTaskInterface")
    if NoviceTaskInterface then
      NoviceTaskInterface:SubmitTaskFinish(4006, 1)
    end
  elseif callback then
    callback(false, userData)
  end
end

function CreateWorldFrameAdvancedSetBtn_OnClick()
  local switch = UGCGetInst("UGCRemoteConfig"):GetCreateWolrdNewModelSwitch()
  if not switch then
    CurNewWorldType = 4
    CreateWorldData.UgcEnterRule = false
    CreateWorldData.UgcEnterOldRule = false
    GetInst("UIManager"):Close("createWorldTemplete")
    local nickName = ReplaceFilterString(AccountManager:getNickName())
    getglobal("WorldRuleBoxMapNameEdit"):SetDefaultText(nickName .. GetS(674))
    UpdateMapModInfo()
    OpenCreateWorldRuleFrame(CreateWorldData.onlyCreate, CreateWorldData.onlyCreateEvt, false)
  else
    CreateWorldTabBtnTemplate_OnClick(2)
  end
end

function CreateWorldFrameAdvancedSetBtn_OnClick_New()
  CurNewWorldType = 4
  GetInst("UIManager"):Close("createWorldTemplete")
  local nickName = ReplaceFilterString(AccountManager:getNickName())
  getglobal("WorldRuleBoxMapNameEdit"):SetDefaultText(nickName .. GetS(674))
  UpdateMapModInfo()
  OpenCreateWorldRuleFrame(CreateWorldData.onlyCreate, CreateWorldData.onlyCreateEvt, false)
  GetCreateWorldData().UgcEnterOldRule = true
  getglobal("CreateWorldRuleFrameTitleName"):SetText(GetS(300402))
  getglobal("CreateWorldRuleFrameCloseBtn"):SetSize(48, 44)
  getglobal("CreateWorldRuleFrameCloseBtnNormal"):SetTexUV("btn_return")
  getglobal("CreateWorldRuleFrameCloseBtnPushedBG"):SetTexUV("btn_return")
end

function CreateWorldFrameUGCAdvancedSetBtn_OnClick()
  CurNewWorldType = 4
  local nickName = ReplaceFilterString(AccountManager:getNickName())
  getglobal("WorldRuleBoxMapNameEdit"):SetDefaultText(nickName .. GetS(674))
  UpdateMapModInfo()
  GetInst("UGCCommon"):UGCStandReportEvent("402", "MINI_CREATEWORLD_EXPERTCREATE", "ExpertCreateTag", "click")
  OpenCreateWorldRuleFrame(CreateWorldData.onlyCreate, CreateWorldData.onlyCreateEvt, true)
  getglobal("CreateWorldRuleFrameTitleName"):SetText(GetS(3014))
  GetInst("UIManager"):Open("createWorldTemplete")
end

function CreateWorldRuleFrameNormalSetBtn_OnClick()
  CreateWorldData.UgcEnterRule = false
  CreateWorldData.UgcEnterOldRule = false
  CurNewWorldType = 0
  CloseCreateWorldRuleFrame()
  standReportEvent(CreateWorldSID, CreateWorldCID.NorMod, CreateWorldOID.Default, CreateWorldEID.View)
  standReportEvent(CreateWorldSID, CreateWorldCID.NorMod, CreateWorldOID.StartGame, CreateWorldEID.View)
end

function CreateWorld_OnLoad()
  if GetClientInfo():GetAppId() ~= 999 then
    getglobal("CreateWorldFrameParamFrame1AdvancedPhysicsFrame"):Hide()
    getglobal("CreateWorldFrameParamFrame2AdvancedPhysicsFrame"):Hide()
  end
  CreateWorldFrameReset()
  CreateWorldFrameUpdate()
  local modBtnInfo = {
    {
      nameID = 3005,
      descID = 461,
      icon = "ui/mobile/texture2/bigtex/img_play_adv.png"
    },
    {
      nameID = 3006,
      descID = 462,
      icon = "ui/mobile/texture2/bigtex/img_play_create.png"
    }
  }
  for i = 1, 2 do
    local priBtnName = "CreateWorldFrameModeBtn"
    getglobal(priBtnName .. i .. "Name"):SetText(GetS(modBtnInfo[i].nameID))
    getglobal(priBtnName .. i .. "Desc"):SetText(GetS(modBtnInfo[i].descID))
    getglobal(priBtnName .. i .. "Icon"):SetTexture(modBtnInfo[i].icon)
  end
  for i = 1, 2 do
    local btnUI = "CreateWorldFrameParamFrame" .. i .. "BigPic"
    getglobal(btnUI .. "Name"):SetText(GetS(modBtnInfo[i].nameID))
    getglobal(btnUI .. "Desc"):SetText(GetS(modBtnInfo[i].descID))
    getglobal(btnUI .. "Icon"):SetTexture(modBtnInfo[i].icon)
  end
  UITemplateBaseFuncMgr:registerFunc("CreateWorldFrameCloseBtn", CreateWorldFrameBackBtn_OnClick, "\229\136\155\229\187\186\229\156\176\229\155\190\229\133\179\233\151\173\230\140\137\233\146\174")
  getglobal("CreateWorldFrameTitleName"):SetText(GetS(3014))
  getglobal("CreateWorldFrameParamFrame1FreeModeParamFrameTipDesc"):SetText(GetS(9010), 61, 69, 70)
end

local m_CreateWorldTabBtnInfo = {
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
    nameID = 6308,
    uiName = "CreateWorldFrameNormalSetBtn",
    OnClick = CreateWorldRuleFrameNormalSetBtn_OnClick
  },
  {
    nameID = 6303,
    uiName = "CreateWorldFrameAdvancedSet",
    OnClick = CreateWorldFrameAdvancedSetBtn_OnClick
  },
  {
    nameID = 300361,
    uiName = "CreateWorldFrameUGCAdvancedSet",
    OnClick = CreateWorldFrameUGCAdvancedSetBtn_OnClick
  }
}

function CreateWorldTabBtnTemplate_OnClick(id)
  if id then
  else
    id = this:GetClientID()
  end
  local inputId = id
  local switch = UGCGetInst("UGCRemoteConfig"):GetCreateWolrdNewModelSwitch()
  if switch and id == 2 then
    id = 3
  end
  print("CreateWorldTabBtnTemplate_OnClick, id = ", id)
  TemplateTabBtn2_SetState(m_CreateWorldTabBtnInfo, id)
  if id == 0 then
    return
  end
  if m_CreateWorldTabBtnInfo[id] and m_CreateWorldTabBtnInfo[id].OnClick then
    m_CreateWorldTabBtnInfo[id].OnClick()
  end
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("CreateWorldFrameShowConfig", {enableEscapeClose = true, onAccelKey_Escape = CreateWorldRuleFrameCloseBtn_OnClick}, true, true)
  end
end

function CreateWorldModeSelectBtnTemplate_OnClick(modeId, cacheCreateWorldData)
  local id = this:GetClientID()
  if modeId or 0 < id then
    print("id = ", modeId or id)
    standReportEvent(CreateWorldSID, CreateWorldCID.NorMod, CreateWorldOID.ModChos, CreateWorldEID.Click)
    CreateWorldData = cacheCreateWorldData or CreateWorldData
    CreateWorldData.CurGameMode = modeId or id
    CurNewWorldType = 0
    CreateWorldData.ShowConfig = false
    CreateWorldFrameUpdate()
  end
  if isAbroadEvn() then
    if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
      local curGuideData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
      if curGuideData and curGuideData.meta.type == "survivalguide" then
        local tb = {}
        tb.standby1 = curGuideData.meta.type
        local guideReport = GetInst("GuideReport")
        tb.standby2 = curGuideData.stepIndex
        guideReport:ReportData("Next", "click", tb)
      end
    end
    GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
      SceneId = EGuideScene.SingleCreateWorld
    })
  end
end

function CreateWorldModeSelectBtnTemplateSetBtn_OnClick()
  local btnname = this:GetName()
  if btnname then
    if string.find(btnname, "CreateWorldFrameModeBtn") then
      CreateWorldFrameShowConfig(true)
    else
      CreateWorldFrameShowConfig(false)
    end
  end
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("CreateWorldFrameShowConfig", {enableEscapeClose = true, onAccelKey_Escape = CreateWorldFrameBackBtn_OnClick}, true, true)
  end
  if isAbroadEvn() then
    GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
      SceneId = EGuideScene.SingleCreateWorld
    })
  end
end

function CreateWorldFrameShowConfig(shown)
  CreateWorldData.ShowConfig = shown
  CreateWorldFrameUpdate()
end

function CreateWorld_OnShow()
  if MiniBaseManager and MiniBaseManager:isMiniBaseGame() then
    getglobal("CreateWorldFrameNormalSetBtn"):Hide()
    getglobal("CreateWorldFrameAdvancedSet"):Hide()
    getglobal("CreateWorldFrameUGCAdvancedSet"):Hide()
  end
  getglobal("CreateWorldRuleFrameTitleName"):SetText(GetS(3014))
  CreateWorld_IsModifyTerrain = false
  isLoadedDefaultMod = false
  local createFrame = getglobal("CreateWorldFrame")
  CreateWorldFrameReset(createFrame:GetClientUserData(OnlyCreateUserDataIdx) == 1, createFrame:GetClientString(), true)
  createFrame:SetClientUserData(OnlyCreateUserDataIdx, 0)
  createFrame:SetClientString("")
  local startBtnTxt = getglobal("CreateWorldFrameStartBtnText")
  if startBtnTxt then
    startBtnTxt:SetText(CreateWorldData.onlyCreate and GetS(381) or GetS(4900))
  end
  local tick = getglobal("CreateWorldFrameParamFrame1FreeModeParamFrameCheckboxAddDefaultModTick")
  if not tick:IsShown() then
    tick:Show()
  end
  CreateWorldTabBtnTemplate_OnClick(0)
  press_btn("CreateWorldFrameNormalSetBtn")
  local isForceGuide = getkv("isOpenForceGuide") or 1
  GetInst("ForceGuideStepControl"):SetOpenForceGuide(isForceGuide == 1)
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
  else
    creatingWorldModInfo.componentCount = 0
    creatingWorldModInfo.modCount = 0
  end
  CreateWorldFrameUpdate()
  if ns_version and ns_version.showUGCSelector and check_apiid_ver_conditions(ns_version.showUGCSelector, false) then
    getglobal("CreateWorldFrameUGCAdvancedSet"):Show()
  else
    getglobal("CreateWorldFrameUGCAdvancedSet"):Hide()
  end
  local switch = UGCGetInst("UGCRemoteConfig"):GetCreateWolrdNewModelSwitch()
  if switch then
    getglobal("CreateWorldFrameAdvancedSet"):Hide()
    getglobal("CreateWorldFrameUGCAdvancedSet"):SetAnchorOffset(0, 20)
  else
    getglobal("CreateWorldFrameAdvancedSet"):Show()
    getglobal("CreateWorldFrameUGCAdvancedSet"):SetAnchorOffset(0, 100)
  end
  standReportEvent(CreateWorldSID, CreateWorldCID.ModSel, CreateWorldOID.Default, CreateWorldEID.View)
end

function CreateWorld_OnHide()
  local tips = getglobal("RegulationsTipsFrame")
  if tips:IsShown() then
    tips:Hide()
  end
end

function CreateWorldFrameTipFrame_OnClick()
  CreateWorldFrameTipBtn_OnClick()
end

function CreateWorldFrameTipBtn_OnClick()
  local tip = getglobal("CreateWorldFrameParamFrame1FreeModeParamFrameTipFrame")
  if tip:IsShown() then
    tip:Hide()
  else
    tip:Show()
  end
end

function CreateWorldFrameTipDesc_OnMouseEnter()
  local tip = getglobal("CreateWorldFrameParamFrame1FreeModeParamFrameTipFrame")
  tip:Show()
end

function CreateWorldFrameTipDesc_OnMouseLeave()
  local tip = getglobal("CreateWorldFrameParamFrame1FreeModeParamFrameTipFrame")
  tip:Hide()
end

function CreateWorldFrameTipDesc_MouseDownUpdate()
  local tip = getglobal("CreateWorldFrameParamFrame1FreeModeParamFrameTipFrame")
  tip:Show()
end

function CreateWorldFrameTipDesc_OnMouseUp()
  local tip = getglobal("CreateWorldFrameParamFrame1FreeModeParamFrameTipFrame")
  tip:Hide()
end

function CJSJ_BtnTemplate_OnClick()
  local btnID = this:GetClientID()
  if btnID == 3 and not AccountManager:getNoviceGuideState("createmapHighMode") then
    AccountManager:setNoviceGuideState("createmapHighMode", true)
  end
  if CreateWorldData.CurGameMode == 1 then
    if 1 <= btnID and btnID <= 3 then
      if CreateWorldData.SurvivalMode.DifficultyModeIndex == 3 and btnID ~= 3 then
        CreateWorldData.SurvivalMode.TerrainModeIndex = 4
      end
      CreateWorldData.SurvivalMode.DifficultyModeIndex = btnID
      if btnID == 3 and isLoadedDefaultMod == false then
        isLoadedDefaultMod = true
      end
    end
    if 4 <= btnID and btnID <= 6 then
      CreateWorldData.SurvivalMode.TerrainModeIndex = btnID
    end
  elseif 4 <= btnID and btnID <= 6 then
    CreateWorldData.CreateMode.TerrainModeIndex = btnID
  end
  CreateWorldFrameUpdate()
end

function CreateWorldFrameSwitchBtn_OnClick()
  local switchName = this:GetName()
  local state = false
  local retState = TemplateSwitchBtn_OnClick(switchName, true)
  if retState == 0 then
    state = false
  else
    state = true
  end
  if CreateWorldData.CurGameMode == 1 then
    CreateWorldData.SurvivalMode.IsUseRandomTerrainSeed = state
  else
    CreateWorldData.CreateMode.IsUseRandomTerrainSeed = state
  end
  CreateWorldFrameUpdate()
end

function CreateWorldFrameTutorialSwitchBtn_OnClick()
  local switchName = this:GetName()
  local state = false
  local retState = TemplateSwitchBtn_OnClick(switchName, true)
  if retState == 0 then
    state = false
  else
    state = true
  end
  GetInst("OverseaGuideMgr"):SetGuideState(state)
end

function CreateWorldFrameForceGudieSwitchBtn_OnClick()
  local switchName = this:GetName()
  local state = false
  local retState = TemplateSwitchBtn_OnClick(switchName, true)
  if retState == 0 then
    state = false
  else
    state = true
  end
  GetInst("ForceGuideStepControl"):SetOpenForceGuide(state, true)
end

function CreateWorldFrameCheckBox_OnClick()
  local btnID = this:GetClientID()
  local btnName = this:GetName()
  local tick = getglobal(this:GetName() .. "Tick")
  local value
  if CreateWorldData.CurGameMode == 1 then
    if btnID == CreateWorldData.SurvivalMode.FlatTerrainIndex then
      return
    end
  elseif btnID == CreateWorldData.CreateMode.FlatTerrainIndex then
    return
  end
  if tick:IsShown() then
    tick:Hide()
    value = false
  else
    tick:Show()
    value = true
  end
  if CreateWorldData.CurGameMode == 1 then
    CreateWorldData.SurvivalMode.FlatTerrainIndex = btnID
  else
    CreateWorldData.CreateMode.FlatTerrainIndex = btnID
  end
  CreateWorldFrameUpdate()
end

function CreateWorldFrameBackBtn_OnClick()
  SandboxLua.eventDispatcher:Emit(nil, "MiniBase_LeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 0))
  if CreateWorldData.ShowConfig then
    CreateWorldFrameShowConfig(false)
    local CreateWorldTempCID = CreateWorldData.CurGameMode == 1 and CreateWorldCID.AdvenModSet or CreateWorldCID.CreateModSet
    standReportEvent(CreateWorldSID, CreateWorldTempCID, CreateWorldOID.Return, CreateWorldEID.Click)
  elseif CreateWorldData.onlyCreate then
    CloseCreateWorldFrame()
  else
    getglobal("BackgroundFrame"):Hide()
    CloseCreateWorldFrame()
    if g_lobbyShowParam then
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
    standReportEvent(CreateWorldSID, CreateWorldCID.ModSel, CreateWorldOID.Close, CreateWorldEID.Click)
  end
end

function CreateWorldChooseModBtn2_OnClick()
  FrameStack.reset()
  local args = {
    editmode = 3,
    uuid = creatingWorldModInfo.defaultMapModUuid
  }
  getglobal("MyModsEditorFrame"):SetFrameLevel(2260)
  if MiniBaseManager and MiniBaseManager:isMiniBaseGame() then
    getglobal("CreateWorldFrameNormalSetBtn"):Hide()
    getglobal("CreateWorldFrameAdvancedSet"):Hide()
  end
  args.isnew = true
  args.enterType = 3
  args.frameLevel = 2260
  args.callback = OnCreateWorldChooseModFinished
  ModsLib_Open(args)
end

function MinieduRemind_IsIgnoreChanel(list)
  if not list or type(list) ~= "table" then
    return true
  end
  local apiId = GetClientInfo():getApiId()
  for k, v in pairs(list) do
    if v == apiId then
      return false
    end
  end
  return true
end

function MinieduRemind_IsOfftime(rtime)
  if not rtime or type(rtime) ~= "number" then
    return false
  end
  local code, login_check_form, off_time = MinieduRemind_GetOfftime()
  if code == ErrorCode.OK and off_time and 0 < off_time then
    local curTime = AccountManager:getSvrTime() or os.time()
    local tb = os.date("*t", curTime)
    local curT = tonumber(tb.hour) * 3600 + tonumber(tb.min) * 60 + tonumber(tb.sec)
    local last_on_time = off_time - curT
    if last_on_time < rtime * 60 then
      return true
    end
  end
  return false
end

function MinieduRemind_GetOfftime()
  local off_time
  local allow_login_flag = true
  local allow_login_time_flag = true
  local ApiID = LuaInterface:getApiId()
  local login_check_form = {
    is_channel_realname_pass = 0,
    channel_isrealname = 0,
    channel_age = 0,
    is_realname_conf = 1,
    is_realname_pass = 0,
    tips = ns_version and ns_version.limit_rule_login and ns_version.limit_rule_login.tips_msg or "\228\186\178\231\136\177\231\154\132\229\134\146\233\153\169\229\174\182\239\188\140\230\160\185\230\141\174\229\155\189\229\174\182\230\184\184\230\136\143\233\152\178\230\178\137\232\191\183\232\167\132\229\174\154\239\188\14018\229\178\129\228\187\165\228\184\139\231\154\132\230\156\170\230\136\144\229\185\180\228\186\186\228\187\133\232\131\189\229\156\168\230\179\149\229\174\154\232\138\130\229\129\135\230\151\165\229\146\140\230\175\143\229\145\168\228\186\148\227\128\129\229\145\168\229\133\173\227\128\129\229\145\168\230\151\16520:00 ~ 21:00\231\142\169\230\184\184\230\136\143\227\128\130",
    is_channel_pass = 1
  }
  
  local function get_week_day(wday)
    if wday then
      if 7 == wday then
        return 6
      elseif 6 == wday then
        return 5
      elseif 5 == wday then
        return 4
      elseif 4 == wday then
        return 3
      elseif 3 == wday then
        return 2
      elseif 2 == wday then
        return 1
      elseif 1 == wday then
        return 7
      end
    end
    return 0
  end
  
  local code, info = AccountManager:realname_get_age()
  if code ~= ErrorCode.OK then
    return false
  end
  local age = 0
  if info.status == "authed" then
    age = info.age or 1
  elseif info.status == "not_auth_yet" then
    return false
  end
  if ns_version and ns_version.limit_rule_login_open and 1 == ns_version.limit_rule_login_open then
    if ns_version.limit_rule_login and ns_version.limit_rule_login.limit_rule then
      local curTime = AccountManager:getSvrTime() or os.time()
      local tb = os.date("*t", curTime)
      local wday = get_week_day(tonumber(tb.wday))
      local cdate = os.date("%Y-%m-%d", curTime)
      local curT = tonumber(tb.hour) * 3600 + tonumber(tb.min) * 60 + tonumber(tb.sec)
      local limit_rule_list = ns_version.limit_rule_login.limit_rule
      for irule = 1, #limit_rule_list do
        local login_min_age = limit_rule_list[irule]["login_min_age_" .. ApiID]
        if login_min_age and age <= login_min_age then
          login_check_form.tips = limit_rule_list[irule]["login_min_age_" .. ApiID .. "_tips"] or "\228\186\178\231\136\177\231\154\132\229\134\146\233\153\169\229\174\182\239\188\140\230\160\185\230\141\174\229\155\189\229\174\182\230\179\149\229\190\139\232\167\132\229\174\154\239\188\14014\229\178\129\228\187\165\228\184\139\230\156\170\230\136\144\229\185\180\228\186\186\231\142\169\230\184\184\230\136\143\233\156\128\231\187\143\229\174\182\233\149\191\229\144\140\230\132\143\239\188\140\231\165\157\229\188\128\229\191\131\231\148\159\230\180\187\239\188\140\229\129\165\229\186\183\230\136\144\233\149\191\227\128\130"
          return ErrorCode.FAILED, login_check_form
        end
        if age >= limit_rule_list[irule].age.min and age <= limit_rule_list[irule].age.max then
          allow_login_flag = false
          allow_login_time_flag = false
          for iallow_week_day = 1, #limit_rule_list[irule].allow_week_day do
            if wday == limit_rule_list[irule].allow_week_day[iallow_week_day] then
              allow_login_flag = true
              break
            end
          end
          for iallow_day = 1, #limit_rule_list[irule].allow_day do
            if limit_rule_list[irule].allow_day[iallow_day] == cdate then
              allow_login_flag = true
              break
            end
          end
          for inot_allow_day = 1, #limit_rule_list[irule].not_allow_day do
            if limit_rule_list[irule].not_allow_day[inot_allow_day] == cdate then
              allow_login_flag = false
              break
            end
          end
          if true == allow_login_flag then
            for iallow_time = 1, #limit_rule_list[irule].allow_time do
              local allow_time_list = limit_rule_list[irule].allow_time[iallow_time]
              local minT = string.sub(allow_time_list.min, 1, 2) * 3600 + string.sub(allow_time_list.min, 4, 5) * 60
              local maxT = string.sub(allow_time_list.max, 1, 2) * 3600 + string.sub(allow_time_list.max, 4, 5) * 60
              if curT >= minT and curT <= maxT then
                allow_login_time_flag = true
                off_time = maxT
              end
            end
          end
          break
        else
          allow_login_flag = true
          allow_login_time_flag = true
        end
      end
    end
    if allow_login_flag == true and allow_login_time_flag == true then
      login_check_form.is_realname_pass = 0
      login_check_form.is_channel_realname_pass = 1
      return ErrorCode.OK, login_check_form, off_time
    else
      return ErrorCode.FAILED, login_check_form
    end
  else
    login_check_form.is_realname_pass = 1
    return ErrorCode.OK, login_check_form, off_time
  end
end

function MinieduRemind_OnStartClick(enterGameCb)
  local function goMinieduCb(linksData)
    local url = linksData.link_phone
    
    if GetClientInfo():isPC() then
      url = linksData.link_windows
    end
    open_http_link(url)
  end
  
  local isRemindTime = false
  local rtime = 0
  local msg = ""
  local linksData
  if ns_version and ns_version.miniedu_remindcfg then
    local isOpenWindow = ns_version.miniedu_remindcfg.openwindow == 1
    rtime = ns_version.miniedu_remindcfg.remain_time
    msg = ns_version.miniedu_remindcfg.msg_content
    linksData = ns_version.miniedu_remindcfg.links_data
    if isOpenWindow then
      local isIgnoreChannel = MinieduRemind_IsIgnoreChanel(ns_version.miniedu_remindcfg.ignore_channel)
      if isIgnoreChannel then
        isRemindTime = MinieduRemind_IsOfftime(rtime)
      end
    end
  end
  local gameMode = 0
  if CreateWorldData.CurGameMode == 2 then
    gameMode = 1
  elseif CurNewWorldType == 4 then
    gameMode = 2
  end
  local isRemindgameMode = gameMode == 1 or gameMode == 2
  if isRemindgameMode and isRemindTime then
    MessageBox(66, msg, function(btn)
      if btn == "left" then
        if enterGameCb then
          enterGameCb()
        end
        standReportEvent("402", "MINI_CREATEWORLD_CREATIVEUSERPOP_1", " Stay", "click", {
          standby1 = tostring(gameMode)
        })
      else
        goMinieduCb(linksData)
        standReportEvent("402", "MINI_CREATEWORLD_CREATIVEUSERPOP_1", "Ok", "click", {
          standby1 = tostring(gameMode)
        })
      end
    end)
    standReportEvent("402", "MINI_CREATEWORLD_CREATIVEUSERPOP_1", "Pop", "view", {
      standby1 = tostring(gameMode)
    })
    standReportEvent("402", "MINI_CREATEWORLD_CREATIVEUSERPOP_1", "Ok", "view", {
      standby1 = tostring(gameMode)
    })
    standReportEvent("402", "MINI_CREATEWORLD_CREATIVEUSERPOP_1", " Stay", "view", {
      standby1 = tostring(gameMode)
    })
  elseif enterGameCb then
    enterGameCb()
  end
end

function CreateWorldFrameStartBtn_OnClick(callback, userData)
  if CreateMapGuideStep == 3 then
    CreateMapGuideStep = 4
    CreateMapGuide()
  end
  local CreateWorldData = GetCreateWorldData()
  local guideControl = GetInst("ForceGuideStepControl")
  if guideControl and guideControl:GetOpenForceGuide() and 1 == CreateWorldData.CurGameMode and CreateWorldData.SurvivalMode.DifficultyModeIndex == 1 then
    local edit = getglobal("CreateWorldFrameParamFrame1NameEdit")
    local worldName = edit:GetText()
    if CheckFilterString(worldName) then
      return
    end
    guideControl:SetNeedForceGuide(true)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/c_ingame",
      "miniui/miniworld/Novice_guidance"
    })
    GetInst("MiniUIManager"):OpenUI("GuidenMain", "miniui/miniworld/adventure", "GuidenMainAutoGen", {callback = callback, userData = userData})
    guideControl:ReportCheckpointEvent(1, 1)
  else
    __CreateWorldFrameStartBtn_OnClick(callback, userData)
  end
end

function __CreateWorldFrameStartBtn_OnClick_Universe(callback, userData)
  local worldType = CreateWorldData.CurGameMode
  if 1 == CreateWorldData.CurGameMode then
    worldType = CreateWorldParamTable[CreateWorldData.SurvivalMode.DifficultyModeIndex].Value
  elseif 2 == CreateWorldData.CurGameMode then
    worldType = 1
  end
  InsertStandReportGameOpenParamArg({
    sceneid = CreateWorldSID,
    cardid = CreateWorldCID.NorMod,
    compid = CreateWorldOID.StartGame,
    standby1 = "11" .. worldType
  })
  print("\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>1 CreateWorldSID", CreateWorldSID)
  print("\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>NorMod", CreateWorldCID.NorMod)
  print("\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>StartGame", CreateWorldOID.StartGame)
  if CreateWorldData.ShowConfig then
    GetInst("OverseaGuideMgr"):SetReportType(1)
    local CreateWorldTempCID = CreateWorldData.CurGameMode == 1 and CreateWorldCID.AdvenModSet or CreateWorldCID.CreateModSet
    standReportEvent(CreateWorldSID, CreateWorldTempCID, CreateWorldOID.StartGame, CreateWorldEID.Click)
    if CreateWorldTempCID == "MINI_CREATEWORLD__NORMALMODE_1" then
      ReportEventToAppsFlyer(CreateWorldSID, CreateWorldTempCID, CreateWorldOID.StartGame, CreateWorldEID.Click)
    end
    InsertStandReportGameOpenParamArg({cardid = CreateWorldTempCID})
    if setReportParamsCache then
      setReportParamsCache(CreateWorldSID, CreateWorldTempCID, CreateWorldOID.StartGame, g_stat_game_src.archive_new_to_single)
    end
  else
    if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
      local curGuideData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
      if curGuideData and curGuideData.meta.type == "startgameguide" then
        local tb = {}
        tb.standby1 = curGuideData.meta.type
        local guideReport = GetInst("GuideReport")
        tb.standby2 = curGuideData.stepIndex
        guideReport:ReportData("Next", "click", tb)
      end
    end
    standReportEvent(CreateWorldSID, CreateWorldCID.NorMod, CreateWorldOID.StartGame, CreateWorldEID.Click)
    ReportEventToAppsFlyer(CreateWorldSID, CreateWorldCID.NorMod, CreateWorldOID.StartGame, CreateWorldEID.Click)
    if setReportParamsCache then
      setReportParamsCache(CreateWorldSID, CreateWorldCID.NorMod, CreateWorldOID.StartGame, g_stat_game_src.archive_new2_to_single)
    end
  end
  if 1 == CreateWorldData.CurGameMode then
    local uin = AccountManager:getUin()
    local keyName = "GuideMap_" .. tostring(uin)
    setkv(keyName, 0)
    local inst = GetInst("OverseaGuideMgr")
    if inst then
      local haveGuideMap = inst:CheckHaveGuideMap()
      if haveGuideMap then
        local uin = AccountManager:getUin()
        local keyName = "HaveGuide_" .. tostring(uin)
        if GetClientInfo():getGameData(keyName) == 0 then
          local function callBack(str, data)
            if str == "right" then
              standReportEvent("402", "MINI_CREATEWORLD__NORMALMODE_1", "Guide_yes_button", "click")
              
              inst:EnterGuideWorld(callback, userData, true)
              return
            else
              standReportEvent("402", "MINI_CREATEWORLD__NORMALMODE_1", "Guide_no_button", "click")
              CJSJ_CheateWorld(callback, userData)
              CreateWorldStatistics()
            end
          end
          
          MessageBox(69, GetS(55261), callBack)
          standReportEvent("402", "MINI_CREATEWORLD__NORMALMODE_1", "Guide_unfinish_popup", "view")
          GetClientInfo():setGameData(keyName, 1)
          return
        end
      end
    end
  end
  CJSJ_CheateWorld(callback, userData)
  CreateWorldStatistics()
  GetInst("MiniUIManager"):CloseUI("MapArchiveListAutoGen")
end

function __CreateWorldFrameStartBtn_OnClick(callback, userData)
  local function enterGameCb()
    if isAbroadEvn() then
      return __CreateWorldFrameStartBtn_OnClick_Universe(callback, userData)
    end
    local worldType = CreateWorldData.CurGameMode
    local cardid = CreateWorldCID.NorMod
    if 1 == CreateWorldData.CurGameMode then
      worldType = CreateWorldParamTable[CreateWorldData.SurvivalMode.DifficultyModeIndex].Value
      if IsShowFguiStartMain() then
        standReportEvent("15", "XSELECT_GAME", "XCWOpengame", "click", {standby1 = "1"})
      end
      cardid = "MINI_CREATEWORLD__ADVENTURE_1"
    elseif 2 == CreateWorldData.CurGameMode then
      worldType = 1
      if IsShowFguiStartMain() then
        standReportEvent("15", "XSELECT_GAME", "XCWOpengame", "click", {standby1 = "0"})
      end
      cardid = "MINI_CREATEWORLD__CREATE_1"
    end
    standReportGameOpenParam = {
      sceneid = CreateWorldSID,
      cardid = cardid,
      compid = CreateWorldOID.StartGame,
      standby1 = "11" .. worldType
    }
    if CreateWorldData.ShowConfig then
      local CreateWorldTempCID = CreateWorldData.CurGameMode == 1 and CreateWorldCID.AdvenModSet or CreateWorldCID.CreateModSet
      standReportEvent(CreateWorldSID, CreateWorldTempCID, CreateWorldOID.StartGame, CreateWorldEID.Click)
      standReportGameOpenParam.cardid = CreateWorldTempCID
      if GetInst("ReportGameDataManager") then
        GetInst("ReportGameDataManager"):NewGameLoadParam(CreateWorldSID, CreateWorldTempCID, CreateWorldOID.StartGame)
      end
    else
      standReportEvent(CreateWorldSID, cardid, CreateWorldOID.StartGame, CreateWorldEID.Click)
      if GetInst("ReportGameDataManager") then
        GetInst("ReportGameDataManager"):NewGameLoadParam(CreateWorldSID, cardid, CreateWorldOID.StartGame)
      end
    end
    GetInst("ReportGameDataManager"):SetGameMapOwn(GetInst("ReportGameDataManager"):GetGameMapOwnDefine().myMap)
    GetInst("ReportGameDataManager"):SetGameNetType(GetInst("ReportGameDataManager"):GetGameNetTypeDefine().singleMode)
    GetInst("ReportGameDataManager"):SetGameMapMode(worldType)
    CJSJ_CheateWorld()
    CreateWorldStatistics()
  end
  
  MinieduRemind_OnStartClick(enterGameCb)
end

function CreateWorldStatistics(param)
  local worldType = CurNewWorldType
  if worldType == -1 then
    worldType = 0
  end
  local roomType = 0
  local terrainModeType = 0
  local terrainType = 0
  local haveComponent = 0
  local haveMod = 0
  local haveCode = 0
  local haveModify = 0
  local haveSet = 0
  if worldType == 0 then
    roomType = CreateWorldData.SurvivalMode.DifficultyModeIndex
    terrainModeType = CreateWorldData.SurvivalMode.TerrainModeIndex
    terrainType = FlatTerrainTypeList[CreateWorldData.SurvivalMode.FlatTerrainIndex]
    haveComponent = creatingWorldModInfo and 0 < creatingWorldModInfo.componentCount and 1 or 0
    haveMod = creatingWorldModInfo and 0 < creatingWorldModInfo.modCount and 1 or 0
    haveSet = CreateWorldHaveSet()
    haveCode = CreateWorldData.SurvivalMode.IsUseRandomTerrainSeed and 1 or 0
    haveModify = CreateWorld_IsModifyTerrain and 1 or 0
  elseif worldType == 1 then
    roomType = 0
    terrainModeType = CreateWorldData.CreateMode.TerrainModeIndex
    terrainType = FlatTerrainTypeList[CreateWorldData.CreateMode.FlatTerrainIndex]
    haveComponent = 0
    haveMod = 0
    haveSet = CreateWorldHaveSet()
    haveCode = CreateWorldData.CreateMode.IsUseRandomTerrainSeed and 1 or 0
    haveModify = 0
  elseif worldType == 4 then
    roomType = 0
    if param then
      terrainModeType = param.terrainModeType
      terrainType = param.terrainType
      haveComponent = param.haveComponent
      haveMod = param.haveMod
      haveSet = CreateWorldHaveSet(param.haveSet)
      haveCode = param.haveCode
      haveModify = param.haveModify
    end
  end
  print("\230\137\147\229\141\176\229\136\155\229\187\186\228\184\150\231\149\140\231\187\159\232\174\161\228\191\161\230\129\175")
  print("worldType: " .. worldType)
  print("roomType: " .. roomType)
  print("terrainModeType: " .. terrainModeType)
  print("terrainType: " .. terrainType)
  print("haveComponent: " .. haveComponent)
  print("haveMod: " .. haveMod)
  print("haveCode: " .. haveCode)
  print("haveModify: " .. haveModify)
  print("haveSet: " .. haveSet)
end

function CreateWorldSetIsModifyTerrain(isModifyTerrain)
  CreateWorld_IsModifyTerrain = isModifyTerrain
end

function CreateWorldHaveSet(paramHaveSet)
  local haveSet = 0
  local worldType = CurNewWorldType
  if worldType == -1 then
    worldType = 0
  end
  if worldType == 0 then
    local defaultName = AccountManager:getNickName() .. GetS(59)
    local defaultRoomType = 1
    local defaultTerrainModeType = 4
    local defaultHaveCode = 0
    local curName = getglobal("CreateWorldFrameParamFrame1NameEdit"):GetText()
    if string.len(curName) == 0 then
      curName = AccountManager:getNickName() .. GetS(59)
    end
    local curRoomType = CreateWorldData.SurvivalMode.DifficultyModeIndex
    local curTerrainModeType = CreateWorldData.SurvivalMode.TerrainModeIndex
    local curHaveCode = CreateWorldData.SurvivalMode.IsUseRandomTerrainSeed and 1 or 0
    if defaultName ~= curName or defaultRoomType ~= curRoomType or defaultTerrainModeType ~= curTerrainModeType or defaultHaveCode ~= curHaveCode then
      haveSet = 1
    end
  elseif worldType == 1 then
    local defaultName = AccountManager:getNickName() .. GetS(60)
    local defaultTerrainModeType = 4
    local defaultHaveCode = 0
    local curName = getglobal("CreateWorldFrameParamFrame2NameEdit"):GetText()
    if string.len(curName) == 0 then
      curName = AccountManager:getNickName() .. GetS(60)
    end
    local curTerrainModeType = CreateWorldData.CreateMode.TerrainModeIndex
    local curHaveCode = CreateWorldData.CreateMode.IsUseRandomTerrainSeed and 1 or 0
    if defaultName ~= curName or defaultTerrainModeType ~= curTerrainModeType or defaultHaveCode ~= curHaveCode then
      haveSet = 1
    end
  elseif worldType == 4 then
    haveSet = paramHaveSet
  end
  return haveSet
end

function CreateWorldFrameParamFrame1NameEdit_OnFocusLost()
end

function CreateWorldFrameParamFrame2NameEdit_OnFocusLost()
end

function CreateWorldFrame_OnEnterPressed()
  CJSJ_CheateWorld()
end

function CreateWorldFrameCheckBoxAddDefaultMod_OnClick()
  local tick = getglobal("CreateWorldFrameParamFrame1FreeModeParamFrameCheckboxAddDefaultModTick")
  if tick:IsShown() then
    tick:Hide()
  else
    tick:Show()
  end
end

RegulationsTipsFrameAlpha = 0

function RegulationsTipsFrame_OnLoad()
  this:setUpdateTime(0.1)
end

function RegulationsTipsFrame_OnUpdate()
  RegulationsTipsFrameAlpha = RegulationsTipsFrameAlpha - 0.02
  if RegulationsTipsFrameAlpha > 1 or RegulationsTipsFrameAlpha < 0 then
    RegulationsTipsFrameAlpha = 1
  end
  if RegulationsTipsFrameAlpha < 0.4 then
    getglobal("RegulationsTipsFrameBkg"):SetBlendAlpha(RegulationsTipsFrameAlpha)
    getglobal("RegulationsTipsFrameTitle"):SetBlendAlpha(RegulationsTipsFrameAlpha)
  end
  if RegulationsTipsFrameAlpha < 0.03 then
    getglobal("RegulationsTipsFrame"):Hide()
  end
end

function RegulationsTipsFrame_OnShow()
  if isAbroadEvn() and IsUIFrameShown("RegulationsTipsFrame") then
    getglobal("RegulationsTipsFrame"):Hide()
  end
  RegulationsTipsFrameAlpha = 1
  getglobal("RegulationsTipsFrameBkg"):SetBlendAlpha(RegulationsTipsFrameAlpha)
  getglobal("RegulationsTipsFrameTitle"):SetBlendAlpha(RegulationsTipsFrameAlpha)
  GetMusicManager():PlaySound2D("sounds/ui/info/guide_get.ogg", 1)
end

function RegulationsTipsFrame_OnHide()
  RegulationsTipsFrameAlpha = 0
end

function AdvancedPhysicsSwitchBtn_OnClick(...)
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
  if CreateWorldData.CurGameMode == 1 then
    CreateWorldData.SurvivalMode.AdvancedPhysics = true
  else
    CreateWorldData.CreateMode.AdvancedPhysics = true
  end
  CreateWorldFrameUpdate()
end

function GetCreateWorldData()
  return CreateWorldData
end

function SetCreateWorldData(value)
  CreateWorldData = value
end

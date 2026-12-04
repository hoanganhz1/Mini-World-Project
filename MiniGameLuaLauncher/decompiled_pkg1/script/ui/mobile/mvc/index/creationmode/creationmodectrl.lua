local CreationModeCtrl = Class("CreationModeCtrl", ClassList.UIBaseCtrl)

function CreationModeCtrl:Create(param)
  return ClassList.CreationModeCtrl.new(param)
end

function CreationModeCtrl:Start()
  self:PreStart()
  self.model:SetIsUseRandomTerrainSeed(false)
  self.view:SetTitle()
  self.view:RuleBoxResetOffsetPos()
  if self.model:GetIsNeedInit() then
    self.model:SetIsNeedInit(false)
    self:SetDefaultRule()
    getglobal("CreationRuleBoxTerrain2Tips"):Hide()
  end
  self.view:ShowDefaultNickName()
  self:UpdateMapModInfo()
end

function CreationModeCtrl:Refresh()
  standReportEvent("10001", "CONTENT_PAGE_1_DEVELOPERMODE_1", nil, "view")
  standReportEvent("10001", "CONTENT_PAGE_1_DEVELOPERMODE_1", "Default", "view")
  local eventTb = {}
  eventTb.standby1 = self.model.startGameStandby1
  standReportEvent("10001", "CONTENT_PAGE_1_DEVELOPERMODE_1", "Startgame", "view", eventTb)
end

function CreationModeCtrl:Init()
  if GetClientInfo():getApiId() ~= 999 then
    getglobal("CreationRuleBoxAdvancedPhysics"):Hide()
    getglobal("CreationRuleBoxPlane"):SetHeight(852)
  end
end

function CreationModeCtrl:Reset()
end

function CreationModeCtrl:PreStart()
  local rows = math.ceil(self.model:GetLandformsMaxNum() / 4)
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
    2075
  }
  local t_MosterSetSid = {696, 697}
  local t_TerrainStringSid = {
    682,
    683,
    684,
    4544
  }
  for i = 1, rows do
    for j = 1, 4 do
      local index = (i - 1) * 4 + j
      if index <= self.model:GetLandformsMaxNum() then
        self.view:SetLandformsPoint(index, (j - 1) * 200 + 125, (i - 1) * 41 + 13)
        self.view:SetLandformsName(index, GetS(t_LandformsSetSid[index]))
      end
    end
  end
  for i = 1, 2 do
    self.view:SetMonsterPoint(i, (i - 1) * 200 + 125, 13)
    self.view:SetMonsterName(i, GetS(t_MosterSetSid[i]))
  end
  for i = 1, #t_TerrainStringSid do
    self.view:SetTerrainName(i, GetS(t_TerrainStringSid[i]))
  end
end

function CreationModeCtrl:SeedSwitchBtn_OnClick()
  local switchName = this:GetName()
  local state = false
  local retState = TemplateSwitchBtn_OnClick(switchName, true)
  if retState == 0 then
    state = false
  else
    state = true
  end
  self:CreateWorldRuleFrameSeedSwitchBtnState(state)
end

function CreationModeCtrl:UpdateMapModInfo()
  self.view:UpdateMapModInfo(self.model:GetModInfo())
end

function CreationModeCtrl:SetDefaultRule()
  getglobal("CreationRuleBoxMapSizeLongEdit"):Clear()
  getglobal("CreationRuleBoxMapSizeWidthEdit"):Clear()
  self:SetWorldTerrain(1, 1)
  for i = 1, self.model:GetLandformsMaxNum() do
    local tick = getglobal("CreationRuleBoxLandforms" .. i .. "Tick")
    if not tick:IsShown() then
      tick:Show()
    end
  end
  for i = 1, 2 do
    local tick = getglobal("CreationRuleBoxMonster" .. i .. "Tick")
    if not tick:IsShown() then
      tick:Show()
    end
  end
end

function CreationModeCtrl:WorldRuleCheckBtnTemplate_OnClick()
  local btnName = this:GetName()
  local tick = getglobal(this:GetName() .. "Tick")
  if string.find(btnName, "Landforms") then
    local optional = this:GetClientUserData(0)
    if optional == 1 then
      ShowGameTips(GetS(698), 3)
      return
    elseif self:IsOneChooseLandforms() and tick:IsShown() then
      ShowGameTips(GetS(740), 3)
      return
    end
  elseif string.find(btnName, "FlatTerrain") then
    local id = this:GetClientID()
    Log("FlatTerrain: id = " .. id)
    self:CreationRule_FlatTerrainCheckBtnState(id)
    return
  elseif string.find(btnName, "Monster") then
  end
  if tick:IsShown() then
    tick:Hide()
  else
    tick:Show()
  end
end

function CreationModeCtrl:IsOneChooseLandforms()
  local num = 0
  for i = 1, self.model:GetLandformsMaxNum() do
    local tick = getglobal("CreationRuleBoxLandforms" .. i .. "Tick")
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

function CreationModeCtrl:CreationRule_FlatTerrainCheckBtnState(id)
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
    self.view:SetTerrainCheckBtnName(i, GetS(FlatTerrainTable[i]))
    if i == id then
      self.view:IsShowTerrainCheckBtnTick(i, true)
      self.model:SetFlatTerrainIndex(id)
      self.model:SetWorldTerrainType(terrainTypeList[id])
    else
      self.view:IsShowTerrainCheckBtnTick(i, false)
    end
  end
end

function CreationModeCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close("CreationMode")
end

function CreationModeCtrl:NameEdit_OnEnterPressed()
  self:CreateBtn_OnClick()
end

function CreationModeCtrl:MapSizeWidthEdit_OnFocusLost()
  self:Edit_OnFocusLost(getglobal("CreationRuleBoxMapSizeWidthEdit"))
end

function CreationModeCtrl:MapSizeLongEdit_OnFocusLost()
  self:Edit_OnFocusLost(getglobal("CreationRuleBoxMapSizeLongEdit"))
end

function CreationModeCtrl:Edit_OnFocusLost(edit)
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
end

function CreationModeCtrl:Terrain1_OnClick()
  if self.model:GetWorldTerrainType() ~= 1 then
    self:SetWorldTerrain(1, 1)
  end
end

function CreationModeCtrl:Terrain2_OnClick()
  self:SetWorldTerrain(0, 2)
end

function CreationModeCtrl:Terrain3_OnClick()
  if self.model:GetWorldTerrainType() ~= 4 then
    self:SetWorldTerrain(4, 3)
  end
end

function CreationModeCtrl:Terrain4_OnClick()
  if self.model:GetWorldTerrainType() ~= 5 then
    self:SetWorldTerrain(5, 4)
  end
end

function CreationModeCtrl:SetWorldTerrain(type, index)
  getglobal("CreationRuleBoxTerrain2Tips"):Hide()
  self.model:SetWorldTerrainType(type)
  self.view:SetWorldTerrainByIndex(index)
  self:SetLandformsOptional(type)
  self:CreateWorldRule_UpdateTerrainSet(index)
end

function CreationModeCtrl:CreateWorldRule_UpdateTerrainSet(curTerrainIndex)
  self.model:SetCurTerrainIndex(curTerrainIndex)
  self.view:UpdateTerrainSetBtn(curTerrainIndex, self.model:GetTerrainParam().paramFrames)
  if curTerrainIndex == 2 then
    local FlatTerrainIndex = self.model:GetTerrainParam().FlatTerrainIndex
    self:CreateWorldRule_FlatTerrainCheckBtnState(FlatTerrainIndex)
  end
  local IsUseSeed = self.model:GetTerrainParam().IsUseRandomTerrainSeed
  self:CreateWorldRuleFrameSeedSwitchBtnState(IsUseSeed)
end

function CreationModeCtrl:CreateWorldRuleFrameSeedSwitchBtnState(bIsOpen)
  local seedFrame = getglobal("CreationRuleBoxTerrainRandomTerrainParamFrameSeedEditFrame")
  local switchName = "SurvivalModeParamFrame1RandomTerrainParamFrameSeedSwitch"
  if bIsOpen then
    seedFrame:Show()
    self:TemplateSwitchBtn_SetState(switchName, 1, true)
  else
    seedFrame:Hide()
    self:TemplateSwitchBtn_SetState(switchName, 0, true)
  end
  self.model:SetIsUseRandomTerrainSeed(bIsOpen)
end

function CreationModeCtrl:TemplateSwitchBtn_SetState(switchName, bIsOpen, bShowBtnName)
  local point = getglobal(switchName .. "Point")
  local name = getglobal(switchName .. "Name")
  if bIsOpen == 1 then
    point:SetPoint("right", switchName, "right", 0, 0)
    if bShowBtnName then
      name:SetPoint("center", switchName .. "Point", "center", 0, 0)
      getglobal(switchName .. "Name"):SetText(GetS(21742))
    end
  else
    point:SetPoint("left", switchName, "left", -2, 0)
    if bShowBtnName then
      name:SetPoint("center", switchName .. "Point", "center", 0, 0)
      getglobal(switchName .. "Name"):SetText(GetS(21743))
    end
  end
end

function CreationModeCtrl:CreateWorldRule_FlatTerrainCheckBtnState(id)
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
    local btnUI = "CreationRuleBoxTerrainFlatTerrainParamFrameCheckbox" .. i
    local tick = getglobal(btnUI .. "Tick")
    local name = getglobal(btnUI .. "Name")
    name:SetText(GetS(FlatTerrainTable[i]))
    if i == id then
      tick:Show()
      self.model:SetFlatTerrainIndex(id)
      self.model:SetWorldTerrainType(terrainTypeList[id])
    else
      tick:Hide()
    end
  end
end

function CreationModeCtrl:SetLandformsOptional(type)
  for i = 1, self.model:GetLandformsMaxNum() do
    local landforms = getglobal("CreationRuleBoxLandforms" .. i)
    local tick = getglobal("CreationRuleBoxLandforms" .. i .. "Tick")
    if self:IsLandformsOptional(type, i) then
      landforms:SetClientUserData(0, 0)
      tick:Show()
    else
      landforms:SetClientUserData(0, 1)
      tick:Hide()
    end
  end
end

function CreationModeCtrl:IsLandformsOptional(type, index)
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

function CreationModeCtrl:ChooseModBtn_OnClick()
  FrameStack.reset()
  local args = {
    editmode = 3,
    uuid = self.model:GetModInfo().defaultMapModUuid
  }
  if UseNewModsLib then
    args.isnew = true
    args.enterType = 3
    FrameStack.enterNewFrame("ModsLib", args, OnCreationModeMapModFinished)
  else
    FrameStack.enterNewFrame("MyModsEditorFrame", args, OnCreationModeMapModFinished)
  end
end

function OnCreationModeMapModFinished(leavingframe, userdata)
  local selfCtrl = GetInst("UIManager"):GetCtrl("CreationMode")
  local creatingWorldModInfo = selfCtrl.model:GetModInfo()
  if creatingWorldModInfo then
    local duration = 0.3
    local interval = 0.15
    if creatingWorldModInfo.componentCount ~= leavingframe.componentCount then
      selfCtrl.model:SetModInfoComponentCount(leavingframe.componentCount)
      AnimMgr:playBlink("WorldRuleBoxModDesc1", duration, interval)
    end
    if creatingWorldModInfo.modCount ~= leavingframe.modCount then
      selfCtrl.model:SetModInfoModCount(leavingframe.modCount)
      AnimMgr:playBlink("WorldRuleBoxModDesc2", duration, interval)
    end
  end
  selfCtrl:UpdateMapModInfo()
end

function CreationModeCtrl:GetCreatingWorldModeInfo()
  return self.model:GetModInfo()
end

function CreationModeCtrl:AdvancedPhysicsSwitchBtn_OnClick(...)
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

function CreationModeCtrl:GuideArrow_OnUpdate()
  local changeSpeed = 4
  local changeOffset = changeSpeed
  local curOffset = 0
  local arrow = getglobal("CreationModeGuideArrow")
  curOffset = curOffset + changeOffset
  if 20 < curOffset then
    curOffset = 15
    changeOffset = -changeSpeed
  elseif curOffset <= 0 then
    curOffset = 0
    changeOffset = changeSpeed * 0.5
  end
  arrow:SetPoint("bottomright", "CreationRuleBox", "bottomright", 0, -(curOffset + 2))
  if getglobal("CreationRuleBox"):getCurOffsetY() < -190 then
    getglobal("CreationModeGuideArrow"):Hide()
    AccountManager:setNoviceGuideState("guidechoosemod", true)
  end
end

function CreationModeCtrl:ResetBtn_OnClick()
  standReportEvent("10001", "CONTENT_PAGE_1_DEVELOPERMODE_1", "Default", "click")
  self:SetDefaultRule()
end

function CreationModeCtrl:GetWorldRuleLandformsBit()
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
    BIOME_RAINFOREST
  }
  local landformsBit = 0
  for i = 1, self.model:GetLandformsMaxNum() do
    local tick = getglobal("CreationRuleBoxLandforms" .. i .. "Tick")
    if not tick:IsShown() then
      landformsBit = landformsBit + 2 ^ t_LandformsBit[i]
    end
  end
  return landformsBit
end

function CreationModeCtrl:CreateBtn_OnClick()
  local eventTb = {}
  eventTb.standby1 = self.model.startGameStandby1
  standReportEvent("10001", "CONTENT_PAGE_1_DEVELOPERMODE_1", "Startgame", "click", eventTb)
  InsertStandReportGameOpenParamArg({
    standby1 = self.model.startGameStandby1
  })
  local worldName = getglobal("CreationRuleBoxMapNameEdit"):GetText()
  if CheckFilterString(worldName) then
    return
  end
  if worldName == "" then
    worldName = getglobal("CreationRuleBoxMapNameEdit"):GetDefaultText()
  end
  local long = getglobal("CreationRuleBoxMapSizeLongEdit"):GetText()
  if long == "" then
    long = 0
  end
  local width = getglobal("CreationRuleBoxMapSizeWidthEdit"):GetText()
  if width == "" then
    width = 0
  end
  local landformsBit = self:GetWorldRuleLandformsBit()
  local monBit = 0
  if not getglobal("CreationRuleBoxMonster1Tick"):IsShown() then
    monBit = monBit + 2
  end
  if not getglobal("CreationRuleBoxMonster2Tick"):IsShown() then
    monBit = monBit + 1
  end
  local modUUids = GetSelectedModTable()
  for i = 1, #modUUids do
    ModMgr:markForAddMod(modUUids[i])
  end
  local seedEditUI = "CreationRuleBoxTerrainRandomTerrainParamFrameSeedEditFrameEdit"
  local seedEditObj = getglobal(seedEditUI)
  local mapSeed = ""
  local WorldTerrainType = self.model:GetWorldTerrainType()
  if WorldTerrainType == 1 then
    if self.model:GetTerrainParam().IsUseRandomTerrainSeed then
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
  InsertStandReportGameOpenParamArg({
    standby1 = self.model.startGameStandby1,
    sceneid = "10001",
    cardid = "CONTENT_PAGE_1_DEVELOPERMODE_1",
    compid = "Startgame"
  })
  GetInst("ReportGameDataManager"):NewGameLoadParam("10001", "CONTENT_PAGE_1_DEVELOPERMODE_1", "Startgame")
  if AccountManager:requestCreateWorld(4, worldName, m_WorldTerrainType, mapSeed, AccountManager:getRoleModel(), long, width, landformsBit, monBit) then
    if not AccountManager:getNoviceGuideState("createworld") then
      AccountManager:setNoviceGuideState("createworld", true)
    end
    StatisticsWorldCreationEvent(4)
    statisticsGameEvent(8003, "%d", 4)
    statisticsGameEvent(8006, "%d", 4)
    getglobal("CreationMode"):Hide()
    self:CloseBtn_OnClick()
    HideMiniContent()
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

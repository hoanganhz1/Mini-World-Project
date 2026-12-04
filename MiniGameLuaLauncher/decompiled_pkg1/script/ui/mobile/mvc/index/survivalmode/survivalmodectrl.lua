local SurvivalModeCtrl = Class("SurvivalModeCtrl", ClassList.UIBaseCtrl)

function SurvivalModeCtrl:Create(param)
  return ClassList.SurvivalModeCtrl.new(param)
end

function SurvivalModeCtrl:Init(param)
  if GetClientInfo():getApiId() ~= 999 then
    getglobal("SurvivalModeParamFrame1AdvancedPhysicsFrame"):Hide()
  end
end

function SurvivalModeCtrl:Start()
  self.model:SurvivalModeReset()
  self:SurvivalModeFrameUpdate()
  self.view:SetTitle()
  self.view:SetPluginTipsDesc()
  local BigPicInfo = self.model:GetBigPicInfo()
  self.view:ShowBigPic(BigPicInfo.nameID, BigPicInfo.descID, BigPicInfo.icon)
  self.view:ShowModTick()
  standReportEvent("10001", "CONTENT_PAGE_1_SURVIVEMODE_1", nil, "view")
  local eventTb = {}
  eventTb.standby1 = "11" .. self.model:GetCreateWorldData().CurGameMode
  standReportEvent("10001", "CONTENT_PAGE_1_SURVIVEMODE_1", "Startgame", "view", eventTb)
end

function SurvivalModeCtrl:Refresh()
end

function SurvivalModeCtrl:Reset()
end

function SurvivalModeCtrl:CloseClicked()
  GetInst("UIManager"):Close("SurvivalMode")
end

function SurvivalModeCtrl:SurvivalModeFrameUpdate()
  local curParamFrame = getglobal("SurvivalModeParamFrame1")
  self.view:ShowParamFrame(curParamFrame)
  local curDifficultyIndex = -1
  local curTerrainIndex = -1
  local docName, flatTerrainIndex, IsUseSeed, IsRandomTerrain, IsFlatTerrain, IsTerrainEdit, IsFreeDifficultyMode, IsUsePhysx
  if self.model:GetCreateWorldData().CurGameMode == 1 then
    curDifficultyIndex = self.model:GetCreateWorldData().SurvivalMode.DifficultyModeIndex
    curTerrainIndex = self.model:GetCreateWorldData().SurvivalMode.TerrainModeIndex
    docName = AccountManager:getNickName() .. GetS(59)
    IsUseSeed = self.model:GetCreateWorldData().SurvivalMode.IsUseRandomTerrainSeed
    IsUsePhysx = self.model:GetCreateWorldData().SurvivalMode.AdvancedPhysics
    if self.model:GetCreateWorldData().SurvivalMode.DifficultyModeIndex == 3 then
      IsFreeDifficultyMode = true
    else
      IsFreeDifficultyMode = false
    end
    self.view:IsShowCustomBtn(IsFreeDifficultyMode)
    if self.model:GetCreateWorldData().SurvivalMode.TerrainModeIndex == 4 then
      IsRandomTerrain = true
      IsFlatTerrain = false
      IsTerrainEdit = false
    elseif self.model:GetCreateWorldData().SurvivalMode.TerrainModeIndex == 5 then
      IsRandomTerrain = false
      IsFlatTerrain = true
      IsTerrainEdit = false
    elseif self.model:GetCreateWorldData().SurvivalMode.TerrainModeIndex == 6 then
      IsRandomTerrain = false
      IsFlatTerrain = false
      IsTerrainEdit = true
    end
    flatTerrainIndex = self.model:GetCreateWorldData().SurvivalMode.FlatTerrainIndex
  else
  end
  self.view:ButtonSetting(curParamFrame, self.model:GetCreateWorldParamTable(), curDifficultyIndex, self.model:GetPromptTable(), curTerrainIndex, self.model:GetPromptTable())
  self.view:SetDefaultEditName(curParamFrame, docName)
  self.view:RandomTerrainParam(curParamFrame, IsRandomTerrain, IsUseSeed)
  self.view:FlatTerrainParam(curParamFrame, IsFlatTerrain, self.model:GetFlatTerrainTable(), flatTerrainIndex)
  self.view:CustomTerrainParam(curParamFrame, IsTerrainEdit)
  self.view:FreeModeFrame(curParamFrame, IsFreeDifficultyMode, self.model:GetCreatingWorldModInfo())
  self.view:AdvancedPhysicsFrame(curParamFrame, IsUsePhysx)
end

function SurvivalModeCtrl:CJSJBtnTemplate_OnClicked()
  local btnID = this:GetClientID()
  if btnID == 3 and not AccountManager:getNoviceGuideState("createmapHighMode") then
    AccountManager:setNoviceGuideState("createmapHighMode", true)
  end
  if self.model:GetCreateWorldData().CurGameMode == 1 then
    if 1 <= btnID and btnID <= 3 then
      if self.model:GetCreateWorldData().SurvivalMode.DifficultyModeIndex == 3 and btnID ~= 3 then
        self.model:GetCreateWorldData().SurvivalMode.TerrainModeIndex = 4
      end
      self.model:GetCreateWorldData().SurvivalMode.DifficultyModeIndex = btnID
      if btnID == 3 and self.model:GetIsLoadedDefaultMod() == false then
        self.model:SetIsLoadedDefaultMod(true)
      end
    end
    if 4 <= btnID and btnID <= 6 then
      self.model:GetCreateWorldData().SurvivalMode.TerrainModeIndex = btnID
    else
    end
  end
  self:SurvivalModeFrameUpdate()
end

function SurvivalModeCtrl:TipDesc_OnMouseEnter()
  self.view:IsShowTipDescFrame(true)
end

function SurvivalModeCtrl:TipDesc_OnMouseLeave()
  self.view:IsShowTipDescFrame(false)
end

function SurvivalModeCtrl:TipDesc_MouseDownUpdate()
  self.view:IsShowTipDescFrame(true)
end

function SurvivalModeCtrl:TipDesc_OnMouseUp()
  self.view:IsShowTipDescFrame(false)
end

function SurvivalModeCtrl:CheckBoxAddDefaultMod_OnClick()
  self.view:CheckBoxAddDefaultMod_OnClick()
end

function SurvivalModeCtrl:TipFrame_OnClick()
  self.view:TipFrame_OnClick()
end

function SurvivalModeCtrl:ChooseModBtn_OnClick()
  FrameStack.reset()
  local args = {
    editmode = 3,
    uuid = self.model:GetCreatingWorldModInfo().defaultMapModUuid
  }
  if UseNewModsLib then
    args.isnew = true
    args.enterType = 3
    FrameStack.enterNewFrame("ModsLib", args, OnSurvivalModeMapModFinished)
  else
    FrameStack.enterNewFrame("MyModsEditorFrame", args, OnSurvivalModeMapModFinished)
  end
end

function OnSurvivalModeMapModFinished(leavingframe, userdata)
  local selfCtrl = GetInst("UIManager"):GetCtrl("SurvivalMode")
  local creatingWorldModInfo = selfCtrl.model:GetCreatingWorldModInfo()
  if creatingWorldModInfo then
    if creatingWorldModInfo.componentCount ~= leavingframe.componentCount then
      selfCtrl.model:SetModInfoComponentCount(leavingframe.componentCount)
    end
    if creatingWorldModInfo.modCount ~= leavingframe.modCount then
      selfCtrl.model:SetModInfoModCount(leavingframe.modCount)
    end
  end
  selfCtrl:SurvivalModeFrameUpdate()
end

function SurvivalModeCtrl:SurvivalModeStartBtn_OnClick()
  if CreateMapGuideStep == 3 then
    CreateMapGuideStep = 4
    CreateMapGuide()
  end
  local eventTb = {}
  eventTb.standby1 = "11" .. self.model:GetCreateWorldData().CurGameMode
  standReportEvent("10001", "CONTENT_PAGE_1_SURVIVEMODE_1", "Startgame", "click", eventTb)
  InsertStandReportGameOpenParamArg({
    standby1 = "11" .. self.model:GetCreateWorldData().CurGameMode
  })
  GetInst("ReportGameDataManager"):SetGameMapOwn(GetInst("ReportGameDataManager"):GetGameMapOwnDefine().myMap)
  GetInst("ReportGameDataManager"):SetGameNetType(GetInst("ReportGameDataManager"):GetGameNetTypeDefine().singleMode)
  GetInst("ReportGameDataManager"):SetGameMapMode(self.model:GetCreateWorldData().CurGameMode)
  self:CreateWorld()
end

function CreateWorldBtn_OnEnterPressed()
  self:CreateWorld()
end

function SurvivalModeCtrl:CreateWorld()
  local worldType, worldName, terraitType, seedName
  local needCopyMod = false
  local CreateWorldData = self.model:GetCreateWorldData()
  local CreateWorldParamTable = self.model:GetCreateWorldParamTable()
  local FlatTerrainTypeList = self.model:GetFlatTerrainTypeList()
  if 1 == CreateWorldData.CurGameMode then
    worldType = 0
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
    local edit = getglobal("SurvivalModeParamFrame1NameEdit")
    worldName = edit:GetText()
    if CheckFilterString(worldName) then
      return
    end
    if string.len(worldName) == 0 then
      worldName = AccountManager:getNickName() .. GetS(59)
    end
    if CreateWorldData.SurvivalMode.IsUseRandomTerrainSeed then
      seedName = getglobal("SurvivalModeParamFrame1RandomTerrainParamFrameSeedEditFrameEdit"):GetText()
    else
      seedName = ""
    end
  end
  if worldType == 6 and getglobal("SurvivalModeParamFrame1FreeModeParamFrameCheckboxAddDefaultModTick"):IsShown() then
    needCopyMod = true
  end
  print("requestCreateWorld param: ", worldType, worldName, terraitType, seedName, AccountManager:getRoleModel())
  self:CloseClicked()
  InsertStandReportGameOpenParamArg({
    standby1 = "11" .. self.model:GetCreateWorldData().CurGameMode,
    sceneid = "10001",
    cardid = "CONTENT_PAGE_1_SURVIVEMODE_1",
    compid = "Startgame"
  })
  GetInst("ReportGameDataManager"):NewGameLoadParam("10001", "CONTENT_PAGE_1_SURVIVEMODE_1", "Startgame")
  if AccountManager:requestCreateWorld(worldType, worldName, terraitType, seedName, AccountManager:getRoleModel(), 0, 0, 0, 0, needCopyMod) then
    getglobal("SurvivalMode"):Hide()
    ShowLoadingFrame()
    if not AccountManager:getNoviceGuideState("createworld") then
      AccountManager:setNoviceGuideState("createworld", true)
    end
    StatisticsWorldCreationEvent(worldType)
    statisticsGameEvent(8003, "%d", worldType)
    statisticsGameEvent(8006, "%d", worldType)
    if CreateMapGuideStep == 4 then
      CreateMapGuideStep = 0
    end
  end
end

function SurvivalModeCtrl:CheckBox_OnClick()
  local btnID = this:GetClientID()
  local btnName = this:GetName()
  local tick = getglobal(this:GetName() .. "Tick")
  local CreateWorldData = self.model:GetCreateWorldData()
  if CreateWorldData.CurGameMode == 1 then
    if btnID == CreateWorldData.SurvivalMode.FlatTerrainIndex then
      return
    end
  elseif btnID == CreateWorldData.CreateMode.FlatTerrainIndex then
    return
  end
  if tick:IsShown() then
    tick:Hide()
  else
    tick:Show()
  end
  self.model:SetFlatTerrainIndex(btnID)
  self:SurvivalModeFrameUpdate()
end

function SurvivalModeCtrl:SwitchBtn_OnClick()
  local switchName = this:GetName()
  local state = false
  local retState = TemplateSwitchBtn_OnClick(switchName, true)
  if retState == 0 then
    state = false
  else
    state = true
  end
  self.model:SetIsUseRandomTerrainSeed(state)
  self:SurvivalModeFrameUpdate()
end

function SurvivalModeCtrl:CreateWorldStatistics(param)
  local worldType = self.model:GetCurNewWorldType()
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
    roomType = self.model:GetCreateWorldData().SurvivalMode.DifficultyModeIndex
    terrainModeType = self.model:GetCreateWorldData().SurvivalMode.TerrainModeIndex
    terrainType = self.model:GetFlatTerrainTypeList()[self.model:GetCreateWorldData().SurvivalMode.FlatTerrainIndex]
    haveComponent = 0 < self.model:GetCreatingWorldModInfo().componentCount and 1 or 0
    haveMod = 0 < self.model:GetCreatingWorldModInfo().modCount and 1 or 0
    haveSet = CreateWorldHaveSet()
    haveCode = self.model:GetCreateWorldData().SurvivalMode.IsUseRandomTerrainSeed and 1 or 0
    haveModify = self.model:GetIsModifyTerrain() and 1 or 0
  end
end

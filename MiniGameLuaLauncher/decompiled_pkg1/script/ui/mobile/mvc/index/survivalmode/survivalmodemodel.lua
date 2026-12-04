local SurvivalModeModel = Class("SurvivalModeModel", ClassList.UIBaseModel)

function SurvivalModeModel:Create(param)
  return ClassList.SurvivalModeModel.new(param)
end

function SurvivalModeModel:Init()
  self.CurNewWorldType = 0
  self.creatingWorldModInfo = nil
  self.isLoadedDefaultMod = false
  self.CreateWorldParamTable = {
    {StringId = 6311, Value = 0},
    {StringId = 6312, Value = 2},
    {StringId = 6572, Value = 6},
    {StringId = 6313, Value = 1},
    {StringId = 6315, Value = 0},
    {StringId = 4544, Value = 1}
  }
  self.FlatTerrainTypeList = {
    10,
    11,
    0,
    12
  }
  self.FlatTerrainTable = {
    1144,
    1145,
    1146,
    1154
  }
  self.PromptTable = {
    6573,
    6574,
    6575,
    6576,
    6577,
    9095
  }
  self.CreateWorldData = {}
  self.CreateWorld_IsModifyTerrain = false
  self.BigPicInfo = {
    nameID = 3005,
    descID = 461,
    icon = "ui/mobile/texture2/bigtex/img_play_adv.png"
  }
  self:InitModInfo()
end

function SurvivalModeModel:InitModInfo()
  self.creatingWorldModInfo = nil
  if self.creatingWorldModInfo == nil then
    Log("requestCreateMod...")
    if ModEditorMgr:requestCreateTempMapMod() == true then
      self.creatingWorldModInfo = {}
      local uuid = ModEditorMgr:getCurrentEditModUuid()
      self.creatingWorldModInfo.defaultMapModUuid = uuid
      self.creatingWorldModInfo.componentCount = 0
      self.creatingWorldModInfo.modCount = 0
      Log("uuid = " .. uuid)
      ClearSelectedMods()
      table.insert(MapLoadedMods, uuid)
    end
  else
    self.creatingWorldModInfo.componentCount = 0
    self.creatingWorldModInfo.modCount = 0
  end
end

function SurvivalModeModel:SurvivalModeReset()
  self.CreateWorldData = {
    CurGameMode = 1,
    ShowConfig = true,
    SurvivalMode = {
      DifficultyModeIndex = 1,
      TerrainModeIndex = 4,
      IsUseRandomTerrainSeed = false,
      FlatTerrainIndex = 3,
      AdvancedPhysics = true
    },
    CreateMode = {
      TerrainModeIndex = 4,
      IsUseRandomTerrainSeed = false,
      FlatTerrainIndex = 3,
      AdvancedPhysics = true
    }
  }
end

function SurvivalModeModel:SetFlatTerrainIndex(btnId)
  self.CreateWorldData.SurvivalMode.FlatTerrainIndex = btnId
end

function SurvivalModeModel:SetIsUseRandomTerrainSeed(state)
  self.CreateWorldData.SurvivalMode.IsUseRandomTerrainSeed = state
end

function SurvivalModeModel:SetIsModifyTerrain(isModifyTerrain)
  self.CreateWorld_IsModifyTerrain = isModifyTerrain
end

function SurvivalModeModel:SetModInfoComponentCount(componentCount)
  self.creatingWorldModInfo.componentCount = componentCount
end

function SurvivalModeModel:SetModInfoModCount(modCount)
  self.creatingWorldModInfo.modCount = modCount
end

function SurvivalModeModel:GetCreateWorldData()
  return self.CreateWorldData
end

function SurvivalModeModel:GetCreateWorldParamTable()
  return self.CreateWorldParamTable
end

function SurvivalModeModel:GetPromptTable()
  return self.PromptTable
end

function SurvivalModeModel:GetFlatTerrainTable()
  return self.FlatTerrainTable
end

function SurvivalModeModel:GetCreatingWorldModInfo()
  return self.creatingWorldModInfo
end

function SurvivalModeModel:GetBigPicInfo()
  return self.BigPicInfo
end

function SurvivalModeModel:GetIsLoadedDefaultMod()
  return self.isLoadedDefaultMod
end

function SurvivalModeModel:GetIsLoadedDefaultMod(isLoaded)
  self.isLoadedDefaultMod = isLoaded
end

function SurvivalModeModel:GetCurNewWorldType()
  return self.CurNewWorldType
end

function SurvivalModeModel:GetFlatTerrainTypeList()
  return self.FlatTerrainTypeList
end

function SurvivalModeModel:GetIsModifyTerrain()
  return self.CreateWorld_IsModifyTerrain
end

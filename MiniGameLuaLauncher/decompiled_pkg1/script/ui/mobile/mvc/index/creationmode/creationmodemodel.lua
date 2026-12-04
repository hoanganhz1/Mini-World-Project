local CreationModeModel = Class("CreationModeModel", ClassList.UIBaseModel)

function CreationModeModel:Create(param)
  return ClassList.CreationModeModel.new(param)
end

function CreationModeModel:Init()
  self.startGameStandby1 = "112"
  self.NeedInit = true
  self.WorldTerrainType = 1
  self.Landforms_Max_Num = 10
  self.bisEditCustomize = false
  self.SpecialType = 0
  self.creatingWorldModInfo = nil
  self.CreateWorldRule_TerrainParam = {
    curTerrainIndex = 1,
    FlatTerrainIndex = 3,
    paramFrames = {
      "CreationRuleBoxTerrainRandomTerrainParamFrame",
      "CreationRuleBoxTerrainFlatTerrainParamFrame",
      "",
      "CreationRuleBoxTerrainTerrainEditTerrainParamFrame"
    }
  }
  self.CreateWorldRule_IsModifyTerrain = false
  self:InitModInfo()
end

function CreationModeModel:InitModInfo()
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
  end
end

function CreationModeModel:FrameTerrainReset()
  self.CreateWorldRule_TerrainParam = {
    curTerrainIndex = 1,
    FlatTerrainIndex = 3,
    paramFrames = {
      "CreationRuleBoxTerrainRandomTerrainParamFrame",
      "CreationRuleBoxTerrainFlatTerrainParamFrame",
      "",
      "CreationRuleBoxTerrainTerrainEditTerrainParamFrame"
    }
  }
end

function CreationModeModel:GetIsNeedInit()
  return self.NeedInit
end

function CreationModeModel:GetTerrainParam()
  return self.CreateWorldRule_TerrainParam
end

function CreationModeModel:GetWorldTerrainType()
  return self.WorldTerrainType
end

function CreationModeModel:GetLandformsMaxNum()
  return self.Landforms_Max_Num
end

function CreationModeModel:GetModInfo()
  return self.creatingWorldModInfo
end

function CreationModeModel:GetIsModifyTerrain()
  return self.CreateWorldRule_IsModifyTerrain
end

function CreationModeModel:SetIsNeedInit(isNeed)
  self.NeedInit = isNeed
end

function CreationModeModel:SetFlatTerrainIndex(id)
  self.CreateWorldRule_TerrainParam.FlatTerrainIndex = id
end

function CreationModeModel:SetWorldTerrainType(terrainType)
  self.WorldTerrainType = terrainType
end

function CreationModeModel:SetCurTerrainIndex(index)
  self.CreateWorldRule_TerrainParam.curTerrainIndex = index
end

function CreationModeModel:SetIsUseRandomTerrainSeed(bIsOpen)
  self.CreateWorldRule_TerrainParam.IsUseRandomTerrainSeed = bIsOpen
end

function CreationModeModel:SetIsUseRandomTerrainSeed(bIsModify)
  self.CreateWorldRule_IsModifyTerrain = bIsModify
end

function CreationModeModel:SetModInfoComponentCount(componentCount)
  self.creatingWorldModInfo.componentCount = componentCount
end

function CreationModeModel:SetModInfoModCount(modCount)
  self.creatingWorldModInfo.modCount = modCount
end

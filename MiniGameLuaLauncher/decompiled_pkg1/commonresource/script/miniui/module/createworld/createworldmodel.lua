local MapDataInfos = {}
local CreateWorldModel = Class("CreateWorldModel", ClassList.UIBaseModel)

function CreateWorldModel:Create(param)
  return ClassList.CreateWorldModel.new(param)
end

function CreateWorldModel:Init(param)
  self.super:Init(param)
  self:InitModeMapData()
end

function CreateWorldModel:InitData()
  self.CreateWorldData = nil
end

function CreateWorldModel:SetCurModel(index)
  self.CreateWorldData.CurGameMode = index
end

function CreateWorldModel:GetCurModel()
  return self.CreateWorldData.CurGameMode
end

function CreateWorldModel:SetMapName(str)
  self.CreateWorldData.MapName = str
end

function CreateWorldModel:GetMapName()
  local str = self.CreateWorldData.MapName
  if not str or str == "" then
    str = self.define[self.CreateWorldData.CurGameMode].DefaultMapName
  end
  return str
end

function CreateWorldModel:SetDifficulty(index)
  if self.CreateWorldData.CurGameMode == 1 then
    self.CreateWorldData.SurvivalMode.DifficultyModeIndex = index
  end
end

function CreateWorldModel:GetDifficulty()
  if self.CreateWorldData.CurGameMode == 1 then
    return self.CreateWorldData.SurvivalMode.DifficultyModeIndex
  end
  return nil
end

function CreateWorldModel:SetSubDifficulty(index)
  if self.CreateWorldData.CurGameMode == 1 then
    self.CreateWorldData.SurvivalMode.SubDifficultyModeIndex = index
  end
end

function CreateWorldModel:GetSubDifficulty()
  if self.CreateWorldData.CurGameMode == 1 then
    return self.CreateWorldData.SurvivalMode.SubDifficultyModeIndex
  end
  return nil
end

function CreateWorldModel:SetTerrain(index)
  if self.CreateWorldData.CurGameMode == 1 then
    self.CreateWorldData.SurvivalMode.TerrainModeIndex = index
  elseif self.CreateWorldData.CurGameMode == 2 then
    self.CreateWorldData.CreateMode.TerrainModeIndex = index
  else
    self.CreateWorldData.DevloperMode.TerrainModeIndex = index
  end
end

function CreateWorldModel:GetTerrain()
  if self.CreateWorldData.CurGameMode == 1 then
    return self.CreateWorldData.SurvivalMode.TerrainModeIndex
  elseif self.CreateWorldData.CurGameMode == 2 then
    return self.CreateWorldData.CreateMode.TerrainModeIndex
  else
    return self.CreateWorldData.DevloperMode.TerrainModeIndex
  end
end

function CreateWorldModel:SetSeed(bopen)
  if self.CreateWorldData.CurGameMode == 1 then
    self.CreateWorldData.SurvivalMode.IsUseRandomTerrainSeed = bopen
  elseif self.CreateWorldData.CurGameMode == 2 then
    self.CreateWorldData.CreateMode.IsUseRandomTerrainSeed = bopen
  else
    self.CreateWorldData.DevloperMode.IsUseRandomTerrainSeed = bopen
  end
  self:SetSeedCode("")
end

function CreateWorldModel:GetSeed()
  if self.CreateWorldData.CurGameMode == 1 then
    return self.CreateWorldData.SurvivalMode.IsUseRandomTerrainSeed
  elseif self.CreateWorldData.CurGameMode == 2 then
    return self.CreateWorldData.CreateMode.IsUseRandomTerrainSeed
  else
    return self.CreateWorldData.DevloperMode.IsUseRandomTerrainSeed
  end
end

function CreateWorldModel:SetSeedCode(code)
  if self.CreateWorldData.CurGameMode == 1 then
    self.CreateWorldData.SurvivalMode.TerrainSeedCode = code
  elseif self.CreateWorldData.CurGameMode == 2 then
    self.CreateWorldData.CreateMode.TerrainSeedCode = code
  else
    self.CreateWorldData.DevloperMode.TerrainSeedCode = code
  end
end

function CreateWorldModel:GetSeedCode()
  if self.CreateWorldData.CurGameMode == 1 then
    return self.CreateWorldData.SurvivalMode.TerrainSeedCode
  elseif self.CreateWorldData.CurGameMode == 2 then
    return self.CreateWorldData.CreateMode.TerrainSeedCode
  else
    return self.CreateWorldData.DevloperMode.TerrainSeedCode
  end
end

function CreateWorldModel:SetFlatTerrain(index)
  if self.CreateWorldData.CurGameMode == 1 then
    self.CreateWorldData.SurvivalMode.FlatTerrainIndex = index
  elseif self.CreateWorldData.CurGameMode == 2 then
    self.CreateWorldData.CreateMode.FlatTerrainIndex = index
  else
    self.CreateWorldData.DevloperMode.FlatTerrainIndex = index
  end
end

function CreateWorldModel:GetFlatTerrain()
  if self.CreateWorldData.CurGameMode == 1 then
    return self.CreateWorldData.SurvivalMode.FlatTerrainIndex
  elseif self.CreateWorldData.CurGameMode == 2 then
    return self.CreateWorldData.CreateMode.FlatTerrainIndex
  else
    return self.CreateWorldData.DevloperMode.FlatTerrainIndex
  end
end

function CreateWorldModel:SetAdvancedPhysics(bopen)
  if self.CreateWorldData.CurGameMode == 1 then
    self.CreateWorldData.SurvivalMode.AdvancedPhysics = bopen
  elseif self.CreateWorldData.CurGameMode == 2 then
    self.CreateWorldData.CreateMode.AdvancedPhysics = bopen
  else
    self.CreateWorldData.DevloperMode.AdvancedPhysics = bopen
  end
end

function CreateWorldModel:GetAdvancedPhysics()
  if self.CreateWorldData.CurGameMode == 1 then
    return self.CreateWorldData.SurvivalMode.AdvancedPhysics
  elseif self.CreateWorldData.CurGameMode == 2 then
    return self.CreateWorldData.CreateMode.AdvancedPhysics
  else
    return self.CreateWorldData.DevloperMode.AdvancedPhysics
  end
end

function CreateWorldModel:SetSurCopyMod(bopen)
  if self.CreateWorldData.CurGameMode == 1 then
    self.CreateWorldData.SurvivalMode.CopyDefaultMod = bopen
  end
end

function CreateWorldModel:GetSurCopyMod()
  if self.CreateWorldData.CurGameMode == 1 then
    return self.CreateWorldData.SurvivalMode.CopyDefaultMod
  end
end

function CreateWorldModel:SetGudieSwitch(bopen)
  if self.CreateWorldData.CurGameMode == 1 then
    self.CreateWorldData.SurvivalMode.GudieSwitch = bopen
  end
end

function CreateWorldModel:GetGudieSwitch()
  if self.CreateWorldData.CurGameMode == 1 then
    return self.CreateWorldData.SurvivalMode.GudieSwitch
  end
end

function CreateWorldModel:SetMapSize(len, wid)
  self.CreateWorldData.DevloperMode.MapSizeLong = tonumber(len) or 0
  self.CreateWorldData.DevloperMode.MapSizeWidth = tonumber(wid) or 0
end

function CreateWorldModel:GetMapSize()
  return self.CreateWorldData.DevloperMode.MapSizeLong or 0, self.CreateWorldData.DevloperMode.MapSizeWidth or 0
end

function CreateWorldModel:SetMonsterBit(value)
  self.CreateWorldData.DevloperMode.MonsterBit = value
end

function CreateWorldModel:GetMonsterBit()
  return self.CreateWorldData.DevloperMode.MonsterBit
end

function CreateWorldModel:SetLandformsBit(value)
  self.CreateWorldData.DevloperMode.LandformsBit = value
end

function CreateWorldModel:GetLandformsBit()
  return self.CreateWorldData.DevloperMode.LandformsBit
end

function CreateWorldModel:SetCreateUgcMapFlag(UgcEnterRule)
  self.CreateWorldData.DevloperMode.UgcEnterRule = UgcEnterRule
end

function CreateWorldModel:GetCreateUgcMapFlag()
  return self.CreateWorldData.DevloperMode.UgcEnterRule
end

function CreateWorldModel:SetSpecialType(value)
  self.CreateWorldData.DevloperMode.SpecialType = value
end

function CreateWorldModel:GetSpecialType()
  return self.CreateWorldData.DevloperMode.SpecialType
end

function CreateWorldModel:SetTempMapFlag(value)
  self.CreateWorldData.DevloperMode.TempleMapFlag = value
end

function CreateWorldModel:GetTempMapFlag()
  return self.CreateWorldData.DevloperMode.TempleMapFlag
end

local DefaultCreateWorldData = {
  CurGameMode = 1,
  MapName = "",
  SurvivalMode = {
    AdvancedPhysics = true,
    DifficultyModeIndex = 1,
    SubDifficultyModeIndex = 2,
    TerrainModeIndex = 1,
    FlatTerrainIndex = 1,
    IsUseRandomTerrainSeed = false,
    TerrainSeedCode = "",
    CopyDefaultMod = false,
    GudieSwitch = true
  },
  CreateMode = {
    TerrainModeIndex = 1,
    FlatTerrainIndex = 1,
    IsUseRandomTerrainSeed = false,
    TerrainSeedCode = "",
    AdvancedPhysics = true
  },
  DevloperMode = {
    UgcEnterRule = false,
    AdvancedPhysics = true,
    MapSizeLong = 0,
    MapSizeWidth = 0,
    TerrainModeIndex = 1,
    FlatTerrainIndex = 1,
    IsUseRandomTerrainSeed = false,
    TerrainSeedCode = "",
    LandformsBit = 0,
    MonsterBit = 0,
    SpecialType = 0,
    TempleMapFlag = false
  }
}

function CreateWorldModel:InitCreateWorldData(itype)
  local tCreateWorldData = self:GetCreateWorldData()
  if not tCreateWorldData or not itype then
    tCreateWorldData = copy_table(DefaultCreateWorldData)
  else
    tCreateWorldData.MapName = ""
    if itype == 1 then
      tCreateWorldData.SurvivalMode = copy_table(DefaultCreateWorldData.SurvivalMode)
    elseif itype == 2 then
      tCreateWorldData.CreateMode = copy_table(DefaultCreateWorldData.CreateMode)
    else
      tCreateWorldData.DevloperMode = copy_table(DefaultCreateWorldData.DevloperMode)
    end
  end
  self:SetCreateWorldData(tCreateWorldData)
end

function CreateWorldModel:GetCreateWorldData()
  return self.CreateWorldData
end

function CreateWorldModel:SetCreateWorldData(value)
  self.CreateWorldData = value
end

function CreateWorldModel:InitModeMapData()
  self.data.curSelectIdx = 1
  self.data.curModeType = 1
  self.data.showIdxList = {}
  self:LoadCfg()
  self.data.switch = check_apiid_ver_conditions(self.data.createWorldTempleteManagerListCfg)
  local templeteCfg = self.data.createWorldTempleteCfg
  templeteCfg = deep_copy_table(templeteCfg)
  self.data.templeteMap = {}
  for _, cfg in ipairs(templeteCfg) do
    if (self.data.switch or check_apiid_ver_conditions(cfg)) and cfg.worldParam == 0 and cfg.enable == 1 then
      cfg.templeteId = cfg.templeteId or "notSettempleteId"
      self:adapterCfg(cfg)
      self.data.templeteMap[tostring(cfg.templeteId)] = cfg
    end
  end
  self.data.tabCfg = {}
  local tmp = self.data.createWorldTempleteTabCfg
  if 0 < #tmp then
    for _, tabInfo in ipairs(tmp) do
      if tabInfo.templates then
        tabInfo.oldTemlpetes = tabInfo.templates
        tabInfo.temlpetes = {}
        for _, templeteInfo in ipairs(tabInfo.oldTemlpetes) do
          if check_apiid_ver_conditions(templeteInfo) and self.data.templeteMap[tostring(templeteInfo.id)] then
            table.insert(tabInfo.temlpetes, templeteInfo.id)
          end
        end
        if tabInfo.temlpetes and 0 < #tabInfo.temlpetes then
          table.insert(self.data.tabCfg, tabInfo)
        end
      end
    end
  end
end

function CreateWorldModel:LoadCfg()
  self.data = {}
  self.data.createWorldTempleteCfg = {}
  self.data.createWorldTempleteTabCfg = {}
  self.data.createWorldTempleteManagerListCfg = {}
  local ugcCfg = UGCGetInst("UGCRemoteConfig")
  local ret = GetInst("VisualCfgMgr"):GetCfg("toolConfig", true)
  if ret and ret.toolConfig then
    self.data.createWorldTempleteCfg = ret.toolConfig.createWorldTemplete or {}
    self.data.createWorldTempleteTabCfg = ret.toolConfig.createWorldTempleteTab or {}
    self.data.createWorldTempleteManagerListCfg = ret.toolConfig.createWorldTempleteManagerList or {}
  elseif ugcCfg:GetConfigByKey(ugcCfg.createWorldTemplete_1) and ugcCfg:GetConfigByKey(ugcCfg.createWorldTempleteTab) then
    self.data.createWorldTempleteCfg = ugcCfg:GetConfigByKey(ugcCfg.createWorldTemplete_1) or {}
    self.data.createWorldTempleteTabCfg = ugcCfg:GetConfigByKey(ugcCfg.createWorldTempleteTab) or {}
    self.data.createWorldTempleteManagerListCfg = ugcCfg:GetConfigByKey(ugcCfg.createWolrdNewModelSwitch) or {}
  end
  if #self.data.createWorldTempleteCfg == 0 or #self.data.createWorldTempleteTabCfg == 0 then
    self.data.createWorldTempleteCfg = self:DefaultTempletes()
    self.data.createWorldTempleteTabCfg = self:DefauleTables()
  end
end

function CreateWorldModel:adapterCfg(cfg)
  if cfg.setName == "" then
    cfg.setName = nil
  end
  if cfg.webUrl == "" then
    cfg.webUrl = nil
  end
  if cfg.apiids_no == "" then
    cfg.apiids_no = nil
  end
  if cfg.apiids == "" then
    cfg.apiids = nil
  end
  if cfg.worldParam == nil or cfg.worldParam == "" then
    cfg.worldParam = 0
  end
  if cfg.mapId and type(cfg.mapId) == "string" then
    cfg.mapId = tonumber(cfg.mapId)
  end
  cfg.templeteId = cfg.templeteId or cfg.templateId
end

function CreateWorldModel:GetWorldDescById(owid)
  if not owid then
    return nil
  end
  if not WorldArchiveMgr or not WorldArchiveMgr.getDTWorldList then
    return nil
  end
  local WorldList = WorldArchiveMgr:getDTWorldList()
  if not WorldList or not WorldList.findWorldDesc then
    return nil
  end
  local worldDesc = WorldList:findWorldDesc(owid)
  return worldDesc
end

function CreateWorldModel:DefaultTempletes()
  return {
    {
      templeteId = "1111111",
      mapId = 0,
      webUrl = "http://ws-mdownload.mini1.cn/party/20230302182344.png",
      setName = "\233\154\143\230\156\186\229\156\176\229\189\162",
      worldParam = 1,
      enable = 1
    },
    {
      templeteId = "2222222",
      mapId = 0,
      webUrl = "http://ws-mdownload.mini1.cn/party/20230302182355.png",
      setName = "\231\186\175\231\153\189\231\148\187\229\184\131",
      worldParam = 2,
      enable = 1
    },
    {
      templeteId = "3333333",
      mapId = 0,
      webUrl = "http://ws-mdownload.mini1.cn/party/20230302182350.png",
      setName = "\230\176\180\229\159\159",
      worldParam = 3,
      enable = 1
    },
    {
      templeteId = "4444444",
      mapId = 0,
      webUrl = "http://ws-mdownload.mini1.cn/party/20230302182337.png",
      setName = "\232\141\137\229\156\176",
      worldParam = 4,
      enable = 1
    },
    {
      templeteId = "5555555",
      mapId = 0,
      webUrl = "http://ws-mdownload.mini1.cn/party/20230302182328.png",
      setName = "\230\181\174\231\169\186\229\176\143\229\178\155",
      worldParam = 5,
      enable = 1
    },
    {
      templeteId = "6666666",
      mapId = 0,
      webUrl = "http://ws-mdownload.mini1.cn/party/20230302182242.png",
      setName = "\231\169\186\229\178\155",
      worldParam = 6,
      enable = 1
    }
  }
end

function CreateWorldModel:DefauleTables()
  return {
    {
      name = "\230\137\128\230\156\137\230\168\161\231\137\136",
      templates = {
        {id = "1111111"},
        {id = "2222222"},
        {id = "3333333"},
        {id = "4444444"},
        {id = "5555555"},
        {id = "66666666"}
      }
    }
  }
end

function CreateWorldModel:filterMapInfo(mapTab, defaultTempletes, defaultTable)
  local templeteCfg = defaultTempletes or self.data.createWorldTempleteCfg
  templeteCfg = deep_copy_table(templeteCfg)
  local logs = {}
  table.insert(logs, "templetdId \230\128\187\229\188\128\229\133\179:" .. (self.data.switch and "true" or "false"))
  table.insert(logs, "filterMapInfo===================================== begin")
  self.data.templeteMap = {}
  local flg1, flg2, flg3, flg4, flg5 = false, false, false, false, false
  for _, cfg in ipairs(templeteCfg) do
    self:adapterCfg(cfg)
    flg1 = check_apiid_ver_conditions(cfg)
    flg2 = cfg.enable == 1
    flg3 = mapTab[cfg.mapId] ~= nil
    flg4 = cfg.worldParam ~= 0
    flg5 = mapTab[cfg.mapId] and mapTab[cfg.mapId].temptype == 3
    table.insert(logs, "\230\157\131\233\153\144\229\136\164\229\174\154:" .. (flg1 and "true" or "false"))
    table.insert(logs, "\228\184\138\230\158\182\229\188\128\229\133\179:" .. (flg2 and "true" or "false"))
    table.insert(logs, "\229\156\176\229\155\190id:" .. (flg3 and "true" or "false"))
    table.insert(logs, "\229\174\152\230\150\185\230\168\161\231\137\136\230\160\135\232\174\176:" .. (flg5 and "true" or "false"))
    table.insert(logs, "\229\156\176\229\189\162\229\143\130\230\149\176\227\128\129\229\156\176\229\155\190id\230\168\161\231\137\136\230\160\135\232\174\176:" .. ((flg4 or flg3 and flg5) and "true" or "false"))
    if self.data.switch or flg2 and flg1 and (flg4 or flg3 and flg5) then
      cfg.templeteId = cfg.templeteId or "notSettempleteId"
      self.data.templeteMap[tostring(cfg.templeteId)] = cfg
      local tmpMap = mapTab[cfg.mapId]
      if cfg.setName then
        if type(cfg.setName) == "number" then
          cfg.mapName = GetS(cfg.setName)
        else
          cfg.mapName = cfg.setName
        end
      elseif tmpMap then
        cfg.mapName = tmpMap.name
      end
      cfg.mapName = cfg.mapName or ""
      cfg.mapHttpInfo = tmpMap
      table.insert(logs, "templetdId templeteId [OK] > " .. cfg.templeteId)
      table.insert(logs, "templetdId templeteId [OK] > " .. cfg.mapName)
    else
      cfg.mapName = cfg.mapName or cfg.setName or ""
      table.insert(logs, "templetdId templeteId [Fail] > " .. cfg.templeteId)
      table.insert(logs, "templetdId templeteId [Fail] > " .. cfg.mapName)
    end
  end
  self.data.tabCfg = {}
  local tmp = deep_copy_table(defaultTable or self.data.createWorldTempleteTabCfg)
  if 0 < #tmp then
    for _, tabInfo in ipairs(tmp) do
      if tabInfo.templates then
        tabInfo.oldTemlpetes = tabInfo.templates
        tabInfo.temlpetes = {}
        for _, templeteInfo in ipairs(tabInfo.oldTemlpetes) do
          self:adapterCfg(templeteInfo)
          if check_apiid_ver_conditions(templeteInfo) and self.data.templeteMap[tostring(templeteInfo.id)] then
            table.insert(tabInfo.temlpetes, templeteInfo.id)
          end
        end
        if tabInfo.temlpetes and 0 < #tabInfo.temlpetes then
          table.insert(self.data.tabCfg, tabInfo)
        end
      end
    end
  end
  MiniLog("filterMapInfo tepleteNum, tabNum", table.num_pairs(self.data.templeteMap), #self.data.tabCfg)
  table.insert(logs, "filterMapInfo===================================== end")
  if table.num_pairs(self.data.templeteMap) == 0 or #self.data.tabCfg == 0 then
    MiniLog("filterMapInfo not find content!!!!")
    self:filterMapInfo(mapTab, self:DefaultTempletes(), self:DefauleTables())
    return
  end
  if self.data.switch then
    MiniLog("\n" .. table.concat(logs, "\n"))
  end
end

function CreateWorldModel:InitMapData(callBack)
  if MapDataInfos and next(MapDataInfos) then
    self:filterMapInfo(MapDataInfos)
    if callBack then
      callBack()
    end
    return
  end
  if IsStandAloneMode() then
    MapDataInfos = {}
    self:filterMapInfo(MapDataInfos)
    if callBack then
      callBack()
    end
    return
  end
  self:LoadCfg()
  local mapTab = {}
  
  local function GetRankTemplateListCb()
    self:filterMapInfo(mapTab)
    callBack()
    MapDataInfos = copy_table(mapTab)
  end
  
  local currentOffset = 0
  local reqTemplateData
  
  local function listBackFunc(maps, reqInfo)
    if maps == nil or reqInfo == nil or reqInfo.label == nil or reqInfo.buyType == nil or reqInfo.order == nil or maps and #maps == 0 then
      GetRankTemplateListCb()
      return
    end
    for i, map in ipairs(maps) do
      if map.owid then
        mapTab[map.owid] = map
      end
    end
    currentOffset = currentOffset + 20
    reqTemplateData()
  end
  
  function reqTemplateData()
    GetInst("MiniWorksService"):ReqMapTemplateData(1, 1, 3, listBackFunc, currentOffset, {isFromTemplete = true})
  end
  
  reqTemplateData()
end

function CreateWorldModel:SetMode(mode)
  self.data.curModeType = mode
  self.data.showData = {}
  local tabInfo = self.data.tabCfg[mode]
  if tabInfo then
    for _, templeteId in ipairs(tabInfo.temlpetes) do
      local templeteInfo = self.data.templeteMap[tostring(templeteId)]
      if templeteInfo then
        table.insert(self.data.showData, templeteInfo)
      end
    end
  end
end

function CreateWorldModel:SetSelectIdx(ix)
  self.data.curSelectIdx = ix
end

function CreateWorldModel:GetSelectIdx()
  return self.data.curSelectIdx
end

function CreateWorldModel:GetDataByShowIdx(idx)
  return self.data.showData[idx] or self.data.showData[1]
end

function CreateWorldModel:SetCurrentMapInfo(mapInfo)
  self.data.curMapHttpInfo = mapInfo
end

function CreateWorldModel:GetCurrentMapInfo()
  return self.data.curMapHttpInfo
end

return CreateWorldModel

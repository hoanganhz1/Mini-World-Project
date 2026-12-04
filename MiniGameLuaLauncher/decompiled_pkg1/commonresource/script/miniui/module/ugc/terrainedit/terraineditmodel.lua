local TerrainEditModel = Class("TerrainEditModel", ClassList.UIBaseModel)

function TerrainEditModel:Create(param)
  return ClassList.TerrainEditModel.new(param)
end

function TerrainEditModel:Init(param)
  self.super:Init(param)
  self:InitData()
end

function TerrainEditModel:InitData()
  self.tabData = {
    [1] = {nameID = 9098},
    [2] = {nameID = 9099},
    [3] = {nameID = 9100},
    [4] = {nameID = 9101}
  }
  self.tabSelectedColor = {
    r = 255,
    g = 135,
    b = 63
  }
  self.tabNomalColor = {
    r = 158,
    g = 225,
    b = 231
  }
  self.tabSelectedIndex = 1
  self.TerrainEditSelectFrameParam = {
    TabConfig = nil,
    Tab = {},
    curTabIndex = 1,
    curBlockIndex = 0,
    blockType = -1,
    Init = function(self)
      self.Tab = {}
      self.blockType = -1
    end
  }
  self.MainTerrain = {
    {
      nameID = 688,
      icon = "img_shamo",
      MainTerrainID = 2,
      ChildTerrain = {
        curChildTerrainIndex = 1,
        {
          nameID = 688,
          ChildTerrainID = 2,
          Set = {}
        },
        {
          nameID = 9151,
          ChildTerrainID = 13,
          Set = {}
        }
      }
    },
    {
      nameID = 689,
      icon = "img_senglin",
      MainTerrainID = 3,
      ChildTerrain = {
        curChildTerrainIndex = 1,
        {
          nameID = 689,
          ChildTerrainID = 3,
          Set = {}
        },
        {
          nameID = 9152,
          ChildTerrainID = 14,
          Set = {}
        }
      }
    },
    {
      nameID = 692,
      icon = "img_gaoshan",
      MainTerrainID = 4,
      ChildTerrain = {
        curChildTerrainIndex = 1,
        {
          nameID = 692,
          ChildTerrainID = 4,
          Set = {}
        },
        {
          nameID = 9157,
          ChildTerrainID = 20,
          Set = {}
        }
      }
    },
    {
      nameID = 687,
      icon = "img_caoyuan",
      MainTerrainID = 1,
      ChildTerrain = {
        curChildTerrainIndex = 1,
        {
          nameID = 687,
          ChildTerrainID = 1,
          Set = {}
        },
        {
          nameID = 690,
          ChildTerrainID = 8,
          Set = {}
        },
        {
          nameID = 9149,
          ChildTerrainID = 11,
          Set = {}
        },
        {
          nameID = 9150,
          ChildTerrainID = 12,
          Set = {}
        }
      }
    },
    {
      nameID = 730,
      icon = "img_zaozhe",
      MainTerrainID = 5,
      ChildTerrain = {
        curChildTerrainIndex = 1,
        {
          nameID = 730,
          ChildTerrainID = 5,
          Set = {}
        }
      }
    },
    {
      nameID = 693,
      icon = "img_songshulin",
      MainTerrainID = 6,
      ChildTerrain = {
        curChildTerrainIndex = 1,
        {
          nameID = 693,
          ChildTerrainID = 6,
          Set = {}
        },
        {
          nameID = 9153,
          ChildTerrainID = 15,
          Set = {}
        }
      }
    },
    {
      nameID = 694,
      icon = "img_lindi",
      MainTerrainID = 7,
      ChildTerrain = {
        curChildTerrainIndex = 1,
        {
          nameID = 694,
          ChildTerrainID = 7,
          Set = {}
        },
        {
          nameID = 9154,
          ChildTerrainID = 17,
          Set = {}
        }
      }
    },
    {
      nameID = 9113,
      icon = "img_pendi",
      MainTerrainID = 23,
      ChildTerrain = {
        curChildTerrainIndex = 1,
        {
          nameID = 9113,
          ChildTerrainID = 23,
          Set = {}
        },
        {
          nameID = 9116,
          ChildTerrainID = 24,
          Set = {}
        },
        {
          nameID = 9114,
          ChildTerrainID = 25,
          Set = {}
        },
        {
          nameID = 9115,
          ChildTerrainID = 26,
          Set = {}
        }
      }
    },
    {
      nameID = 2075,
      icon = "img_yulin",
      MainTerrainID = 39,
      ChildTerrain = {
        curChildTerrainIndex = 1,
        {
          nameID = 2075,
          ChildTerrainID = 39,
          Set = {}
        }
      }
    }
  }
  self.surfaceTerrainListData = {}
  self.monsterTerrainListData = {}
  self.isFirstLoadMonsterNum = true
  self.mineralListData = {}
end

function TerrainEditModel:ResetData()
  self.tabSelectedIndex = 1
  self.TerrainEditSelectFrameParam:Init()
  self.surfaceTerrainListData = {}
  self.monsterTerrainListData = {}
  self.mineralListData = {}
end

function TerrainEditModel:SetIncomingParam(param)
  self.data.incomingParam = param
end

function TerrainEditModel:GetIncomingParam()
  return self.data.incomingParam
end

function TerrainEditModel:SetTabSelectedIndex(index)
  self.tabSelectedIndex = index
end

function TerrainEditModel:GetTabSelectedIndex()
  return self.tabSelectedIndex
end

function TerrainEditModel:SetTabConfigByType(blockType)
  TerrainParameterBlocks:LoadCustomBlock()
  if blockType == TerrainEditDef.blockType.SurfaceBlock then
    self.TerrainEditSelectFrameParam.TabConfig = TerrainParameterBlocks.SurfaceBlock
  elseif blockType == TerrainEditDef.blockType.FillBlock then
    self.TerrainEditSelectFrameParam.TabConfig = TerrainParameterBlocks.FillBlock
  elseif blockType == TerrainEditDef.blockType.PlantBlock then
    self.TerrainEditSelectFrameParam.TabConfig = TerrainParameterBlocks.PlantBlock
  elseif blockType == TerrainEditDef.blockType.MineralBlock then
    self.TerrainEditSelectFrameParam.TabConfig = TerrainParameterBlocks.Mineral
  end
end

function TerrainEditModel:SetTerrainEditSelectFrameParam(param)
  self.TerrainEditSelectFrameParam = param
end

function TerrainEditModel:GetTerrainEditSelectFrameParam()
  return self.TerrainEditSelectFrameParam
end

function TerrainEditModel:LoadFormTerrainListData()
  for i = 1, #self.MainTerrain do
    for j = 1, #self.MainTerrain[i].ChildTerrain do
      self.MainTerrain[i].ChildTerrain[j].Set = {}
      self.MainTerrain[i].ChildTerrain[j].Set = {
        Height = {Min = 20, Max = 80},
        SurfaceBlock = {
          Type = "SurfaceBlock",
          blockID = 0
        },
        FillBlock = {Type = "FillBlock", blockID = 0},
        FillHeight = {nameID = 9108, Val = 30},
        Probability = {nameID = 9109, Val = 60}
      }
      local Set = self.MainTerrain[i].ChildTerrain[j].Set
      local ChildTerrainID = self.MainTerrain[i].ChildTerrain[j].ChildTerrainID
      local def = DefMgr:getOriginalBiomeDefById(ChildTerrainID)
      if def then
        Set.Height.Min = math.floor((def.MinHeight + 1.9) * 64 / 3.8 + 32)
        Set.Height.Max = math.floor(def.MaxHeight * 64 / 4 + Set.Height.Min + 16)
        Set.SurfaceBlock.blockID = def.TopBlock or 0
        Set.FillBlock.blockID = def.FillBlock or 0
        Set.FillHeight.Val = def.FillDepth or 0
        Set.Probability.Val = def.geneRate or 0
        if Set.Height.Max < 0 then
          Set.Height.Max = 0
        end
        if 0 > Set.FillHeight.Val then
          Set.FillHeight.Val = 0
        end
        if 0 > Set.Probability.Val then
          Set.Probability.Val = 0
        end
      end
    end
  end
end

function TerrainEditModel:LoadSurfaceTerrainListData()
  self.surfaceTerrainListData = nil
  self.surfaceTerrainListData = {}
  for j = 1, #g_SurfaceAndActor_TerrainConfig.Terrain do
    table.insert(self.surfaceTerrainListData, {
      nameID = g_SurfaceAndActor_TerrainConfig.Terrain[j].nameID,
      terrainID = g_SurfaceAndActor_TerrainConfig.Terrain[j].terrainID,
      curClassIndex = 1,
      ItemClass = {}
    })
    self.surfaceTerrainListData[j].ItemClass[1] = {
      nameID = 9117,
      curItemIndex = 1,
      ItemList = {}
    }
    local t = TerrainParameterBlocks.PlantBlock[1].t
    for k = 1, #t do
      table.insert(self.surfaceTerrainListData[j].ItemClass[1].ItemList, {
        blockID = t[k].ID,
        nDensityVal = t[k].nDensityVal,
        Name = t[k].Name
      })
    end
    self.surfaceTerrainListData[j].ItemClass[2] = {
      nameID = 9118,
      curItemIndex = 1,
      ItemList = {}
    }
    self.surfaceTerrainListData[j].ItemClass[3] = {
      nameID = 9119,
      curItemIndex = 1,
      ItemList = {}
    }
  end
  self:LoadSurfaceItemListData()
  return self.surfaceTerrainListData
end

function TerrainEditModel:LoadSurfaceItemListData()
  local TerrainList = self.surfaceTerrainListData
  if not TerrainList then
    return
  end
  for i = 1, #TerrainList do
    local ItemClass = TerrainList[i].ItemClass
    local terrainID = TerrainList[i].terrainID
    Log("--------terrainID: " .. terrainID .. " -------- ")
    local def = DefMgr:getOriginalBiomeDefById(terrainID)
    if def ~= nil then
      for j = 1, #ItemClass do
        local ItemList = ItemClass[j].ItemList
        if j == 1 then
          for k = 1, #ItemList do
            local blockID = ItemList[k].blockID
            local Name = ItemList[k].Name
            if def[Name] then
              ItemList[k].nDensityVal = def[Name]
            else
              local nDensityVal = 0
              if string.find(Name, "ChunkGrass") then
                nDensityVal = DefMgr:getOriginalBiomeArrayVal(terrainID, blockID, "ChunkGrass")
              elseif string.find(Name, "ChunkFlowers") then
                nDensityVal = DefMgr:getOriginalBiomeArrayVal(terrainID, blockID, "ChunkFlowers")
              elseif string.find(Name, "ChunkCorals") then
                nDensityVal = DefMgr:getOriginalBiomeArrayVal(terrainID, blockID, "ChunkCorals")
              elseif string.find(Name, "ChunkSeaPlants") then
                nDensityVal = DefMgr:getOriginalBiomeArrayVal(terrainID, blockID, "ChunkSeaPlants")
              elseif string.find(Name, "ChunkJaggedFern") then
                nDensityVal = DefMgr:getOriginalBiomeArrayVal(terrainID, blockID, "ChunkJaggedFern")
              elseif string.find(Name, "ChunkTreex") then
                local plantConfig = g_SurfaceAndActor_TerrainConfig.Terrain[i].plantConfig
                if plantConfig then
                  for k = 1, #plantConfig do
                    if Name == plantConfig[k].Name then
                      nDensityVal = plantConfig[k].nDensityVal
                      break
                    end
                  end
                end
              end
              ItemList[k].nDensityVal = nDensityVal
            end
          end
        end
      end
    end
  end
end

function TerrainEditModel:GetSurfaceTerrainListData()
  return self.surfaceTerrainListData
end

function TerrainEditModel:AddPlantBlockToList(listData, blockID, density)
  if not (listData and blockID) or not density then
    return
  end
  if type(listData) ~= "table" then
    return
  end
  for key, value in pairs(listData) do
    if value.blockID == blockID then
      if value.nDensityVal <= 0 then
        value.nDensityVal = density
      else
        ShowGameTips(GetS(10508), 3)
      end
      return key
    end
  end
end

function TerrainEditModel:LoadMonsterTerrainListData()
  self.monsterTerrainListData = nil
  self.monsterTerrainListData = {}
  for j = 1, #g_SurfaceAndActor_TerrainConfig.Terrain do
    table.insert(self.monsterTerrainListData, {
      nameID = g_SurfaceAndActor_TerrainConfig.Terrain[j].nameID,
      terrainID = g_SurfaceAndActor_TerrainConfig.Terrain[j].terrainID,
      curClassIndex = 1,
      MonsterClass = {}
    })
    for nMonsterClassIndex = 1, #g_TerrainParameter_MonsterConfig do
      table.insert(self.monsterTerrainListData[j].MonsterClass, {
        nameID = g_TerrainParameter_MonsterConfig[nMonsterClassIndex].nameID,
        maxNum = g_TerrainParameter_MonsterConfig[nMonsterClassIndex].maxNum,
        typeID = g_TerrainParameter_MonsterConfig[nMonsterClassIndex].typeID,
        curMonsterIndex = 1,
        MonsterList = {}
      })
      for nMonsterIndex = 1, #g_TerrainParameter_MonsterConfig[nMonsterClassIndex].MonsterIDList do
        table.insert(self.monsterTerrainListData[j].MonsterClass[nMonsterClassIndex].MonsterList, {
          MonsterID = g_TerrainParameter_MonsterConfig[nMonsterClassIndex].MonsterIDList[nMonsterIndex],
          curNum = 0
        })
      end
    end
  end
  self:LoadMonsterNum()
end

function TerrainEditModel:LoadMonsterNum()
  for i = 1, #self.monsterTerrainListData do
    local terrainID = self.monsterTerrainListData[i].terrainID
    for j = 1, #self.monsterTerrainListData[i].MonsterClass do
      for k = 1, #self.monsterTerrainListData[i].MonsterClass[j].MonsterList do
        local Monster = self.monsterTerrainListData[i].MonsterClass[j].MonsterList[k]
        local MonsterID = Monster.MonsterID
        local curNum = DefMgr:getOriginalBiomeArrayVal(terrainID, MonsterID, "MonsterNum")
        Monster.curNum = curNum
      end
    end
  end
  if g_isTerrainEditFrameFirstShow then
    local OriginalMonsterInfo = {}
    for i = 1, #self.monsterTerrainListData do
      OriginalMonsterInfo[i] = {}
      OriginalMonsterInfo[i].MonsterClass = {}
      for j = 1, #self.monsterTerrainListData[i].MonsterClass do
        OriginalMonsterInfo[i].MonsterClass[j] = {}
        OriginalMonsterInfo[i].MonsterClass[j].MonsterList = {}
        for k = 1, #self.monsterTerrainListData[i].MonsterClass[j].MonsterList do
          local _curNum = self.monsterTerrainListData[i].MonsterClass[j].MonsterList[k].curNum
          OriginalMonsterInfo[i].MonsterClass[j].MonsterList[k] = {curNum = _curNum}
        end
      end
    end
    GetInst("TerrainEditManage"):SetOriginalMonsterInfoData(OriginalMonsterInfo)
  end
end

function TerrainEditModel:ResetMonsterNum()
  local OriginalMonsterInfo = GetInst("TerrainEditManage"):GetOriginalMonsterInfoData()
  for i = 1, #self.monsterTerrainListData do
    local terrainID = self.monsterTerrainListData[i].terrainID
    for j = 1, #self.monsterTerrainListData[i].MonsterClass do
      for k = 1, #self.monsterTerrainListData[i].MonsterClass[j].MonsterList do
        local MonsterID = self.monsterTerrainListData[i].MonsterClass[j].MonsterList[k].MonsterID
        local curNum = OriginalMonsterInfo[i].MonsterClass[j].MonsterList[k].curNum
        local def = DefMgr:getBiomeDef(terrainID)
        ModMgr:SetBiomeMonsterValByID(MonsterID, curNum, def)
        self.monsterTerrainListData[i].MonsterClass[j].MonsterList[k].curNum = curNum
      end
    end
  end
end

function TerrainEditModel:LoadMineralListData()
  self.mineralListData = nil
  self.mineralListData = {}
  local ItemList = self.mineralListData
  local nIndex = 1
  local t = g_TerrainParameter_MineralConfig.MineralList
  for i = 1, #t do
    local blockID = t[i].mineralID
    local def = DefMgr:getOriginalOreDefById(blockID)
    if def then
      ItemList[nIndex] = nil
      ItemList[nIndex] = {}
      ItemList[nIndex].SeniorParam = nil
      ItemList[nIndex].SeniorParam = {}
      ItemList[nIndex].mineralID = blockID
      ItemList[nIndex].minHeight = def.MinHeight or 1
      ItemList[nIndex].maxHeight = def.MaxHeight or 1
      ItemList[nIndex].SeniorParam.nReplaceBlockID = def.ReplaceBlock or 0
      ItemList[nIndex].SeniorParam.TryGenCount = def.TryGenCount or 1
      ItemList[nIndex].SeniorParam.nVeinNum = def.MaxVeinBlocks or 1
      nIndex = nIndex + 1
    end
  end
end

function TerrainEditModel:GetMineralListData()
  return self.mineralListData
end

function TerrainEditModel:AddMineralToList(listData, blockID)
  if blockID then
    for i = 1, #listData do
      if listData[i].mineralID == blockID then
        ShowGameTips(GetS(10508), 3)
        return
      end
    end
    ShowGameTips(GetS(4079), 3)
    table.insert(listData, {
      mineralID = blockID,
      minHeight = 10,
      maxHeight = 80,
      SeniorParam = {
        nReplaceBlockID = 0,
        bSwitchIsOpen = false,
        nProbability = 50,
        TryGenCount = 5,
        nVeinNum = 5
      }
    })
  end
end

function TerrainEditModel:NewTerrainEditorBiomeSave(editDef)
  local t_info = {
    mod_desc = {},
    property = {},
    foreign_ids = {}
  }
  t_info.property.id = editDef.ID
  t_info.property.copyid = editDef.copyId
  if editDef.ModDescInfo.version == nil or string.len(editDef.ModDescInfo.version) == 0 then
    t_info.mod_desc.version = ModMgr:getCurUserModVersion()
  else
    t_info.mod_desc.version = editDef.ModDescInfo.version
  end
  if editDef.ModDescInfo.author == nil or string.len(editDef.ModDescInfo.author) == 0 then
    t_info.mod_desc.author = AccountManager:getUin()
  else
    t_info.mod_desc.author = editDef.ModDescInfo.author
  end
  if editDef.ModDescInfo.uuid == nil or string.len(editDef.ModDescInfo.uuid) == 0 then
    if ModEditorMgr:getCurrentEditModDesc() then
      t_info.mod_desc.uuid = ModEditorMgr:getCurrentEditModDesc().uuid
    else
      t_info.mod_desc.uuid = ""
    end
  else
    t_info.mod_desc.uuid = editDef.ModDescInfo.uuid
  end
  if editDef.ModDescInfo.filename == nil or string.len(editDef.ModDescInfo.filename) == 0 then
    t_info.mod_desc.filename = editDef.ModDescInfo.filename
  end
  t_info.property.parentId = tonumber(editDef.parentId)
  t_info.property.minHeight = tonumber(editDef.MinHeight)
  t_info.property.maxHeight = tonumber(editDef.MaxHeight)
  t_info.property.topBlockId = tonumber(editDef.TopBlock)
  t_info.property.fillBlockId = tonumber(editDef.FillBlock)
  t_info.property.fillDepth = tonumber(editDef.FillDepth)
  t_info.property.geneRate = tonumber(editDef.geneRate)
  t_info.property.ChunkPumpkin = editDef.ChunkPumpkin
  t_info.property.ChunkWatermelon = editDef.ChunkWatermelon
  t_info.property.ChunkDeadBush = editDef.ChunkDeadBush
  t_info.property.ChunkReeds = editDef.ChunkReeds
  t_info.property.ChunkCactus = editDef.ChunkCactus
  t_info.property.ChunkMushroom = editDef.ChunkMushroom
  t_info.property.ChunkWaterlily = editDef.ChunkWaterlily
  t_info.property.ChunkDuckweed = editDef.ChunkDuckweed
  t_info.property.ChunkGrass = {}
  t_info.property.ChunkGrassNum = {}
  t_info.property.ChunkFlowers = {}
  t_info.property.ChunkFlowerNum = {}
  t_info.property.ChunkCorals = {}
  t_info.property.ChunkCoralNum = {}
  t_info.property.ChunkSeaPlants = {}
  t_info.property.ChunkSeaPlantNum = {}
  t_info.property.ChunkNewCorals = {}
  t_info.property.ChunkNewCoralNum = {}
  t_info.property.ChunkJaggedFern = {}
  t_info.property.ChunkJaggedFernNum = {}
  for i = 1, 4 do
    local index = i - 1
    local id = DefMgr:getBiomeDefId(2, editDef.ID, index)
    local count = DefMgr:getBiomeDefNum(2, editDef.ID, index)
    t_info.property.ChunkGrass[i] = id
    t_info.property.ChunkGrassNum[i] = count
  end
  for i = 1, 4 do
    local index = i - 1
    local id = DefMgr:getBiomeDefId(3, editDef.ID, index)
    local count = DefMgr:getBiomeDefNum(3, editDef.ID, index)
    t_info.property.ChunkFlowers[i] = id
    t_info.property.ChunkFlowerNum[i] = count
  end
  for i = 1, 8 do
    local index = i - 1
    local id = DefMgr:getBiomeDefId(4, editDef.ID, index)
    local count = DefMgr:getBiomeDefNum(4, editDef.ID, index)
    t_info.property.ChunkCorals[i] = id
    t_info.property.ChunkCoralNum[i] = count
  end
  for i = 1, 4 do
    local index = i - 1
    local id = DefMgr:getBiomeDefId(5, editDef.ID, index)
    local count = DefMgr:getBiomeDefNum(5, editDef.ID, index)
    t_info.property.ChunkSeaPlants[i] = id
    t_info.property.ChunkSeaPlantNum[i] = count
  end
  for i = 1, 8 do
    local index = i - 1
    local id = DefMgr:getBiomeDefId(7, editDef.ID, index)
    local count = DefMgr:getBiomeDefNum(7, editDef.ID, index)
    t_info.property.ChunkNewCorals[i] = id
    t_info.property.ChunkNewCoralNum[i] = count
  end
  for i = 1, 1 do
    local index = i - 1
    local id = DefMgr:getBiomeDefId(8, editDef.ID, index)
    local count = DefMgr:getBiomeDefNum(8, editDef.ID, index)
    t_info.property.ChunkJaggedFern[i] = id
    t_info.property.ChunkJaggedFernNum[i] = count
  end
  t_info.property.ChunkTreex = {}
  t_info.property.ChunkTreeNum = {}
  for i = 1, 10 do
    local index = i - 1
    local id = DefMgr:getBiomeDefId(6, editDef.ID, index)
    local count = DefMgr:getBiomeDefNum(6, editDef.ID, index)
    t_info.property.ChunkTreex[i] = id
    t_info.property.ChunkTreeNum[i] = count
  end
  t_info.property.biomeMonster = {}
  t_info.property.biomeMonsterNum = {}
  for i = 1, 48 do
    local index = i - 1
    local id = DefMgr:getBiomeDefId(1, editDef.ID, index)
    local count = DefMgr:getBiomeDefNum(1, editDef.ID, index)
    t_info.property.biomeMonster[i] = id
    t_info.property.biomeMonsterNum[i] = count
  end
  Log("t_info:XXXX")
  local dataStr = JSON:encode(t_info)
  return dataStr
end

function TerrainEditModel:NewTerrainEditorOreSave(editDef)
  local t_info = {
    property = {}
  }
  t_info.property.id = editDef.ID
  t_info.property.copyid = editDef.copyId
  t_info.property.MinHeight = editDef.MinHeight
  t_info.property.MaxHeight = editDef.MaxHeight
  t_info.property.TryGenCount = editDef.TryGenCount
  t_info.property.MaxVeinBlocks = editDef.MaxVeinBlocks
  t_info.property.ReplaceBlock = editDef.ReplaceBlock
  local dataStr = JSON:encode(t_info)
  return dataStr
end

function TerrainEditModel:SaveTerrainEditData()
  local m_biomeDef
  local m_biomeDef = {}
  ModEditorMgr:clearBiomeDef()
  do
    local MainTerrain = self.MainTerrain
    for i = 1, #MainTerrain do
      local MainTerrainID = MainTerrain[i].MainTerrainID
      local ChildTerrain = MainTerrain[i].ChildTerrain
      for j = 1, #ChildTerrain do
        local ChildTerrainID = ChildTerrain[j].ChildTerrainID
        local Set = ChildTerrain[j].Set
        local parentId = MainTerrainID or 0
        local copyId = ChildTerrainID or 0
        local minHeight = (Set.Height.Min - 32) * 3.8 / 64 - 1.9
        local maxHeight = (Set.Height.Max - Set.Height.Min - 16) / 16
        if 2 < maxHeight then
          maxHeight = 2
        end
        minHeight = string.format("%.1f", minHeight)
        maxHeight = string.format("%.1f", maxHeight)
        Log("pushValue: Set.Height.Min = " .. Set.Height.Min .. ", Set.Height.Max = " .. Set.Height.Max)
        Log("saveValue: minHeight = " .. minHeight .. ", maxHeight = " .. maxHeight)
        local topBlockId = Set.SurfaceBlock.blockID or 165
        local fillBlockId = Set.FillBlock.blockID or 165
        local fillDepth = Set.FillHeight.Val or 2
        local geneRate = Set.Probability.Val or 100
        local def = ModEditorMgr:retriveTempBiomeDef(parentId, copyId)
        if def ~= nil then
          def.MinHeight = minHeight
          def.MaxHeight = maxHeight
          def.FillBlock = fillBlockId
          def.FillDepth = fillDepth
          def.TopBlock = topBlockId
          def.geneRate = geneRate
          if nil == m_biomeDef[def.copyId] then
            m_biomeDef[def.copyId] = {}
            m_biomeDef[def.copyId].ID = def.ID
            m_biomeDef[def.copyId].copyId = def.copyId
            m_biomeDef[def.copyId].parentId = def.parentId
            m_biomeDef[def.copyId].ModDescInfo = def.ModDescInfo
            m_biomeDef[def.copyId].MinHeight = def.MinHeight
            m_biomeDef[def.copyId].MaxHeight = def.MaxHeight
            m_biomeDef[def.copyId].TopBlock = def.TopBlock
            m_biomeDef[def.copyId].FillBlock = def.FillBlock
            m_biomeDef[def.copyId].FillDepth = def.FillDepth
            m_biomeDef[def.copyId].geneRate = def.geneRate
            m_biomeDef[def.copyId].ChunkPumpkin = def.ChunkPumpkin
            m_biomeDef[def.copyId].ChunkWatermelon = def.ChunkWatermelon
            m_biomeDef[def.copyId].ChunkDeadBush = def.ChunkDeadBush
            m_biomeDef[def.copyId].ChunkReeds = def.ChunkReeds
            m_biomeDef[def.copyId].ChunkCactus = def.ChunkCactus
            m_biomeDef[def.copyId].ChunkMushroom = def.ChunkMushroom
            m_biomeDef[def.copyId].ChunkWaterlily = def.ChunkWaterlily
            m_biomeDef[def.copyId].ChunkDuckweed = def.ChunkDuckweed
          end
          m_biomeDef[def.copyId].MinHeight = minHeight
          m_biomeDef[def.copyId].MaxHeight = maxHeight
          m_biomeDef[def.copyId].FillBlock = fillBlockId
          m_biomeDef[def.copyId].FillDepth = fillDepth
          m_biomeDef[def.copyId].TopBlock = topBlockId
          m_biomeDef[def.copyId].geneRate = geneRate
        end
      end
    end
  end
  do
    local TerrainList = self.surfaceTerrainListData
    for i = 1, #TerrainList do
      local ItemClass = TerrainList[i].ItemClass
      local terrainID = TerrainList[i].terrainID
      local parentId = self:GetParentByChildTerrainId(terrainID)
      local def = ModEditorMgr:retriveTempBiomeDef(parentId, terrainID)
      if def ~= nil then
        if nil == m_biomeDef[def.copyId] then
          Log("2.copyId = " .. def.copyId)
          m_biomeDef[def.copyId] = {}
          m_biomeDef[def.copyId].ID = def.ID
          m_biomeDef[def.copyId].copyId = def.copyId
          m_biomeDef[def.copyId].parentId = def.parentId
          m_biomeDef[def.copyId].ModDescInfo = def.ModDescInfo
          m_biomeDef[def.copyId].MinHeight = def.MinHeight
          m_biomeDef[def.copyId].MaxHeight = def.MaxHeight
          m_biomeDef[def.copyId].TopBlock = def.TopBlock
          m_biomeDef[def.copyId].FillBlock = def.FillBlock
          m_biomeDef[def.copyId].FillDepth = def.FillDepth
          m_biomeDef[def.copyId].geneRate = def.geneRate
          m_biomeDef[def.copyId].ChunkPumpkin = def.ChunkPumpkin
          m_biomeDef[def.copyId].ChunkWatermelon = def.ChunkWatermelon
          m_biomeDef[def.copyId].ChunkDeadBush = def.ChunkDeadBush
          m_biomeDef[def.copyId].ChunkReeds = def.ChunkReeds
          m_biomeDef[def.copyId].ChunkCactus = def.ChunkCactus
          m_biomeDef[def.copyId].ChunkMushroom = def.ChunkMushroom
          m_biomeDef[def.copyId].ChunkWaterlily = def.ChunkWaterlily
          m_biomeDef[def.copyId].ChunkDuckweed = def.ChunkDuckweed
        end
        for j = 1, #ItemClass do
          local ItemList = ItemClass[j].ItemList
          for k = 1, #ItemList do
            local blockID = ItemList[k].blockID
            local Name = ItemList[k].Name
            local nDensityVal = ItemList[k].nDensityVal
            Log("terrainID = " .. terrainID .. ", blockID = " .. blockID .. ", nDensityVal = " .. nDensityVal .. ", Name = " .. Name)
            if def[Name] then
              def[Name] = nDensityVal
              ModMgr:SetBiomeChunkArrayValByIndex(blockID, nDensityVal, def, Name)
              Log("1111: Name = " .. Name .. ", val = " .. def[Name])
              m_biomeDef[def.copyId][Name] = nDensityVal
            elseif string.find(Name, "ChunkGrass") then
              ModMgr:SetBiomeChunkArrayValByIndex(blockID, nDensityVal, def, "ChunkGrass")
            elseif string.find(Name, "ChunkFlowers") then
              ModMgr:SetBiomeChunkArrayValByIndex(blockID, nDensityVal, def, "ChunkFlowers")
            elseif string.find(Name, "ChunkCorals") then
              ModMgr:SetBiomeChunkArrayValByIndex(blockID, nDensityVal, def, "ChunkCorals")
            elseif string.find(Name, "ChunkSeaPlants") then
              ModMgr:SetBiomeChunkArrayValByIndex(blockID, nDensityVal, def, "ChunkSeaPlants")
            elseif string.find(Name, "ChunkTreex") then
              ModMgr:SetBiomeChunkArrayValByIndex(blockID, nDensityVal, def, "ChunkTreex")
            elseif string.find(Name, "ChunkNewCorals") then
              ModMgr:SetBiomeChunkArrayValByIndex(blockID, nDensityVal, def, "ChunkNewCorals")
            elseif string.find(Name, "ChunkJaggedFern") then
              ModMgr:SetBiomeChunkArrayValByIndex(blockID, nDensityVal, def, "ChunkJaggedFern")
            end
          end
        end
      end
    end
  end
  do
    local TerrainList = self.monsterTerrainListData
    for i = 1, #TerrainList do
      local MonsterClass = TerrainList[i].MonsterClass
      local terrainID = TerrainList[i].terrainID
      local def = DefMgr:getBiomeDef(terrainID)
      if def ~= nil then
        if nil == m_biomeDef[def.copyId] then
          m_biomeDef[def.copyId] = {}
          m_biomeDef[def.copyId].ID = def.ID
          m_biomeDef[def.copyId].copyId = def.copyId
          m_biomeDef[def.copyId].parentId = def.parentId
          m_biomeDef[def.copyId].ModDescInfo = def.ModDescInfo
          m_biomeDef[def.copyId].MinHeight = def.MinHeight
          m_biomeDef[def.copyId].MaxHeight = def.MaxHeight
          m_biomeDef[def.copyId].TopBlock = def.TopBlock
          m_biomeDef[def.copyId].FillBlock = def.FillBlock
          m_biomeDef[def.copyId].FillDepth = def.FillDepth
          m_biomeDef[def.copyId].geneRate = def.geneRate
          m_biomeDef[def.copyId].ChunkPumpkin = def.ChunkPumpkin
          m_biomeDef[def.copyId].ChunkWatermelon = def.ChunkWatermelon
          m_biomeDef[def.copyId].ChunkDeadBush = def.ChunkDeadBush
          m_biomeDef[def.copyId].ChunkReeds = def.ChunkReeds
          m_biomeDef[def.copyId].ChunkCactus = def.ChunkCactus
          m_biomeDef[def.copyId].ChunkMushroom = def.ChunkMushroom
          m_biomeDef[def.copyId].ChunkWaterlily = def.ChunkWaterlily
          m_biomeDef[def.copyId].ChunkDuckweed = def.ChunkDuckweed
        end
        m_biomeDef[def.copyId].biomeMonster = {}
        m_biomeDef[def.copyId].biomeMonsterNum = {}
        local t_3_info = {
          biomeMonster = {},
          biomeMonsterNum = {}
        }
        local biomeMonster = {}
        local biomeMonsterNum = {}
        for j = 1, #MonsterClass do
          local MonsterList = MonsterClass[j].MonsterList
          for k = 1, #MonsterList do
            local MonsterID = MonsterList[k].MonsterID
            local curNum = MonsterList[k].curNum
            t_3_info.biomeMonster[k] = MonsterID
            t_3_info.biomeMonsterNum[k] = curNum
            ModMgr:SetBiomeMonsterValByID(MonsterID, MonsterList[k].curNum, def)
            m_biomeDef[def.copyId].biomeMonster[k] = MonsterID
            m_biomeDef[def.copyId].biomeMonsterNum[k] = curNum
          end
        end
      end
    end
    if m_biomeDef then
      for i = 0, MAX_BIOME_TYPE - 1 do
        if m_biomeDef[i] then
          local dataStr = self:NewTerrainEditorBiomeSave(m_biomeDef[i], {}, true)
          local name = "biomes_" .. m_biomeDef[i].copyId
          print("biomeSave-" .. m_biomeDef[i].copyId .. "--" .. m_biomeDef[i].ID .. "---" .. dataStr)
          ModEditorMgr:requestCreateBiome(dataStr, name)
        end
      end
    end
  end
  ModMgr:enableClearMapDefaultOreWorld()
  do
    local ItemList = self.mineralListData
    for i = 1, #ItemList do
      local minHeight = ItemList[i].minHeight
      local maxHeight = ItemList[i].maxHeight
      local mineralID = ItemList[i].mineralID
      local nReplaceBlockID = ItemList[i].SeniorParam.nReplaceBlockID
      local TryGenCount = ItemList[i].SeniorParam.TryGenCount
      local nVeinNum = ItemList[i].SeniorParam.nVeinNum
      local def = ModEditorMgr:retriveTempOreDef(mineralID)
      if def ~= nil then
        def.MinHeight = minHeight
        def.MaxHeight = maxHeight
        def.TryGenCount = TryGenCount
        def.MaxVeinBlocks = nVeinNum
        def.ReplaceBlock = nReplaceBlockID
        local dataStr = self:NewTerrainEditorOreSave(def)
        local name = "ores_" .. def.ID
        ModEditorMgr:requestCreateOre(dataStr, name)
      end
    end
  end
  ModEditorMgr:requestSaveTempMapModSetting()
end

function TerrainEditModel:GetParentByChildTerrainId(_ChildTerrainID)
  local MainTerrain = self.MainTerrain
  for i = 1, #MainTerrain do
    local MainTerrainID = MainTerrain[i].MainTerrainID
    local ChildTerrain = MainTerrain[i].ChildTerrain
    for j = 1, #ChildTerrain do
      local ChildTerrainID = ChildTerrain[j].ChildTerrainID
      if _ChildTerrainID == ChildTerrainID then
        return MainTerrainID
      end
    end
  end
  return _ChildTerrainID
end

function TerrainEditModel:LoadTemporaryData()
  self.MainTerrain = GetInst("TerrainEditManage"):GetMainTerrainData()
  self.surfaceTerrainListData = GetInst("TerrainEditManage"):GetSurfaceTerrainListData()
  self.mineralListData = GetInst("TerrainEditManage"):GetMineralListData()
end

function TerrainEditModel:UpdateTemporaryData()
  GetInst("TerrainEditManage"):SetMainTerrainData(self.MainTerrain)
  GetInst("TerrainEditManage"):SetSurfaceTerrainListData(self.surfaceTerrainListData)
  GetInst("TerrainEditManage"):SetMineralListData(self.mineralListData)
end

function TerrainEditModel:GetCurorldType()
  local params = self:GetIncomingParam()
  if params and params.curtype then
    return params.curtype
  end
  return 0
end

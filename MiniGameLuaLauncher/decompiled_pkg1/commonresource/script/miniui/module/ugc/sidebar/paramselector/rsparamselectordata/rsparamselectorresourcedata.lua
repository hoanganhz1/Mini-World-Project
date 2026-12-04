local RSParamSelectorResourceData = ClassEx("RSParamSelectorResourceData")

function RSParamSelectorResourceData:Init()
  self.pluginAddId = -1001
  self.m_ResData = {}
  self.ModelDataConfig = {
    tcount = 6,
    [1] = {
      name = GetS(31006),
      tabicon = {
        "ui://ugc_visualcode/icon_mat_41",
        "ui://ugc_visualcode/icon_mat_42_selector"
      },
      subtab = 5,
      [1] = {
        subName = GetS(3820)
      },
      [2] = {
        subName = GetS(15366)
      },
      [3] = {
        subName = GetS(15367)
      },
      [4] = {
        subName = GetS(15368)
      },
      [5] = {
        subName = GetS(15369)
      }
    },
    [2] = {
      name = GetS(31004),
      tabicon = {
        "ui://ugc_visualcode/icon_var_171",
        "ui://ugc_visualcode/icon_var_172"
      },
      subtab = 4,
      [1] = {
        subName = GetS(3820)
      },
      [2] = {
        subName = GetS(30107)
      },
      [3] = {
        subName = GetS(30104)
      },
      [4] = {
        subName = GetS(9246)
      }
    },
    [3] = {
      name = GetS(3627),
      tabicon = {
        "ui://ugc_visualcode/icon_model_31",
        "ui://ugc_visualcode/icon_model_32"
      },
      subtab = 3,
      [1] = {
        subName = GetS(3820)
      },
      [2] = {
        subName = GetS(16101)
      },
      [3] = {
        subName = GetS(16100)
      }
    },
    [4] = {
      name = GetS(34604),
      tabicon = {
        "ui://ugc_visualcode/icon_mat_21",
        "ui://ugc_visualcode/icon_mat_22_selector"
      },
      subtab = 5,
      [1] = {
        subName = GetS(3820)
      },
      [2] = {
        subName = GetS(16282)
      },
      [3] = {
        subName = GetS(16284)
      },
      [4] = {
        subName = GetS(8508)
      },
      [5] = {
        subName = GetS(9062)
      }
    },
    [5] = {
      name = GetS(3528),
      tabicon = {
        "ui://ugc_visualcode/icon_mat_11",
        "ui://ugc_visualcode/icon_mat_12_selector"
      },
      subtab = 5,
      [1] = {
        subName = GetS(3820)
      },
      [2] = {
        subName = GetS(15351)
      },
      [3] = {
        subName = GetS(15352)
      },
      [4] = {
        subName = GetS(15353)
      },
      [5] = {
        subName = GetS(15354)
      }
    },
    [6] = {
      name = "\229\174\158\228\189\147-\230\181\139\232\175\149",
      tabicon = {
        "ui://ugc_visualcode/icon_mat_11",
        "ui://ugc_visualcode/icon_mat_12_selector"
      },
      subtab = 1,
      [1] = {
        subName = GetS(3820)
      }
    }
  }
  self.EntityModelConfig = {
    {
      Name = "\229\156\134\230\159\177-\230\181\139\232\175\149",
      index = 2,
      id = 10995
    },
    {
      Name = "\229\156\134\233\148\165-\230\181\139\232\175\149",
      index = 3,
      id = 10996
    },
    {
      Name = "\233\149\191\230\150\185\228\189\147-\230\181\139\232\175\149",
      index = 0,
      id = 10997
    },
    {
      Name = "\231\144\131-\230\181\139\232\175\149",
      index = 1,
      id = 10998
    },
    {
      Name = "\230\150\156\233\157\162-\230\181\139\232\175\149",
      index = 4,
      id = 10999
    }
  }
  self.MaterialDataConfig = {
    tcount = 1,
    [1] = {
      name = "\229\174\158\228\189\147-\230\181\139\232\175\149",
      tabicon = {
        "ui://ugc_visualcode/icon_mat_11",
        "ui://ugc_visualcode/icon_mat_12_selector"
      },
      subtab = 1,
      [1] = {
        subName = GetS(3820)
      }
    }
  }
  self.EntityMaterialConfig = {
    {
      Name = "\230\181\139\232\175\1491",
      matcapTex = "Resources/minigame/mcTest.png",
      diffuseTex = "Resources/minigame/custommat/wall.png",
      iconPath = "icon1.png"
    }
  }
end

function RSParamSelectorResourceData:Clear()
  self.m_ResData = {}
end

function RSParamSelectorResourceData:entityModelIdToType(id)
  local realId = tonumber(id)
  for i = 1, #self.EntityModelConfig do
    if realId == self.EntityModelConfig.id then
      return i
    end
  end
  return 1
end

function RSParamSelectorResourceData:GetModel()
  if self.m_ResData[SceneEditorUIDef.selectorResource.model] then
    return self.m_ResData[SceneEditorUIDef.selectorResource.model]
  end
  if GetInst("GeniusMgr"):IsOpenGeniusSys() then
    self.ModelDataConfig[2] = {
      name = GetS(31004),
      tabicon = {
        "ui://ugc_visualcode/icon_var_171",
        "ui://ugc_visualcode/icon_var_172"
      },
      subtab = 3,
      [1] = {
        subName = GetS(3820)
      },
      [2] = {
        subName = GetS(30104)
      },
      [3] = {
        subName = GetS(9246)
      }
    }
  end
  local Data = {}
  Data.tcount = self.ModelDataConfig.tcount
  for i = 1, Data.tcount do
    if i == 1 then
      Data[i] = self:GetModelByTab({ix = i, ingoreadd = true})
    else
      Data[i] = copy_table(self.ModelDataConfig[i])
      Data[i].next = {ix = i}
    end
  end
  if not self.m_ResData[SceneEditorUIDef.selectorResource.model] then
    self.m_ResData[SceneEditorUIDef.selectorResource.model] = Data
  end
  return Data
end

function RSParamSelectorResourceData:GetModelByTab(info)
  local Data = copy_table(self.ModelDataConfig[info.ix])
  
  local function insertData(subIndex, def, isImportPrefab)
    if subIndex and def and Data[subIndex + 1] then
      local item = {}
      if info.ix == 1 then
        item.id = "mob_" .. def.ID
        item.name = def.Name
      elseif info.ix == 2 then
        local ix = subIndex
        if GetInst("GeniusMgr"):IsOpenGeniusSys() then
          ix = ix + 1
        end
        if ix == 1 then
          item.id = "role_" .. def.Model
          item.name = def.Name
        elseif ix == 2 then
          item.id = "skin_" .. def.ID
          item.name = def.Name
        elseif ix == 3 then
          if def.addflag then
            item = def
          else
            item.id = "avator_" .. def.id
            item.def = def
            item.name = def.name
          end
        end
      elseif info.ix == 4 then
        item.id = "item_" .. def.ID
        item.name = def.Name
      elseif info.ix == 5 then
        item.id = "block_" .. def.ID
        item.name = def.Name
      elseif info.ix == 3 then
        item = def
      elseif info.ix == 6 then
        item.id = "item_" .. def.id
        item.index = tostring(def.index)
        item.name = def.Name
        item.baseShape = true
      end
      table.insert(Data[subIndex + 1], item)
      if subIndex + 1 ~= 1 and not item.addflag then
        if info.ix ~= 3 then
          table.insert(Data[1], item)
        else
          for k, v in pairs(Data[1]) do
            if v.id == item.id then
              return
            end
          end
          table.insert(Data[1], item)
        end
      end
    else
      local item = {}
      if info.ix == 6 then
        item.id = "item_" .. def.id
        item.index = tostring(def.index)
        item.name = def.Name
        item.baseShape = true
      end
      table.insert(Data[1], item)
    end
  end
  
  if info.ix == 1 then
    local num = MonsterCsv:getNum()
    for i = 1, num do
      local def = MonsterCsv:getByIndex(i - 1)
      if def and def.Model ~= "" and def.CopyID == 0 and def.ScriptDisable ~= 1 then
        if def.TriggerType == 1 then
          insertData(1, def)
        elseif def.TriggerType == 2 then
          insertData(2, def)
        elseif def.TriggerType == 3 or def.TriggerType == 5 then
          local horseDef = DefMgr:getHorseDef(def.ID)
          if horseDef then
            if horseDef.HorseType == 2 then
              insertData(3, def)
            end
          else
            insertData(3, def)
          end
        elseif def.TriggerType == 4 and def.ID ~= 3122 then
          insertData(4, def)
        end
      end
    end
    local horseInfos = AccountManager:getAccountData():getHorse_all()
    for i = 1, #horseInfos do
      local horseInfo = horseInfos[i]
      local horseID = horseInfo.RiderID
      local level = horseInfo.RiderLevel
      for curLv = 1, level do
        local realHorseId = horseID + curLv
        local horseDef = DefMgr:getHorseDef(realHorseId)
        local monsterDef = MonsterCsv:get(realHorseId)
        if monsterDef and horseDef and horseDef.HorseType == 3 then
          insertData(3, monsterDef)
        end
      end
    end
  end
  if info.ix == 2 then
    local roleix = 1
    if not GetInst("GeniusMgr"):IsOpenGeniusSys() then
      local num = DefMgr:getRoleDefNum()
      local model = math.floor(num / 3)
      for i = 1, model do
        local def = DefMgr:getRoleDef(i, 0)
        if def and AccountManager:getAccountData():getGenuisLv(def.Model) > -1 then
          insertData(roleix, def)
        end
      end
      roleix = roleix + 1
    end
    local num = RoleSkinCsv:getNum()
    for i = 1, num do
      local skinDef = RoleSkinCsv:getByIndex(i - 1)
      if skinDef and AccountManager:getAccountData():getSkinTime(skinDef.ID) == -1 then
        insertData(roleix, skinDef)
      end
    end
    roleix = roleix + 1
    insertData(roleix, {addflag = true})
    local icount = ChangeModelManager:getAvatorCount()
    for i = 1, icount do
      local json = ChangeModelManager:getAvatorData(i - 1)
      if json ~= "" then
        local data = json2table(json)
        insertData(roleix, data)
      end
    end
  end
  if info.ix == 3 then
    local _tab = LoadResourceLibModel(RES_MODEL_CLASS)
    for index, model in ipairs(_tab) do
      insertData(1, {
        modeltype = model.modeltype,
        modelfilename = model.modelfilename,
        class = model.class,
        name = model.modelname,
        folderIndex = model.folderIndex,
        id = model.id
      })
    end
    _tab = LoadResourceLibModel(MAP_MODEL_CLASS)
    for index, model in ipairs(_tab) do
      insertData(2, {
        modeltype = model.modeltype,
        modelfilename = model.modelfilename,
        class = model.class,
        name = model.modelname,
        folderIndex = model.folderIndex,
        id = model.id
      })
    end
    _tab = LoadResourceLibModel_UGC(true)
    for index, model in ipairs(_tab) do
      insertData(2, model, true)
    end
  end
  if info.ix == 4 then
    local num = ItemDefCsv:getNum()
    for i = 4095, num do
      local def = ItemDefCsv:get(i - 1)
      if def and def.ScriptMasking and def.ScriptMasking ~= 1 and def.TriggerType >= 6 and def.TriggerType <= 12 and def.ID ~= 12781 and def.Model and def.Model ~= "" and def.CopyID == 0 then
        if def.TriggerType == 8 then
          insertData(1, def)
        elseif def.TriggerType == 10 then
          insertData(2, def)
        elseif def.TriggerType == 12 then
          insertData(3, def)
        elseif def.TriggerType == 6 or def.TriggerType == 7 or def.TriggerType == 9 then
          insertData(4, def)
        end
      end
    end
  end
  if info.ix == 5 then
    local num = BlockDefCsv:getNum()
    for i = 1, num do
      local def = BlockDefCsv:get(i - 1, false)
      if def and 1 <= def.TriggerType and def.TriggerType <= 4 and def.CopyID == 0 and def.MeshType ~= 0 then
        local ret = ChangeModelManager:hasMeshBlock(def.ID)
        if ret then
          if def.TriggerType == 1 then
            insertData(1, def)
          elseif def.TriggerType == 2 then
            insertData(2, def)
          elseif def.TriggerType == 3 then
            insertData(3, def)
          elseif def.TriggerType == 4 then
            insertData(4, def)
          end
        end
      end
    end
  end
  if info.ix == 6 then
    insertData(-1, self.EntityModelConfig[1])
    insertData(-1, self.EntityModelConfig[2])
    insertData(-1, self.EntityModelConfig[3])
    insertData(-1, self.EntityModelConfig[4])
    insertData(-1, self.EntityModelConfig[5])
  end
  if not info.ingoreadd then
    self.m_ResData[SceneEditorUIDef.selectorResource.model][info.ix] = Data
  end
  return Data
end

function RSParamSelectorResourceData:GetMaterial()
  if self.m_ResData[SceneEditorUIDef.selectorResource.material] then
    return self.m_ResData[SceneEditorUIDef.selectorResource.material]
  end
  local Data = {}
  Data.tcount = self.MaterialDataConfig.tcount
  for i = 1, Data.tcount do
    if i == 1 then
      Data[i] = self:GetMaterialByTab({ix = i, ingoreadd = true})
    else
      Data[i] = copy_table(self.MaterialDataConfig[i])
      Data[i].next = {ix = i}
    end
  end
  if not self.m_ResData[SceneEditorUIDef.selectorResource.material] then
    self.m_ResData[SceneEditorUIDef.selectorResource.material] = Data
  end
  return Data
end

function RSParamSelectorResourceData:GetMaterialByTab(info)
  local Data = copy_table(self.MaterialDataConfig[info.ix])
  
  local function insertData(subIndex, def)
    if def then
      local item = {}
      if info.ix == 1 then
        item.id = "mat_" .. tostring(def.ID)
      end
      table.insert(Data[1], item)
    end
  end
  
  if info.ix == 1 then
    local csvConfig = GetInst("CsvConfig")
    local lineSize = csvConfig:GetLineNum("ResMaterial")
    for i = 1, lineSize do
      local row = csvConfig:GetOneLineValues("ResMaterial", i)
      insertData(-1, row)
    end
  end
  if not info.ingoreadd then
    self.m_ResData[SceneEditorUIDef.selectorResource.material][info.ix] = Data
  end
  return Data
end

function RSParamSelectorResourceData:ResetResDataByType(type)
  if self.m_ResData[type] then
    self.m_ResData[type] = nil
  end
end

function RSParamSelectorResourceData:SetModifyPluginData(data)
  self.m_modifyPluginData = data
end

function RSParamSelectorResourceData:CorrectModifyPluginData(def)
  if self.m_modifyPluginData and def and self.m_modifyPluginData.id and def.ID and self.m_modifyPluginData.id == def.ID then
    def.CopyID = self.m_modifyPluginData.CopyID
    self.m_modifyPluginData = nil
  end
end

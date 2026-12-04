local UGCSelectorResourceData = ClassEx("UGCSelectorResourceData")

function UGCSelectorResourceData:Init()
  self.pluginAddId = -1001
  self.m_ResData = {}
end

function UGCSelectorResourceData:initDataConfig()
  local cfgTable = UGCSelectorCfg.scencecfgTabel[UGCSelectorDef.ScenceType.Default]
  self.NewEditType = cfgTable.NewEditType
  self.GetDataConfig = cfgTable.GetDataConfig
  self.ModelDataConfig = cfgTable.ModelDataConfig
  self.MaterialDataConfig = cfgTable.MaterialDataConfig
  self.PicDataConfig = cfgTable.PicDataConfig
end

function UGCSelectorResourceData:initWithScenceType(scenceType)
  self:initDataConfig()
  if not scenceType or scenceType == UGCSelectorDef.ScenceType.Default then
    return
  end
  local cfgTable = UGCSelectorCfg.scencecfgTabel[scenceType]
  if not cfgTable then
    return
  end
  if cfgTable.NewEditType then
    self.NewEditType = cfgTable.NewEditType
  end
  if cfgTable.GetDataConfig then
    self.GetDataConfig = cfgTable.GetDataConfig
  end
  if cfgTable.ModelDataConfig then
    self.ModelDataConfig = cfgTable.ModelDataConfig
  end
  if cfgTable.MaterialDataConfig then
    self.MaterialDataConfig = cfgTable.MaterialDataConfig
  end
  if cfgTable.PicDataConfig then
    self.PicDataConfig = cfgTable.PicDataConfig
  end
end

function UGCSelectorResourceData:Clear()
  self.m_ResData = {}
end

function UGCSelectorResourceData:GetModel()
  if self.m_ResData[UGCSelectorDef.selectorResource.model] then
    return self.m_ResData[UGCSelectorDef.selectorResource.model]
  end
  local Data = {}
  Data.tcount = self.ModelDataConfig.tcount
  for i = 1, Data.tcount do
    if self.ModelDataConfig[i].type == UGCSelectorDef.ModelType.ROLE and GetInst("GeniusMgr"):IsOpenGeniusSys() then
      self.ModelDataConfig[i] = {
        name = GetS(31004),
        tabicon = {
          "ui://ugc_visualcode/icon_var_171",
          "ui://ugc_visualcode/icon_var_172"
        },
        subtab = 3,
        type = UGCSelectorDef.ModelType.ROLE,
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
    if i == 1 then
      Data[i] = self:GetModelByTab({ix = i, ingoreadd = true})
    else
      Data[i] = copy_table(self.ModelDataConfig[i])
      Data[i].next = {ix = i}
    end
  end
  if not self.m_ResData[UGCSelectorDef.selectorResource.model] then
    self.m_ResData[UGCSelectorDef.selectorResource.model] = Data
  end
  return Data
end

function UGCSelectorResourceData:GetModelByTab(info)
  local Data = copy_table(self.ModelDataConfig[info.ix])
  local type = self.ModelDataConfig[info.ix].type
  
  local function insertData(subIndex, def, isImportPrefab)
    if subIndex and def and Data[subIndex + 1] then
      local item = {}
      if type == UGCSelectorDef.ModelType.MONSTER then
        item.id = "mob_" .. def.ID
        item.name = def.Name
      elseif type == UGCSelectorDef.ModelType.ROLE then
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
      elseif type == UGCSelectorDef.ModelType.ITEM then
        item.id = "item_" .. def.ID
        item.name = def.Name
      elseif type == UGCSelectorDef.ModelType.BLOCK then
        item.id = "block_" .. def.ID
        item.name = def.Name
      elseif type == UGCSelectorDef.ModelType.RESOURCE then
        item = def
      elseif type == UGCSelectorDef.ModelType.ENTITY then
        item.id = "newModel_" .. def.ID
        item.name = def.Name
        item.subType = def.SubType
        item.index = def.ID % 10
        item.baseShape = true
      end
      table.insert(Data[subIndex + 1], item)
      if subIndex + 1 ~= 1 and not item.addflag then
        if type ~= UGCSelectorDef.ModelType.RESOURCE then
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
    end
  end
  
  if type == UGCSelectorDef.ModelType.MONSTER then
    local num = MonsterCsv:getNum()
    for i = 1, num do
      local def = MonsterCsv:getByIndex(i - 1)
      if def and def.Model ~= "" and not string.startswith(def.Model, "p") and def.CopyID == 0 and def.ScriptDisable ~= 1 then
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
  if type == UGCSelectorDef.ModelType.ROLE then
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
  if type == UGCSelectorDef.ModelType.RESOURCE then
    _tab = LoadResourceLibModel_UGC(true)
    for index, model in ipairs(_tab) do
      insertData(2, model, true)
    end
  end
  if type == UGCSelectorDef.ModelType.ITEM then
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
  if type == UGCSelectorDef.ModelType.BLOCK then
    local num = BlockDefCsv:getNum()
    for i = 1, num do
      local def = BlockDefCsv:get(i - 1, false)
      if def and 1 <= def.TriggerType and def.TriggerType <= 4 and def.CopyID == 0 and def.MeshType ~= 0 then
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
  if type == UGCSelectorDef.ModelType.ENTITY then
    local csvConfig = GetInst("CsvConfig")
    local lineSize = csvConfig:GetLineNum("ResModel")
    for i = 1, lineSize do
      local def = csvConfig:GetOneLineValues("ResModel", i)
      if def then
        if def.SubType == 1 then
          insertData(1, def)
        elseif def.SubType == 2 then
          insertData(2, def)
        elseif def.SubType == 3 then
          insertData(3, def)
        end
      end
    end
  end
  if not info.ingoreadd then
    self.m_ResData[UGCSelectorDef.selectorResource.model][info.ix] = Data
  end
  return Data
end

function UGCSelectorResourceData:GetPirture(isWorldSkyCB, foreReload)
  if self.m_ResData[UGCSelectorDef.selectorResource.priture] and not foreReload then
    return self.m_ResData[UGCSelectorDef.selectorResource.priture]
  end
  local Data = {}
  if not GetInst("UIEditorPicSelectorMgr").data.curLayerOneTab or foreReload then
    GetInst("UIEditorPicSelectorMgr"):getLayerOneTab(isWorldSkyCB)
  end
  local tabs = GetInst("UIEditorPicSelectorMgr").data.curLayerOneTab
  local ix = 1
  for i = 1, #tabs do
    if tabs[i] == 10 or tabs[i] == 11 or tabs[i] == 8 or tabs[i] == 0 then
      local tmdata = copy_table(self.PicDataConfig[tabs[i]])
      local cfg = GetInst("UIEditorPicSelectorMgr"):getSelectorData(i, isWorldSkyCB)
      local data = GetInst("UIEditorPicSelectorMgr"):GetPirtureByTab(i, isWorldSkyCB)
      if data and cfg then
        tmdata.subtab = #cfg
        if data.tableList and 0 < #data.tableList then
          for j = 1, #data.tableList do
            tmdata[j] = data.tableList[j]
            tmdata[j].subName = cfg[j].name
          end
          if tabs[i] == 11 or tabs[i] == 8 then
            table.insert(tmdata[1], 1, {addflag = true})
          end
          Data[ix] = tmdata
          ix = ix + 1
        end
      end
    elseif self.PicDataConfig[tabs[i]] then
      Data[ix] = copy_table(self.PicDataConfig[tabs[i]])
      Data[ix].next = {
        ix = i,
        type = tabs[i]
      }
      ix = ix + 1
    end
  end
  if not self.m_ResData[UGCSelectorDef.selectorResource.priture] then
    self.m_ResData[UGCSelectorDef.selectorResource.priture] = Data
  end
  Data.tcount = #Data
  return Data
end

local CodeObjectCfg = {
  [1] = {
    name = GetS(300344),
    tabicon = {
      "ui://ugc_visualcode/icon_custom_1",
      "ui://ugc_visualcode/icon_custom_2"
    },
    subtab = 1,
    [1] = {
      subName = GetS(41215)
    }
  },
  [2] = {
    name = GetS(300345),
    tabicon = {
      "ui://ugc_visualcode/icon_var_61",
      "ui://ugc_visualcode/icon_var_62"
    },
    subtab = 7,
    [1] = {
      subName = GetS(41215)
    },
    [2] = {
      subName = GetS(3528)
    },
    [3] = {
      subName = GetS(31006)
    },
    [4] = {
      subName = GetS(34604)
    },
    [5] = {
      subName = GetS(1231)
    },
    [6] = {
      subName = GetS(1230)
    },
    [7] = {
      subName = GetS(11006)
    },
    [8] = {
      subName = GetS(34606)
    }
  },
  [3] = {
    name = GetS(300346),
    tabicon = {
      "ui://ugc_visualcode/icon_ui",
      "ui://ugc_visualcode/icon_ui_select"
    },
    subtab = 1,
    [1] = {
      subName = GetS(41215)
    }
  },
  tcount = 3
}

function UGCSelectorResourceData:GetCodeObject()
  local cfg = UgcDeepCopy(CodeObjectCfg)
  local workspaceDB = GetInst("CodeActorMgr"):GetWorkSpaceList()
  local codeObjs = {}
  for id, workspace in pairs(workspaceDB or {}) do
    local actorType = workspace.VCEnterEnv.actorType
    local actorId = workspace.VCEnterEnv.actorId
    if actorType == UGCSelectorDef.ActorType.UI then
      actorId = workspace.VCEnterEnv.uiid
    end
    if not codeObjs[actorType] then
      codeObjs[actorType] = {}
    end
    if not codeObjs[actorType][actorId] then
      codeObjs[actorType][actorId] = {}
    end
    codeObjs[actorType][actorId] = workspace
  end
  for actorType, workspaceList in pairs(codeObjs or {}) do
    for actorId, workspace in pairs(workspaceList) do
      local list
      if actorType == UGCSelectorDef.ActorType.Global then
        list = cfg[1][1]
        table.insert(list, workspace)
      elseif actorType == UGCSelectorDef.ActorType.UI then
        list = cfg[3][1]
        table.insert(list, workspace)
      else
        local idx = actorType + 1
        list = cfg[2][idx]
        table.insert(cfg[2][1], workspace)
        table.insert(list, workspace)
      end
    end
  end
  return cfg
end

local BluePrintObj = {
  [1] = {
    name = GetS(6032),
    tabicon = {
      "ui://ugc_visualcode/icon_blueprint_official",
      "ui://ugc_visualcode/icon_blueprint_official_sel"
    }
  },
  [2] = {
    name = "\232\135\170\229\174\154\228\185\137",
    tabicon = {
      "ui://ugc_visualcode/icon_custom_1",
      "ui://ugc_visualcode/icon_custom_2"
    }
  },
  tcount = 2
}

function UGCSelectorResourceData:GetBluePrint()
  local types = {
    [1] = OfficialBluePrint,
    [2] = CustomBluePrint
  }
  local cfg = UgcDeepCopy(BluePrintObj)
  if UGCBluePrintMgrIns then
    for index = 1, 2 do
      local typ = types[index]
      local num = UGCBluePrintMgrIns:GetBluePrintNums(typ)
      for i = 1, num do
        local idx = i - 1
        local blueprint = UGCBluePrintMgrIns:GetBluePrint(typ, idx)
        if blueprint then
          table.insert(cfg[index], {
            type = typ,
            key = blueprint:GetKey(),
            id = string.format("%d,%s", typ, blueprint:GetKey()),
            name = blueprint:GetName()
          })
        end
      end
    end
  end
  return cfg
end

local WorldSkyObj = {
  [1] = {
    name = GetS(6032),
    tabicon = {
      "ui://ugc_visualcode/icon_blueprint_official",
      "ui://ugc_visualcode/icon_blueprint_official_sel"
    }
  },
  tcount = 1
}

function UGCSelectorResourceData:GetSkyBoxTemplate()
  local cfg = UgcDeepCopy(WorldSkyObj)
  if EnvSetData then
    local skyTemplates = EnvSetData:GetSkyTemplates()
    if skyTemplates then
      for i = 1, #skyTemplates do
        local template = skyTemplates[i]
        if template then
          table.insert(cfg[1], {
            type = 1,
            key = i,
            id = template.TemplateIdx,
            name = EnvSetData:GetSkyTemplateName(template.TemplateIdx),
            iconPath = template.iconPath
          })
        end
      end
    end
  end
  return cfg
end

function UGCSelectorResourceData:GetPostProcessLUTTemplate()
  local cfg = UgcDeepCopy(WorldSkyObj)
  if EnvSetData then
    local defTemplate = EnvSetData:GetLutTexDefaultTemplate()
    if defTemplate then
      table.insert(cfg[1], {
        type = 1,
        key = 1,
        id = 1,
        name = defTemplate.Name,
        iconPath = defTemplate.iconPath
      })
    end
    local templates = EnvSetData:GetLutTexTemplates()
    if templates then
      for i = 1, #templates do
        local t = templates[i]
        if t then
          table.insert(cfg[1], {
            type = 1,
            key = i + 1,
            id = i + 1,
            name = t.Name,
            iconPath = t.iconPath
          })
        end
      end
    end
  end
  return cfg
end

function UGCSelectorResourceData:GetPostProcessTemplate()
  local cfg = UgcDeepCopy(WorldSkyObj)
  if EnvSetData then
    local templates = EnvSetData:GetPostProcessTemplates()
    if templates then
      for i = 1, #templates do
        local t = templates[i]
        if t then
          table.insert(cfg[1], {
            type = 1,
            key = t.TemplateIdx,
            id = t.TemplateIdx,
            name = EnvSetData:GetPostProcessTemplateName(t.TemplateIdx),
            iconPath = t.iconPath
          })
        end
      end
    end
  end
  return cfg
end

function UGCSelectorResourceData:GetPirtureByTab(info, isWorldSkyCB)
  local Data = copy_table(self.PicDataConfig[info.type])
  local data = GetInst("UIEditorPicSelectorMgr"):GetPirtureByTab(info.ix, isWorldSkyCB)
  local tabs = GetInst("UIEditorPicSelectorMgr").data.curLayerOneTab
  if data then
    local cfg = GetInst("UIEditorPicSelectorMgr"):getSelectorData(info.ix, isWorldSkyCB)
    if cfg then
      Data.subtab = #cfg
      if data.tableList then
        for j = 1, #data.tableList do
          if cfg[j] then
            Data[j] = data.tableList[j]
            Data[j].subName = cfg[j].name
          end
        end
        if tabs[info.ix] == 11 or tabs[info.ix] == 8 then
          table.insert(Data[1], 1, {addflag = true})
        end
      end
    end
  end
  for i = 1, #self.m_ResData[UGCSelectorDef.selectorResource.priture] do
    if self.m_ResData[UGCSelectorDef.selectorResource.priture][i].next and self.m_ResData[UGCSelectorDef.selectorResource.priture][i].next.type == info.type then
      self.m_ResData[UGCSelectorDef.selectorResource.priture][i] = Data
      break
    end
  end
  return Data
end

function UGCSelectorResourceData:GetPirtureTabIdInfo()
  return GetInst("UIEditorPicSelectorMgr").data.curLayerOneTab
end

function UGCSelectorResourceData:GetData(type)
  if self.m_ResData[type] then
    return self.m_ResData[type]
  end
  self.m_selectuuid = GetInst("VisualCodeUIHelper"):GetCurUUID() or ""
  if self.m_selectuuid == ModMgr:getMapDefaultModUUID() or not ModMgr:getMapModByUUID(self.m_selectuuid) then
    self.m_selectuuid = ""
  end
  local icount = 0
  local tcount = 0
  local Data = {}
  local addedData = {}
  local pluginAddId = self.pluginAddId
  local pluginAddDef
  if not self.GetDataConfig[type] then
    return Data
  end
  local cfg = self.GetDataConfig[type]
  
  local function parsedata(itype, def)
    if not def then
      return
    end
    if not Data[itype] then
      tcount = tcount + 1
      Data[itype] = {}
      Data[itype].name = cfg.GetTypeName(itype)
      Data[itype].tabicon = cfg.GetTabIconPath(itype)
    end
    icount = icount + 1
    if def.ID == pluginAddId then
      table.insert(Data[itype], {
        id = def.ID,
        name = def.Name,
        isplugn = cfg.isPlugin and cfg.isPlugin(def) or nil,
        addflag = def.addflag,
        FirstClassifyID = def.FirstClassifyID,
        SecondClassifyID = def.SecondClassifyID
      })
    else
      local FirstClassifyIDTemp
      if pluginAddDef and pluginAddDef.FirstClassifyID then
        FirstClassifyIDTemp = pluginAddDef.FirstClassifyID
      end
      if not addedData[def.ID] then
        addedData[def.ID] = true
      else
        return
      end
      table.insert(Data[itype], {
        id = def.ID,
        name = def.Name,
        isplugn = cfg.isPlugin and cfg.isPlugin(def) or nil,
        iconpath = cfg.GetIconPath and cfg.GetIconPath(def) or nil,
        edited = cfg.IsEdited and cfg.IsEdited(def, itype) or nil,
        FirstClassifyID = FirstClassifyIDTemp,
        uuid = cfg.GetUUID and cfg.GetUUID(def) or nil,
        TriggerType = def.TriggerType or nil,
        type = itype,
        CopyID = def.CopyID
      })
    end
  end
  
  if cfg.GetCustomPluginAddDef then
    pluginAddDef = cfg.GetCustomPluginAddDef()
    if self.m_selectuuid == "" and pluginAddDef then
      local addType = cfg.CheckDef(pluginAddDef)
      if addType then
        parsedata(addType, pluginAddDef)
      end
    end
  end
  if cfg.GetDefaultCount then
    local num = cfg.GetDefaultCount()
    for i = 1, num do
      local def = cfg.GetDefaultDef(i)
      self:CorrectModifyPluginData(def)
      local itype = cfg.CheckDef(def)
      if itype then
        parsedata(itype, def)
      end
    end
    if type == UGCSelectorDef.selectorResource.motion and not Data[2] then
      Data[2] = Data[3]
      Data[3] = nil
    end
    if cfg.GetCustomCount and cfg.GetCustomDef then
      local num, list = cfg.GetCustomCount()
      for i = 1, num do
        local def
        if list then
          def = list[i]
        else
          def = cfg.GetCustomDef(i)
        end
        self:CorrectModifyPluginData(def)
        local itype = cfg.CheckDef(def)
        if itype then
          parsedata(itype, def)
        end
      end
    end
  end
  Data.icount = icount
  Data.tcount = tcount
  if not self.m_ResData[type] then
    self.m_ResData[type] = Data
  end
  return Data
end

function UGCSelectorResourceData:ResetResDataByType(type)
  if self.m_ResData[type] then
    self.m_ResData[type] = nil
  end
end

function UGCSelectorResourceData:SetModifyPluginData(data)
  self.m_modifyPluginData = data
end

function UGCSelectorResourceData:CorrectModifyPluginData(def)
  if self.m_modifyPluginData and def and self.m_modifyPluginData.id and def.ID and self.m_modifyPluginData.id == def.ID then
    def.CopyID = self.m_modifyPluginData.CopyID
    self.m_modifyPluginData = nil
  end
end

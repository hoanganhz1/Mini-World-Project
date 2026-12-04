local AllModelSelectorModel = Class("AllModelSelectorModel", ClassList.UIBaseModel)

function AllModelSelectorModel:Create(param)
  return ClassList.AllModelSelectorModel.new(param)
end

function AllModelSelectorModel:Init()
  self.data.curTabIndex = 1
  self.data.curSubIndex = 0
  self.data.curCellIndex = 1
  self.data.lastCellIndex = 0
  self.data.curScale = 1
  self.data.isDeleting = false
  self.data.selectList = {}
  self.data.TabList = {}
  self.data.CoustomAvator = 0
end

function AllModelSelectorModel:insertData(tabIndex, subIndex, def)
  if tabIndex and subIndex and def and self.data.TabList[tabIndex] and self.data.TabList[tabIndex][subIndex] then
    local item = {def = def, type = subIndex}
    table.insert(self.data.TabList[tabIndex][subIndex].DefList, item)
    if subIndex ~= 0 then
      table.insert(self.data.TabList[tabIndex][0].DefList, item)
    end
  end
end

function AllModelSelectorModel:OrganizeTabList()
  if self:GetIncomingParam().resLibOnly then
    self:OrganizeResLibList()
    return
  end
  self.data.TabList = {
    [self.define.tabType.MONSTER] = {
      tabName = GetS(31006),
      tabNum = 5,
      [0] = {
        DefList = {},
        subName = GetS(3820)
      },
      [1] = {
        DefList = {},
        subName = GetS(15366)
      },
      [2] = {
        DefList = {},
        subName = GetS(15367)
      },
      [3] = {
        DefList = {},
        subName = GetS(15368)
      },
      [4] = {
        DefList = {},
        subName = GetS(15369)
      }
    },
    [self.define.tabType.RESOURCE_LIB] = {
      tabName = GetS(3627),
      tabNum = 3,
      [0] = {
        DefList = {},
        subName = GetS(3820)
      },
      [1] = {
        DefList = {},
        subName = GetS(16101)
      },
      [2] = {
        DefList = {},
        subName = GetS(16100)
      }
    },
    [self.define.tabType.TOOL] = {
      tabName = GetS(34604),
      tabNum = 5,
      [0] = {
        DefList = {},
        subName = GetS(3820)
      },
      [1] = {
        DefList = {},
        subName = GetS(16282)
      },
      [2] = {
        DefList = {},
        subName = GetS(16284)
      },
      [3] = {
        DefList = {},
        subName = GetS(8508)
      },
      [4] = {
        DefList = {},
        subName = GetS(9062)
      }
    },
    [self.define.tabType.BLOCK] = {
      tabName = GetS(3528),
      tabNum = 5,
      [0] = {
        DefList = {},
        subName = GetS(3820)
      },
      [1] = {
        DefList = {},
        subName = GetS(15351)
      },
      [2] = {
        DefList = {},
        subName = GetS(15352)
      },
      [3] = {
        DefList = {},
        subName = GetS(15353)
      },
      [4] = {
        DefList = {},
        subName = GetS(15354)
      }
    }
  }
  if not Genius_Helper or not GetInst("GeniusMgr"):IsOpenGeniusSys() then
    self.data.TabList[self.define.tabType.ACTOR] = {
      tabName = GetS(31004),
      tabNum = 4,
      [0] = {
        DefList = {},
        subName = GetS(3820)
      },
      [1] = {
        DefList = {},
        subName = GetS(30107)
      },
      [2] = {
        DefList = {},
        subName = GetS(30104)
      },
      [3] = {
        DefList = {},
        subName = GetS(9246)
      }
    }
  else
    self.data.TabList[self.define.tabType.ACTOR] = {
      tabName = GetS(31004),
      tabNum = 3,
      [0] = {
        DefList = {},
        subName = GetS(3820)
      },
      [1] = {
        DefList = {},
        subName = GetS(30104)
      },
      [2] = {
        DefList = {},
        subName = GetS(9246)
      }
    }
  end
  local CUR = 1
  local num = MonsterCsv:getNum()
  for i = 1, num do
    local def = MonsterCsv:getByIndex(i - 1)
    if def and def.Model ~= "" and def.CopyID == 0 and def.ScriptDisable ~= 1 then
      if def.TriggerType == 1 then
        self:insertData(CUR, 1, def)
      elseif def.TriggerType == 2 then
        self:insertData(CUR, 2, def)
      elseif def.TriggerType == 3 or def.TriggerType == 5 then
        local horseDef = DefMgr:getHorseDef(def.ID)
        if horseDef then
          if horseDef.HorseType == 2 then
            self:insertData(CUR, 3, def)
          end
        else
          self:insertData(CUR, 3, def)
        end
      elseif def.TriggerType == 4 and def.ID ~= 3122 then
        self:insertData(CUR, 4, def)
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
        self:insertData(CUR, 3, monsterDef)
      end
    end
  end
  CUR = 2
  local roleTypeIdx = 0
  if not GetInst("GeniusMgr"):IsOpenGeniusSys() then
    roleTypeIdx = roleTypeIdx + 1
    local num = DefMgr:getRoleDefNum()
    local model = math.floor(num / 3)
    for i = 1, model do
      local def = DefMgr:getRoleDef(i, 0)
      if def and AccountManager:getAccountData():getGenuisLv(def.Model) > -1 then
        self:insertData(CUR, roleTypeIdx, def)
      end
    end
  end
  roleTypeIdx = roleTypeIdx + 1
  local num = RoleSkinCsv:getNum()
  for i = 1, num do
    local skinDef = RoleSkinCsv:getByIndex(i - 1)
    if skinDef and AccountManager:getAccountData():getSkinTime(skinDef.ID) == -1 then
      self:insertData(CUR, roleTypeIdx, skinDef)
    end
  end
  roleTypeIdx = roleTypeIdx + 1
  local icount = ChangeModelManager and ChangeModelManager:getAvatorCount() or ResourceCenter:getMapAcatorCount()
  for i = 1, icount do
    local json = ChangeModelManager and ChangeModelManager:getAvatorData(i - 1) or ResourceCenter:getAvatorData(i - 1)
    if json ~= "" then
      local data = json2table(json)
      self:insertData(CUR, roleTypeIdx, data)
      self.data.CoustomAvator = self.data.CoustomAvator + 1
    end
  end
  CUR = 3
  self.mapCache = {}
  local _tab = LoadResourceLibModel(RES_MODEL_CLASS)
  for index, model in ipairs(_tab) do
    self:insertData(CUR, 1, {
      modeltype = model.modeltype,
      modelfilename = model.modelfilename,
      class = model.class,
      name = model.modelname,
      folderIndex = model.folderIndex
    })
  end
  _tab = LoadResourceLibModel(MAP_MODEL_CLASS)
  for index, model in ipairs(_tab) do
    self:insertData(CUR, 2, {
      modeltype = model.modeltype,
      modelfilename = model.modelfilename,
      class = model.class,
      name = model.modelname,
      folderIndex = model.folderIndex
    })
    self.mapCache[model.modelfilename] = true
  end
  CUR = 4
  local num = ItemDefCsv:getNum()
  for i = 1, num do
    local def = ItemDefCsv:get(i - 1)
    if def and def.ScriptMasking and def.ScriptMasking ~= 1 then
      if 1 <= def.TriggerType and 4 >= def.TriggerType and def.CopyID == 0 and def.MeshType ~= 0 then
        local ret = false
        ret = ChangeModelManager:hasMeshBlock(def.ID)
        if ret then
          if def.TriggerType == 1 then
            self:insertData(5, 1, def)
          elseif def.TriggerType == 2 then
            self:insertData(5, 2, def)
          elseif def.TriggerType == 3 then
            self:insertData(5, 3, def)
          elseif def.TriggerType == 4 then
            self:insertData(5, 4, def)
          end
        end
      elseif def.TriggerType >= 6 and def.TriggerType <= 12 and def.ID ~= 12781 and def.Model and def.Model ~= "" and def.CopyID == 0 then
        if def.TriggerType == 8 then
          self:insertData(CUR, 1, def)
        elseif def.TriggerType == 10 then
          self:insertData(CUR, 2, def)
        elseif def.TriggerType == 12 then
          self:insertData(CUR, 3, def)
        elseif def.TriggerType == 6 or def.TriggerType == 7 or def.TriggerType == 9 then
          self:insertData(CUR, 4, def)
        end
      end
    end
  end
end

function AllModelSelectorModel:OrganizeResLibList()
  self.data.TabList = {
    [self.define.tabType.RESOURCE_LIB] = {
      tabName = GetS(3627),
      tabNum = 3,
      [0] = {
        DefList = {},
        subName = GetS(3820)
      },
      [1] = {
        DefList = {},
        subName = GetS(16101)
      },
      [2] = {
        DefList = {},
        subName = GetS(16100)
      }
    }
  }
  local CUR = self.define.tabType.RESOURCE_LIB
  self.mapCache = {}
  local _tab = LoadResourceLibModel(RES_MODEL_CLASS)
  for index, model in ipairs(_tab) do
    self:insertData(CUR, 1, {
      modeltype = model.modeltype,
      modelfilename = model.modelfilename,
      class = model.class,
      name = model.modelname,
      folderIndex = model.folderIndex
    })
  end
  _tab = LoadResourceLibModel(MAP_MODEL_CLASS)
  for index, model in ipairs(_tab) do
    self:insertData(CUR, 2, {
      modeltype = model.modeltype,
      modelfilename = model.modelfilename,
      class = model.class,
      name = model.modelname,
      folderIndex = model.folderIndex
    })
    self.mapCache[model.modelfilename] = true
  end
end

function AllModelSelectorModel:UpdateDingzhiTabList()
  local tabIndex = 2
  local subIndex = not GetInst("GeniusMgr"):IsOpenGeniusSys() and 3 or 2
  local num = 0
  self.data.TabList[tabIndex][subIndex].DefList = {}
  local icount = ChangeModelManager and ChangeModelManager:getAvatorCount() or ResourceCenter:getMapAcatorCount()
  for i = 1, icount do
    local json = ChangeModelManager and ChangeModelManager:getAvatorData(i - 1) or ResourceCenter:getAvatorData(i - 1)
    if json ~= "" then
      local data = json2table(json)
      table.insert(self.data.TabList[tabIndex][subIndex].DefList, {def = data, type = subIndex})
      self.data.selectList[i] = false
      num = num + 1
    end
  end
  self.data.TabList[tabIndex][0].DefList = {}
  for i = 1, self.data.TabList[tabIndex].tabNum - 1 do
    for _, item in ipairs(self.data.TabList[tabIndex][i].DefList) do
      table.insert(self.data.TabList[tabIndex][0].DefList, item)
    end
  end
  self.data.CoustomAvator = num
  return num
end

function AllModelSelectorModel:IsEnableModelType(modeltype)
  return true
end

function AllModelSelectorModel:CheckSaveToMap()
  local curTabList = self:GetCurSelectedTabList()
  if curTabList.DefList and #curTabList.DefList > 0 then
    local def = curTabList.DefList[self:GetCurCellIndex()].def
    if def and def.class == RES_MODEL_CLASS and not self.mapCache[def.modelfilename] then
      ResourceCenter:moveResToClass(RES_MODEL_CLASS, MAP_MODEL_CLASS, def.folderIndex, 0, def.modelfilename, CUSTOM_MODEL_TYPE)
      g_LuaEvent:dispatchEvent(ET.COPY_CUSTOM_MODEL_TO_MAP_SUCC)
    end
  end
end

function AllModelSelectorModel:GetTabList()
  return self.data.TabList
end

function AllModelSelectorModel:SetCurTabIndex(index)
  self.data.curTabIndex = index
end

function AllModelSelectorModel:GetCurTabIndex()
  return self.data.curTabIndex
end

function AllModelSelectorModel:SetCurSubIndex(index)
  self.data.curSubIndex = index
end

function AllModelSelectorModel:GetCurSubIndex()
  return self.data.curSubIndex
end

function AllModelSelectorModel:SetCurCellIndex(index)
  self.data.lastCellIndex = self.data.curCellIndex
  self.data.curCellIndex = index
end

function AllModelSelectorModel:GetCurCellIndex()
  return self.data.curCellIndex
end

function AllModelSelectorModel:GetLastCellIndex()
  return self.data.lastCellIndex
end

function AllModelSelectorModel:SetScale(curScale)
  if curScale then
    self.data.curScale = curScale
  end
end

function AllModelSelectorModel:GetScale()
  return self.data.curScale or 1
end

function AllModelSelectorModel:isDingzhi(index, subIndex)
  index = index or self:GetCurTabIndex()
  subIndex = subIndex or self:GetCurSubIndex()
  if not GetInst("GeniusMgr"):IsOpenGeniusSys() then
    return index == 2 and subIndex == 3
  end
  return index == 2 and subIndex == 2
end

function AllModelSelectorModel:GetCurModelID()
  local item = self.data.TabList[self.data.curTabIndex][self.data.curSubIndex].DefList[self.data.curCellIndex]
  local id = ""
  if item and item.def then
    local def = item.def
    if self.data.curTabIndex == self.define.tabType.RESOURCE_LIB then
      if def.modeltype == IMPORT_ACTOR_MODEL or def.modeltype == IMPORT_ITEM_MODEL or def.modeltype == IMPORT_BLOCK_MODEL then
        id = "importmodel_" .. def.modelfilename
      elseif def.modeltype == FULLY_ACTOR_MODEL or def.modeltype == FULLY_PACKING_CUSTOM_MODEL or def.modeltype == FULLY_BLOCK_MODEL or def.modeltype == FULLY_ITEM_MODEL then
        id = "fullycustom_" .. def.modelfilename
      elseif def.modeltype == ACTOR_MODEL then
        id = "custom_" .. def.modelfilename
      elseif def.modeltype >= BLOCK_MODEL and def.modeltype <= BOW_MODEL then
        id = "custom_" .. def.modelfilename
      end
    elseif self.data.curTabIndex == 1 then
      id = "mob_" .. def.ID
    elseif self.data.curTabIndex == 2 then
      if not GetInst("GeniusMgr"):IsOpenGeniusSys() then
        if item.type == 1 then
          id = "role_" .. def.Model
        elseif item.type == 2 then
          id = "skin_" .. def.ID
        elseif item.type == 3 then
          id = "avator_" .. def.id
        end
      elseif item.type == 1 then
        id = "skin_" .. def.ID
      elseif item.type == 2 then
        id = "avator_" .. def.id
      end
    elseif self.data.curTabIndex == 4 then
      id = "item_" .. def.ID
    elseif self.data.curTabIndex == 5 then
      id = "block_" .. def.ID
    end
  end
  return id
end

function AllModelSelectorModel:GetCurSelectedTabList()
  if self.data.TabList and self.data.TabList[self.data.curTabIndex] and self.data.TabList[self.data.curTabIndex][self.data.curSubIndex] then
    return self.data.TabList[self.data.curTabIndex][self.data.curSubIndex]
  end
  return {}
end

function AllModelSelectorModel:SetAvatorDelBtnState(isDeleting)
  self.data.isDeleting = isDeleting
  for i = 1, #self.data.selectList do
    self.data.selectList[i] = false
  end
end

function AllModelSelectorModel:GetAvatorDelBtnState()
  return self.data.isDeleting
end

function AllModelSelectorModel:SetAvatorSelectState(index, bState)
  self.data.selectList[index] = bState
end

function AllModelSelectorModel:GetAvatorSelectState(index)
  return self.data.selectList[index]
end

function AllModelSelectorModel:GetAvatorSelectList()
  return self.data.selectList
end

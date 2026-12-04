local VisualCodeCfgListModel = ClassEx("VisualCodeCfgListModel")

function VisualCodeCfgListModel:Create(param)
  return ClassList.VisualCodeCfgListModel.new(param)
end

function VisualCodeCfgListModel:Init(param)
  print("VisualCodeCfgListModel:init")
  self.incomingParam = param.incomingParam or {}
  self._dataManager = GetInst("VisualCodeDataManager")
  self.data = {}
  self.data.blockType = {}
  self.data.hasInit = false
  self.data.blockListTab = {}
  self.data.varlibBlock = {}
  self.data.varlibsorsortTab = {
    {},
    {}
  }
  self.data.curBlockType = self.incomingParam.showBlockType or 0
  self.data.layer2ChooseIdx = {}
  self.data.BlockTypelistPosY = {}
  self.data.actorInfo = {}
  local help = GetInst("VisualCodeUIHelper")
  self.data.actorInfo.actorType = help.actorType
  self.data.actorInfo.actorDefId = help.actorDefId
  self.data.actorInfo.actorDefType = help.actorDefType
  self.data.actorInfo.isInTempleteMap = help.isInTempleteMap
  self.SceneFilterFlag = {
    GLOBAL = 1,
    LOCAL = 2,
    ITEMTYPE = 3,
    TEMPLATE_MAP = 4,
    CUSTOM_UI = 5,
    SELECTOR = 6
  }
  self.triggerSortIdx = 10001
  self.FunctionSortIdx = 10002
end

local VarDatacfg = {
  [1018] = {
    sortid = 3,
    titleIdx = 4,
    isgroup = false,
    checktype = 17
  },
  [1019] = {
    sortid = 3,
    titleIdx = 4,
    isgroup = true,
    checktype = 18
  },
  [1031] = {
    sortid = 4,
    titleIdx = 3,
    isgroup = false,
    checktype = 30
  },
  [1033] = {
    sortid = 4,
    titleIdx = 3,
    isgroup = true,
    checktype = 32
  },
  [1025] = {
    sortid = 5,
    titleIdx = 9,
    isgroup = false,
    checktype = 24
  },
  [1067] = {
    sortid = 5,
    titleIdx = 9,
    isgroup = true,
    checktype = 66
  },
  [1028] = {
    sortid = 6,
    titleIdx = 10,
    isgroup = false,
    checktype = 27
  },
  [1068] = {
    sortid = 6,
    titleIdx = 10,
    isgroup = true,
    checktype = 67
  },
  [1040] = {
    sortid = 12,
    titleIdx = 12,
    isgroup = false,
    checktype = 39
  },
  [1070] = {
    sortid = 12,
    titleIdx = 12,
    isgroup = true,
    checktype = 69
  },
  [1045] = {
    sortid = 14,
    titleIdx = 11,
    isgroup = false,
    checktype = 44
  },
  [1071] = {
    sortid = 14,
    titleIdx = 11,
    isgroup = true,
    checktype = 70
  },
  [1001] = {
    sortid = 21,
    titleIdx = 6,
    isgroup = false,
    checktype = 2
  },
  [1063] = {
    sortid = 21,
    titleIdx = 6,
    isgroup = true,
    checktype = 62
  },
  [1002] = {
    sortid = 22,
    titleIdx = 5,
    isgroup = false,
    checktype = 3
  },
  [1062] = {
    sortid = 22,
    titleIdx = 5,
    isgroup = true,
    checktype = 61
  },
  [1005] = {
    sortid = 23,
    titleIdx = 1,
    isgroup = false,
    checktype = 6
  },
  [1064] = {
    sortid = 23,
    titleIdx = 1,
    isgroup = true,
    checktype = 63
  },
  [1010] = {
    sortid = 24,
    titleIdx = 2,
    isgroup = false,
    checktype = 11
  },
  [1065] = {
    sortid = 24,
    titleIdx = 2,
    isgroup = true,
    checktype = 64
  },
  [1014] = {
    sortid = 25,
    titleIdx = 7,
    isgroup = false,
    checktype = 13
  },
  [1066] = {
    sortid = 25,
    titleIdx = 7,
    isgroup = true,
    checktype = 65
  },
  [1032] = {
    sortid = 26,
    titleIdx = 8,
    isgroup = false,
    checktype = 31
  },
  [1069] = {
    sortid = 26,
    titleIdx = 8,
    isgroup = true,
    checktype = 68
  },
  [1084] = {
    sortid = 27,
    titleIdx = 13,
    isgroup = false,
    checktype = 83
  },
  [1085] = {
    sortid = 28,
    titleIdx = 14,
    isgroup = false,
    checktype = 84
  }
}

function VisualCodeCfgListModel:GetSortIdxCfg(layer1Type)
  local ret = {}
  if layer1Type ~= VisualCodeDef.ShowBlockType.VARLIB then
    local actorType = GetInst("VisualCodeUIHelper").actorType
    for i = 1, 28 do
      table.insert(ret, i)
    end
    table.remove(ret, 10)
    table.insert(ret, 3, 10)
    if actorType == VisualCodeDef.ActorType.UI then
      table.remove(ret, 13)
      table.insert(ret, 1, 13)
    end
    if layer1Type == VisualCodeDef.ShowBlockType.ACTION then
      table.remove(ret, 18)
      table.insert(ret, 3, 18)
    end
  else
    for _, v in pairs(VarDatacfg) do
      local ix = v.titleIdx
      if not ret[ix] then
        ret[ix] = v.sortid
      end
    end
  end
  return ret
end

function VisualCodeCfgListModel:GetVarTitleIx(checktype)
  for _, v in pairs(VarDatacfg) do
    if v.checktype == checktype then
      return v.titleIdx
    end
  end
  return 1
end

function VisualCodeCfgListModel:GetConfigTab()
  if self.data.hasInit then
    return
  end
  local list = self._dataManager:GetTemplateCfg()
  local blockListTab = {}
  local blockTypeList = {}
  local interface = GetInst("VisualCodeInterface")
  local count = 1
  for layer1Type, group in ipairs(list) do
    local color = interface:GetColorShowblockType(layer1Type)
    local typeInfo = {
      sortTab = {},
      sortList = {},
      color = color,
      category = group.category,
      name = interface:GetLayer1TypeName(layer1Type)
    }
    table.insert(blockTypeList, typeInfo)
    blockListTab[layer1Type] = {}
    local oneBlockList = blockListTab[layer1Type]
    local sortListCfg = self:GetSortIdxCfg(layer1Type)
    group.blocklist = group.blocklist or {}
    local titleIdx = layer1Type == VisualCodeDef.ShowBlockType.EVENT and 2 or 1
    for _, sortIdx in ipairs(sortListCfg) do
      local sortCfg = group.blocklist[sortIdx]
      if sortCfg then
        if not typeInfo.sortTab[sortIdx] and layer1Type ~= VisualCodeDef.ShowBlockType.VARLIB then
          local title = {
            isTitle = true,
            name = interface:GetLayer2Name(sortIdx),
            titleIdx = titleIdx
          }
          table.insert(oneBlockList, title)
          table.insert(typeInfo.sortList, sortIdx)
          typeInfo.sortTab[sortIdx] = 1
        elseif layer1Type == VisualCodeDef.ShowBlockType.VARLIB and sortIdx ~= 7 then
          table.insert(typeInfo.sortList, sortIdx)
          titleIdx = 0
          typeInfo.sortTab[sortIdx] = 0
        end
        for _, cfg in ipairs(sortCfg) do
          if cfg.BlockType ~= 11 and cfg.BlockType ~= 12 and self:filterData(cfg.ID, layer1Type, cfg.SceneFilter, sortIdx, cfg.Display) then
            count = count + 1
            local param = {
              cfg = cfg,
              color = color,
              category = group.category,
              uiCfg = GetInst("VisualCodeDataManager"):ChangeBlockCfg(cfg),
              titleIdx = titleIdx
            }
            table.insert(oneBlockList, param)
            typeInfo.sortTab[sortIdx] = typeInfo.sortTab[sortIdx] + 1
          elseif (cfg.BlockType == 11 or cfg.BlockType == 12) and 50099 ~= cfg.ID then
            local scope = cfg.BlockType == 11 and 2 or 1
            local checktype = cfg.output
            
            local function GetMapVarData(tscope, tchecktype)
              local data = GetInst("VisualCodeSelectorVarlibData"):GetDataByTypeEx(tscope, tchecktype)
              for _, v in pairs(data) do
                local blockCfg = GetInst("VisualCodeCreater"):GetCustomVarBlockCfg(v.id, tchecktype, tscope == 2, v.name)
                local param = {
                  cfg = blockCfg,
                  color = color,
                  category = group.category,
                  uiCfg = GetInst("VisualCodeDataManager"):ChangeBlockCfg(blockCfg),
                  scope = tscope,
                  id = v.id
                }
                table.insert(oneBlockList, param)
                typeInfo.sortTab[sortIdx] = typeInfo.sortTab[sortIdx] + 1
                self.data.varlibsorsortTab[tscope][sortIdx] = self.data.varlibsorsortTab[tscope][sortIdx] + 1
              end
            end
            
            if self:GetVarGroupCheckType(cfg.ID) then
              local groupname = interface:GetVarlibName(sortIdx, true)
              if groupname then
                local grouptitle = {
                  isTitle = true,
                  scope = scope,
                  name = groupname,
                  titleIdx = self:GetVarTitleIx(cfg.output)
                }
                table.insert(oneBlockList, grouptitle)
                typeInfo.sortTab[sortIdx] = typeInfo.sortTab[sortIdx] + 1
                if not self.data.varlibsorsortTab[scope][sortIdx] then
                  self.data.varlibsorsortTab[scope][sortIdx] = 0
                end
                self.data.varlibsorsortTab[scope][sortIdx] = self.data.varlibsorsortTab[scope][sortIdx] + 1
                table.insert(oneBlockList, {
                  isAdd = true,
                  scope = scope,
                  checktype = self:GetVarGroupCheckType(cfg.ID)
                })
                typeInfo.sortTab[sortIdx] = typeInfo.sortTab[sortIdx] + 1
                GetMapVarData(scope, self:GetVarGroupCheckType(cfg.ID))
                self.data.varlibsorsortTab[scope][sortIdx] = self.data.varlibsorsortTab[scope][sortIdx] + 1
              end
            else
              local title = {
                isTitle = true,
                scope = scope,
                name = interface:GetVarlibName(sortIdx, false),
                titleIdx = self:GetVarTitleIx(cfg.output)
              }
              table.insert(oneBlockList, title)
              typeInfo.sortTab[sortIdx] = typeInfo.sortTab[sortIdx] + 1
              if not self.data.varlibsorsortTab[scope][sortIdx] then
                self.data.varlibsorsortTab[scope][sortIdx] = 0
              end
              self.data.varlibsorsortTab[scope][sortIdx] = self.data.varlibsorsortTab[scope][sortIdx] + 1
              table.insert(oneBlockList, {
                isAdd = true,
                scope = scope,
                checktype = checktype
              })
              typeInfo.sortTab[sortIdx] = typeInfo.sortTab[sortIdx] + 1
              GetMapVarData(scope, checktype)
              self.data.varlibsorsortTab[scope][sortIdx] = self.data.varlibsorsortTab[scope][sortIdx] + 1
            end
          end
        end
        if typeInfo.sortTab[sortIdx] == 1 then
          table.remove(oneBlockList, #oneBlockList)
          table.remove(typeInfo.sortList, #typeInfo.sortList)
          print("Type " .. layer1Type .. " Remove sort " .. sortIdx)
        else
          titleIdx = titleIdx + 1
        end
      end
    end
  end
  self.data.blockListTab = blockListTab
  self.data.blockTypeList = blockTypeList
  self:AddTriggerEventCfg()
  self:AddFunctionCfg()
  self:FlushVarLib()
  self.data.hasInit = true
end

function VisualCodeCfgListModel:AddTriggerEventCfg()
  local interface = GetInst("VisualCodeInterface")
  local blockListTab = self.data.blockListTab
  local blockTypeList = self.data.blockTypeList
  local title = {
    isTitle = true,
    name = interface:GetLayer2Name(self.triggerSortIdx),
    titleIdx = 1
  }
  local param = {
    cfg = {
      visual = true,
      BlockName = GetS(13001),
      Type = VisualCodeDef.ShowBlockType.EVENT,
      type = VCBlockName.Event,
      name = VCBlockName.Event,
      blockType = VSBlockType.Event,
      eventName = "EventClickBlock",
      preStatement = VSStatementType.Null,
      nextStatement = VSStatementType.Input,
      Icon = "trigger",
      messages = {
        {
          msg = GetS(300167)
        }
      }
    },
    titleIdx = 1,
    trigger = self:TriggerCfg()
  }
  param.uiCfg = GetInst("VisualCodeDataManager"):ChangeBlockCfg(param.cfg)
  table.insert(blockListTab[VisualCodeDef.ShowBlockType.EVENT], 1, title)
  table.insert(blockListTab[VisualCodeDef.ShowBlockType.EVENT], 2, param)
  blockTypeList[VisualCodeDef.ShowBlockType.EVENT].sortTab[self.triggerSortIdx] = 2
  table.insert(blockTypeList[VisualCodeDef.ShowBlockType.EVENT].sortList, 1, self.triggerSortIdx)
end

function VisualCodeCfgListModel:TriggerCfg()
  return {
    type = VCSpecialType.TriggerBlock,
    blockType = VSBlockType.TriggerBlock,
    children = {
      event = {},
      condition = {},
      action = {}
    }
  }
end

local function ns_switch_sheet(key)
  local on = false
  if ns_version then
    on = check_apiid_ver_conditions(ns_version[key], false)
  end
  return on
end

local function ns_switch_black_sheet(key)
  local off = false
  if ns_version then
    off = check_apiid_ver_conditions(ns_version[key], false)
  end
  return off
end

function VisualCodeCfgListModel:filterData(id, blocksListIndex, sceneFilter, sort, display)
  local vcHelp = self.data.actorInfo
  if display and 1 <= display then
    if display == 1 and getCreateLevel() <= 0 then
      return false
    elseif display == 2 and GetClientInfo():getApiId() ~= 999 then
      return false
    elseif display == 3 and AccountManager:getUin() >= 10000 then
      return false
    elseif display == 4 and isAbroadEvn() then
      return false
    elseif display == 5 and not isAbroadEvn() then
      return false
    elseif display == 6 and (isAbroadEvn() or not ScriptSupportFunc:checkIsDeveloper()) then
      return false
    elseif display == 7 and (not isAbroadEvn() or not ScriptSupportFunc:checkIsDeveloper()) then
      return false
    end
  end
  if vcHelp.isInTempleteMap and tonumber(sceneFilter[self.SceneFilterFlag.TEMPLATE_MAP]) == 0 then
    return false
  end
  if tonumber(sceneFilter[self.SceneFilterFlag.SELECTOR]) == 1 then
    return false
  end
  if VisualCodeDef.NS_Sheet[id] and not ns_switch_sheet(VisualCodeDef.NS_Sheet[id]) then
    return false
  end
  if VisualCodeDef.NS_BlackSheet[id] and ns_switch_black_sheet(VisualCodeDef.NS_BlackSheet[id]) then
    return false
  end
  local ret = true
  local actorType = vcHelp.actorType
  if actorType then
    if actorType == VisualCodeDef.ActorType.Global then
      ret = 0 < tonumber(sceneFilter[self.SceneFilterFlag.GLOBAL])
    elseif actorType == VisualCodeDef.ActorType.UI then
      ret = 0 < tonumber(sceneFilter[self.SceneFilterFlag.CUSTOM_UI])
    else
      local actorFlag = tonumber(sceneFilter[self.SceneFilterFlag.LOCAL])
      ret = 0 < actorFlag
      if actorFlag == 99 then
        return ret
      end
      local actorDefType = vcHelp.actorDefType
      if blocksListIndex == VisualCodeDef.ShowBlockType.EVENT then
        ret = actorFlag == actorType
        local itemFlag = false
        if ret and actorType == VisualCodeDef.ActorType.Item and sort == 6 then
          local itemTypeVar = sceneFilter[self.SceneFilterFlag.ITEMTYPE]
          if type(itemTypeVar) == "string" then
            itemTypeVar = utils.split(sceneFilter[self.SceneFilterFlag.ITEMTYPE], "|")
          end
          if itemTypeVar[1] and tonumber(itemTypeVar[1]) == 0 then
            itemFlag = true
          else
            for index = 1, #itemTypeVar do
              if tonumber(itemTypeVar[index]) == actorDefType then
                itemFlag = true
                break
              end
            end
          end
          ret = itemFlag
        end
      end
    end
  end
  return ret
end

function VisualCodeCfgListModel:ClearFunctionCfg()
  local functionCfgList = self.data.blockListTab[VisualCodeDef.ShowBlockType.FUNCTION]
  local functionTypeList = self.data.blockTypeList[VisualCodeDef.ShowBlockType.FUNCTION]
  for i = 3, #functionCfgList do
    functionCfgList[i] = nil
  end
  functionTypeList.sortTab[self.FunctionSortIdx] = 2
end

function VisualCodeCfgListModel:AddFunctionCfg()
  local interface = GetInst("VisualCodeInterface")
  local blockListTab = self.data.blockListTab
  local blockTypeList = self.data.blockTypeList
  local title = {
    isTitle = true,
    name = interface:GetLayer2Name(self.FunctionSortIdx),
    titleIdx = 1
  }
  local param = {
    cfg = {},
    isFunction = true,
    titleIdx = 1
  }
  local oneBlockList = blockListTab[VisualCodeDef.ShowBlockType.FUNCTION]
  table.insert(oneBlockList, 1, title)
  table.insert(oneBlockList, 2, param)
  blockTypeList[VisualCodeDef.ShowBlockType.FUNCTION].sortTab[self.FunctionSortIdx] = 2
  table.insert(blockTypeList[VisualCodeDef.ShowBlockType.FUNCTION].sortList, 1, self.FunctionSortIdx)
  self:GetCustomFunctions()
end

function VisualCodeCfgListModel:GetCustomFunctions()
  local interface = GetInst("VisualCodeInterface")
  local blockListTab = self.data.blockListTab
  local blockTypeList = self.data.blockTypeList
  local cfgList = GetInst("VCFunctionMgr"):GetFuncDeclareList()
  local sortIdx = self.FunctionSortIdx
  local oneBlockList = blockListTab[VisualCodeDef.ShowBlockType.FUNCTION]
  local sortTab = blockTypeList[VisualCodeDef.ShowBlockType.FUNCTION].sortTab
  local color = interface:GetColorShowblockType(VisualCodeDef.ShowBlockType.FUNCTION)
  for _, cfg in pairs(cfgList or {}) do
    local param = {
      cfg = UgcDeepCopy(cfg),
      color = color,
      category = "Custom",
      uiCfg = GetInst("VisualCodeDataManager"):ChangeBlockCfg(cfg)
    }
    table.insert(oneBlockList, param)
    sortTab[sortIdx] = sortTab[sortIdx] + 1
  end
end

function VisualCodeCfgListModel:SetLayer2ChooseIdx(layer1Type, idx)
  self.data.layer2ChooseIdx[layer1Type] = idx
end

function VisualCodeCfgListModel:SetBlockTypeListPos(layer1Type, pos)
  self.data.BlockTypelistPosY[layer1Type] = pos
end

function VisualCodeCfgListModel:GetBlockTypeListPos(layer1Type)
  return self.data.BlockTypelistPosY[layer1Type] or 0
end

function VisualCodeCfgListModel:FlushVarLib()
  self.data.varlibBlock = {
    {},
    {}
  }
  local data = self.data.blockListTab[VisualCodeDef.ShowBlockType.VARLIB]
  for k, v in pairs(data) do
    table.insert(self.data.varlibBlock[v.scope], v)
  end
end

function VisualCodeCfgListModel:GetVarLibBlock(scope)
  return self.data.varlibBlock[scope] or {}
end

function VisualCodeCfgListModel:GetVarGroupCheckType(id)
  local cfg = {
    [50025] = 18,
    [50030] = 32,
    [50039] = 61,
    [50040] = 62,
    [50041] = 63,
    [50042] = 64,
    [50043] = 65,
    [50044] = 66,
    [50045] = 67,
    [50046] = 68,
    [50047] = 69,
    [50048] = 70,
    [50125] = 18,
    [50130] = 32,
    [50139] = 61,
    [50140] = 62,
    [50141] = 63,
    [50142] = 64,
    [50143] = 65,
    [50144] = 66,
    [50145] = 67,
    [50146] = 68,
    [50147] = 69,
    [50148] = 70
  }
  if cfg[id] then
    return cfg[id]
  end
end

function VisualCodeCfgListModel:OnCreateVarFinsh(data)
  local scope = math.modf(data.varID / 100000000)
  local temp1 = math.fmod(data.varID, 100000000)
  local vtype = math.modf(temp1 / 10000)
  local sortcfg = VarDatacfg[vtype]
  if not sortcfg then
    return
  end
  local ix = 0
  local bfind = false
  for i, v in pairs(self.data.varlibBlock[scope]) do
    if v.titleIdx and v.titleIdx == sortcfg.titleIdx and not bfind then
      if not sortcfg.isgroup then
        ix = i
        bfind = true
      elseif ix == 0 then
        ix = i
      else
        ix = i
        bfind = true
      end
    elseif bfind and v.titleIdx then
      ix = i
      break
    end
  end
  if 1 < ix then
    local list = self._dataManager:GetTemplateCfg()
    local blockCfg = GetInst("VisualCodeCreater"):GetCustomVarBlockCfg(data.varID, sortcfg.checktype, scope == 2, data.name)
    local param = {
      cfg = blockCfg,
      color = GetInst("VisualCodeInterface"):GetColorShowblockType(6),
      category = list[VisualCodeDef.ShowBlockType.VARLIB].category,
      uiCfg = GetInst("VisualCodeDataManager"):ChangeBlockCfg(blockCfg),
      scope = scope,
      id = data.varID
    }
    if vtype == 1085 or scope == 2 and vtype == 1070 then
      table.insert(self.data.varlibBlock[scope], param)
    else
      table.insert(self.data.varlibBlock[scope], ix, param)
    end
    self.data.varlibsorsortTab[scope][sortcfg.sortid] = self.data.varlibsorsortTab[scope][sortcfg.sortid] + 1
  end
end

function VisualCodeCfgListModel:OnEditVarFinsh(data)
  if not data.varID then
    return
  end
  local scope = math.modf(data.varID / 100000000)
  local temp1 = math.fmod(data.varID, 100000000)
  local vtype = math.modf(temp1 / 10000)
  local sortcfg = VarDatacfg[vtype]
  if not sortcfg then
    return
  end
  local list = self._dataManager:GetTemplateCfg()
  for k, v in pairs(self.data.varlibBlock[scope]) do
    if v.id and v.id == data.varID then
      local blockCfg = GetInst("VisualCodeCreater"):GetCustomVarBlockCfg(data.varID, sortcfg.checktype, scope == 2, data.name)
      local param = {
        cfg = blockCfg,
        color = GetInst("VisualCodeInterface"):GetColorShowblockType(6),
        category = list[VisualCodeDef.ShowBlockType.VARLIB].category,
        uiCfg = GetInst("VisualCodeDataManager"):ChangeBlockCfg(blockCfg),
        scope = scope,
        id = data.varID
      }
      self.data.varlibBlock[scope][k] = param
      return
    end
  end
end

function VisualCodeCfgListModel:OnDeleteVarFinsh(data)
  if not data.varID then
    return
  end
  local scope = math.modf(data.varID / 100000000)
  local temp1 = math.fmod(data.varID, 100000000)
  local vtype = math.modf(temp1 / 10000)
  local sortcfg = VarDatacfg[vtype]
  if not sortcfg then
    return
  end
  for k, v in pairs(self.data.varlibBlock[scope]) do
    if v.id and v.id == data.varID then
      table.remove(self.data.varlibBlock[scope], k)
      self.data.varlibsorsortTab[scope][sortcfg.sortid] = self.data.varlibsorsortTab[scope][sortcfg.sortid] - 1
      return
    end
  end
end

function VisualCodeCfgListModel:GetSearchData(allData)
  self.data.blockSearchData = {
    titleData = {},
    searchData = {}
  }
  if not self.data.curBlockType then
    return nil
  end
  if allData then
    for index = 1, #self.data.blockListTab do
      self:GetSearchDataOneBlockType(index)
    end
  else
    self:GetSearchDataOneBlockType(self.data.curBlockType)
  end
  return self.data.blockSearchData.searchData
end

function VisualCodeCfgListModel:ChangeSearchData(resultData)
  return resultData
end

function VisualCodeCfgListModel:GetSearchDataOneBlockType(blockType)
  if not blockType then
    return
  end
  if not self.data.blockSearchData.searchData then
    self.data.blockSearchData.searchData = {}
  end
  self.data.blockSearchData.searchData[blockType] = {}
  if blockType ~= VisualCodeDef.ShowBlockType.VARLIB then
    if self.data.blockListTab[blockType] then
      local list = self.data.blockListTab[blockType]
      for _, v in ipairs(list) do
        if v.isTitle then
        elseif v.uiCfg and next(v.uiCfg) then
          local data = copy_table(v)
          table.insert(self.data.blockSearchData.searchData[blockType], data)
        end
      end
    end
  elseif self.data.varlibBlock then
    local list = self.data.varlibBlock
    for _, scopeList in ipairs(list) do
      for index = 1, #scopeList do
        local v = scopeList[index]
        if v.isTitle then
        elseif v.uiCfg and next(v.uiCfg) then
          local data = copy_table(v)
          table.insert(self.data.blockSearchData.searchData[blockType], data)
        end
      end
    end
  end
  return self.data.blockSearchData.searchData[blockType]
end

function VisualCodeCfgListModel:ReSetVarSortList(scope)
  self.data.blockTypeList[VisualCodeDef.ShowBlockType.VARLIB].tmpsortList = {}
  local data = self.data.blockTypeList[VisualCodeDef.ShowBlockType.VARLIB].sortList
  for i = 1, 30 do
    if data[i] then
      if scope == 1 and data[i] ~= 30 then
        table.insert(self.data.blockTypeList[VisualCodeDef.ShowBlockType.VARLIB].tmpsortList, data[i])
      elseif scope == 2 and data[i] ~= 27 and data[i] ~= 28 then
        table.insert(self.data.blockTypeList[VisualCodeDef.ShowBlockType.VARLIB].tmpsortList, data[i])
      end
    end
  end
end

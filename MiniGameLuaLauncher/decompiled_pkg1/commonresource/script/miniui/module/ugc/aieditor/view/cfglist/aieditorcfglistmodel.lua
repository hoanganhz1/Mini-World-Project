local AIEditorCfgListModel = ClassEx("AIEditorCfgListModel")

function AIEditorCfgListModel:Create(param)
  return ClassList.AIEditorCfgListModel.new(param)
end

function AIEditorCfgListModel:Init(param)
  print("AIEditorCfgListModel:init")
  self.incomingParam = param.incomingParam or {}
  self._dataAdapter = GetInst("AIDataAdapter")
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
  self.SceneFilterFlag = {
    GLOBAL = 1,
    LOCAL = 2,
    ITEMTYPE = 3,
    TEMPLATE_MAP = 4,
    CUSTOM_UI = 5,
    SELECTOR = 6
  }
end

function AIEditorCfgListModel:GetSortIdxCfg(layer1Type)
  local ret = {}
  if layer1Type ~= AIDefine.AIBlockType.Variable then
    for i = 1, 120 do
      table.insert(ret, i)
    end
    table.remove(ret, 103)
    table.remove(ret, 102)
    table.remove(ret, 101)
    table.insert(ret, 3, 103)
    table.insert(ret, 3, 102)
    table.insert(ret, 3, 101)
  else
    for _, v in pairs(AIDefine.VarDatacfg) do
      local ix = v.titleIdx
      if not ret[ix] then
        ret[ix] = v.sortid
      end
    end
  end
  return ret
end

function AIEditorCfgListModel:GetVarTitleIx(checktype)
  for _, v in pairs(AIDefine.VarDatacfg) do
    if v.checktype == checktype then
      return v.titleIdx
    end
  end
  return 1
end

function AIEditorCfgListModel:ResetData()
  self.data.hasInit = false
  self:GetConfigTab()
end

function AIEditorCfgListModel:GetConfigTab()
  if self.data.hasInit then
    return
  end
  local list = self._dataAdapter:GetBlockCfg()
  local blockListTab = {}
  local blockTypeList = {}
  local interface = GetInst("AIEditorFunction")
  local count = 1
  for layer1Type, group in ipairs(list) do
    local color = interface:GetColorBlockType(layer1Type)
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
    local titleIdx = layer1Type == AIDefine.AIBlockType.Event and 2 or 1
    for _, sortIdx in ipairs(sortListCfg) do
      local sortCfg = group.blocklist[sortIdx]
      if sortCfg then
        if not typeInfo.sortTab[sortIdx] and layer1Type ~= AIDefine.AIBlockType.Variable then
          local title = {
            isTitle = true,
            name = interface:GetLayer2Name(sortIdx),
            titleIdx = titleIdx
          }
          table.insert(oneBlockList, title)
          table.insert(typeInfo.sortList, sortIdx)
          typeInfo.sortTab[sortIdx] = 1
        elseif layer1Type == AIDefine.AIBlockType.Variable and sortIdx ~= 7 then
          table.insert(typeInfo.sortList, sortIdx)
          titleIdx = 0
          typeInfo.sortTab[sortIdx] = 0
        end
        for _, cfg in ipairs(sortCfg) do
          if cfg.BlockType ~= 7 and cfg.BlockType ~= 8 and self:filterData(cfg.ID, layer1Type, cfg.SceneFilter, sortIdx, cfg.Display) then
            count = count + 1
            local param = {
              cfg = cfg,
              color = color,
              category = group.category,
              uiCfg = GetInst("AIDataAdapter"):ConvertNodeCfgToUI(cfg),
              titleIdx = titleIdx
            }
            table.insert(oneBlockList, param)
            typeInfo.sortTab[sortIdx] = typeInfo.sortTab[sortIdx] + 1
          elseif cfg.BlockType == 7 or cfg.BlockType == 8 then
            local scope = cfg.BlockType == 8 and AIDefine.AIVarlibType.GameVarlib or AIDefine.AIVarlibType.BlackBorad
            local checktype = cfg.output
            
            local function GetMapVarData(tscope, tchecktype)
              if tscope == AIDefine.AIVarlibType.BlackBorad then
                local project = GetInst("AIProjectManager"):GetCurProject()
                if project then
                  local data = project:GetVariable(GetInst("AIEditorFactory"):GetVarParamID(tchecktype))
                  if data then
                    for _, v in pairs(data) do
                      local blockCfg = GetInst("AIEditorFactory"):GetCustomVarCfg(v.uuid, tchecktype, v.name)
                      local param = {
                        cfg = blockCfg,
                        color = color,
                        category = group.category,
                        uiCfg = GetInst("AIDataAdapter"):ConvertNodeCfgToUI(blockCfg),
                        scope = tscope,
                        uuid = v.uuid
                      }
                      table.insert(oneBlockList, param)
                      typeInfo.sortTab[sortIdx] = typeInfo.sortTab[sortIdx] + 1
                      self.data.varlibsorsortTab[tscope][sortIdx] = self.data.varlibsorsortTab[tscope][sortIdx] + 1
                    end
                  end
                end
              else
                local data = GetInst("AIEditorSelectorVarlibData"):GetDataByTypeEx(tscope, tchecktype)
                for _, v in pairs(data) do
                  local blockCfg = GetInst("AIEditorFactory"):GetCustomVarCfg(v.id, tchecktype, v.name)
                  local param = {
                    cfg = blockCfg,
                    color = color,
                    category = group.category,
                    uiCfg = GetInst("AIDataAdapter"):ConvertNodeCfgToUI(blockCfg),
                    scope = tscope,
                    uuid = v.id
                  }
                  table.insert(oneBlockList, param)
                  typeInfo.sortTab[sortIdx] = typeInfo.sortTab[sortIdx] + 1
                  self.data.varlibsorsortTab[tscope][sortIdx] = self.data.varlibsorsortTab[tscope][sortIdx] + 1
                end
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
  self:FlushVarLib()
  self.data.hasInit = true
end

function AIEditorCfgListModel:TriggerCfg()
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

function AIEditorCfgListModel:filterData(id, blocksListIndex, sceneFilter, sort, display)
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
    elseif display == 8 then
      return false
    end
  end
  return true
end

function AIEditorCfgListModel:SetLayer2ChooseIdx(layer1Type, idx)
  self.data.layer2ChooseIdx[layer1Type] = idx
end

function AIEditorCfgListModel:SetBlockTypeListPos(layer1Type, pos)
  self.data.BlockTypelistPosY[layer1Type] = pos
end

function AIEditorCfgListModel:GetBlockTypeListPos(layer1Type)
  return self.data.BlockTypelistPosY[layer1Type] or 0
end

function AIEditorCfgListModel:FlushVarLib()
  self.data.varlibBlock = {
    {},
    {}
  }
  local data = self.data.blockListTab[AIDefine.AIBlockType.Variable]
  for k, v in pairs(data) do
    table.insert(self.data.varlibBlock[v.scope], v)
  end
end

function AIEditorCfgListModel:GetVarLibBlock(scope)
  return self.data.varlibBlock[scope] or {}
end

function AIEditorCfgListModel:GetVarGroupCheckType(id)
  local cfg = {
    [700008] = 201,
    [700010] = 18,
    [700015] = 32,
    [700018] = 61,
    [700019] = 62,
    [700020] = 63,
    [700021] = 64,
    [700022] = 65,
    [700023] = 66,
    [700024] = 67,
    [700025] = 68,
    [700026] = 69,
    [700027] = 70,
    [708007] = 18,
    [708012] = 32,
    [708015] = 61,
    [708016] = 62,
    [708017] = 63,
    [708018] = 64,
    [708019] = 65,
    [708020] = 66,
    [708021] = 67,
    [708022] = 68,
    [708023] = 69,
    [708024] = 70
  }
  if cfg[id] then
    return cfg[id]
  end
end

function AIEditorCfgListModel:OnCreateVarFinsh(data)
  local scope = AIDefine.AIVarlibType.GameVarlib
  local vtype = 0
  if type(data.varID) == "number" then
    scope = AIDefine.AIVarlibType.GameVarlib
    local temp1 = math.fmod(data.varID, 100000000)
    vtype = math.modf(temp1 / 10000)
  else
    scope = AIDefine.AIVarlibType.BlackBorad
    vtype = data.paramID
  end
  local sortcfg = AIDefine.VarDatacfg[vtype]
  if not sortcfg then
    return
  end
  local ix = 0
  local bfind = 0
  for i, v in pairs(self.data.varlibBlock[scope]) do
    if v.titleIdx and v.titleIdx == sortcfg.titleIdx and bfind == 0 then
      if not sortcfg.isgroup then
        ix = i
        bfind = 1
      elseif ix == 0 then
        ix = i
      else
        ix = i
        bfind = 1
      end
    elseif bfind == 1 and v.titleIdx then
      ix = i
      bfind = 2
      break
    end
  end
  if bfind == 1 then
    ix = #self.data.varlibBlock[scope] + 1
  end
  if 1 < ix then
    local list = self._dataAdapter:GetBlockCfg()
    local blockCfg = GetInst("AIEditorFactory"):GetCustomVarCfg(data.varID, sortcfg.checktype, data.name)
    local param = {
      cfg = blockCfg,
      color = GetInst("AIEditorFunction"):GetColorBlockType(AIDefine.AIBlockType.Variable),
      category = list[AIDefine.AIBlockType.Variable].category,
      uiCfg = GetInst("AIDataAdapter"):ConvertNodeCfgToUI(blockCfg),
      scope = scope,
      uuid = data.varID
    }
    table.insert(self.data.varlibBlock[scope], ix, param)
    self.data.varlibsorsortTab[scope][sortcfg.sortid] = self.data.varlibsorsortTab[scope][sortcfg.sortid] + 1
  end
end

function AIEditorCfgListModel:OnEditVarFinsh(data)
  if not data.varID then
    return
  end
  local scope = AIDefine.AIVarlibType.GameVarlib
  local vtype = 0
  if type(data.varID) == "number" then
    scope = AIDefine.AIVarlibType.GameVarlib
    local temp1 = math.fmod(data.varID, 100000000)
    vtype = math.modf(temp1 / 10000)
  else
    scope = AIDefine.AIVarlibType.BlackBorad
    vtype = data.paramID
  end
  local sortcfg = AIDefine.VarDatacfg[vtype]
  if not sortcfg then
    return
  end
  local list = self._dataAdapter:GetBlockCfg()
  for k, v in pairs(self.data.varlibBlock[scope]) do
    if v.uuid and v.uuid == data.varID then
      local blockCfg = GetInst("AIEditorFactory"):GetCustomVarCfg(data.varID, sortcfg.checktype, data.name)
      local param = {
        cfg = blockCfg,
        color = GetInst("AIEditorFunction"):GetColorBlockType(AIDefine.AIBlockType.Variable),
        category = list[AIDefine.AIBlockType.Variable].category,
        uiCfg = GetInst("AIDataAdapter"):ConvertNodeCfgToUI(blockCfg),
        scope = scope,
        uuid = data.varID
      }
      self.data.varlibBlock[scope][k] = param
      return
    end
  end
end

function AIEditorCfgListModel:OnDeleteVarFinsh(data)
  if not data.varID then
    return
  end
  local scope = AIDefine.AIVarlibType.GameVarlib
  local vtype = 0
  if type(data.varID) == "number" then
    scope = AIDefine.AIVarlibType.GameVarlib
    local temp1 = math.fmod(data.varID, 100000000)
    vtype = math.modf(temp1 / 10000)
  else
    scope = AIDefine.AIVarlibType.BlackBorad
    vtype = data.paramID
  end
  local sortcfg = AIDefine.VarDatacfg[vtype]
  if not sortcfg then
    return
  end
  for k, v in pairs(self.data.varlibBlock[scope]) do
    if v.uuid and v.uuid == data.varID then
      table.remove(self.data.varlibBlock[scope], k)
      self.data.varlibsorsortTab[scope][sortcfg.sortid] = self.data.varlibsorsortTab[scope][sortcfg.sortid] - 1
      return
    end
  end
end

function AIEditorCfgListModel:GetSearchData(allData)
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

function AIEditorCfgListModel:ChangeSearchData(resultData)
  return resultData
end

function AIEditorCfgListModel:GetSearchDataOneBlockType(blockType)
  if not blockType then
    return
  end
  if not self.data.blockSearchData.searchData then
    self.data.blockSearchData.searchData = {}
  end
  self.data.blockSearchData.searchData[blockType] = {}
  if blockType ~= AIDefine.AIBlockType.Variable then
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

function AIEditorCfgListModel:ReSetVarSortList(scope)
  self.data.blockTypeList[AIDefine.AIBlockType.Variable].tmpsortList = {}
  local data = self.data.blockTypeList[AIDefine.AIBlockType.Variable].sortList
  for i = 1, 28 do
    if data[i] then
      if scope == 1 and data[i] ~= 30 then
        table.insert(self.data.blockTypeList[AIDefine.AIBlockType.Variable].tmpsortList, data[i])
      elseif scope == 2 and data[i] ~= 5 and data[i] ~= 6 then
        table.insert(self.data.blockTypeList[AIDefine.AIBlockType.Variable].tmpsortList, data[i])
      end
    end
  end
end

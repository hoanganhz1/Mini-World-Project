local UIEditorPicSelectorMgr = Class("UIEditorPicSelectorMgr")
local instance

function UIEditorPicSelectorMgr:GetInst()
  if instance == nil then
    instance = ClassList.UIEditorPicSelectorMgr.instance()
  end
  return instance
end

function UIEditorPicSelectorMgr:Init(param)
  self.define = {}
  self.define.RecentlyUsed = 10
  self.define.CUSTOMPIC_MAPLIB = 11
  DEVUI_ICONRES_TYPE_CUSTOMPIC = DEVUI_ICONRES_TYPE_CUSTOMPIC or 8
  DEVUI_ICONRES_TYPE_MAX = DEVUI_ICONRES_TYPE_CUSTOMPIC + 1
  self.data = {}
  self.data.hasInitDef = {
    [self.define.RecentlyUsed] = true,
    [DEVUI_ICONRES_TYPE_CUSTOMPIC] = true
  }
  self.data.selectorCfg = {
    [self.define.RecentlyUsed] = {
      titleName = 111801,
      tabBtnNames = {7305},
      tableList = {
        [1] = {}
      }
    },
    [self.define.CUSTOMPIC_MAPLIB] = {
      titleName = 16100,
      tabBtnNames = {7305},
      tableList = {
        [1] = {}
      }
    },
    [DEVUI_ICONRES_TYPE_CUSTOMPIC] = {
      titleName = 16101,
      tabBtnNames = {7305},
      tableList = {
        [1] = {}
      }
    },
    [DEVUI_ICONRES_TYPE_NORMAL] = {
      titleName = 111803,
      tabBtnNames = {
        7305,
        11094,
        16216,
        101025,
        101026,
        101027,
        101028,
        101029,
        40063
      }
    },
    [DEVUI_ICONRES_TYPE_ITEM] = {
      titleName = 15356,
      tabBtnNames = {
        7305,
        15357,
        15358,
        15359,
        15360,
        15361,
        15362,
        15363,
        4544
      }
    },
    [DEVUI_ICONRES_TYPE_BLOCK] = {
      titleName = 8544,
      tabBtnNames = {
        7305,
        15351,
        15352,
        15353,
        15354,
        15355,
        4544
      }
    },
    [DEVUI_ICONRES_TYPE_MONSTER] = {
      titleName = 15365,
      tabBtnNames = {
        7305,
        15366,
        15367,
        15368,
        15369,
        15370,
        3127,
        4544
      }
    },
    [DEVUI_ICONRES_TYPE_ICONBANK] = {
      titleName = 11094,
      tabBtnNames = {
        7305,
        25601,
        25602,
        25603,
        25604
      }
    }
  }
  self.data.layerOneTab = {
    self.define.RecentlyUsed,
    DEVUI_ICONRES_TYPE_NORMAL,
    DEVUI_ICONRES_TYPE_ITEM,
    DEVUI_ICONRES_TYPE_BLOCK,
    DEVUI_ICONRES_TYPE_MONSTER,
    DEVUI_ICONRES_TYPE_ICONBANK,
    self.define.CUSTOMPIC_MAPLIB,
    DEVUI_ICONRES_TYPE_CUSTOMPIC
  }
end

function UIEditorPicSelectorMgr:resetData()
  local uin = AccountManager:getUin()
  local tab = self.data.selectorCfg[self.define.RecentlyUsed].tableList[1]
  local num = #tab
  for i = num, 1, -1 do
    if tab[i].isCustom or tab[i].uin and tab[i].uin ~= uin then
      table.remove(tab, i)
    elseif tab[i].mapid and tab[i].mapid ~= G_GetFromMapid() then
      table.remove(tab, i)
    end
  end
end

function UIEditorPicSelectorMgr:clearRecentlyUsedNotExit()
  local tab = self.data.selectorCfg[self.define.RecentlyUsed].tableList[1]
  local num = #tab
  for i = num, 1, -1 do
    local findFlg = false
    for index, value in ipairs(self.data.curLayerOneTab) do
      if 1 < index then
        local tableCfg = self.data.selectorCfg[value]
        local defList = tableCfg.defList
        if defList and defList[tab[i].internalID] then
          findFlg = true
          tab[i].flag = defList[tab[i].internalID].flag
          break
        end
      end
    end
    if not findFlg then
      table.remove(tab, i)
    end
  end
end

function UIEditorPicSelectorMgr:leaveUI()
end

function UIEditorPicSelectorMgr:getLayerOneTab(fromEnvSetting)
  self:initCustomPic()
  local ret = {}
  local typeTab = {}
  local str
  for index, value in ipairs(self.data.layerOneTab) do
    str = self.data.selectorCfg[value].titleName
    if type(str) == "number" then
      str = GetS(str)
    end
    local isCustomPicLayer = (index == 7 or index == 8) and RC_CustomPicLibIsOpen()
    if fromEnvSetting then
      if isCustomPicLayer or index == 2 then
        table.insert(ret, str)
        table.insert(typeTab, value)
      end
    elseif 1 < index and index < 7 or index == 1 and #self.data.selectorCfg[value].tableList[1] > 0 or isCustomPicLayer then
      table.insert(ret, str)
      table.insert(typeTab, value)
    end
  end
  self.data.curLayerOneTab = typeTab
  return ret
end

function UIEditorPicSelectorMgr:getLayerOneTypeByIdx(idx)
  return self.data.curLayerOneTab[idx]
end

function UIEditorPicSelectorMgr:getLayerOneIdx(typ)
  if not typ then
    return
  end
  for index, value in ipairs(self.data.curLayerOneTab or {}) do
    if value == typ then
      return index
    end
  end
  return
end

function UIEditorPicSelectorMgr:initDefByType(layerOneType)
  if not self.data.hasInitDef[layerOneType] and self.data.selectorCfg[layerOneType] then
    local selectCfg = self.data.selectorCfg[layerOneType]
    selectCfg.tableList = {}
    selectCfg.defList = {}
    for index, value in ipairs(selectCfg.tabBtnNames) do
      selectCfg.tableList[index] = {}
    end
    self:LoadDefFromCSV(layerOneType)
    self.data.hasInitDef[layerOneType] = true
  end
end

function UIEditorPicSelectorMgr:clearNotDefInfo(layerOneType)
  if layerOneType > DEVUI_ICONRES_TYPE_NORMAL and layerOneType <= DEVUI_ICONRES_TYPE_MONSTER then
    local selectCfg = self.data.selectorCfg[layerOneType]
    local totalTab = selectCfg.tableList[1]
    local tatalNum = #totalTab
    for i = tatalNum, selectCfg.defCount + 1, -1 do
      local param = totalTab[i]
      selectCfg.defList[param.internalID] = nil
      totalTab[i] = nil
    end
    selectCfg.tableList[#selectCfg.tableList] = {}
    if layerOneType == DEVUI_ICONRES_TYPE_MONSTER then
      selectCfg.tableList[7] = {}
    end
  end
end

function UIEditorPicSelectorMgr:initRoleHead()
  local selectCfg = self.data.selectorCfg[DEVUI_ICONRES_TYPE_MONSTER]
  local curUin = AccountManager:getUin()
  local tab = {}
  local num = DefMgr:getRoleDefNum()
  local model = math.floor(num / 3)
  for i = 1, model do
    local def = DefMgr:getRoleDef(i, 0)
    if def and AccountManager:getAccountData():getGenuisLv(def.Model) > -1 then
      local param = {
        internalID = def.Model + DEVUI_ICONRES_TYPE_ROLE * 1000000,
        name = def.Name,
        uin = curUin
      }
      table.insert(tab, param)
      table.insert(selectCfg.tableList[1], param)
      selectCfg.defList[param.internalID] = param
    end
  end
  local num = RoleSkinCsv:getNum()
  for i = 1, num do
    local skinDef = RoleSkinCsv:getByIndex(i - 1)
    if skinDef and AccountManager:getAccountData():getSkinTime(skinDef.ID) == -1 then
      local param = {
        internalID = skinDef.ID + DEVUI_ICONRES_TYPE_ROLESKIN * 1000000,
        name = skinDef.Name,
        uin = curUin
      }
      table.insert(tab, param)
      table.insert(selectCfg.tableList[1], param)
      selectCfg.defList[param.internalID] = param
    end
  end
  selectCfg.tableList[7] = tab
end

function UIEditorPicSelectorMgr:initCustomPic()
  local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr")
  if not ctrl then
    return
  end
  local interface = GetInst("ResourceCenterCustomPicMgrInterface")
  local folderDatas = interface:GetFolderInfo()
  local curUin = AccountManager:getUin()
  local selectCfgs = {
    self.data.selectorCfg[self.define.CUSTOMPIC_MAPLIB],
    self.data.selectorCfg[DEVUI_ICONRES_TYPE_CUSTOMPIC]
  }
  local folderIndies = {MAP_LIB, PUBLIC_LIB}
  if RC_CustomPicLibIsOpen() then
    for cfgIndex, selectCfg in ipairs(selectCfgs) do
      local tabBtnNames = {7305}
      local tableList = {
        {}
      }
      local defList = {}
      local count = 1
      if folderDatas[folderIndies[cfgIndex]] then
        for index, folder in ipairs(folderDatas[folderIndies[cfgIndex]]) do
          tableList[count + 1] = {}
          if #folder.fileList > 0 then
            for idx, fileInfo in ipairs(folder.fileList) do
              local flag = tonumber(fileInfo.open_svr)
              local param = {
                internalID = DEVUI_ICONRES_TYPE_CUSTOMPIC .. "_" .. fileInfo.id,
                name = fileInfo.name,
                filename = fileInfo.filename,
                folderIndex = index,
                uin = curUin,
                flag = flag == 91,
                open_svr = tonumber(fileInfo.open_svr)
              }
              table.insert(tableList[count + 1], param)
              table.insert(tableList[1], param)
              defList[param.internalID] = param
            end
          end
          count = count + 1
          folder.name = folder.name == "default" and GetS(3462) or folder.name
          table.insert(tabBtnNames, folder.name)
        end
        if folderIndies[cfgIndex] == MAP_LIB then
          local mapDataList = GetInst("ResourceLibDataManager"):GetMapResTypeListByType(13)
          if 0 < #mapDataList then
            for i = 1, #mapDataList do
              local resId = mapDataList[i]
              local mapData = GetInst("ResourceLibDataManager"):GetMapResDataByResId(resId)
              if mapData then
                local open_svr = mapData.resourceStatus or 0
                local param = {
                  uin = curUin,
                  open_svr = open_svr,
                  flag = open_svr == 91,
                  name = mapData.resourceName,
                  filename = mapData.fileName,
                  internalID = DEVUI_ICONRES_TYPE_CUSTOMPIC .. "_" .. resId
                }
                local folderIdx = mapData.secondClassify + 1 + 1
                tableList[folderIdx] = tableList[folderIdx] or {}
                table.insert(tableList[folderIdx], param)
                table.insert(tableList[1], param)
                defList[param.internalID] = param
              end
            end
          end
        end
      end
      selectCfg.defList = defList
      selectCfg.tabBtnNames = tabBtnNames
      selectCfg.tableList = tableList
    end
  else
    selectCfgs[1].defList = {}
    selectCfgs[1].tabBtnNames = {7305}
    selectCfgs[1].tableList = {
      {}
    }
    selectCfgs[2].defList = {}
    selectCfgs[2].tabBtnNames = {7305}
    selectCfgs[2].tableList = {
      {}
    }
    print("[UIEditorPicSelectorMgr:initCustomPic] is called", selectCfgs[1])
    print("[UIEditorPicSelectorMgr:initCustomPic] is called", selectCfgs[2])
  end
end

function UIEditorPicSelectorMgr:getCustomDef(layerOneType)
  local filterlist = {}
  if layerOneType == DEVUI_ICONRES_TYPE_ITEM then
    local num = ModMgr:getItemCountEx()
    for i = 1, num do
      local def = ModMgr:tryGetItemDefByIndexEx(i - 1)
      if def and def.CopyID > 0 and def.TriggerType >= 6 then
        table.insert(filterlist, {
          ID = def.ID,
          name = def.Name,
          define = def
        })
      end
    end
  elseif layerOneType == DEVUI_ICONRES_TYPE_BLOCK then
    local num = ModMgr:getBlockCountEx()
    for i = 1, num do
      local def = ModMgr:tryGetBlockDefByIndexEx(i - 1)
      if def and def.CopyID > 0 then
        def = ItemDefCsv:get(def.ID)
        table.insert(filterlist, {
          ID = def.ID,
          name = def.Name,
          define = def
        })
      end
    end
  elseif layerOneType == DEVUI_ICONRES_TYPE_MONSTER then
    local num = ModMgr:getMonsterCountEx()
    for i = 1, num do
      local def = ModMgr:tryGetMonsterDefByIndexEx(i - 1)
      if def and def.CopyID > 0 then
        table.insert(filterlist, {
          ID = def.ID,
          name = def.Name,
          define = def
        })
      end
    end
  end
  if 0 < #filterlist then
    print("layerOneType : ", filterlist)
    local selectCfg = self.data.selectorCfg[layerOneType]
    selectCfg.tableList[#selectCfg.tableList] = {}
    for index, value in ipairs(filterlist) do
      local param = self:createParamWidthDef(layerOneType, value.define)
      table.insert(selectCfg.tableList[#selectCfg.tableList], param)
      table.insert(selectCfg.tableList[1], param)
      param.isCustom = true
      selectCfg.defList[param.internalID] = param
    end
  end
end

function UIEditorPicSelectorMgr:LoadDefFromCSV(layerOneType)
  local num, getDefFunc = self:CreateCSVParserFactory(layerOneType)
  local tmp = {}
  local count = 0
  local selectCfg = self.data.selectorCfg[layerOneType]
  if 0 < num and getDefFunc then
    for j = 1, num do
      local def = getDefFunc(j - 1)
      if def and (not def.CopyID or not (0 < def.CopyID)) then
        local param = self:createParamWidthDef(layerOneType, def)
        if layerOneType == DEVUI_ICONRES_TYPE_NORMAL and def.OpenState == 1 then
          table.insert(tmp, {param = param, def = def})
          table.insert(selectCfg.tableList[1], param)
        elseif layerOneType == DEVUI_ICONRES_TYPE_ITEM then
          table.insert(selectCfg.tableList[1], param)
          table.insert(selectCfg.tableList[def.TriggerType - 6 + 1 + 1], param)
        elseif layerOneType == DEVUI_ICONRES_TYPE_BLOCK then
          table.insert(selectCfg.tableList[1], param)
          table.insert(selectCfg.tableList[def.TriggerType + 1], param)
        elseif layerOneType == DEVUI_ICONRES_TYPE_MONSTER then
          table.insert(selectCfg.tableList[1], param)
          table.insert(selectCfg.tableList[def.TriggerType + 1], param)
        elseif layerOneType == DEVUI_ICONRES_TYPE_ICONBANK then
          table.insert(selectCfg.tableList[1], param)
          table.insert(selectCfg.tableList[def.Type + 1], param)
        end
        selectCfg.defList[param.internalID] = param
        count = count + 1
      end
    end
  end
  if layerOneType == DEVUI_ICONRES_TYPE_NORMAL and 0 < #tmp then
    table.sort(tmp, function(a, b)
      if a.def.Order == b.def.Order then
        return a.def.ID < b.def.ID
      else
        return a.def.Order < b.def.Order
      end
    end)
    for index, data in ipairs(tmp) do
      table.insert(selectCfg.tableList[data.def.Type + 1], data.param)
    end
  end
  selectCfg.defCount = count
end

function UIEditorPicSelectorMgr:createParamWidthDef(layerOneType, _objDef)
  local param = {internalID = 0, name = ""}
  if _objDef then
    local id = _objDef.ID
    param.name = _objDef.Name or GetS(16105)
    if _objDef.CopyID and 0 < _objDef.CopyID and _objDef.Icon and _objDef.Icon ~= "" and string.find(_objDef.Icon, "%*") then
      id = tonumber(string.sub(_objDef.Icon, 2, -1)) or 0
    end
    if layerOneType >= DEVUI_ICONRES_TYPE_NORMAL and layerOneType <= DEVUI_ICONRES_TYPE_ICONBANK then
      param.internalID = id + layerOneType * 1000000
    end
  else
    param = nil
  end
  return param
end

function UIEditorPicSelectorMgr:getNameByInternalId(internalID)
  if nil == internalID then
    return GetS(16105)
  end
  local layerOneType = DEVUI_ICONRES_TYPE_MAX
  local nInternalID = tonumber(internalID)
  if nil == nInternalID or nInternalID .. "" ~= internalID .. "" then
    local pos = string.find(internalID, "_")
    if not pos then
      return GetS(16105)
    end
    layerOneType = tonumber(string.sub(internalID, 0, pos - 1))
    print("[UIEditorPicSelectorMgr:getNameByInternalId]", internalID, layerOneType)
    if layerOneType == nil then
      return GetS(16105)
    end
  else
    layerOneType = math.floor(nInternalID / 1000000)
  end
  layerOneType = layerOneType or DEVUI_ICONRES_TYPE_MAX
  if layerOneType >= DEVUI_ICONRES_TYPE_ROLE and layerOneType <= DEVUI_ICONRES_TYPE_ROLEAVATOR then
    layerOneType = DEVUI_ICONRES_TYPE_MONSTER
  end
  if layerOneType >= DEVUI_ICONRES_TYPE_NORMAL and layerOneType <= DEVUI_ICONRES_TYPE_ICONBANK or layerOneType == DEVUI_ICONRES_TYPE_CUSTOMPIC or layerOneType == self.define.CUSTOMPIC_MAPLIB then
    self:prepareLayerTypeData(layerOneType)
    local selectCfg = self.data.selectorCfg[layerOneType]
    if internalID and selectCfg.defList and selectCfg.defList[internalID] then
      return selectCfg.defList[internalID].name
    end
    if nInternalID and selectCfg.defList and selectCfg.defList[nInternalID] then
      return selectCfg.defList[nInternalID].name
    end
  else
    print("[getNameByInternalId] error type:", layerOneType)
  end
  return GetS(16105)
end

function UIEditorPicSelectorMgr:prepareLayerTypeData(layerOneType)
  local viscodeInterface = GetInst("VisualCodeInterface")
  local val = viscodeInterface:GetPicPrepareDataTime()
  if val then
    if 0 < val then
      viscodeInterface:SetPicPrepareDataTime(val - 1)
    else
      return
    end
  end
  if layerOneType >= DEVUI_ICONRES_TYPE_NORMAL and layerOneType <= DEVUI_ICONRES_TYPE_ICONBANK then
    self:initDefByType(layerOneType)
    self:clearNotDefInfo(layerOneType)
    self:getCustomDef(layerOneType)
    if layerOneType == DEVUI_ICONRES_TYPE_MONSTER then
      self:initRoleHead()
    end
  elseif layerOneType == DEVUI_ICONRES_TYPE_CUSTOMPIC or layerOneType == self.define.CUSTOMPIC_MAPLIB then
    self:initCustomPic()
  end
  self:clearRecentlyUsedNotExit()
end

function UIEditorPicSelectorMgr:CreateCSVParserFactory(layerOneType)
  local num = 0
  local getDefFunc
  if layerOneType == DEVUI_ICONRES_TYPE_NORMAL then
    num = GetDevUIResourceCsvCfg and GetDevUIResourceCsvCfg():getNum() or 0
    
    function getDefFunc(index)
      return GetDevUIResourceCsvCfg and GetDevUIResourceCsvCfg():getByIndex(index) or nil
    end
  elseif layerOneType == DEVUI_ICONRES_TYPE_ITEM then
    num = ItemDefCsv:getNum()
    
    function getDefFunc(index)
      if 10100 <= index and index <= 10111 or index == 10114 then
        return nil
      end
      local def = ItemDefCsv:get(index)
      if def and def.TriggerType >= 6 and def.TriggerType <= 12 then
        return def
      end
    end
  elseif layerOneType == DEVUI_ICONRES_TYPE_BLOCK then
    num = BlockDefCsv:getNum()
    
    function getDefFunc(index)
      local def = BlockDefCsv:get(index, false)
      if def and def.TriggerType > 0 and def.TriggerType < 6 then
        return def
      end
    end
  elseif layerOneType == DEVUI_ICONRES_TYPE_MONSTER then
    num = MonsterCsv:getNum()
    
    function getDefFunc(index)
      local def = MonsterCsv:getByIndex(index)
      if def and def.TriggerType >= 1 and def.TriggerType <= 5 then
        return def
      end
    end
  else
    if layerOneType == DEVUI_ICONRES_TYPE_ICONBANK then
      num = DefMgr:getIconLibDefNum()
      
      function getDefFunc(index)
        local def = DefMgr:getIconLibDefByIndex(index)
        if def and def.Editing ~= 0 then
          return def
        end
      end
    else
    end
  end
  print("layerOneType num:", layerOneType, num)
  return num, getDefFunc
end

function UIEditorPicSelectorMgr:getSelectorData(layerOneIdx, fromEnvSetting)
  local layerOneType = self:getLayerOneTypeByIdx(layerOneIdx)
  self:prepareLayerTypeData(layerOneType)
  local envSettingBlock = layerOneIdx == 1 and fromEnvSetting
  local selectCfg = self.data.selectorCfg[layerOneType]
  local ret = {}
  if not envSettingBlock then
    for index, name in ipairs(selectCfg.tabBtnNames) do
      local num = #selectCfg.tableList[index]
      if 0 < num or layerOneType == self.data.RecentlyUsed or layerOneType == DEVUI_ICONRES_TYPE_CUSTOMPIC or layerOneType == self.define.CUSTOMPIC_MAPLIB then
        if type(name) == "number" then
          name = GetS(name)
        end
        table.insert(ret, {num = num, name = name})
      end
    end
  elseif selectCfg.tabBtnNames[9] then
    local num = #selectCfg.tableList[9]
    if 0 < num then
      local name = selectCfg.tabBtnNames[9]
      if type(name) == "number" then
        name = GetS(name)
      end
      table.insert(ret, {num = num, name = name})
    end
  end
  return ret
end

function UIEditorPicSelectorMgr:setCellIconBySelect(layerOneIdx, secondIdx, index, iconObj, fromEnvSetting)
  local layerOneType = self:getLayerOneTypeByIdx(layerOneIdx)
  local internalID = self:getInternalId(layerOneIdx, secondIdx, index, fromEnvSetting)
  if internalID ~= 0 then
    self:setCellIconById(internalID, iconObj)
  end
end

function UIEditorPicSelectorMgr:setCellIconById(internalID, iconObj)
  DEVUISetIconByResId(tolua.cast(iconObj, "fairygui::GLoader"), internalID)
end

function UIEditorPicSelectorMgr:getInternalId(layerOneIdx, secondIdx, index, fromEnvSetting)
  local param = self:getTabParam(layerOneIdx, secondIdx, index, fromEnvSetting)
  if param then
    return param.internalID
  end
  return 0
end

function UIEditorPicSelectorMgr:getTabParam(layerOneIdx, secondIdx, index, fromEnvSetting)
  if layerOneIdx == 1 and fromEnvSetting then
    secondIdx = 9
  end
  local layerOneType = self:getLayerOneTypeByIdx(layerOneIdx)
  local selectCfg = self.data.selectorCfg[layerOneType]
  if selectCfg and selectCfg.tableList then
    return selectCfg.tableList[secondIdx] and selectCfg.tableList[secondIdx][index]
  end
end

function UIEditorPicSelectorMgr:addRecentlyUsed(layerOneIdx, secondIdx, index, fromEnvSetting)
  local recentTab = self.data.selectorCfg[self.define.RecentlyUsed].tableList[1]
  local param = self:getTabParam(layerOneIdx, secondIdx, index, fromEnvSetting)
  local layerOneType = self:getLayerOneTypeByIdx(layerOneIdx)
  param.layerOneType = param.layerOneType or layerOneType
  table.insert(recentTab, 1, param)
  for index, value in ipairs(recentTab) do
    if 1 < index and value.internalID == param.internalID then
      table.remove(recentTab, index)
      break
    end
  end
  if 32 < #recentTab then
    recentTab[#recentTab] = nil
  end
end

function UIEditorPicSelectorMgr:getSelectorTitleName(layerOneType)
  local selectCfg = self.data.selectorCfg[layerOneType]
  if selectCfg and selectCfg.titleName then
    return selectCfg.titleName
  end
  return nil
end

function UIEditorPicSelectorMgr:GetPirtureByTab(layerOneIdx, fromEnvSetting)
  local layerOneType = self:getLayerOneTypeByIdx(layerOneIdx)
  local selectCfg = self.data.selectorCfg[layerOneType]
  if layerOneIdx == 1 and fromEnvSetting and selectCfg and selectCfg.tableList then
    local envCfg = {}
    envCfg.tableList = {}
    if #selectCfg.tableList >= 9 then
      envCfg.tableList[1] = selectCfg.tableList[9]
    end
    return envCfg
  end
  return selectCfg
end

function UIEditorPicSelectorMgr:getCustomPicSelectorResClass(layerOneIdx, secondIdx, selectedIndex)
  local layerOneType = self:getLayerOneTypeByIdx(layerOneIdx)
  if self.define.CUSTOMPIC_MAPLIB == layerOneType then
    return MAP_LIB
  elseif DEVUI_ICONRES_TYPE_CUSTOMPIC == layerOneType then
    return PUBLIC_LIB
  elseif self.define.RecentlyUsed == layerOneType then
    if not RC_CustomPicLibIsOpen() then
      return nil
    end
    local isMapLibExist = false
    local isResLibExist = false
    local tab = self.data.selectorCfg[self.define.RecentlyUsed].tableList[1]
    if not tab or not tab[selectedIndex] then
      return nil
    end
    for index, value in ipairs(self.data.curLayerOneTab) do
      if 1 < index then
        local tableCfg = self.data.selectorCfg[value]
        local defList = tableCfg.defList
        if defList and defList[tab[selectedIndex].internalID] then
          if value == self.define.CUSTOMPIC_MAPLIB then
            isMapLibExist = true
            return MAP_LIB
          elseif not isMapLibExist and value == DEVUI_ICONRES_TYPE_CUSTOMPIC then
            isResLibExist = true
            return PUBLIC_LIB
          else
            return nil
          end
        end
      end
    end
  end
  return nil
end

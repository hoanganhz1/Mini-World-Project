local DeveloperEditTriggerModel = Class("DeveloperEditTriggerModel", ClassList.UIBaseModel)

function DeveloperEditTriggerModel:Create(param)
  return ClassList.DeveloperEditTriggerModel.new(param)
end

function DeveloperEditTriggerModel:Init()
  self.data.itemConfig = {}
  self.data.groupDataList = {}
  self.data.stateList = {}
  self.data.openList = {}
  self.data.ItemOrderConfig = {}
  self.data.handleMode = self.define.handleMode.none
  self.data.handleModeParam = {}
  self.data.itemParams = {}
  self.data.debugSwitchState = false
  self.data.LocalEventTypeID = {
    actorid = 4,
    blockid = 5,
    itemid = 6,
    craftid = 9,
    furnaceid = 10,
    plotid = 11,
    statusid = 8,
    coustomuiid = 12
  }
end

function DeveloperEditTriggerModel:InitItemConfig()
  self:LoadClickNewTriggerItemPro()
  self.data.itemConfig = {}
  self.data.itemConfig[self.define.itemConfig.event] = {}
  self.data.itemConfig[self.define.itemConfig.condition] = {}
  self.data.itemConfig[self.define.itemConfig.action] = {}
  local localtrgger = false
  local curtype = self:GetCurType()
  if curtype and curtype.name then
    localtrgger = ScriptSupportCtrl:checkLocalMainType(curtype.name)
  end
  local itemtype = -1
  if self:GetIncomingParam() then
    itemtype = self:GetIncomingParam().Itemtype or -1
  end
  local keyname
  if localtrgger and curtype and curtype.require then
    local key, id = next(curtype.require)
    keyname = key
  end
  local iscommerce = false
  local worldDesc = AccountManager:getCurWorldDesc()
  if worldDesc and worldDesc.TempType then
  elseif self.data.LocalEventTypeID[keyname] == 12 then
    iscommerce = true
  end
  local NS_Sheet = {
    [3160004] = "video_trigger_switch",
    [1130001] = "music_trigger_switch",
    [2100004] = "music_trigger_switch",
    [3140022] = "music_trigger_switch",
    [3140023] = "music_trigger_switch",
    [1020012] = "iqiyi_event_switch",
    [3200002] = "display_board_video",
    [3200006] = "display_board_video",
    [3200007] = "display_board_video",
    [3200003] = "display_board_UI",
    [2130001] = "triggerPlayAD",
    [3160001] = "triggerPlayAD",
    [3160002] = "triggerItemOpenDevStore",
    [3160003] = "triggerItemOpenTopPurchase",
    [3160005] = "triggerPlayAD",
    [3160006] = "triggerItemOpenDevStoreNew",
    [3160007] = "triggerItemOpenDevStoreTab",
    [3210015] = "trigger_data"
  }
  local NS_BlackSheet = {
    [2130001] = "triggerItemBlackList",
    [3160001] = "triggerItemBlackList",
    [3160002] = "triggerItemBlackList",
    [3160003] = "triggerItemBlackList",
    [3160005] = "triggerItemBlackList",
    [3160006] = "triggerItemBlackList"
  }
  
  local function display_board_switch()
    local on = false
    if ns_version then
      on = check_apiid_ver_conditions(ns_version.display_board_switch, false)
    end
    return on
  end
  
  local function checkNsSwitch(id)
    local on = false
    if NS_Sheet[id] and ns_version then
      on = check_apiid_ver_conditions(ns_version[NS_Sheet[id]], false)
      if NS_BlackSheet[id] then
        on = not check_apiid_ver_conditions(ns_version[NS_BlackSheet[id]], false)
      end
    end
    return on
  end
  
  local uitrgger = curtype and curtype.name == "coustomui"
  
  local function CanshowTable(data)
    if data == nil and data.DisplayFilter == nil then
      return true
    end
    if localtrgger and data.Type == self.define.itemConfig.event and keyname and data.ChildType ~= self.data.LocalEventTypeID[keyname] then
      return false
    end
    if data.Type == 3 and data.ChildType == 20 and not display_board_switch() then
      return false
    end
    local returnTypeTable = StringSplit(data.DisplayFilter, ",")
    if returnTypeTable == nil then
      return false
    end
    if localtrgger then
      local ignlist = StringSplit(returnTypeTable[3], "|")
      if itemtype ~= -1 and tonumber(ignlist[1]) ~= 0 then
        for k, v in pairs(ignlist) do
          if tonumber(v) == itemtype then
            return true
          end
        end
        return false
      else
        return tonumber(returnTypeTable[2]) == 1
      end
    else
      if 4 <= #returnTypeTable and iscommerce then
        return tonumber(returnTypeTable[4]) == 0
      end
      if NS_Sheet[data.ID] then
        return tonumber(returnTypeTable[1]) == 1 and checkNsSwitch(data.ID)
      end
      if uitrgger == false and (data.Type == 3 and data.ChildType == 19 or data.Type == 2 and data.ChildType == 15 or data.Type == 1 and data.ChildType == 12) then
        return data.ID == 3190009 or data.ID == 3190010
      end
      return tonumber(returnTypeTable[1]) == 1
    end
    return false
  end
  
  local function getTypeConfig(typeTable, type, childType)
    local childTypeTable = {}
    local typeBase = type * self.define.itemConfig.itemTypeBase
    local childTypeBase = childType * self.define.itemConfig.itemChildTypeBase
    local startIndex = typeBase + childTypeBase + 1
    local endIndex = startIndex + self.define.itemConfig.itemChildTypeMaxCount
    for i = startIndex, endIndex do
      local triggerItemDef = ScriptSupportFunc:getTriggerItemDef(i, true)
      if triggerItemDef and CanshowTable(triggerItemDef) then
        table.insert(childTypeTable, triggerItemDef)
        self:CheckAndAddNewTriggerItemDef(triggerItemDef, type, childType)
      else
      end
    end
    if #childTypeTable ~= 0 then
      typeTable[childType] = childTypeTable
    end
  end
  
  for i = 1, self.define.itemConfig.maxChildType do
    getTypeConfig(self.data.itemConfig[self.define.itemConfig.event], self.define.itemConfig.event, i)
    getTypeConfig(self.data.itemConfig[self.define.itemConfig.condition], self.define.itemConfig.condition, i)
    getTypeConfig(self.data.itemConfig[self.define.itemConfig.action], self.define.itemConfig.action, i)
  end
end

function DeveloperEditTriggerModel:InitItemOrderConfig()
  self.data.ItemOrderConfig = {
    fucTypeDefine = {
      none = 0,
      group = 1,
      item = 2,
      option = 3
    },
    fucType = 0,
    groupIndex = 0,
    itemIndex = 0,
    itemType = 0,
    itemInnerChildIndex = 0
  }
end

function DeveloperEditTriggerModel:GetItemConfigByType(type, childType)
  if not childType then
    return self.data.itemConfig[type]
  else
    return self.data.itemConfig[type][childType]
  end
end

function DeveloperEditTriggerModel:GetItemConfigByTypeForDisplay(type)
  local curtype = self:GetCurType()
  local uitrgger = curtype and curtype.name == "coustomui"
  local tab = self.data.itemConfig[type]
  if not (ns_version and ns_version.triggerItemOpenDevStoreNew) or not check_apiid_ver_conditions(ns_version.triggerItemOpenDevStoreNew) then
    tab = self:DeleteDeveloperItem(tab, 3160006)
  end
  if not (ns_version and ns_version.triggerItemOpenTopPurchase) or not check_apiid_ver_conditions(ns_version.triggerItemOpenTopPurchase) then
    tab = self:DeleteDeveloperItem(tab, 3160003)
  end
  if not (ns_version and ns_version.triggerItemOpenDevStoreTab) or not check_apiid_ver_conditions(ns_version.triggerItemOpenDevStoreTab) then
    tab = self:DeleteDeveloperItem(tab, 3160007)
  end
  if not uitrgger then
    tab = self:DeleteDeveloperItem(tab, 3160002)
    tab = self:DeleteDeveloperItem(tab, 3160008)
    if not isAbroadEvn() then
      tab = self:DeletePlayAD(tab)
    end
    tab = self:CheckDeveloperBlackList(tab)
    return tab
  end
  local firstChildType
  if type == self.define.itemConfig.event then
    firstChildType = 12
  elseif type == self.define.itemConfig.condition then
    firstChildType = 15
  elseif type == self.define.itemConfig.action then
    firstChildType = 19
  end
  local ret = {}
  for i = 1, self.define.itemConfig.maxChildType do
    if tab[i] then
      if firstChildType == i then
        table.insert(ret, 1, tab[i])
      else
        table.insert(ret, tab[i])
      end
    end
  end
  if isAbroadEvn() then
    if not (ns_version and ns_version.triggerPlayAD and ns_version.triggerPlayAD.creator_level) or 0 == ns_version.triggerPlayAD.creator_level or not check_apiid_ver_conditions(ns_version.triggerPlayAD) then
      ret = self:DeletePlayAD(ret)
    end
  elseif not (ns_version and ns_version.triggerPlayAD and ns_version.triggerPlayAD.creator_limit) or 0 == ns_version.triggerPlayAD.creator_limit or not check_apiid_ver_conditions(ns_version.triggerPlayAD) then
    ret = self:DeletePlayAD(ret)
  end
  if not (ns_version and ns_version.triggerItemOpenDevStore) or not check_apiid_ver_conditions(ns_version.triggerItemOpenDevStore) then
    ret = self:DeleteDeveloperItem(ret, 3160002)
  end
  ret = self:CheckDeveloperBlackList(ret)
  return ret
end

function DeveloperEditTriggerModel:DeleteDeveloperItem(list, deleteID)
  local ret = {}
  for k, v in pairs(list) do
    if v[1] then
      local Type = v[1].Type
      local ChildType = v[1].ChildType
      if Type == 3 and ChildType == 16 then
        local tmp = {}
        for k2, v2 in ipairs(v) do
          local ID = v2.ID
          if ID ~= deleteID then
            table.insert(tmp, v2)
          end
        end
        if tmp[1] then
          ret[k] = tmp
        end
      else
        ret[k] = v
      end
    else
      ret[k] = v
    end
  end
  return ret
end

function DeveloperEditTriggerModel:DeletePlayAD(list)
  local ret = {}
  for k, v in pairs(list) do
    if v[1] then
      local Type = v[1].Type
      local ChildType = v[1].ChildType
      if Type == 3 and ChildType == 16 then
        local tmp = {}
        for k2, v2 in ipairs(v) do
          local ID = v2.ID
          if ID ~= 3160005 then
            table.insert(tmp, v2)
          end
        end
        if tmp[1] then
          ret[k] = tmp
        end
      elseif Type == 2 and ChildType == 13 then
        local tmp = {}
        for k2, v2 in ipairs(v) do
          local ID = v2.ID
          if ID ~= 2130001 then
            table.insert(tmp, v2)
          end
        end
        if tmp[1] then
          ret[k] = tmp
        end
      else
        ret[k] = v
      end
    else
      ret[k] = v
    end
  end
  return ret
end

function DeveloperEditTriggerModel:CheckDeveloperBlackList(list)
  if ns_version and ns_version.triggerItemBlackList and check_apiid_ver_conditions(ns_version.triggerItemBlackList) then
    local ret = {}
    for k, v in pairs(list) do
      if v[1] then
        local Type = v[1].Type
        local ChildType = v[1].ChildType
        if Type == 3 and ChildType == 16 then
          local tmp = {}
          for k2, v2 in ipairs(v) do
            local ID = v2.ID
            if ID ~= 3160001 and ID ~= 3160002 and ID ~= 3160003 and ID ~= 3160005 and ID ~= 3160006 then
              table.insert(tmp, v2)
            end
          end
          if tmp[1] then
            ret[k] = tmp
          end
        elseif Type == 2 and ChildType == 13 then
          local tmp = {}
          for k2, v2 in ipairs(v) do
            local ID = v2.ID
            if ID ~= 2130001 then
              table.insert(tmp, v2)
            end
          end
          if tmp[1] then
            ret[k] = tmp
          end
        else
          ret[k] = v
        end
      else
        ret[k] = v
      end
    end
    return ret
  end
  return list
end

function DeveloperEditTriggerModel:GetItemConfigByID(id)
  local type = math.floor(id / self.define.itemConfig.itemTypeBase)
  local childType = math.floor((id - type * self.define.itemConfig.itemTypeBase) / self.define.itemConfig.itemChildTypeBase)
  local configs = self.data.itemConfig[type][childType]
  for i = 1, #configs do
    if configs[i].ID == id then
      return configs[i]
    end
  end
  return nil
end

function DeveloperEditTriggerModel:OrganizeDataList()
  local owid = self:GetCurMapId()
  local curType = self:GetCurType()
  local defaultGroup = self.define.groupBtnDefine.btnDefaultName .. "1"
  self.data.groupDataList = ScriptSupportCtrl:getScriptList(owid, curType, defaultGroup)
  if not self.data.groupDataList or #self.data.groupDataList == 0 then
    self.data.groupDataList = {
      {}
    }
  end
  self:OrganizeStateList()
  self:MergeGroupDataDirtyFlag()
end

function DeveloperEditTriggerModel:OrganizeStateList()
  self.data.stateList = {}
  local groupDataCount = #self.data.groupDataList
  for i = 1, groupDataCount do
    self:OrganizeGroupState(i)
  end
  if GetInst("SingleEditorFrameManager"):IsShown() then
    local redsign = not self:GetTriggerCompleted()
    GetInst("ModsLibPkgRedPoint"):SetModRedSignCheck(self.data.curType, redsign)
    local editCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
    if editCtrl then
      editCtrl:RefreshRedTag(redsign)
    end
  end
end

function DeveloperEditTriggerModel:InitGroupDataDirtyFlag(isDirty)
  self.data.groupDataDirtyFlag = {}
  local groupDataCount = #self.data.groupDataList
  for i = 1, groupDataCount do
    self:SetGroupDataDirtyByIndex(i, isDirty)
  end
end

function DeveloperEditTriggerModel:MergeGroupDataDirtyFlag(old_groupDataList, new_groupDataList)
  self:InitGroupDataDirtyFlag(true)
end

function DeveloperEditTriggerModel:SetGroupDataDirtyByIndex(groupIndex, isDirty)
  if groupIndex and self.data.groupDataList and self.data.groupDataList[groupIndex] then
    self.data.groupDataList[groupIndex].isDirty = isDirty
  end
end

function DeveloperEditTriggerModel:OrganizeOpenList()
  self.data.openList = {}
  for i = 1, #self.data.groupDataList do
    self.data.openList[i] = {}
    self.data.openList[i].isOpen = false
    self.data.openList[i].param = {}
    local groupData = self.data.groupDataList[i]
    for j = 1, #groupData do
      self.data.openList[i].param[j] = {}
      self.data.openList[i].param[j].param = {}
      for k = 1, self.define.itemConfig.action do
        self.data.openList[i].param[j].param[k] = {}
        self.data.openList[i].param[j].param[k].isOpen = false
      end
    end
  end
end

function DeveloperEditTriggerModel:GetOpenList()
  return self.data.openList
end

function DeveloperEditTriggerModel:ChangeOpen(groupIndex, itemIndex, optionIndex, isOpen)
  if groupIndex then
    if itemIndex and optionIndex then
      if not self.data.openList[groupIndex] then
        self.data.openList[groupIndex] = {}
        self.data.openList[groupIndex].param = {}
      end
      if not self.data.openList[groupIndex].param[itemIndex] then
        self.data.openList[groupIndex].param[itemIndex] = {}
        self.data.openList[groupIndex].param[itemIndex].param = {}
      end
      if not self.data.openList[groupIndex].param[itemIndex].param[optionIndex] then
        self.data.openList[groupIndex].param[itemIndex].param[optionIndex] = {}
      end
      if isOpen ~= nil then
        self.data.openList[groupIndex].param[itemIndex].param[optionIndex].isOpen = isOpen
      else
        self.data.openList[groupIndex].param[itemIndex].param[optionIndex].isOpen = not self.data.openList[groupIndex].param[itemIndex].param[optionIndex].isOpen
      end
    else
      if not self.data.openList[groupIndex] then
        self.data.openList[groupIndex] = {}
        self.data.openList[groupIndex].param = {}
      end
      if isOpen ~= nil then
        self.data.openList[groupIndex].isOpen = isOpen
      else
        self.data.openList[groupIndex].isOpen = not self.data.openList[groupIndex].isOpen
      end
    end
  end
end

function DeveloperEditTriggerModel:GetGroupDataList()
  return self.data.groupDataList
end

function DeveloperEditTriggerModel:GetCurType()
  return self.data.curType
end

function DeveloperEditTriggerModel:SetCurType(curMapId, curType)
  self.data.curMapId = curMapId
  self.data.curType = curType
end

function DeveloperEditTriggerModel:GetCurIndex()
  local groupIndex, itemIndex = self:GetCurEditIndex()
  local index = {groupidx = groupIndex, dataidx = itemIndex}
  return index
end

function DeveloperEditTriggerModel:SetCurEditIndex(groupIndex, itemIndex)
  self.data.curGroupIndex = groupIndex
  self.data.curItemIndex = itemIndex
  self:SetGroupDataDirtyByIndex(groupIndex, true)
end

function DeveloperEditTriggerModel:GetCurEditIndex()
  return self.data.curGroupIndex, self.data.curItemIndex
end

function DeveloperEditTriggerModel:SetCurEditInnerIndex(innerIndex, innerChildIndex)
  self.data.curInnerIndex = innerIndex
  self.data.curInnerChildIndex = innerChildIndex
end

function DeveloperEditTriggerModel:GetCurEditInnerIndex()
  return self.data.curInnerIndex, self.data.curInnerChildIndex
end

function DeveloperEditTriggerModel:AddGroup()
  local curType = self:GetCurType()
  local index = {}
  local groupDataList = self:GetGroupDataList()
  local groupCount = #groupDataList
  index.groupidx = groupCount + 1
  index.dataidx = 0
  local group = ScriptSupportCtrl:getScriptGroupData(curType, index)
  if not group then
    ScriptSupportCtrl:addScriptGroup(curType, index, self.define.groupBtnDefine.btnDefaultName .. index.groupidx)
  end
  self:OrganizeDataList()
end

function DeveloperEditTriggerModel:DeleteGroup(groupIndex)
  local curType = self:GetCurType()
  local index = {}
  index.groupidx = groupIndex
  index.dataidx = 0
  ScriptSupportCtrl:delScriptGroup(curType, index)
  self:OrganizeDataList()
  table.remove(self.data.openList, groupIndex)
end

function DeveloperEditTriggerModel:RenameGroup(name, groupIndex)
  local curType = self:GetCurType()
  local index = {}
  index.groupidx = groupIndex
  index.dataidx = 0
  ScriptSupportCtrl:setScriptGroupName(curType, index, name)
  self:OrganizeDataList()
end

function DeveloperEditTriggerModel:AddItem(groupIndex, itemIndex, scriptData, isAddByMove)
  local curType = self:GetCurType()
  local index = {}
  index.groupidx = groupIndex
  index.dataidx = itemIndex
  local itemData = {}
  itemData.scriptData = scriptData
  if not itemData.scriptData then
    itemData.scriptData = {
      title = self.define.groupBtnDefine.childDefaultBtnName .. index.dataidx,
      event = {},
      condition = {},
      action = {},
      desc = ""
    }
  end
  itemData.isAddByMove = isAddByMove
  local group = ScriptSupportCtrl:getScriptGroupData(curType, index)
  if not group then
    ScriptSupportCtrl:addScriptGroup(curType, index, self.define.groupBtnDefine.btnDefaultName .. index.groupidx)
  end
  ScriptSupportCtrl:addScriptData(curType, index, itemData)
  self:OrganizeDataList()
end

function DeveloperEditTriggerModel:DeleteItem(groupIndex, itemIndex, isMove)
  local curType = self:GetCurType()
  local index = {}
  index.groupidx = groupIndex
  index.dataidx = itemIndex
  ScriptSupportCtrl:delScriptData(curType, index, isMove)
  self:OrganizeDataList()
  self:SetGroupDataDirtyByIndex(groupIndex, true)
  table.remove(self.data.openList[groupIndex].param, itemIndex)
end

function DeveloperEditTriggerModel:RenameItem(name, groupIndex, itemIndex)
  local allGroupData = self:GetGroupDataList()
  local groupData = allGroupData[groupIndex]
  local itemData = groupData[itemIndex]
  itemData.title = name
  local curType = self:GetCurType()
  local index = {}
  index.groupidx = groupIndex
  index.dataidx = itemIndex
  local param = {}
  param.scriptData = itemData
  local ret, errorcode = ScriptSupportCtrl:setScriptData(curType, index, param)
  if ret and curType.modpacketid and curType.modpacketid ~= "" then
    GetInst("ModsLibPkgManager"):SetPluginModify(true)
  end
  self:OrganizeDataList()
  self:SetGroupDataDirtyByIndex(groupIndex, true)
end

function DeveloperEditTriggerModel:AddItemData(itemType, optionID, pos)
  local curType = self:GetCurType()
  local index = self:GetCurIndex()
  local data = self:AddItemDataByID(optionID)
  if itemType == self.define.itemType.event then
    if not pos then
      table.insert(self.data.itemData.event, data)
    else
      table.insert(self.data.itemData.event, pos, data)
    end
  elseif itemType == self.define.itemType.condition then
    if not pos then
      table.insert(self.data.itemData.condition, data)
    else
      table.insert(self.data.itemData.condition, pos, data)
    end
  elseif itemType == self.define.itemType.action then
    if not pos then
      table.insert(self.data.itemData.action, data)
    else
      table.insert(self.data.itemData.action, pos, data)
    end
  end
  local param = {}
  param.scriptData = self.data.itemData
  local ret, errorcode = ScriptSupportCtrl:setScriptData(curType, index, param)
  if ret and curType.modpacketid and curType.modpacketid ~= "" then
    GetInst("ModsLibPkgManager"):SetPluginModify(true)
  end
  self:OrganizeDataList()
end

function DeveloperEditTriggerModel:AddItemDataByCopy(groupIndex, itemIndex, itemType, itemData, itemChildData)
  local curType = self:GetCurType()
  local index = {}
  index.groupidx = groupIndex
  index.dataidx = itemIndex
  if itemType == self.define.itemType.event then
    table.insert(itemData.event, itemChildData)
  elseif itemType == self.define.itemType.condition then
    table.insert(itemData.condition, itemChildData)
  elseif itemType == self.define.itemType.action then
    table.insert(itemData.action, itemChildData)
  end
  local param = {}
  param.scriptData = itemData
  local ret, errorcode = ScriptSupportCtrl:setScriptData(curType, index, param)
  if ret and curType.modpacketid and curType.modpacketid ~= "" then
    GetInst("ModsLibPkgManager"):SetPluginModify(true)
  end
  self:OrganizeDataList()
end

function DeveloperEditTriggerModel:DeleteItemData(itemType, optionIndex)
  local curType = self:GetCurType()
  local index = self:GetCurIndex()
  local data = self:GetItemDataByType(itemType)
  table.remove(data, optionIndex)
  local param = {}
  param.scriptData = self.data.itemData
  local ret, errorcode = ScriptSupportCtrl:setScriptData(curType, index, param)
  if ret and curType.modpacketid and curType.modpacketid ~= "" then
    GetInst("ModsLibPkgManager"):SetPluginModify(true)
  end
  self:OrganizeDataList()
end

function DeveloperEditTriggerModel:DeleteItemDataByMove(groupIndex, itemIndex, itemType, optionIndex, itemData)
  local curType = self:GetCurType()
  local index = {}
  index.groupidx = groupIndex
  index.dataidx = itemIndex
  local data
  if itemType == self.define.itemType.event then
    data = itemData.event
  elseif itemType == self.define.itemType.condition then
    data = itemData.condition
  elseif itemType == self.define.itemType.action then
    data = itemData.action
  end
  table.remove(data, optionIndex)
  local param = {}
  param.scriptData = itemData
  local ret, errorcode = ScriptSupportCtrl:setScriptData(curType, index, param)
  if ret and curType.modpacketid and curType.modpacketid ~= "" then
    GetInst("ModsLibPkgManager"):SetPluginModify(true)
  end
  self:OrganizeDataList()
end

function DeveloperEditTriggerModel:GetItemData()
  local curType = self:GetCurType()
  local index = self:GetCurIndex()
  if index.groupidx and index.dataidx then
    local data = ScriptSupportCtrl:getScriptData(curType, index)
    self.data.itemData = data.scriptData
  else
    self.data.itemData = {}
    self.data.itemData.title = self.define.groupBtnDefine.childDefaultBtnName
    self.data.itemData.event = {}
    self.data.itemData.condition = {}
    self.data.itemData.action = {}
  end
  return self.data.itemData
end

function DeveloperEditTriggerModel:GetItemDataByType(itemType, itemData)
  local itemData = itemData or self.data.itemData
  local data
  if itemType == self.define.itemType.event then
    data = itemData.event
  elseif itemType == self.define.itemType.condition then
    data = itemData.condition
  elseif itemType == self.define.itemType.action then
    data = itemData.action
  end
  return data or {}
end

function DeveloperEditTriggerModel:SetItemDetail(detailText)
  self.data.itemDetail = detailText
  local curType = self:GetCurType()
  local index = self:GetCurIndex()
  self.data.itemData.desc = self.data.itemDetail
  if self.data.groupDataList[index.groupidx] then
    local itemData = self.data.groupDataList[index.groupidx][index.dataidx]
    itemData.desc = self.data.itemData.desc
  end
  local param = {}
  param.scriptData = self.data.itemData
  local ret, errorcode = ScriptSupportCtrl:setScriptData(curType, index, param)
  if ret and curType.modpacketid and curType.modpacketid ~= "" then
    GetInst("ModsLibPkgManager"):SetPluginModify(true)
  end
end

function DeveloperEditTriggerModel:SetItemData()
  local curType = self:GetCurType()
  local index = self:GetCurIndex()
  local param = {}
  param.scriptData = self.data.itemData
  local ret, errorcode = ScriptSupportCtrl:setScriptData(curType, index, param)
  if ret and curType.modpacketid and curType.modpacketid ~= "" then
    GetInst("ModsLibPkgManager"):SetPluginModify(true)
  end
end

function DeveloperEditTriggerModel:MoveUpDownGroupData(bIsMoveUp, groupIndex)
  local curType = self:GetCurType()
  local index = self:GetCurIndex()
  local indexAfterMove = groupIndex
  local groupidx1 = groupIndex
  local groupidx2 = groupIndex
  if bIsMoveUp then
    indexAfterMove = groupIndex - 1
  else
    indexAfterMove = groupIndex + 1
  end
  groupidx2 = indexAfterMove
  if ScriptSupportCtrl:swapScriptGroupDataByIndex(curType, groupidx1, groupidx2) then
    if self.data.openList and self.data.openList[groupidx1] and self.data.openList[groupidx2] then
      local openList = self.data.openList
      local tempNode = copy_table(openList[groupidx1])
      openList[groupidx1] = openList[groupidx2]
      openList[groupidx2] = tempNode
    end
    local fucType = self.data.ItemOrderConfig.fucTypeDefine.group
    self:SetOrderConfig(fucType, indexAfterMove, 0, 0, 0)
    index.groupidx = indexAfterMove
    self:SetCurEditIndex(index.groupidx, index.dataidx)
    self:OrganizeDataList()
    return true
  end
  return false
end

function DeveloperEditTriggerModel:InsertNewGroup(groupidx, groupName)
  local curType = self:GetCurType()
  local index = {}
  index.groupidx = groupidx
  index.dataidx = 0
  groupName = groupName or self.define.groupBtnDefine.btnDefaultName .. index.groupidx
  ScriptSupportCtrl:addScriptGroup(curType, index, groupName)
  local curGroupIndex, itemIndex = self:GetCurEditIndex()
  if curGroupIndex and groupidx <= curGroupIndex then
    self:SetCurEditIndex(curGroupIndex + 1, itemIndex)
  end
  table.insert(self.data.openList, groupidx, {
    param = {}
  })
  self:ChangeOpen(groupidx, nil, nil, false)
  self:OrganizeDataList()
end

function DeveloperEditTriggerModel:MoveGroupData(groupIndex, dstGroupIndex)
  local curType = self:GetCurType()
  local indexAfterMove = dstGroupIndex
  local groupidx1 = groupIndex
  local groupidx2 = indexAfterMove
  if ScriptSupportCtrl:swapScriptGroupDataByIndex(curType, groupidx1, groupidx2) then
    if self.data.openList and self.data.openList[groupidx1] and self.data.openList[groupidx2] then
      local openList = self.data.openList
      local tempNode = copy_table(openList[groupidx1])
      openList[groupidx1] = openList[groupidx2]
      openList[groupidx2] = tempNode
    end
    self:OrganizeDataList()
    return true
  end
  return false
end

function DeveloperEditTriggerModel:MoveUpDownGroupItemData(bIsMoveUp, groupIndex, itemIndex)
  print("MoveUpDownGroupItemData: groupIndex = ", groupIndex, ", itemIndex = ", itemIndex)
  local curType = self:GetCurType()
  local groupDataList = self:GetGroupDataList()
  local indexAfterMove = itemIndex
  local allGroupData = self:GetGroupDataList()
  local groupData = allGroupData[groupIndex]
  local groupData_copy = copy_table(groupData)
  if bIsMoveUp then
    if itemIndex <= 1 then
      return false
    end
  elseif itemIndex >= #groupData then
    return false
  end
  print("22222:")
  local param = {}
  local index = {}
  index.groupidx = groupIndex
  index.dataidx = itemIndex
  if bIsMoveUp then
    indexAfterMove = indexAfterMove - 1
    param.scriptData = groupData_copy[itemIndex]
    index.dataidx = itemIndex - 1
    local ret, errorcode = ScriptSupportCtrl:setScriptData(curType, index, param)
    if ret and curType.modpacketid and curType.modpacketid ~= "" then
      GetInst("ModsLibPkgManager"):SetPluginModify(true)
    end
    print("55555:")
    param.scriptData = groupData_copy[itemIndex - 1]
    index.dataidx = itemIndex
    local ret, errorcode = ScriptSupportCtrl:setScriptData(curType, index, param)
    if ret and curType.modpacketid and curType.modpacketid ~= "" then
      GetInst("ModsLibPkgManager"):SetPluginModify(true)
    end
  else
    indexAfterMove = indexAfterMove + 1
    param.scriptData = groupData_copy[itemIndex]
    index.dataidx = itemIndex + 1
    local ret, errorcode = ScriptSupportCtrl:setScriptData(curType, index, param)
    if ret and curType.modpacketid and curType.modpacketid ~= "" then
      GetInst("ModsLibPkgManager"):SetPluginModify(true)
    end
    print("66666:")
    param.scriptData = groupData_copy[itemIndex + 1]
    index.dataidx = itemIndex
    ret, errorcode = ScriptSupportCtrl:setScriptData(curType, index, param)
    if ret and curType.modpacketid and curType.modpacketid ~= "" then
      GetInst("ModsLibPkgManager"):SetPluginModify(true)
    end
  end
  local fucType = self.data.ItemOrderConfig.fucTypeDefine.item
  self:SetOrderConfig(fucType, groupIndex, indexAfterMove, 0, 0)
  self:SetCurEditIndex(groupIndex, indexAfterMove)
  self:OrganizeDataList()
  self:SetGroupDataDirtyByIndex(groupIndex, true)
  return true
end

function DeveloperEditTriggerModel:MoveUpDownItemData(bIsMoveUp, itemType, itemInnerChildIndex)
  print("DeveloperEditTriggerModel:MoveUpDownItemData:")
  local curType = self:GetCurType()
  local index = self:GetCurIndex()
  local itemData = self.data.itemData
  print("itemData:")
  print(itemData)
  local itemInnerData
  if itemType == self.define.itemType.event then
    itemInnerData = itemData.event
  elseif itemType == self.define.itemType.condition then
    itemInnerData = itemData.condition
  elseif itemType == self.define.itemType.action then
    itemInnerData = itemData.action
  end
  print("itemInnerData:")
  print(itemInnerData)
  local indexAfterMove = itemInnerChildIndex
  local ret, indexAfterMove = self:OrderData(bIsMoveUp, itemInnerData, itemInnerChildIndex)
  if not ret then
    return false
  end
  local fucType = self.data.ItemOrderConfig.fucTypeDefine.option
  local groupIndex = self.data.ItemOrderConfig.groupIndex
  self:SetOrderConfig(fucType, groupIndex, nil, itemType, indexAfterMove)
  local param = {}
  param.scriptData = itemData
  local ret, errorcode = ScriptSupportCtrl:setScriptData(curType, index, param)
  if ret and curType.modpacketid and curType.modpacketid ~= "" then
    GetInst("ModsLibPkgManager"):SetPluginModify(true)
  end
  self:OrganizeDataList()
  return true
end

function DeveloperEditTriggerModel:OrderData(bIsMoveUp, orgData, index)
  local indexAfterMove = index
  if bIsMoveUp then
    if index <= 1 then
      return false
    end
    local tempData = copy_table(orgData[index - 1])
    orgData[index - 1] = orgData[index]
    orgData[index] = tempData
    indexAfterMove = indexAfterMove - 1
  else
    if index >= #orgData then
      return false
    end
    local tempData = copy_table(orgData[index + 1])
    orgData[index + 1] = orgData[index]
    orgData[index] = tempData
    indexAfterMove = indexAfterMove + 1
  end
  return true, indexAfterMove
end

function DeveloperEditTriggerModel:SetOrderConfig(fucType, groupIndex, itemIndex, itemType, itemInnerChildIndex)
  print("DeveloperEditTriggerModel:SetOrderConfig:")
  local index = self:GetCurIndex()
  self.data.ItemOrderConfig.fucType = fucType
  self.data.ItemOrderConfig.groupIndex = groupIndex or index.groupidx
  self.data.ItemOrderConfig.itemIndex = itemIndex or index.dataidx
  self.data.ItemOrderConfig.itemType = itemType
  self.data.ItemOrderConfig.itemInnerChildIndex = itemInnerChildIndex
  print("self.data.ItemOrderConfig:")
  print(self.data.ItemOrderConfig)
  self:SetGroupDataDirtyByIndex(groupIndex, true)
end

function DeveloperEditTriggerModel:SetOrderConfig_FucTypeDef(fucTypeDefine)
  if fucTypeDefine then
    self.data.ItemOrderConfig.fucTypeDefine = fucTypeDefine
  end
end

function DeveloperEditTriggerModel:GetItemOrderConfit()
  return self.data.ItemOrderConfig
end

function DeveloperEditTriggerModel:SetCurItemChildIndex(curItemChildIndex)
  self.data.curItemChildIndex = curItemChildIndex
end

function DeveloperEditTriggerModel:GetCurItemChildIndex()
  return self.data.curItemChildIndex
end

function DeveloperEditTriggerModel:GetCurMapId()
  return self.data.curMapId
end

function DeveloperEditTriggerModel:AddItemDataByID(optionID)
  local data = self:AddData(optionID, "TriggerItem")
  return data
end

function DeveloperEditTriggerModel:AddData(optionID, configName)
  local data = {}
  data.factor = optionID
  data.param = {}
  data.listen = {}
  
  local function safeSetParam(data, param, paramIndex)
    for j = 1, paramIndex - 1 do
      if not data.param[j] then
        data.param[j] = {}
      end
    end
    data.param[paramIndex] = param
  end
  
  local isfunc = false
  local config
  if configName == "TriggerItem" then
    config = ScriptSupportFunc:getTriggerItemDef(data.factor)
  else
    config = ScriptSupportFunc:getTriggerFunctionDef(data.factor)
    isfunc = true
  end
  if config then
    for i = 1, self.define.paramMaxCount do
      local aParam = config["Param" .. i]
      if aParam and aParam ~= "" then
        aParam = StringSplit(aParam, ",")
        if isfunc and aParam[3] then
          table.insert(data.listen, i)
        end
      end
      local aDefaultParam = config["DefaultParam" .. i]
      if aDefaultParam and aDefaultParam ~= "" then
        aDefaultParam = StringSplit(aDefaultParam, "|")
        local aParamType = tonumber(aParam[1])
        local aDefaultParamType = tonumber(aDefaultParam[1])
        local aDefaultParamValue = aDefaultParam[2]
        if aDefaultParamType == self.define.paramType.input then
          if aParamType ~= self.define.stringTypeId and aParamType ~= self.define.ColorTypeId and aParamType ~= self.define.UrlTypeId and aParamType ~= self.define.rankTypeId then
            aDefaultParamValue = tonumber(aDefaultParamValue)
          end
          safeSetParam(data, aDefaultParamValue, i)
        elseif aDefaultParamType == self.define.paramType.lib then
          local triggerParamDef = DefMgr:getTriggerParamDef(aParamType)
          local useLibrary = triggerParamDef.UseLibrary
          local datas = StringSplit(useLibrary, ",")
          local libraryParam = {}
          libraryParam.factor = DeveloperLibraryTypeID
          libraryParam.param = {}
          libraryParam.paramtype = aParamType
          libraryParam.param.factor = tonumber(datas[1])
          libraryParam.param.param = tonumber(aDefaultParamValue)
          safeSetParam(data, libraryParam, i)
        elseif aDefaultParamType == self.define.paramType.fuc then
          local triggerFunctionDef = ScriptSupportFunc:getTriggerFunctionDef(tonumber(aDefaultParamValue))
          local fucParam = self:AddData(triggerFunctionDef.ID, "TriggerFunction")
          if type(fucParam) == "table" then
            fucParam.paramtype = aParamType
          end
          safeSetParam(data, fucParam, i)
        elseif aDefaultParamType == self.define.paramType.enum then
          local enumParam = {}
          enumParam.factor = DeveloperEnumTypeID
          enumParam.param = tonumber(aDefaultParamValue)
          enumParam.paramtype = aParamType
          safeSetParam(data, enumParam, i)
        else
          if aDefaultParamType == self.define.paramType.obj then
            local objParam = {}
            objParam.factor = DeveloperEnumTypeID
            objParam.param = tonumber(aDefaultParamValue)
            objParam.paramtype = aParamType
            safeSetParam(data, objParam, i)
          else
          end
        end
      end
    end
  end
  data.listen = #data.listen > 0 and data.listen or nil
  return data
end

function DeveloperEditTriggerModel:GetStateList()
  return self.data.stateList
end

function DeveloperEditTriggerModel:GetCurUiid()
  local curtype = self:GetCurType()
  if curtype and curtype.name == "coustomui" then
    return curtype.require and curtype.require.coustomuiid
  end
end

function DeveloperEditTriggerModel:SetCompleteState(isComplete, groupIndex, itemIndex, itemChildIndex, optionIndex)
  if groupIndex then
    if not itemIndex then
      self.data.stateList[groupIndex].isComplete = isComplete
    elseif not itemChildIndex then
      self.data.stateList[groupIndex].param[itemIndex].isComplete = isComplete
    elseif not optionIndex then
      self.data.stateList[groupIndex].param[itemIndex].param[itemChildIndex].isComplete = isComplete
    else
      self.data.stateList[groupIndex].param[itemIndex].param[itemChildIndex].param[optionIndex].isComplete = isComplete
    end
  end
end

function DeveloperEditTriggerModel:SetPaUsefulState(isPaUseful, groupIndex, itemIndex, childIndex, optionIndex)
  local stateGroups = self.data.stateList[groupIndex]
  if optionIndex ~= nil then
    local allDoneFlag = true
    local stateChilds = stateGroups.param[itemIndex].param[childIndex]
    stateChilds.param[optionIndex].isPaUseful = isPaUseful
    for idx = 1, #stateChilds.param do
      local flag_compl = stateChilds.param[idx].isPaUseful
      if flag_compl == false then
        allDoneFlag = false
      end
    end
    if not allDoneFlag then
      stateChilds.isPaUseful = false
    end
  end
  if childIndex ~= nil then
    local allDoneFlag = true
    local stateItems = stateGroups.param[itemIndex]
    stateItems.param[childIndex].isPaUseful = isPaUseful
    for idx = 1, #stateItems.param do
      local flag_compl = stateItems.param[idx].isPaUseful
      if flag_compl == false then
        allDoneFlag = false
      end
    end
    if not allDoneFlag then
      stateItems.isPaUseful = false
    end
  end
  if itemIndex ~= nil then
    local allDoneFlag = true
    stateGroups.param[itemIndex].isPaUseful = isPaUseful
    for idx = 1, #stateGroups.param do
      local flag_compl = stateGroups.param[idx].isPaUseful
      if flag_compl == false then
        allDoneFlag = false
      end
    end
    if not allDoneFlag then
      stateGroups.isPaUseful = false
    end
  end
end

function DeveloperEditTriggerModel:SetUseState(isUse, groupIndex, itemIndex, itemChildIndex, optionIndex)
  local itemData = self.data.groupDataList[groupIndex][itemIndex]
  local data
  if groupIndex and itemIndex then
    if itemChildIndex and optionIndex then
      self.data.stateList[groupIndex].param[itemIndex].param[itemChildIndex].param[optionIndex].isUse = isUse
      local itemChildData = self:GetItemDataByType(itemChildIndex, itemData)
      itemChildData[optionIndex].toggle = isUse
      data = itemChildData[optionIndex]
      if itemChildIndex == self.define.itemConfig.event then
        local ret_cmpl, ret_useful = self:OrganizeItemCompleteState(groupIndex, itemIndex)
        self:SetPaUsefulState(ret_useful, groupIndex, itemIndex)
      end
    else
      self.data.stateList[groupIndex].param[itemIndex].isUse = isUse
      itemData.toggle = isUse
    end
    self:SetGroupDataDirtyByIndex(groupIndex, true)
  end
  local curType = self:GetCurType()
  local index = {groupidx = groupIndex, dataidx = itemIndex}
  local param = {}
  param.scriptData = itemData
  local ret, errorcode = ScriptSupportCtrl:setScriptData(curType, index, param)
  if ret and curType.modpacketid and curType.modpacketid ~= "" then
    GetInst("ModsLibPkgManager"):SetPluginModify(true)
  end
  return data
end

function DeveloperEditTriggerModel:GetItemFactor(groupIndex, itemIndex, itemChildIndex, optionIndex)
  local itemData = self.data.groupDataList[groupIndex][itemIndex]
  if itemData then
    local itemChildData = self:GetItemDataByType(itemChildIndex, itemData)
    if itemChildData and itemChildData[optionIndex] then
      return itemChildData[optionIndex].factor
    end
  end
end

function DeveloperEditTriggerModel:IsDataUse(data)
  if data then
    if data.toggle ~= nil then
      return data.toggle
    else
      return true
    end
  end
  return false
end

function DeveloperEditTriggerModel:IsDataComplete(data)
  local curType = self:GetCurType()
  local modpacketid = curType.modpacketid and curType.modpacketid or ""
  local isComplete = false
  
  local function checkParam(param)
    local completeCount = 0
    for i = 1, #param do
      local aParam = param[i]
      if type(aParam) ~= "table" then
        completeCount = completeCount + 1
      elseif aParam.factor == DeveloperEnumTypeID or aParam.factor == DeveloperScriptTypeID or aParam.factor == DeveloperVariableTypeID or aParam.factor == DeveloperObjTypeID or aParam.factor == DeveloperTriggerTypeID or aParam.factor == DeveloperDevGoodsFactorID then
        completeCount = completeCount + 1
      elseif aParam.factor == DeveloperLibraryTypeID then
        local selecttype = aParam.param.factor
        local selectID = aParam.param.param
        if selecttype == 12 then
          if ScriptSupportFunc:IsModelDataComplete(selectID) then
            completeCount = completeCount + 1
          end
        else
          local data
          local configName = ""
          local typename = ""
          if selecttype == 1 then
            configName = "itemdef"
            typename = "block"
          elseif selecttype == 9 or selecttype == 2 then
            configName = "itemdef"
            typename = "item"
          elseif selecttype == 4 then
            configName = "monster"
            typename = "actor"
          elseif selecttype == 5 then
            configName = "buffdef"
            typename = "status"
            selectID = ScriptSupportFunc:Buff2Csvid(selectID) or selectID
          elseif 13 <= selecttype and selecttype <= 15 then
            configName = selecttype == 13 and "coustomUI" or selecttype == 14 and "elementID" or "textureID"
            data = {}
          elseif selecttype == 16 then
            configName = "pageIndex"
            data = {}
          elseif selecttype == 17 then
            configName = "qqMusicId"
            data = {}
          elseif selecttype == 18 then
            configName = "shoppage"
            data = {}
          else
            if 0 < selectID then
              completeCount = completeCount + 1
            end
            if selectID < 0 then
              completeCount = completeCount + 1
            end
          end
          if modpacketid ~= "" then
            local PluginAllocate = SSMgrResource:GetPluginAllocate()
            if PluginAllocate then
              selectID = PluginAllocate:TransfomOrigin2Current(modpacketid, typename, selectID, true)
            end
            data = {IsGetModDef = true}
          end
          local itemdef = ScriptSupportFunc:GetCsvConfig(selectID, configName, data)
          if itemdef then
            completeCount = completeCount + 1
          end
        end
      else
        local childParam = aParam.param
        if childParam and type(childParam) == "table" then
          if 0 < #childParam then
            local childComplete = checkParam(childParam)
            if childComplete then
              completeCount = completeCount + 1
            end
          else
            local triggerFunctionDef = ScriptSupportFunc:getTriggerFunctionDef(aParam.factor)
            local hasParam = false
            if triggerFunctionDef then
              for i = 1, self.define.paramMaxCount do
                if triggerFunctionDef["Param" .. i] ~= nil and triggerFunctionDef["Param" .. i] ~= "" then
                  hasParam = true
                  break
                end
              end
            end
            if not hasParam then
              completeCount = completeCount + 1
            end
          end
        end
      end
    end
    if completeCount == #param then
      return true
    else
      return false
    end
  end
  
  if data and data.factor and data.param then
    if data.param and type(data.param) ~= "table" then
      isComplete = true
    else
      local triggerItemDef = ScriptSupportFunc:getTriggerItemDef(data.factor)
      local paramCount = 0
      if triggerItemDef ~= nil then
        for i = 1, self.define.paramMaxCount do
          local aParam = triggerItemDef["Param" .. i]
          if aParam and aParam ~= "" then
            paramCount = paramCount + 1
          end
        end
      end
      if paramCount > #data.param then
        isComplete = false
      else
        isComplete = checkParam(data.param)
      end
    end
  end
  return isComplete
end

function DeveloperEditTriggerModel:IsParamCanUse(data, itemParams)
  if not data or not data.factor then
    return false
  end
  local params = {}
  local allParams = TriggerEventAllParams
  
  local function getParamId(cParam)
    if type(cParam) ~= "table" then
      return
    end
    if type(cParam.param) ~= "table" then
      for idx = 1, #allParams do
        if cParam.param == allParams[idx] then
          return cParam.param
        end
      end
    else
      for idx = 1, #cParam.param do
        local subParam = cParam.param[idx]
        local paramVal = getParamId(subParam)
        if paramVal then
          params[#params + 1] = paramVal
        end
      end
    end
  end
  
  local paramVal = getParamId(data)
  if paramVal then
    params[#params + 1] = paramVal
  end
  if #params == 0 then
    return true
  end
  if not itemParams or #itemParams == 0 then
    return true
  end
  for idx = 1, #params do
    local isFind = false
    for jdx = 1, #itemParams do
      if params[idx] == itemParams[jdx] then
        isFind = true
      end
    end
    if not isFind then
      return false
    end
  end
  return true
end

function DeveloperEditTriggerModel:getItemParams(groupIndex, itemIndex, refresh)
  if not groupIndex or not itemIndex then
    return
  end
  local itemParams = self.data.itemParams
  local citemIdx = itemParams.itemIndex
  local cgroupIdx = itemParams.groupIndex
  if groupIndex == cgroupIdx and itemIndex == citemIdx and not refresh then
    return itemParams.data
  end
  local type_event = self.define.itemConfig.event
  local itemData = self.data.groupDataList[groupIndex][itemIndex]
  local itemEvents = self:GetItemDataByType(type_event, itemData)
  itemParams.itemIndex = itemIndex
  itemParams.groupIndex = groupIndex
  if type(itemEvents) ~= "table" then
    itemParams.data = {}
    return itemParams.data
  end
  local result = {}
  for idx = 1, #itemEvents do
    local toggle = itemEvents[idx].toggle
    local factor = itemEvents[idx].factor
    if (toggle == nil or toggle == true) and factor then
      local itemDef = ScriptSupportFunc:getTriggerItemDef(factor)
      if itemDef and itemDef.Type == 1 then
        local strParams = itemDef.TriggerEventParams
        local eventParams = StringSplit(strParams, "|")
        if type(eventParams) == "table" then
          for jdx = 1, #eventParams do
            local param = tonumber(eventParams[jdx])
            if param and param ~= 0 then
              table.insert(result, param)
            end
          end
        end
      end
    end
  end
  itemParams.data = result
  return itemParams.data
end

function DeveloperEditTriggerModel:RefreshData(groupIndex, itemIndex)
  local allGroupData = self:GetGroupDataList()
  local groupData = allGroupData[groupIndex]
  local itemData = groupData[itemIndex]
  local curType = self:GetCurType()
  local index = {}
  index.groupidx = groupIndex
  index.dataidx = itemIndex
  local param = {}
  param.scriptData = itemData
  local ret, errorcode = ScriptSupportCtrl:setScriptData(curType, index, param)
  if ret and curType.modpacketid and curType.modpacketid ~= "" then
    GetInst("ModsLibPkgManager"):SetPluginModify(true)
  end
end

function DeveloperEditTriggerModel:UpdateParams(ctype, triggerIds, isDel, addId)
  local groupsData = self.data.groupDataList
  local actType = self.define.itemConfig.action
  
  local function updateParam(params, idx)
    if type(params[idx]) ~= "table" then
      return
    end
    if params[idx].factor ~= DeveloperTriggerTypeID then
      return
    end
    local childIds = params[idx].param.param
    local childType = params[idx].param.factor
    if tonumber(childType) == 1 then
      if not isDel then
        return
      end
      for index = 1, #triggerIds do
        if childIds[1] == triggerIds[index] then
          params[idx] = {}
          return true
        end
      end
    else
      for wdx = 1, #childIds do
        for index = 1, #triggerIds do
          if triggerIds[index] == childIds[wdx] then
            if not isDel then
              table.insert(params[idx].param.param, addId)
            end
            if isDel and ctype == 1 then
              table.remove(params[idx].param.param, wdx)
            end
            if isDel and ctype == 2 then
              params[idx] = {}
            end
            return true
          end
        end
      end
    end
  end
  
  for idx = 1, #groupsData do
    local groupData = groupsData[idx]
    for jdx = 1, #groupData do
      local hasChange = false
      local actions = self:GetItemDataByType(actType, groupData[jdx])
      for kdx = 1, #actions do
        local params = actions[kdx].param
        local factor = actions[kdx].factor
        for xdx = 1, #params do
          local ret = updateParam(params, xdx)
          if ret then
            hasChange = true
          end
        end
      end
      if hasChange then
        self:RefreshData(idx, jdx)
      end
    end
  end
end

function DeveloperEditTriggerModel:OrganizeItemChildOptionCompleteState(groupIndex, itemIndex, itemChildIndex, optionIndex)
  if not self.data.stateList[groupIndex].param[itemIndex].param[itemChildIndex].param then
    self.data.stateList[groupIndex].param[itemIndex].param[itemChildIndex].param = {}
  end
  if not self.data.stateList[groupIndex].param[itemIndex].param[itemChildIndex].param[optionIndex] then
    self.data.stateList[groupIndex].param[itemIndex].param[itemChildIndex].param[optionIndex] = {}
  end
  local itemChildData = self:GetItemDataByType(itemChildIndex, self.data.groupDataList[groupIndex][itemIndex])
  local optionData = itemChildData[optionIndex]
  local isComplete = self:IsDataComplete(optionData)
  local isPaUseful = true
  local type_event = self.define.itemConfig.event
  if itemChildIndex ~= type_event then
    local itemParams = self:getItemParams(groupIndex, itemIndex, true)
    isPaUseful = self:IsParamCanUse(optionData, itemParams)
  end
  self.data.stateList[groupIndex].param[itemIndex].param[itemChildIndex].param[optionIndex].isComplete = isComplete
  self.data.stateList[groupIndex].param[itemIndex].param[itemChildIndex].param[optionIndex].isPaUseful = isPaUseful
  return isComplete, isPaUseful
end

function DeveloperEditTriggerModel:OrganizeItemChildCompleteState(groupIndex, itemIndex, itemChildIndex)
  if not self.data.stateList[groupIndex].param[itemIndex].param then
    self.data.stateList[groupIndex].param[itemIndex].param = {}
  end
  if not self.data.stateList[groupIndex].param[itemIndex].param[itemChildIndex] then
    self.data.stateList[groupIndex].param[itemIndex].param[itemChildIndex] = {}
  end
  local itemChildData = self:GetItemDataByType(itemChildIndex, self.data.groupDataList[groupIndex][itemIndex])
  local completeCount, usefulCount = 0, 0
  local isComplete, isPaUseful = false, false
  for i = 1, #itemChildData do
    isComplete, isPaUseful = self:OrganizeItemChildOptionCompleteState(groupIndex, itemIndex, itemChildIndex, i)
    if isPaUseful then
      usefulCount = usefulCount + 1
    end
    if isComplete then
      completeCount = completeCount + 1
    end
  end
  local isItemComplete, isParamCanUsed = true, true
  if usefulCount ~= #itemChildData then
    isParamCanUsed = false
  end
  if completeCount ~= #itemChildData then
    isItemComplete = false
  end
  self.data.stateList[groupIndex].param[itemIndex].param[itemChildIndex].isComplete = isItemComplete
  self.data.stateList[groupIndex].param[itemIndex].param[itemChildIndex].isPaUseful = isParamCanUsed
  return isItemComplete, isParamCanUsed
end

function DeveloperEditTriggerModel:OrganizeItemCompleteState(groupIndex, itemIndex)
  local completeCount, usefulCount = 0, 0
  local isComplete, isPaUseful = false, false
  isComplete, isPaUseful = self:OrganizeItemChildCompleteState(groupIndex, itemIndex, self.define.itemConfig.event)
  if isComplete then
    completeCount = completeCount + 1
  end
  if isPaUseful then
    usefulCount = usefulCount + 1
  end
  isComplete, isPaUseful = self:OrganizeItemChildCompleteState(groupIndex, itemIndex, self.define.itemConfig.condition)
  if isComplete then
    completeCount = completeCount + 1
  end
  if isPaUseful then
    usefulCount = usefulCount + 1
  end
  isComplete, isPaUseful = self:OrganizeItemChildCompleteState(groupIndex, itemIndex, self.define.itemConfig.action)
  if isComplete then
    completeCount = completeCount + 1
  end
  if isPaUseful then
    usefulCount = usefulCount + 1
  end
  local isItemComplete, isParamCanUsed = true, true
  if usefulCount ~= 3 then
    isParamCanUsed = false
  end
  if completeCount ~= 3 then
    isItemComplete = false
  end
  self.data.stateList[groupIndex].param[itemIndex].isComplete = isItemComplete
  self.data.stateList[groupIndex].param[itemIndex].isPaUseful = isParamCanUsed
  local stateList = self.data.stateList[groupIndex]
  if not isItemComplete then
    stateList.isComplete = false
  end
  if not isParamCanUsed then
    stateList.isPaUseful = false
  end
  if isItemComplete and isParamCanUsed then
    stateList.isComplete, stateList.isPaUseful = true, true
    for idx = 1, #stateList.param do
      local itemComplete = stateList.param[idx].isComplete
      local itemPaUseful = stateList.param[idx].isPaUseful
      if itemComplete == false then
        stateList.isComplete = false
      end
      if itemPaUseful == false then
        stateList.isPaUseful = false
      end
    end
  end
  return isItemComplete, isParamCanUsed
end

function DeveloperEditTriggerModel:OrganizeItemUseState(groupIndex, itemIndex)
  if not self.data.stateList[groupIndex].param[itemIndex].param then
    self.data.stateList[groupIndex].param[itemIndex].param = {}
  end
  if not self.data.stateList[groupIndex].param[itemIndex].param[self.define.itemConfig.event] then
    self.data.stateList[groupIndex].param[itemIndex].param[self.define.itemConfig.event] = {}
  end
  if not self.data.stateList[groupIndex].param[itemIndex].param[self.define.itemConfig.condition] then
    self.data.stateList[groupIndex].param[itemIndex].param[self.define.itemConfig.condition] = {}
  end
  if not self.data.stateList[groupIndex].param[itemIndex].param[self.define.itemConfig.action] then
    self.data.stateList[groupIndex].param[itemIndex].param[self.define.itemConfig.action] = {}
  end
  for i = 1, self.define.itemConfig.action do
    local itemChildData = self:GetItemDataByType(i, self.data.groupDataList[groupIndex][itemIndex])
    for j = 1, #itemChildData do
      local optionData = itemChildData[j]
      if not self.data.stateList[groupIndex].param[itemIndex].param[i].param then
        self.data.stateList[groupIndex].param[itemIndex].param[i].param = {}
      end
      if not self.data.stateList[groupIndex].param[itemIndex].param[i].param[j] then
        self.data.stateList[groupIndex].param[itemIndex].param[i].param[j] = {}
      end
      local isUse = self:IsDataUse(optionData)
      self.data.stateList[groupIndex].param[itemIndex].param[i].param[j].isUse = isUse
    end
  end
  local itemData = self.data.groupDataList[groupIndex][itemIndex]
  if itemData.toggle ~= nil then
    self.data.stateList[groupIndex].param[itemIndex].isUse = itemData.toggle
  else
    self.data.stateList[groupIndex].param[itemIndex].isUse = true
  end
end

function DeveloperEditTriggerModel:OrganizeGroupState(groupIndex)
  if not self.data.stateList[groupIndex] then
    self.data.stateList[groupIndex] = {}
  end
  local groupData = self.data.groupDataList[groupIndex]
  local completeCount, usefulCount = 0, 0
  local isComplete, isPaUseful = false, false
  for i = 1, #groupData do
    if not self.data.stateList[groupIndex].param then
      self.data.stateList[groupIndex].param = {}
    end
    self.data.stateList[groupIndex].param[i] = {}
    isComplete, isPaUseful = self:OrganizeItemCompleteState(groupIndex, i)
    if isComplete then
      completeCount = completeCount + 1
    end
    if isPaUseful then
      usefulCount = usefulCount + 1
    end
    self:OrganizeItemUseState(groupIndex, i)
  end
  if completeCount == #groupData then
    self.data.stateList[groupIndex].isComplete = true
  else
    self.data.stateList[groupIndex].isComplete = false
  end
  if usefulCount == #groupData then
    self.data.stateList[groupIndex].isPaUseful = true
  else
    self.data.stateList[groupIndex].isPaUseful = false
  end
end

function DeveloperEditTriggerModel:SetHandleMode(handleMode, param)
  self.data.handleMode = handleMode
  self.data.handleModeParam = param
end

function DeveloperEditTriggerModel:GetHandleMode()
  return self.data.handleMode, self.data.handleModeParam
end

function DeveloperEditTriggerModel:SetDebugSwitchState(bState)
  self.data.debugSwitchState = bState
  ScriptSupportDebug:setDebugOnOff(bState)
end

function DeveloperEditTriggerModel:GetDebugSwitchState()
  return ScriptSupportDebug:getDebugOnOff()
end

function DeveloperEditTriggerModel:CheckSameType(paramMapId, paramType)
  local curMapId = self.data.curMapId
  local curType = self.data.curType
  if not paramMapId or not paramType then
    return false
  end
  if curMapId ~= paramMapId then
    return false
  end
  local res, name = ScriptSupportSetting:checkLoadedType(paramType)
  if res == false then
    return false
  end
  if not ScriptSupportFunc:DataCompare(curType, paramType) then
    return false
  end
  return true
end

function DeveloperEditTriggerModel:UpdateFrameType()
  local incomingParam = self:GetIncomingParam()
  local paramMapId = (not incomingParam or not incomingParam.curMapId) and CurWorld and CurWorld:getOWID()
  local paramType = incomingParam and incomingParam.curType or self.define.typeGame
  if not self:CheckSameType(paramMapId, paramType) then
    self:Clean()
    self:SetCurType(paramMapId, paramType)
    return true
  end
  return false
end

function DeveloperEditTriggerModel:Clean()
  self:SetCurEditIndex(nil, nil)
  self:SetCurEditInnerIndex(nil, nil)
  self:SetOrderConfig(0, 0, 0, 0, 0)
end

function DeveloperEditTriggerModel:GetTriggerCompleted()
  local stateList = self.data.stateList
  if not stateList then
    return true
  end
  for i = 1, #stateList do
    if not stateList[i].isComplete or not stateList[i].isPaUseful then
      return false
    end
  end
  return true
end

function DeveloperEditTriggerModel:LoadClickNewTriggerItemPro()
  self.data.t_NewItemVersionTag = {}
  self.data.t_ClickItemVersionTag = {}
  self.data.t_NewItemCount = {
    [self.define.itemConfig.event] = {},
    [self.define.itemConfig.condition] = {},
    [self.define.itemConfig.action] = {}
  }
  for i = 1, self.define.itemConfig.maxChildType do
    self.data.t_NewItemCount[self.define.itemConfig.event][i] = 0
    self.data.t_NewItemCount[self.define.itemConfig.condition][i] = 0
    self.data.t_NewItemCount[self.define.itemConfig.action][i] = 0
  end
  local bit = require("bit")
  self.data.myVer = bit.band(bit.rshift(GetClientInfo():GetClientVersion(), 8), 255)
  local itemList = getkv("trigger_click_item") or {}
  if itemList ~= nil then
    self.data.t_ClickItemVersionTag = itemList
  end
end

function DeveloperEditTriggerModel:SaveClickNewTriggerItemPro()
  setkv("trigger_click_item", self.data.t_ClickItemVersionTag)
end

function DeveloperEditTriggerModel:CheckAndAddNewTriggerItemDef(itemDef, type, childType)
  if itemDef.Version == "" then
    return false
  end
  local version = tonumber(itemDef.Version) or 0
  if 0 > self.data.myVer - version or self.data.myVer - version > 2 then
    return false
  end
  if self.data.t_ClickItemVersionTag[itemDef.ID] then
    return false
  end
  if self.data.t_NewItemVersionTag[itemDef.ID] then
    return false
  end
  self.data.t_NewItemVersionTag[itemDef.ID] = true
  if not self.data.t_NewItemCount[type] then
    self.data.t_NewItemCount[type] = {}
  end
  if not self.data.t_NewItemCount[type][childType] then
    self.data.t_NewItemCount[type][childType] = 0
  end
  self.data.t_NewItemCount[type][childType] = self.data.t_NewItemCount[type][childType] + 1
end

function DeveloperEditTriggerModel:RemoveNewTriggerItemDef(itemDef)
  if self.data.t_NewItemVersionTag[itemDef.ID] then
    self.data.t_NewItemVersionTag[itemDef.ID] = nil
    self.data.t_ClickItemVersionTag[itemDef.ID] = true
    local type = math.floor(itemDef.ID / self.define.itemConfig.itemTypeBase)
    local childType = math.floor((itemDef.ID - type * self.define.itemConfig.itemTypeBase) / self.define.itemConfig.itemChildTypeBase)
    if not self.data.t_NewItemCount[type] then
      self.data.t_NewItemCount[type] = {}
    end
    if not self.data.t_NewItemCount[type][childType] then
      self.data.t_NewItemCount[type][childType] = 0
    end
    self.data.t_NewItemCount[type][childType] = self.data.t_NewItemCount[type][childType] - 1
  end
end

function DeveloperEditTriggerModel:IsNewTriggerItemDef(itemDef)
  return self.data.t_NewItemVersionTag[itemDef.ID] == true
end

function DeveloperEditTriggerModel:GetNewTriggerItemDefCount(type, childType)
  if self.data.t_NewItemCount[type] and self.data.t_NewItemCount[type][childType] then
    return self.data.t_NewItemCount[type][childType]
  end
  return 0
end

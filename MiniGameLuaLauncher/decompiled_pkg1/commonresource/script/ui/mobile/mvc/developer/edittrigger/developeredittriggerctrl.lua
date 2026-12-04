local DeveloperEditTriggerCtrl = Class("DeveloperEditTriggerCtrl", ClassList.UIBaseCtrl)

function DeveloperEditTriggerCtrl:Create(param)
  return ClassList.DeveloperEditTriggerCtrl.new(param)
end

function DeveloperEditTriggerCtrl:Init(param)
  self.define.groupBtnDefine = {
    startY = 5,
    offsetY = 3,
    height = 62,
    childHeight = 56,
    childOffsetX = 10,
    btnDefaultName = GetS(13010),
    btnCount = DeveloperTriggerDefines.GroupCount,
    childCount = DeveloperTriggerDefines.ChildCount + 1,
    childAddBtnName = GetS(13006),
    childDefaultBtnName = GetS(13011),
    addItemIndex = 21,
    planeBaseWidth = 271,
    planeBaseHeight = 475,
    btnListHeight = 480,
    btnListWidth = 250
  }
  self.define.openAngle = 90
  self.define.closeAngle = 0
  self.define.itemBtnDefine = {
    offsetY = 0,
    height = 66,
    childHeight = 58,
    childOffsetX = 12,
    btnName = {
      GetS(13012),
      GetS(13013),
      GetS(13014)
    },
    addTitleName = {
      GetS(13015, GetS(13012)),
      GetS(13015, GetS(13013)),
      GetS(13015, GetS(13014))
    },
    childCount = 50,
    titleDefault = GetS(13009) .. " (" .. GetS(10647) .. ")",
    planeBaseWidth = 800,
    planeBaseHeight = 506,
    btnListHeight = 437
  }
  self.define.typeGame = {name = "game", scripttype = 2}
  self.define.itemConfig = {
    event = 1,
    condition = 2,
    action = 3,
    maxChildType = 22,
    itemTypeBase = 1000000,
    itemChildTypeBase = 10000,
    itemChildTypeMaxCount = 100
  }
  self.define.itemType = {
    event = 1,
    condition = 2,
    action = 3
  }
  self.define.paramMaxCount = 10
  self.define.libraryType = {
    {configName = "itemdef"},
    {configName = "itemdef"},
    {configName = "itemdef"},
    {configName = "monster"},
    {configName = "buffdef"},
    {configName = "triggeract"},
    {
      configName = "particledef"
    },
    {configName = "sounddef"},
    {configName = "itemdef"},
    {},
    {},
    {},
    {configName = "coustomUI"},
    {configName = "elementID"},
    {configName = "textureID"},
    {configName = "pageIndex"},
    {configName = "qqMusicId"},
    {configName = "shoppage"}
  }
  self.define.textColor = {
    red = "e91514",
    green = "01c010",
    blue = "017cc2",
    black = "373630",
    orange = "e8671b"
  }
  self.define.paramType = {
    input = 1,
    lib = 2,
    fuc = 3,
    var = 4,
    enum = 5,
    obj = 6,
    trigger = 7
  }
  self.define.stringTypeId = 1010
  self.define.rankTypeId = 1084
  self.define.ColorTypeId = 1056
  self.define.UrlTypeId = 1073
  self.define.countLimitTips = GetS(13055)
  self.define.countLimitTipsTime = 3
  self.define.handleMode = {
    none = 0,
    normal = 1,
    sort = 2,
    copy = 3,
    move = 4,
    insert = 5
  }
  self.define.refreshType = {
    all = 1,
    group = 2,
    item = 3,
    state = 4
  }
  self.define.m_boldmodle = false
  if param and param.boldmodle then
    self.define.m_boldmodle = param.boldmodle
  end
  self.define.modpacketid = ""
end

function DeveloperEditTriggerCtrl:Start()
  self.model:InitItemConfig()
  self.model:InitItemOrderConfig()
  local owid = self.model:GetCurMapId()
  local sstype = self.model:GetCurType()
  local param = {
    name = "DeveloperEditTriggerVarLib",
    owid = owid
  }
  GetInst("UIManager"):Open("DeveloperEditTriggerVarLib", param)
  GetInst("UIManager"):Close("DeveloperEditTriggerVarLib")
end

function DeveloperEditTriggerCtrl:CanOpenView()
  if GetClientInfo():GetAppId() == 999 and GetClientInfo():isPC() then
    return true
  end
  local wdesc = AccountManager:getCurWorldDesc()
  local mapOwnerUin = wdesc and wdesc.realowneruin or nil
  local uin = AccountManager:getUin()
  if mapOwnerUin and uin and uin == mapOwnerUin then
    return true
  end
  return false
end

function DeveloperEditTriggerCtrl:Refresh()
  if not self:CanOpenView() then
    return
  end
  if not self.model:UpdateFrameType() then
    return
  end
  self.model:InitItemConfig()
  local curtype = self.model:GetCurType()
  self.define.modpacketid = curtype.modpacketid or ""
  local trggername = curtype ~= nil and curtype.name or ""
  self.define.m_boldmodle = not ScriptSupportCtrl:checkLocalMainType(trggername)
  if trggername == "game" or trggername == "coustomui" then
    self.define.m_boldmodle = false
  end
  self.define.trggername = curtype.name
  self.model:SetHandleMode(self.define.handleMode.normal)
  self.view:ShowCoverBtn(false)
  self.model:OrganizeDataList()
  self.model:OrganizeOpenList()
  self.model:InitGroupDataDirtyFlag(true)
  self.view:SetTitleBoxDefaultText()
  self.model:ChangeOpen(1)
  self:RefreshGroup()
  self:RefreshItem()
  self:UpdateDebugBtnState()
  local varName = "DeveloperEditTriggerVarLib"
  local varCtrl = GetInst("UIManager"):GetCtrl(varName)
  if varCtrl ~= nil then
    local owid = self.model:GetCurMapId()
    local param = {
      name = varName,
      owid = owid,
      sstype = {
        modpacketid = curtype and curtype.modpacketid or "",
        name = curtype.name
      }
    }
    varCtrl:ResetParam(param)
  else
    print("SS ERROR! DeveloperEditTriggerCtrl:Refresh, DeveloperEditTriggerVarLib not found!")
  end
  self:setOldModele(self.define.m_boldmodle)
  if self:GetOpenFrom() == UGCENUM.TRIGGER_FROM.TRIGGER then
    standReportEvent("5001", "TRIGGER", "-", "view", {
      cid = tostring(G_GetFromMapid())
    })
  elseif self:GetOpenFrom() == UGCENUM.TRIGGER_FROM.UIEDITOR then
    standReportEvent("3402", "TRIGGER", "-", "view", {
      cid = tostring(G_GetFromMapid())
    })
  end
  threadpool:work(function()
    GetInst("ResourceService"):reqPullUploadedResList()
  end)
end

function DeveloperEditTriggerCtrl:Reset()
  self.model:SetIncomingParam(nil)
end

function DeveloperEditTriggerCtrl:RefreshGroup()
  local allGroupData = self.model:GetGroupDataList()
  local openList = self.model:GetOpenList()
  local allState = self.model:GetStateList()
  local groupIndex, itemIndex = self.model:GetCurEditIndex()
  local itemData = self.model:GetItemData()
  local ItemOrderConfig = self.model:GetItemOrderConfit()
  self.view:UpdateGroup(allGroupData, openList, groupIndex, itemIndex, itemData, allState, ItemOrderConfig)
  if openList then
    for i = 1, #openList do
      if openList[i] and openList[i].isOpen then
        self.model:SetGroupDataDirtyByIndex(i, false)
      end
    end
  end
end

function DeveloperEditTriggerCtrl:UpdateGroupChildByIndex(groupIndex, itemIndex)
  if not groupIndex or not itemIndex then
    return
  end
  local groupDataList = self.model:GetGroupDataList()
  local stateList = self.model:GetStateList()
  local curGroupIndex, curItemIndex = self.model:GetCurEditIndex()
  local itemData = self.model:GetItemData()
  local ItemOrderConfig = self.model:GetItemOrderConfit()
  self.view:UpdateGroupChildByIndex(groupIndex, itemIndex, groupDataList, curGroupIndex, curItemIndex, itemData, stateList, ItemOrderConfig)
  self.model:SetGroupDataDirtyByIndex(groupIndex, false)
end

function DeveloperEditTriggerCtrl:RefreshItem(noRefreshList)
  local allGroupData = self.model:GetGroupDataList()
  local groupIndex, itemIndex = self.model:GetCurEditIndex()
  local openList = self.model:GetOpenList()
  local allState = self.model:GetStateList()
  local ItemOrderConfig = self.model:GetItemOrderConfit()
  local itemParams = self.model:getItemParams(groupIndex, itemIndex, true)
  if groupIndex and itemIndex then
    local itemData = self.model:GetItemData()
    self.view:UpdateItem(groupIndex, openList, itemIndex, itemData, allState, ItemOrderConfig, itemParams, noRefreshList)
  else
    self.view:UpdateItem()
  end
end

function DeveloperEditTriggerCtrl:UpdateItemChildByIndex(itemInnerIndex, itemInnerChildIndex, bNeedShowOkBtn)
  if not itemInnerIndex or not itemInnerChildIndex then
    return
  end
  local groupIndex, itemIndex = self.model:GetCurEditIndex()
  if not groupIndex or not itemIndex then
    return
  end
  local stateList = self.model:GetStateList()
  local itemData = self.model:GetItemData()
  local ItemOrderConfig = self.model:GetItemOrderConfit()
  local itemParams = self.model:getItemParams(groupIndex, itemIndex, true)
  self.view:UpdateItemChildByIndex(groupIndex, itemIndex, itemData, stateList, ItemOrderConfig, itemParams, itemInnerIndex, itemInnerChildIndex, bNeedShowOkBtn)
end

function DeveloperEditTriggerCtrl:RefreshView(ctype)
  local openList = self.model:GetOpenList()
  local stateList = self.model:GetStateList()
  local groupsData = self.model:GetGroupDataList()
  local itemsData = self.model:GetItemData()
  local groupIndex, itemIndex = self.model:GetCurEditIndex()
  
  local function LocalRefreshItem()
    local ItemOrderConfig = self.model:GetItemOrderConfit()
    local itemParams = self.model:getItemParams(groupIndex, itemIndex, true)
    self.view:UpdateItem(groupIndex, openList, itemIndex, itemsData, stateList, ItemOrderConfig, itemParams)
    self.view:UpdateViewState(groupsData, openList, stateList, groupIndex, itemIndex, itemParams)
  end
  
  local function LocalRefreshGroup()
    local ItemOrderConfig = self.model:GetItemOrderConfit()
    self.view:UpdateGroup(groupsData, openList, groupIndex, itemIndex, itemsData, stateList, ItemOrderConfig)
    self.model:SetGroupDataDirtyByIndex(groupIndex, false)
  end
  
  local function LocalRefreshState()
    local itemParams = self.model:getItemParams(groupIndex, itemIndex, true)
    self.view:UpdateViewState(groupsData, openList, stateList, groupIndex, itemIndex, itemParams)
  end
  
  if ctype == self.define.refreshType.state then
    if not groupIndex or not itemIndex then
      LocalRefreshGroup()
    else
      LocalRefreshState()
    end
  elseif ctype == self.define.refreshType.item then
    LocalRefreshItem()
  elseif ctype == self.define.refreshType.group then
    LocalRefreshGroup()
  elseif ctype == self.define.refreshType.all then
    LocalRefreshGroup()
    LocalRefreshItem()
  end
end

function DeveloperEditTriggerCtrl:GroupBtnClicked()
  local handleMode, handleParam = self.model:GetHandleMode()
  
  local function copyOrMove()
    if not handleParam.itemInnerIndex then
      local allGroupData = self.model:GetGroupDataList()
      local srcGroupIndex = handleParam.groupIndex
      local srcItemIndex = handleParam.itemIndex
      local srcItemData = allGroupData[srcGroupIndex][srcItemIndex]
      local dstGroupIndex = this:GetClientID()
      local dstItemIndex = #allGroupData[dstGroupIndex] + 1
      self:AddItemByCopyOrMove(dstGroupIndex, dstItemIndex, srcItemData, handleMode)
      if handleMode == self.define.handleMode.copy then
        self:ExitItemCopyMode()
      elseif handleMode == self.define.handleMode.move then
        local param = {groupIndex = srcGroupIndex, itemIndex = srcItemIndex}
        self:DeleteItemByMove(param)
        self:ExitItemMoveMode()
      end
      self:RefreshGroup()
    end
  end
  
  if handleMode == self.define.handleMode.normal then
    local index = this:GetClientID()
    self.model:ChangeOpen(index)
    self:RefreshGroup()
  elseif handleMode == self.define.handleMode.copy or handleMode == self.define.handleMode.move then
    copyOrMove()
  end
end

function DeveloperEditTriggerCtrl:GroupFucBtnClicked()
  local param = {
    groupIndex = this:GetParentFrame():GetClientID(),
    editCtrl = self,
    localtrgger = self.define.m_boldmodle
  }
  SceneEditorUIInterface:OpenUI("FunctionSet", "miniui/miniworld/DeveloperFunctionSet", "FunctionSetAutoGen", param)
end

function DeveloperEditTriggerCtrl:DeleteGroup(param)
  self.model:DeleteGroup(param.groupIndex)
  local groupIndex, itemIndex = self.model:GetCurEditIndex()
  if groupIndex ~= nil then
    if groupIndex == param.groupIndex then
      self.model:SetCurEditIndex(nil, nil)
    elseif groupIndex > param.groupIndex then
      self.model:SetCurEditIndex(groupIndex - 1, itemIndex)
    end
  end
  self:RefreshGroup()
  self:RefreshItem()
end

function DeveloperEditTriggerCtrl:GetGroupName(param)
  local groupIndex = param.groupIndex
  if groupIndex then
    local allGroupData = self.model:GetGroupDataList()
    local groupData = allGroupData[groupIndex]
    return groupData.groupname
  end
end

function DeveloperEditTriggerCtrl:RenameGroup(name, param)
  local groupIndex = param.groupIndex
  self.model:RenameGroup(name, groupIndex)
  self:RefreshGroup()
end

function DeveloperEditTriggerCtrl:GroupChildBtnClicked()
  local handleMode, handleParam = self.model:GetHandleMode()
  
  local function copyOrMove()
    if handleParam.itemInnerIndex then
      local allGroupData = self.model:GetGroupDataList()
      local srcGroupIndex = handleParam.groupIndex
      local srcItemIndex = handleParam.itemIndex
      local srcItemInnerIndex = handleParam.itemInnerIndex
      local srcItemInnerChildIndex = handleParam.itemInnerChildIndex
      local srcItemData = allGroupData[srcGroupIndex][srcItemIndex]
      local srcItemInnerData
      if srcItemInnerIndex == self.define.itemType.event then
        srcItemInnerData = srcItemData.event
      elseif srcItemInnerIndex == self.define.itemType.condition then
        srcItemInnerData = srcItemData.condition
      elseif srcItemInnerIndex == self.define.itemType.action then
        srcItemInnerData = srcItemData.action
      end
      local srcItemInnerChildData = srcItemInnerData[srcItemInnerChildIndex]
      local dstGroupIndex = this:GetParentFrame():GetParentFrame():GetClientID()
      local dstItemIndex = this:GetClientID() + 1
      local dstItemData = allGroupData[dstGroupIndex][dstItemIndex]
      local dstItemInnerData
      if srcItemInnerIndex == self.define.itemType.event then
        dstItemInnerData = dstItemData.event
      elseif srcItemInnerIndex == self.define.itemType.condition then
        dstItemInnerData = dstItemData.condition
      elseif srcItemInnerIndex == self.define.itemType.action then
        dstItemInnerData = dstItemData.action
      end
      self:AddItemDataByCopy(dstGroupIndex, dstItemIndex, srcItemInnerIndex, dstItemData, dstItemInnerData, srcItemInnerChildData)
      if handleMode == self.define.handleMode.copy then
        self:ExitOptionCopyMode()
      else
        self:DeleteOptionByMove(srcGroupIndex, srcItemIndex, srcItemInnerIndex, srcItemInnerChildIndex, srcItemData)
        self:ExitOptionMoveMode()
      end
      self:RefreshGroup()
    end
  end
  
  local allGroupData = self.model:GetGroupDataList()
  local groupIndex = this:GetParentFrame():GetParentFrame():GetClientID()
  local itemIndex = this:GetClientID() + 1
  local groupData = allGroupData[groupIndex]
  local addItemIndex = groupData and #groupData
  addItemIndex = addItemIndex + 1
  if handleMode == self.define.handleMode.normal then
    if itemIndex == addItemIndex then
      local itemCount = #groupData
      if #groupData < self.define.groupBtnDefine.childCount - 1 then
        self.model:AddItem(groupIndex, itemCount + 1)
        self.model:SetCurEditIndex(groupIndex, itemCount + 1)
        self.model:ChangeOpen(groupIndex, itemCount + 1, self.define.itemConfig.event, true)
        self.model:ChangeOpen(groupIndex, itemCount + 1, self.define.itemConfig.condition, true)
        self.model:ChangeOpen(groupIndex, itemCount + 1, self.define.itemConfig.action, true)
        self:RefreshGroup()
        self:RefreshItem()
        self.view:scrollGroupToBottom(groupIndex)
      else
        ShowGameTips(self.define.countLimitTips, self.define.countLimitTipsTime)
      end
      if not self.define.trggername or self.define.trggername == "game" then
        standReportEvent("2001", "MINI_MINEMAP_GAME_1", "", "develop_trigger_creat")
      else
        standReportEvent("2001", "MINI_MINEMAP_GAME_1", "", "develop_topotrigger_creat")
      end
    else
      self.model:SetCurEditIndex(groupIndex, itemIndex)
      self.model:ChangeOpen(groupIndex, itemIndex, self.define.itemConfig.event, true)
      self.model:ChangeOpen(groupIndex, itemIndex, self.define.itemConfig.condition, true)
      self.model:ChangeOpen(groupIndex, itemIndex, self.define.itemConfig.action, true)
      self:UpdateCheckState()
      self:RefreshItem()
    end
  elseif handleMode == self.define.handleMode.copy or handleMode == self.define.handleMode.move then
    if itemIndex == addItemIndex then
      return
    end
    copyOrMove()
  end
end

function DeveloperEditTriggerCtrl:AddItemByCopyOrMove(groupIndex, itemIndex, itemData, handleMode)
  local allGroupData = self.model:GetGroupDataList()
  local groupData = allGroupData[groupIndex]
  if #groupData < self.define.groupBtnDefine.childCount - 1 then
    local isAddByMove = handleMode == self.define.handleMode.move and true or false
    self.model:AddItem(groupIndex, itemIndex, itemData, isAddByMove)
    self.model:SetCurEditIndex(groupIndex, itemIndex)
    self.model:ChangeOpen(groupIndex)
    self.model:ChangeOpen(groupIndex, itemIndex, self.define.itemConfig.event, true)
    self.model:ChangeOpen(groupIndex, itemIndex, self.define.itemConfig.condition, true)
    self.model:ChangeOpen(groupIndex, itemIndex, self.define.itemConfig.action, true)
    self:RefreshGroup()
    self:RefreshItem()
  else
    ShowGameTips(self.define.countLimitTips, self.define.countLimitTipsTime)
  end
end

function DeveloperEditTriggerCtrl:GroupChildFucBtnClicked()
  local param = {
    groupIndex = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID(),
    itemIndex = this:GetParentFrame():GetClientID() + 1,
    editCtrl = self
  }
  SceneEditorUIInterface:OpenUI("FunctionSet", "miniui/miniworld/DeveloperFunctionSet", "FunctionSetAutoGen", param)
end

function DeveloperEditTriggerCtrl:GroupChildSwitchBtnClicked()
  local groupIndex = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID()
  local itemIndex = this:GetParentFrame():GetClientID() + 1
  local stateList = self.model:GetStateList()
  local isUse = stateList[groupIndex].param[itemIndex].isUse
  self.model:SetUseState(not isUse, groupIndex, itemIndex)
  self:GroupChildSwitchUpData(not isUse)
  self:UpdateGroupChildByIndex(groupIndex, itemIndex)
  self:RefreshItem(true)
end

function DeveloperEditTriggerCtrl:GroupChildSwitchUpData(isUse)
  local btState = 0
  if isUse then
    btState = 1
  end
  if self:GetOpenFrom() == UGCENUM.TRIGGER_FROM.TRIGGER then
    standReportEvent("5001", "TRIGGER", "TriggerSwitch1", "click", {
      cid = tostring(G_GetFromMapid()),
      button_state = tostring(btState)
    })
  elseif self:GetOpenFrom() == UGCENUM.TRIGGER_FROM.UIEDITOR then
    standReportEvent("3402", "TRIGGER", "TriggerSwitch1", "click", {
      cid = tostring(G_GetFromMapid()),
      button_state = tostring(btState)
    })
  end
end

function DeveloperEditTriggerCtrl:DeleteItem(param, isMove)
  self.model:DeleteItem(param.groupIndex, param.itemIndex, isMove)
  local groupIndex, itemIndex = self.model:GetCurEditIndex()
  if groupIndex ~= nil and itemIndex ~= nil then
    if groupIndex == param.groupIndex and itemIndex == param.itemIndex then
      self.model:SetCurEditIndex(nil, nil)
    elseif groupIndex == param.groupIndex and itemIndex > param.itemIndex then
      self.model:SetCurEditIndex(groupIndex, itemIndex - 1)
    end
  end
  self.model:SetGroupDataDirtyByIndex(groupIndex, true)
  self:RefreshGroup()
  self:RefreshItem()
end

function DeveloperEditTriggerCtrl:DeleteItemByMove(param)
  self:DeleteItem(param, true)
end

function DeveloperEditTriggerCtrl:GetItemName(param)
  local groupIndex = param.groupIndex
  local itemIndex = param.itemIndex
  if groupIndex and itemIndex then
    local allGroupData = self.model:GetGroupDataList()
    local groupData = allGroupData[groupIndex]
    local itemData = groupData[itemIndex]
    return itemData.title
  end
end

function DeveloperEditTriggerCtrl:RenameItem(name, param)
  self.model:RenameItem(name, param.groupIndex, param.itemIndex)
  self:UpdateGroupChildByIndex(param.groupIndex, param.itemIndex)
  self:RefreshItem(true)
end

function DeveloperEditTriggerCtrl:AddGroupBtnClicked()
  local allGroupData = self.model:GetGroupDataList()
  if #allGroupData < self.define.groupBtnDefine.btnCount then
    self.model:AddGroup()
    local allGroupData = self.model:GetGroupDataList()
    local groupIndex = #allGroupData
    local itemIndex = 1
    self.model:AddItem(groupIndex, itemIndex)
    self.model:SetCurEditIndex(groupIndex, itemIndex)
    self.model:ChangeOpen(groupIndex)
    self.model:ChangeOpen(groupIndex, itemIndex, self.define.itemConfig.event, false)
    self.model:ChangeOpen(groupIndex, itemIndex, self.define.itemConfig.condition, false)
    self.model:ChangeOpen(groupIndex, itemIndex, self.define.itemConfig.action, false)
    self:RefreshGroup()
    self:RefreshItem()
  else
    ShowGameTips(self.define.countLimitTips, self.define.countLimitTipsTime)
  end
end

function DeveloperEditTriggerCtrl:TitleBoxFocusLost()
  local titleText = self.view:GetTitleBoxText()
  if CheckFilterString(titleText) then
    self.view:SetTitleBoxText("")
    ShowGameTips(GetS(121), 3)
  else
    self.model:SetItemDetail(titleText)
  end
end

function DeveloperEditTriggerCtrl:TitleBoxTextSet()
  local titleText = self.view:GetTitleBoxText()
  if titleText ~= "" then
    self.view:SetTitleBoxDefaultText("")
  else
    self.view:SetTitleBoxDefaultText()
  end
end

function DeveloperEditTriggerCtrl:ItemBtnClicked()
  local groupIndex, itemIndex = self.model:GetCurEditIndex()
  local optionIndex = this:GetClientID()
  self.model:ChangeOpen(groupIndex, itemIndex, optionIndex)
  self:RefreshItem()
end

function DeveloperEditTriggerCtrl:AddItemChildBtnClicked()
  local type = this:GetParentFrame():GetClientID()
  local itemData = self.model:GetItemData()
  local itemTypeData = self.model:GetItemDataByType(type)
  if #itemTypeData < self.define.itemBtnDefine.childCount then
    local typeConfig = self.model:GetItemConfigByTypeForDisplay(type)
    local param = {}
    param.typeConfig = typeConfig
    param.triggerCtrl = self
    param.type = type
    param.title = self.define.itemBtnDefine.addTitleName[type]
    GetInst("UIManager"):Open("DeveloperEditTriggerItem", param)
  else
    ShowGameTips(self.define.countLimitTips, self.define.countLimitTipsTime)
  end
end

function DeveloperEditTriggerCtrl:GetCurType()
  return self.model:GetCurType()
end

function DeveloperEditTriggerCtrl:AddItemData(optionIndex, optionID)
  self.model:AddItemData(optionIndex, optionID)
  local groupIndex, itemIndex = self.model:GetCurEditIndex()
  self.model:ChangeOpen(groupIndex, itemIndex, optionIndex, true)
  self:RefreshView(self.define.refreshType.item)
end

function DeveloperEditTriggerCtrl:AddItemDataByCopy(groupIndex, itemIndex, optionIndex, itemData, itemTypeData, itemTypeChildData)
  if #itemTypeData < self.define.itemBtnDefine.childCount then
    self.model:AddItemDataByCopy(groupIndex, itemIndex, optionIndex, itemData, itemTypeChildData)
    self.model:ChangeOpen(groupIndex, itemIndex, optionIndex, true)
    self.model:SetCurEditIndex(groupIndex, itemIndex)
    self:RefreshGroup()
    self:RefreshItem()
  else
    ShowGameTips(self.define.countLimitTips, self.define.countLimitTipsTime)
  end
end

function DeveloperEditTriggerCtrl:AddItemDataByInsert(optionIndex, optionID)
  local handleMode, handleParam = self.model:GetHandleMode()
  if handleMode == self.define.handleMode.insert then
    self.model:AddItemData(optionIndex, optionID, handleParam.itemInnerChildIndex)
    self:RefreshGroup()
    self:RefreshItem()
    self:ExitOptionInsertMode()
  end
end

function DeveloperEditTriggerCtrl:ItemChildBtnClicked(itemInnerIndex, itemInnerChildIndex, autoCloseCallback)
  itemInnerIndex = itemInnerIndex or this:GetParentFrame():GetParentFrame():GetClientID()
  itemInnerChildIndex = itemInnerChildIndex or this:GetClientID() + 1
  self.model:SetCurEditInnerIndex(itemInnerIndex, itemInnerChildIndex)
  local itemData = self.model:GetItemData()
  local itemTypeData = self.model:GetItemDataByType(itemInnerIndex)
  local stateList = self.model:GetStateList()
  local groupIndex, itemIndex = self.model:GetCurEditIndex()
  local ok, isUse = pcall(function()
    return stateList[groupIndex].param[itemIndex].param[itemInnerIndex].param[itemInnerChildIndex].isUse
  end)
  if not ok then
    print("SS ERROR! DeveloperEditTriggerCtrl:ItemChildBtnClicked() failed!", groupIndex, itemIndex, itemInnerIndex, itemInnerChildIndex)
    return
  end
  local curtype = self.model:GetCurType()
  local param = {}
  param.title = itemData.title
  param.isUse = isUse
  param.data = itemTypeData[itemInnerChildIndex]
  param.triggerCtrl = self
  param.itemParams = self.model:getItemParams(groupIndex, itemIndex)
  param.sstype = curtype
  param.dataIndex = {
    triggerid = itemData.triggerid,
    itemIndex = itemIndex,
    typeIndex = itemInnerIndex,
    childIndex = itemInnerChildIndex,
    modpacketid = self.define.modpacketid
  }
  param.autoCloseCallback = autoCloseCallback
  GetInst("UIManager"):Open("DeveloperEditTriggerDetail", param)
end

function DeveloperEditTriggerCtrl:ItemChildFucBtnClicked()
  local groupIndex, itemIndex = self.model:GetCurEditIndex()
  local itemInnerIndex = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID()
  local itemInnerChildIndex = this:GetParentFrame():GetClientID() + 1
  local itemId = self.model:GetItemFactor(groupIndex, itemIndex, itemInnerIndex, itemInnerChildIndex)
  local param = {
    groupIndex = groupIndex,
    itemIndex = itemIndex,
    itemInnerIndex = itemInnerIndex,
    itemInnerChildIndex = itemInnerChildIndex,
    editCtrl = self,
    localtrgger = self.define.m_boldmodle,
    itemId = itemId
  }
  SceneEditorUIInterface:OpenUI("FunctionSet", "miniui/miniworld/DeveloperFunctionSet", "FunctionSetAutoGen", param)
end

function DeveloperEditTriggerCtrl:ItemChildTipBtnClicked()
  local groupIndex, itemIndex = self.model:GetCurEditIndex()
  local itemTypeIndex = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID()
  local itemChildIndex = this:GetParentFrame():GetClientID() + 1
  local itemData = self.model:GetItemDataByType(itemTypeIndex)
  local params = {}
  if itemData and itemChildIndex <= #itemData then
    local factor = itemData[itemChildIndex].factor
    local itemDef = ScriptSupportFunc:getTriggerItemDef(factor)
    if itemDef and itemDef.Type == 1 then
      local strParams = itemDef.TriggerEventParams
      local paramFactors = StringSplit(strParams, "|")
      if type(paramFactors) == "table" then
        for idx = 1, #paramFactors do
          local paramId = tonumber(paramFactors[idx])
          local enumDef = ScriptSupportFunc:getTriggerEnumDef(paramId, true)
          if enumDef then
            params[#params + 1] = enumDef.EnumName
          end
        end
      end
    end
  end
  local content = ""
  if #params == 0 then
    content = GetS(58)
  else
    for idx = 1, #params do
      local param = string.format("#B%s#n", params[idx])
      content = content .. param .. ", "
    end
    content = string.gsub(content, "(, )$", "")
  end
  PopParamTips(GetS(13056) .. ": " .. content, #params == 7 and 20 or 24, 2)
end

function DeveloperEditTriggerCtrl:ItemChildSwitchBtnClicked()
  local groupIndex, itemIndex = self.model:GetCurEditIndex()
  local itemInnerIndex = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID()
  local itemInnerChildIndex = this:GetParentFrame():GetClientID() + 1
  local stateList = self.model:GetStateList()
  local isUse = stateList[groupIndex].param[itemIndex].param[itemInnerIndex].param[itemInnerChildIndex].isUse
  local cdata = self.model:SetUseState(not isUse, groupIndex, itemIndex, itemInnerIndex, itemInnerChildIndex)
  if itemInnerIndex == self.define.itemConfig.event then
    self.model:getItemParams(groupIndex, itemIndex)
    self.model:OrganizeItemCompleteState(groupIndex, itemIndex)
  end
  self:UpdateItemChildByIndex(itemInnerIndex, itemInnerChildIndex)
  if cdata then
    local btState = 0
    if not isUse then
      btState = 1
    end
    if self:GetOpenFrom() == UGCENUM.TRIGGER_FROM.TRIGGER then
      standReportEvent("5001", "TRIGGER", "ItemSwitch", "view", {
        cid = tostring(G_GetFromMapid()),
        standby1 = tostring(cdata.factor),
        button_state = tostring(btState)
      })
      standReportEvent("5001", "TRIGGER", "ItemSwitch", "click", {
        cid = tostring(G_GetFromMapid()),
        standby1 = tostring(cdata.factor),
        button_state = tostring(btState)
      })
    elseif self:GetOpenFrom() == UGCENUM.TRIGGER_FROM.UIEDITOR then
      standReportEvent("3402", "TRIGGER", "ItemSwitch", "view", {
        cid = tostring(G_GetFromMapid()),
        standby1 = tostring(cdata.factor),
        button_state = tostring(btState)
      })
      standReportEvent("3402", "TRIGGER", "ItemSwitch", "click", {
        cid = tostring(G_GetFromMapid()),
        standby1 = tostring(cdata.factor),
        button_state = tostring(btState)
      })
    end
  end
end

function DeveloperEditTriggerCtrl:ChildItemOkBtnClicked()
  local ItemOrderConfig = self.model:GetItemOrderConfit()
  self.model:SetOrderConfig(0, ItemOrderConfig.groupIndex, 0, 0, 0)
  self:RefreshItem()
end

function DeveloperEditTriggerCtrl:FrameOkBtnClicked()
  local ItemOrderConfig = self.model:GetItemOrderConfit()
  self.model:SetOrderConfig(0, ItemOrderConfig.groupIndex, 0, 0, 0)
  self:RefreshGroup()
end

function DeveloperEditTriggerCtrl:GroupUpBtnClicked(bIsMoveUp)
  local groupIndex = this:GetParentFrame():GetClientID()
  if self.model:MoveUpDownGroupData(bIsMoveUp, groupIndex) then
    self:RefreshGroup()
    self:RefreshItem()
  end
end

function DeveloperEditTriggerCtrl:GroupItemUpBtnClicked(bIsMoveUp)
  local groupIndex = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID()
  local itemIndex = this:GetParentFrame():GetClientID() + 1
  if groupIndex and itemIndex then
    local curGroupIndex, curItemIndex = self.model:GetCurEditIndex()
    if self.model:MoveUpDownGroupItemData(bIsMoveUp, groupIndex, itemIndex) then
      local newIndex = bIsMoveUp and itemIndex - 1 or itemIndex + 1
      self:UpdateGroupChildByIndex(groupIndex, itemIndex)
      self:UpdateGroupChildByIndex(groupIndex, newIndex)
      if curGroupIndex and curItemIndex then
        self:UpdateGroupChildByIndex(curGroupIndex, curItemIndex)
      end
      self:RefreshItem()
      self.view.sortOKBtn:Show()
    end
  end
end

function DeveloperEditTriggerCtrl:GroupItemChildUpBtnClicked(bIsMoveUp)
  local groupIndex, itemIndex = self.model:GetCurEditIndex()
  local itemInnerIndex = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID()
  local itemInnerChildIndex = this:GetParentFrame():GetClientID() + 1
  if groupIndex and itemIndex and self.model:MoveUpDownItemData(bIsMoveUp, itemInnerIndex, itemInnerChildIndex) then
    local newIndex = bIsMoveUp and itemInnerChildIndex - 1 or itemInnerChildIndex + 1
    self:UpdateItemChildByIndex(itemInnerIndex, itemInnerChildIndex, true)
    self.model:SetCurEditInnerIndex(itemInnerIndex, itemInnerChildIndex)
    self:UpdateItemChildByIndex(itemInnerIndex, newIndex, true)
  end
end

function DeveloperEditTriggerCtrl:ItemChildShowUpDownBtn(fucTypeDefine, fucType, param)
  print("ItemChildShowUpDownBtn: fucType = ", fucType)
  print(param)
  print(fucTypeDefine)
  if param and fucTypeDefine then
    if next(fucTypeDefine) then
      self.model:SetOrderConfig_FucTypeDef(fucTypeDefine)
    end
    self.model:SetOrderConfig(fucType, param.groupIndex, param.itemIndex, param.itemInnerIndex, param.itemInnerChildIndex)
    if fucTypeDefine.group == fucType then
      self:CloseAllGroup()
      self:RefreshGroup()
    elseif fucTypeDefine.item == fucType then
      self:UpdateGroupChildByIndex(param.groupIndex, param.itemIndex)
    else
      self:UpdateItemChildByIndex(param.itemInnerIndex, param.itemInnerChildIndex, true)
    end
  end
end

function DeveloperEditTriggerCtrl:GetCurEditInnerIndex()
  return self.model:GetCurEditIndex()
end

function DeveloperEditTriggerCtrl:ChangeOptionUseState(curIsUse)
  local groupIndex, itemIndex = self.model:GetCurEditIndex()
  local itemInnerIndex, itemInnerChildIndex = self.model:GetCurEditInnerIndex()
  if not itemInnerIndex or not itemInnerChildIndex then
    return
  end
  local stateList = self.model:GetStateList()
  local ok, isUse = pcall(function()
    return stateList[groupIndex].param[itemIndex].param[itemInnerIndex].param[itemInnerChildIndex].isUse
  end)
  if not ok then
    print("SS ERROR! DeveloperEditTriggerCtrl:ChangeOptionUseState failed!", groupIndex, itemIndex, itemInnerIndex, itemInnerChildIndex)
    return
  end
  if curIsUse ~= nil then
    self.model:SetUseState(curIsUse, groupIndex, itemIndex, itemInnerIndex, itemInnerChildIndex)
  else
    self.model:SetUseState(not isUse, groupIndex, itemIndex, itemInnerIndex, itemInnerChildIndex)
  end
  self:RefreshView(self.define.refreshType.state)
end

function DeveloperEditTriggerCtrl:DeleteOption(param)
  self.model:DeleteItemData(param.itemInnerIndex, param.itemInnerChildIndex)
  self:RefreshView(self.define.refreshType.item)
end

function DeveloperEditTriggerCtrl:DeleteOptionByMove(groupIndex, itemIndex, itemInnerIndex, itemInnerChildIndex, itemData)
  self.model:DeleteItemDataByMove(groupIndex, itemIndex, itemInnerIndex, itemInnerChildIndex, itemData)
  self:RefreshGroup()
  self:RefreshItem()
end

function DeveloperEditTriggerCtrl:ItemEditDetailCallback()
  self.model:OrganizeDataList()
  self:RefreshItem()
end

function DeveloperEditTriggerCtrl:SwitchBtnClicked()
  local groupIndex, itemIndex = self.model:GetCurEditIndex()
  local stateList = self.model:GetStateList()
  local isUse = stateList[groupIndex].param[itemIndex].isUse
  self.model:SetUseState(not isUse, groupIndex, itemIndex)
  self:GroupChildSwitchUpData(not isUse)
  self:UpdateGroupChildByIndex(groupIndex, itemIndex)
  self:RefreshItem(true)
end

function DeveloperEditTriggerCtrl:VarLibBtnClicked()
  local owid = self.model:GetCurMapId()
  local sstype = self.model:GetCurType()
  local param = {
    name = "DeveloperEditTriggerVarLib",
    owid = owid,
    sstype = {
      modpacketid = sstype and sstype.modpacketid or "",
      name = sstype.name
    }
  }
  GetInst("UIManager"):Open("DeveloperEditTriggerVarLib", param)
end

function DeveloperEditTriggerCtrl:EnterItemCopyMode(param)
  self:CloseAllGroup()
  self:RefreshGroup()
  self.view:ShowYellowTagTagForGroup(true, param.groupIndex)
  self.view:ShowExitHandleModeBtn(true)
  self.view:ShowCoverBtn(true)
  self.model:SetHandleMode(self.define.handleMode.copy, param)
end

function DeveloperEditTriggerCtrl:ExitItemCopyMode()
  local handleMode, handleParam = self.model:GetHandleMode()
  self.view:ShowYellowTagTagForGroup(false, handleParam.groupIndex)
  self.view:ShowExitHandleModeBtn(false)
  self.view:ShowCoverBtn(false)
  self.model:SetHandleMode(self.define.handleMode.normal)
end

function DeveloperEditTriggerCtrl:EnterItemMoveMode(param)
  self:EnterItemCopyMode(param)
  self.model:SetHandleMode(self.define.handleMode.move, param)
end

function DeveloperEditTriggerCtrl:ExitItemMoveMode()
  self:ExitItemCopyMode()
end

function DeveloperEditTriggerCtrl:EnterOptionCopyMode(param)
  self:OpenAllGroup()
  self:RefreshGroup()
  self.view:ShowYellowTagTagForItem(true, param.groupIndex, param.itemIndex)
  self.view:ShowExitHandleModeBtn(true)
  self.view:ShowCoverBtn(true)
  self.model:SetHandleMode(self.define.handleMode.copy, param)
end

function DeveloperEditTriggerCtrl:ExitOptionCopyMode()
  local handleMode, handleParam = self.model:GetHandleMode()
  self.view:ShowYellowTagTagForItem(false, handleParam.groupIndex, handleParam.itemIndex)
  self.view:ShowExitHandleModeBtn(false)
  self.view:ShowCoverBtn(false)
  self.model:SetHandleMode(self.define.handleMode.normal)
end

function DeveloperEditTriggerCtrl:EnterOptionMoveMode(param)
  self:EnterOptionCopyMode(param)
  self.model:SetHandleMode(self.define.handleMode.move, param)
end

function DeveloperEditTriggerCtrl:ExitOptionMoveMode()
  self:ExitOptionCopyMode()
end

function DeveloperEditTriggerCtrl:ClickGroupCopyBtn(param)
  MessageBox(5, GetS(13068), function(str)
    if str == "left" then
      self:CopyTriggerGroup(param)
    end
  end)
end

function DeveloperEditTriggerCtrl:CopyTriggerGroup(param)
  if param and param.groupIndex then
    local srcGroupIndex = param.groupIndex
    local allGroupData = self.model:GetGroupDataList()
    local srcGroupData = allGroupData[srcGroupIndex]
    if srcGroupData then
      if #allGroupData >= self.define.groupBtnDefine.btnCount then
        ShowGameTips(self.define.countLimitTips, self.define.countLimitTipsTime)
        return
      end
      self.model:InsertNewGroup(srcGroupIndex + 1, srcGroupData.groupname)
      allGroupData = self.model:GetGroupDataList()
      local dstGroupIndex = srcGroupIndex + 1
      local dstItemIndex = #allGroupData[dstGroupIndex]
      for k, srcItemData in ipairs(srcGroupData) do
        dstItemIndex = dstItemIndex + 1
        self.model:AddItem(dstGroupIndex, dstItemIndex, srcItemData, false)
      end
      self:RefreshGroup()
    end
  end
end

function DeveloperEditTriggerCtrl:EnterOptionInsertMode(param)
  local type = param.itemInnerIndex
  local itemData = self.model:GetItemData()
  local itemTypeData = self.model:GetItemDataByType(type)
  if #itemTypeData < self.define.itemBtnDefine.childCount then
    self.model:SetHandleMode(self.define.handleMode.insert, param)
    local typeConfig = self.model:GetItemConfigByTypeForDisplay(type)
    local param = {}
    param.typeConfig = typeConfig
    param.triggerCtrl = self
    param.type = type
    param.title = self.define.itemBtnDefine.addTitleName[type]
    param.isInsert = true
    GetInst("UIManager"):Open("DeveloperEditTriggerItem", param)
  else
    ShowGameTips(self.define.countLimitTips, self.define.countLimitTipsTime)
  end
end

function DeveloperEditTriggerCtrl:ExitOptionInsertMode()
  self.model:SetHandleMode(self.define.handleMode.normal)
end

function DeveloperEditTriggerCtrl:ExitHandleModeBtnClicked()
  local handleMode, handleParam = self.model:GetHandleMode()
  if handleMode == self.define.handleMode.copy or handleMode == self.define.handleMode.move then
    if not handleParam.itemInnerIndex then
      self:ExitItemCopyMode()
    else
      self:ExitOptionCopyMode()
    end
  end
end

function DeveloperEditTriggerCtrl:OpenAllGroup()
  local allGroupData = self.model:GetGroupDataList()
  for i = 1, #allGroupData do
    self.model:ChangeOpen(i, nil, nil, true)
  end
end

function DeveloperEditTriggerCtrl:CloseAllGroup()
  local allGroupData = self.model:GetGroupDataList()
  for i = 1, #allGroupData do
    self.model:ChangeOpen(i, nil, nil, false)
  end
end

function DeveloperEditTriggerCtrl:DebugBtnClick()
  local state = self.model:GetDebugSwitchState()
  if state then
    self.model:SetDebugSwitchState(false)
  else
    self.model:SetDebugSwitchState(true)
  end
  self:UpdateDebugBtnState()
end

function DeveloperEditTriggerCtrl:UpdateDebugBtnState()
  local state = self.model:GetDebugSwitchState()
  self.view:UpdateDebugBtnState(state)
end

function DeveloperEditTriggerCtrl:DebugInfoBtnClick()
  local owid = self.model:GetCurMapId()
  local param = {}
  param.owid = owid
  GetInst("UIManager"):Open("DeveloperRuntimeInfo", param)
end

function DeveloperEditTriggerCtrl:GetGroupDataList()
  return self.model:GetGroupDataList()
end

function DeveloperEditTriggerCtrl:OnShow()
  if loadDeveloperInfo then
    loadDeveloperInfo()
  end
end

function DeveloperEditTriggerCtrl:setOldModele(boldmodle)
  local allGroupData = self.model:GetGroupDataList()
  self.view:updateOldModleView(allGroupData)
end

function DeveloperEditTriggerCtrl:UpdateCheckState()
  local count = self.define.groupBtnDefine.btnCount
  local groupDataList = self.model:GetGroupDataList()
  local groupIndex, itemIndex = self.model:GetCurEditIndex()
  for i = 1, count do
    if i <= #groupDataList then
      local btnObj = self.view:GetChild("Btn" .. i, self.view.groupSlidingFrame)
      local groupData = groupDataList[i]
      local list = self.view:GetChild("List", btnObj)
      for idx = 1, #groupData do
        local childItem = list:cellAtIndex(idx - 1)
        if childItem then
          local checked = self.view:GetChild("Checked", childItem)
          if i == groupIndex and idx == itemIndex then
            checked:Show()
          else
            checked:Hide()
          end
        end
      end
    end
  end
end

function DeveloperEditTriggerCtrl:RemarkSetBtnClicked()
  local itemData = self.model:GetItemData()
  if itemData.desc and itemData.desc ~= "" then
    self.view:SetTitleBoxText(itemData.desc)
  else
    self.view:SetTitleBoxText("")
  end
  self.view:ShowRemarkReSet()
end

function DeveloperEditTriggerCtrl:GetOpenFrom()
  return self.model:GetCurType().name
end

function DeveloperEditTriggerCtrl:RemarkSetPanelClose()
  local itemData = self.model:GetItemData()
  local isMark = 1
  if itemData.desc and itemData.desc ~= "" then
    self.view:SetIsRemark(true)
    isMark = 2
  else
    self.view:SetIsRemark(false)
  end
  if self:GetOpenFrom() == UGCENUM.TRIGGER_FROM.TRIGGER then
    standReportEvent("5001", "TRIGGER", "Instruction", "click", {
      cid = tostring(G_GetFromMapid()),
      standby1 = tostring(isMark)
    })
  elseif self:GetOpenFrom() == UGCENUM.TRIGGER_FROM.UIEDITOR then
    standReportEvent("3402", "TRIGGER", "Instruction", "click", {
      cid = tostring(G_GetFromMapid()),
      standby1 = tostring(isMark)
    })
  end
  self.view:CloseRemarkReSet()
end

function DeveloperEditTriggerCtrl:GetRemarkIsShown()
  if self.view then
    return self.view:GetRemarkIsShown()
  end
  return false
end

function DeveloperEditTriggerCtrl:AddCustomUIBtnTrigger(btnid)
  for groupIndex = 1, self.define.groupBtnDefine.btnCount do
    local allGroupData = self.model:GetGroupDataList()
    local itemCount = #allGroupData[groupIndex]
    if itemCount < self.define.groupBtnDefine.childCount - 1 then
      self.model:AddItem(groupIndex, itemCount + 1)
      self.model:SetCurEditIndex(groupIndex, itemCount + 1)
      self.model:ChangeOpen(groupIndex, itemCount + 1, self.define.itemConfig.event, true)
      self.model:ChangeOpen(groupIndex, itemCount + 1, self.define.itemConfig.condition, true)
      self.model:ChangeOpen(groupIndex, itemCount + 1, self.define.itemConfig.action, true)
      self:RefreshGroup()
      self:RefreshItem()
      self:AddItemData(1, 1120006)
      local uiid = self.model:GetCurUiid()
      self:ItemChildBtnClicked(1, 1, function(triggerDetailCtrl)
        local libraryParam1 = {factor = 14, param = btnid}
        triggerDetailCtrl:AutoAddLibraryOption(1, libraryParam1)
      end)
      return
    end
  end
end

function DeveloperEditTriggerCtrl:AddCustomUIPageTrigger()
  for groupIndex = 1, self.define.groupBtnDefine.btnCount do
    local allGroupData = self.model:GetGroupDataList()
    local itemCount = #allGroupData[groupIndex]
    if itemCount < self.define.groupBtnDefine.childCount - 1 then
      self.model:AddItem(groupIndex, itemCount + 1)
      self.model:SetCurEditIndex(groupIndex, itemCount + 1)
      self.model:ChangeOpen(groupIndex, itemCount + 1, self.define.itemConfig.event, true)
      self.model:ChangeOpen(groupIndex, itemCount + 1, self.define.itemConfig.condition, true)
      self.model:ChangeOpen(groupIndex, itemCount + 1, self.define.itemConfig.action, true)
      self:RefreshGroup()
      self:RefreshItem()
      self:AddItemData(1, 1020007)
      self:AddItemData(3, 3190009)
      self:ItemChildBtnClicked(3, 1, function(triggerDetailCtrl)
        triggerDetailCtrl:AutoAddEnumOption(1, 250001)
        triggerDetailCtrl:AutoAddEnumOption(2, 520001)
      end)
      return
    end
  end
end

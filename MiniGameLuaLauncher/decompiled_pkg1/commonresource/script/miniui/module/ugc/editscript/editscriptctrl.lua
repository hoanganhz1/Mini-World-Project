local EditScriptCtrl = ClassEx("EditScriptCtrl", ClassList.UIBaseCtrl)

function EditScriptCtrl:Create(param)
  return ClassList.EditScriptCtrl.new(param)
end

function EditScriptCtrl:Init(param)
  local str = GetS(13204)
  self.define.groupBtnDefine = {
    btnName = {
      str .. "1",
      str .. "2",
      str .. "3",
      str .. "4",
      str .. "5",
      str .. "6",
      str .. "7",
      str .. "8",
      str .. "9",
      str .. "10"
    },
    btnColor = {
      {
        121,
        89,
        58
      },
      {
        236,
        204,
        142
      }
    },
    btnNamePrefix = GetS(13204)
  }
  self.define.itemBtnDefine = {
    count = 20,
    defaultName = GetS(13205)
  }
  self.define.typeGame = {name = "game", scripttype = 1}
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
  self.define.m_boldmodle = false
  if param and param.boldmodle then
    self.define.m_boldmodle = param.boldmodle
  end
end

function EditScriptCtrl:Start()
  self.model:InitItemOrderConfig()
end

function EditScriptCtrl:RegisterUIEvents()
  local miniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  if miniUIEventDispatcher then
    miniUIEventDispatcher:addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseBtnClicked()
    end)
    GetInst("MiniUIComponents"):setCallback(self.view.groupList, "GList.itemRenderer", function(comp, idx, obj)
      self:UpdateGroupItem(idx, obj)
    end)
    miniUIEventDispatcher:addEventListener(self.view.groupList, UIEventType_ClickItem, function(obj, context)
      local index = self.view.groupList:getSelectedIndex()
      self:GroupBtnClicked(index)
    end)
    GetInst("MiniUIComponents"):setCallback(self.view.itemList, "GList.itemRenderer", function(comp, idx, obj)
      self:UpdateItem(idx, obj)
    end)
    miniUIEventDispatcher:addEventListener(self.view.itemList, UIEventType_ClickItem, function(obj, context)
      local index = self.view.itemList:getSelectedIndex()
      self:ItemBtnClicked(index)
    end)
    miniUIEventDispatcher:addEventListener(self.view.sortOKBtn, UIEventType_Click, function(obj, context)
      self:SortOkBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.exitHandleModeBtn, UIEventType_Click, function(obj, context)
      self:ExitHandleModeBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.addGroupBtn, UIEventType_Click, function(obj, context)
      self:AddGroupBtnClicked()
    end)
  end
end

function EditScriptCtrl:Refresh()
  if not self:CanOpenView() then
    return
  end
  if not self.model:UpdateFrameType() then
    return
  end
  local curtype = self.model:GetCurType()
  local trggername = curtype ~= nil and curtype.name or ""
  self.define.m_boldmodle = not ScriptSupportCtrl:checkLocalMainType(trggername)
  if trggername == "game" or trggername == "coustomui" then
    self.define.m_boldmodle = false
  end
  self.define.trggername = curtype.name
  self.model:SetHandleMode(self.define.handleMode.normal)
  self.view:ShowCoverBtn(false)
  self.model:OrganizeDataList()
  self:RefreshGroup(true)
  self.view:ShowExitHandleModeBtn(false)
end

function EditScriptCtrl:Reset()
end

function EditScriptCtrl:OnRemove()
end

function EditScriptCtrl:FGUIHandleEvent(eventName)
end

function EditScriptCtrl:CanOpenView()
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

function EditScriptCtrl:CloseBtnClicked()
  GetInst("MiniUIManager"):CloseUI("EditScriptAutoGen")
end

function EditScriptCtrl:GroupBtnClicked(index)
  index = index + 1
  self.model:SetSelectGroupIndex(index)
  local handleMode, handleParam = self.model:GetHandleMode()
  if handleMode == self.define.handleMode.normal then
    self:SelectGroup()
  elseif handleMode == self.define.handleMode.copy or handleMode == self.define.handleMode.move then
    self:CopyOrMove(index)
  end
end

function EditScriptCtrl:CopyOrMove(dstGroupIndex)
  local handleMode, handleParam = self.model:GetHandleMode()
  if not handleParam.itemInnerIndex then
    local allGroupData = self.model:GetGroupDataList()
    local srcGroupIndex = handleParam.groupIndex
    local srcItemIndex = handleParam.itemIndex
    local srcItemData = allGroupData[srcGroupIndex][srcItemIndex]
    local dstItemIndex = #allGroupData[dstGroupIndex] + 1
    self:AddItemByCopyOrMove(dstGroupIndex, dstItemIndex, srcItemData, handleMode)
    if handleMode == self.define.handleMode.copy then
      self:ExitItemCopyMode()
    elseif handleMode == self.define.handleMode.move then
      local param = {groupIndex = srcGroupIndex, itemIndex = srcItemIndex}
      self.model:DeleteItem(srcGroupIndex, param.itemIndex)
      self:ExitItemCopyMode()
    end
    self:RefreshGroup()
  end
end

function EditScriptCtrl:DeleteItem(param)
  self.model:DeleteItem(param.groupIndex, param.itemIndex)
  self:RefreshItem()
end

function EditScriptCtrl:AddItemByCopyOrMove(groupIndex, itemIndex, itemData, handleMode)
  local allGroupData = self.model:GetGroupDataList()
  local groupData = allGroupData[groupIndex]
  local isAddByMove = handleMode == self.define.handleMode.move and true or false
  if #groupData < self.define.itemBtnDefine.count then
    self.model:AddItem(groupIndex, itemIndex, itemData, isAddByMove)
  else
    ShowGameTips(self.define.countLimitTips, self.define.countLimitTipsTime)
  end
end

function EditScriptCtrl:DeleteGroup(param)
  self.model:DeleteGroup(param.groupIndex)
  local groupIndex = self.model:GetSelectGroupIndex()
  if groupIndex == param.groupIndex then
    self.model:SetSelectGroupIndex(1)
    self:RefreshGroup(true)
  elseif groupIndex > param.groupIndex then
    self.model:SetSelectGroupIndex(groupIndex - 1)
    self:RefreshGroup()
  else
    self:RefreshGroup()
  end
end

function EditScriptCtrl:GetGroupName(param)
  local groupIndex = param.groupIndex
  if groupIndex then
    local allGroupData = self.model:GetGroupDataList()
    local groupData = allGroupData[groupIndex]
    return groupData.groupname
  end
end

function EditScriptCtrl:RenameGroup(name, param)
  local groupIndex = param.groupIndex
  self.model:RenameGroup(name, groupIndex)
  self.view:UpdateGroupName(name, groupIndex)
end

function EditScriptCtrl:GroupFucBtnClicked(idx)
  local param = {
    groupIndex = idx,
    editCtrl = self,
    ScriptEdit = true
  }
  SceneEditorUIInterface:OpenUI("FunctionSet", "miniui/miniworld/DeveloperFunctionSet", "FunctionSetAutoGen", param)
end

function EditScriptCtrl:ItemBtnClicked(itemIndex)
  itemIndex = itemIndex + 1
  local groupIndex = self.model:GetSelectGroupIndex()
  local groupData = self.model:GetSelectGroupData(groupIndex)
  local itemCount = #groupData
  if itemIndex <= itemCount then
    self:EditItem(itemIndex)
  else
    self:AddItem()
    if not self.define.trggername or self.define.trggername == "game" then
      standReportEvent("2001", "MINI_MINEMAP_GAME_1", "", "develop_script_creat")
    else
      standReportEvent("2001", "MINI_MINEMAP_GAME_1", "", "develop_toposcript_creat")
    end
  end
end

function EditScriptCtrl:AddItem()
  local curGroupIndex = self.model:GetSelectGroupIndex()
  local groupData = self.model:GetSelectGroupData(curGroupIndex)
  if #groupData < self.define.itemBtnDefine.count then
    self.model:AddItemData()
    self:RefreshItem()
    groupData = self.model:GetSelectGroupData(curGroupIndex)
    local param = {}
    param.scriptCtrl = self
    param.groupIndex = curGroupIndex
    param.itemIndex = #groupData
    param.curType = self.model:GetCurType()
    param.clearCoustomMod = false
    GetInst("MiniUIManager"):OpenUI("developerScriptEditor", "miniui/miniworld/ugc_developerScriptEdtior", "DeveloperScriptEditorAutoGen", param)
    if UIDisplayStatisticsForShowStartNew then
      local cid = tostring(G_GetFromMapid() or ScriptSupportCtrl:getCurOwid())
      UIDisplayStatisticsForShowStartNew("DeveloperEditScriptItem", {owid = cid})
    end
  else
    ShowGameTips(self.define.countLimitTips, self.define.countLimitTipsTime)
  end
end

function EditScriptCtrl:ItemFucBtnClicked(itemIndex)
  local param = {
    groupIndex = self.model:GetSelectGroupIndex(),
    itemIndex = itemIndex,
    editCtrl = self
  }
  SceneEditorUIInterface:OpenUI("FunctionSet", "miniui/miniworld/DeveloperFunctionSet", "FunctionSetAutoGen", param)
end

function EditScriptCtrl:GetItemName(param)
  local groupIndex = param.groupIndex
  local itemIndex = param.itemIndex
  if groupIndex and itemIndex then
    local allGroupData = self.model:GetGroupDataList()
    local groupData = allGroupData[groupIndex]
    local itemData = groupData[itemIndex]
    return itemData.title
  end
end

function EditScriptCtrl:RenameItem(name, param)
  self.model:RenameItem(name, param.groupIndex, param.itemIndex)
  self.view:UpdateItemName(name, param.itemIndex)
end

function EditScriptCtrl:EditItem(itemIndex)
  local curGroupIndex = self.model:GetSelectGroupIndex()
  local param = {}
  param.scriptCtrl = self
  param.groupIndex = curGroupIndex
  param.itemIndex = itemIndex
  param.curType = self.model:GetCurType()
  param.clearCoustomMod = self.model:GetClearCoustomMod()
  GetInst("MiniUIManager"):OpenUI("developerScriptEditor", "miniui/miniworld/ugc_developerScriptEdtior", "DeveloperScriptEditorAutoGen", param)
  if UIDisplayStatisticsForShowStartNew then
    local cid = tostring(G_GetFromMapid() or ScriptSupportCtrl:getCurOwid())
    UIDisplayStatisticsForShowStartNew("DeveloperEditScriptItem", {owid = cid})
  end
end

function EditScriptCtrl:AddGroupBtnClicked()
  local allGroupData = self.model:GetGroupDataList()
  if #allGroupData < #self.define.groupBtnDefine.btnName then
    self.model:AddGroup()
    allGroupData = self.model:GetGroupDataList()
    local groupIndex = #allGroupData
    self.model:SetSelectGroupIndex(groupIndex)
    self:RefreshGroup()
  else
    ShowGameTips(self.define.countLimitTips, self.define.countLimitTipsTime)
  end
end

function EditScriptCtrl:GroupUpBtnClicked(groupIndex, bIsMoveUp)
  if self.model:MoveUpDownGroupData(bIsMoveUp, groupIndex) then
    self:RefreshGroup()
  end
end

function EditScriptCtrl:ItemUpBtnClicked(itemIndex, bIsMoveUp)
  local groupIndex = self.model:GetSelectGroupIndex()
  if groupIndex and itemIndex and self.model:MoveUpDownItemData(bIsMoveUp, itemIndex) then
    self:RefreshItem()
  end
end

function EditScriptCtrl:ItemSwitchBtnClicked(itemIndex, switch)
  local groupIndex = self.model:GetSelectGroupIndex()
  local stateList = self.model:GetStateList()
  local isUse = stateList[groupIndex].param[itemIndex].isUse
  isUse = not isUse
  self.model:SetUseState(isUse, groupIndex, itemIndex)
  local select = switch:getController("select")
  if isUse then
    select:setSelectedIndex(1)
  else
    select:setSelectedIndex(0)
  end
end

function EditScriptCtrl:SortOkBtnClicked()
  local ItemOrderConfig = self.model:GetItemOrderConfit()
  self.model:SetOrderConfig(0, ItemOrderConfig.groupIndex, 0, 0, 0)
  self:RefreshGroup()
end

function EditScriptCtrl:ItemChildShowUpDownBtn(fucTypeDefine, fucType, param)
  if param then
    if fucTypeDefine and next(fucTypeDefine) then
      self.model:SetOrderConfig_FucTypeDef(fucTypeDefine)
    end
    self.model:SetOrderConfig(fucType, param.groupIndex, param.itemIndex)
    if fucType == 1 then
      self:RefreshGroup()
    else
      self:RefreshItem()
    end
  end
end

function EditScriptCtrl:EnterItemCopyMode(param)
  self.view:ShowExitHandleModeBtn(true)
  self.view:ShowCoverBtn(true)
  self.model:SetHandleMode(self.define.handleMode.copy, param)
  self:RefreshGroup()
end

function EditScriptCtrl:EnterItemMoveMode(param)
  self.view:ShowExitHandleModeBtn(true)
  self.view:ShowCoverBtn(true)
  self.model:SetHandleMode(self.define.handleMode.move, param)
  self:RefreshGroup()
end

function EditScriptCtrl:ExitHandleModeBtnClicked()
  local handleMode, handleParam = self.model:GetHandleMode()
  if (handleMode == self.define.handleMode.copy or handleMode == self.define.handleMode.move) and not handleParam.itemInnerIndex then
    self:ExitItemCopyMode()
  end
end

function EditScriptCtrl:ExitItemCopyMode()
  self.view:ShowExitHandleModeBtn(false)
  self.view:ShowCoverBtn(false)
  self.model:SetHandleMode(self.define.handleMode.normal)
  self:RefreshGroup()
end

function EditScriptCtrl:RefreshGroup(isInit)
  local allGroupData = self.model:GetGroupDataList()
  local num = allGroupData and #allGroupData or 0
  if isInit and 0 < num then
    self.model:SetSelectGroupIndex(1)
  end
  self.view:setEmpty(0 >= self.model:GetSelectGroupIndex())
  self.view.groupList:setNumItems(num)
  if 0 < num then
    self.view.groupList:setSelectedIndex(self.model:GetSelectGroupIndex() - 1)
  end
  self:RefreshItem()
end

function EditScriptCtrl:SelectGroup()
  local allGroupData = self.model:GetGroupDataList()
  local num = allGroupData and #allGroupData or 0
  self.view:setEmpty(0 >= self.model:GetSelectGroupIndex())
  self:RefreshItem()
end

function EditScriptCtrl:UpdateGroupItem(idx, obj)
  idx = idx + 1
  local allGroupData = self.model:GetGroupDataList()
  local ItemOrderConfig = self.model:GetItemOrderConfit()
  local handleMode = self.model:GetHandleMode()
  local selectedIdx = self.model:GetSelectGroupIndex()
  self.view:UpdateGroupItem(obj, idx, allGroupData, ItemOrderConfig, handleMode, selectedIdx, self)
end

function EditScriptCtrl:RefreshItem()
  local groupIdx = self.model:GetSelectGroupIndex()
  local itemList = self.model:GetSelectGroupData(groupIdx)
  local num = itemList and #itemList or 0
  if self.define.m_boldmodle == false then
    num = num + 1
  end
  self.view.itemList:setNumItems(num)
  local ItemOrderConfig = self.model:GetItemOrderConfit()
  self.view:UpdateSortBtn(ItemOrderConfig)
end

function EditScriptCtrl:UpdateItem(idx, obj)
  idx = idx + 1
  local stateList = self.model:GetStateList()
  local groupIdx = self.model:GetSelectGroupIndex()
  local groupData = self.model:GetSelectGroupData(groupIdx)
  if idx > #groupData then
    self.view:UpdateItem(obj, idx, groupData)
    return
  end
  local isUse = stateList[groupIdx].param[idx].isUse
  local ItemOrderConfig = self.model:GetItemOrderConfit()
  self.view:UpdateItem(obj, idx, groupData, isUse, ItemOrderConfig, self)
end

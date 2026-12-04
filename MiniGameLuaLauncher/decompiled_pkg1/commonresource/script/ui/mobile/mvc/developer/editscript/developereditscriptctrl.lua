local DeveloperEditScriptCtrl = Class("DeveloperEditScriptCtrl", ClassList.UIBaseCtrl)

function DeveloperEditScriptCtrl:Create(param)
  return ClassList.DeveloperEditScriptCtrl.new(param)
end

function DeveloperEditScriptCtrl:Init(param)
  self.define.groupBtnDefine = {
    startY = 5,
    offsetY = 3,
    height = 62,
    btnName = {
      GetS(13204) .. "1",
      GetS(13204) .. "2",
      GetS(13204) .. "3",
      GetS(13204) .. "4",
      GetS(13204) .. "5",
      GetS(13204) .. "6",
      GetS(13204) .. "7",
      GetS(13204) .. "8",
      GetS(13204) .. "9",
      GetS(13204) .. "10"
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
    btnNamePrefix = GetS(13204),
    planeBaseWidth = 271,
    planeBaseHeight = 475
  }
  self.define.itemBtnDefine = {
    offsetY = 0,
    height = 58,
    count = 20,
    defaultName = GetS(13205),
    planeBaseWidth = 800,
    planeBaseHeight = 536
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

function DeveloperEditScriptCtrl:Start()
  self.model:InitItemOrderConfig()
end

function DeveloperEditScriptCtrl:CanOpenView()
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

function DeveloperEditScriptCtrl:Refresh()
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
  local allGroupData = self.model:GetGroupDataList()
  self.view:UpdateGroup(allGroupData)
  self.model:SetSelectGroupIndex(0)
  local stateList = self.model:GetStateList()
  self.view:UpdateItem(self.model:GetSelectGroupData(0), stateList, 0)
  self:setOldModele()
end

function DeveloperEditScriptCtrl:Reset()
  self.model:SetIncomingParam(nil)
end

function DeveloperEditScriptCtrl:SelectGroup(groupIndex)
  local allGroupData = self.model:GetGroupDataList()
  local curGroupIndex = self.model:GetSelectGroupIndex()
  if groupIndex ~= curGroupIndex then
    self.model:SetSelectGroupIndex(groupIndex)
    self.view:UpdateGroup(allGroupData, groupIndex)
    local stateList = self.model:GetStateList()
    self.view:UpdateItem(self.model:GetSelectGroupData(groupIndex), stateList, groupIndex)
  end
end

function DeveloperEditScriptCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function DeveloperEditScriptCtrl:SaveBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function DeveloperEditScriptCtrl:GroupBtnClicked()
  local handleMode, handleParam = self.model:GetHandleMode()
  if handleMode == self.define.handleMode.normal then
    local groupIndex = this:GetClientID()
    self:SelectGroup(groupIndex)
  elseif handleMode == self.define.handleMode.copy or handleMode == self.define.handleMode.move then
    self:CopyOrMove()
  end
end

function DeveloperEditScriptCtrl:CopyOrMove()
  local handleMode, handleParam = self.model:GetHandleMode()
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

function DeveloperEditScriptCtrl:AddItemByCopyOrMove(groupIndex, itemIndex, itemData, handleMode)
  local allGroupData = self.model:GetGroupDataList()
  local groupData = allGroupData[groupIndex]
  local isAddByMove = handleMode == self.define.handleMode.move and true or false
  if #groupData < self.define.itemBtnDefine.count then
    self.model:AddItem(groupIndex, itemIndex, itemData, isAddByMove)
    self:RefreshGroup()
    self:RefreshItem()
  else
    ShowGameTips(self.define.countLimitTips, self.define.countLimitTipsTime)
  end
end

function DeveloperEditScriptCtrl:DeleteItemByMove(param)
  self:DeleteItem(param)
end

function DeveloperEditScriptCtrl:DeleteGroup(param)
  self.model:DeleteGroup(param.groupIndex)
  local groupIndex = self.model:GetSelectGroupIndex()
  if groupIndex == param.groupIndex then
    self.model:SetSelectGroupIndex(nil)
  elseif groupIndex > param.groupIndex then
    self.model:SetSelectGroupIndex(groupIndex - 1)
  end
  local allGroupData = self.model:GetGroupDataList()
  groupIndex = self.model:GetSelectGroupIndex()
  self.view:UpdateGroup(allGroupData, groupIndex)
  local stateList = self.model:GetStateList()
  self.view:UpdateItem(self.model:GetSelectGroupData(groupIndex), stateList, groupIndex)
end

function DeveloperEditScriptCtrl:GetGroupName(param)
  local groupIndex = param.groupIndex
  if groupIndex then
    local allGroupData = self.model:GetGroupDataList()
    local groupData = allGroupData[groupIndex]
    return groupData.groupname
  end
end

function DeveloperEditScriptCtrl:RenameGroup(name, param)
  local groupIndex = param.groupIndex
  self.model:RenameGroup(name, groupIndex)
  local allGroupData = self.model:GetGroupDataList()
  self.view:UpdateGroup(allGroupData, groupIndex)
end

function DeveloperEditScriptCtrl:GroupFucBtnClicked()
  local param = {
    groupIndex = this:GetParentFrame():GetClientID(),
    editCtrl = self,
    ScriptEdit = true
  }
  SceneEditorUIInterface:OpenUI("FunctionSet", "miniui/miniworld/DeveloperFunctionSet", "FunctionSetAutoGen", param)
end

function DeveloperEditScriptCtrl:ItemBtnClicked()
  local itemIndex = this:GetClientID()
  local groupIndex = self.model:GetSelectGroupIndex()
  local groupData = self.model:GetSelectGroupData(groupIndex)
  local itemCount = #groupData
  local itemMaxCount = self.define.itemBtnDefine.count
  if itemIndex < itemMaxCount + 1 then
    self:EditItem(itemIndex)
  elseif itemIndex == itemMaxCount + 1 then
    self:AddItem()
    if not self.define.trggername or self.define.trggername == "game" then
      standReportEvent("2001", "MINI_MINEMAP_GAME_1", "", "develop_script_creat")
    else
      standReportEvent("2001", "MINI_MINEMAP_GAME_1", "", "develop_toposcript_creat")
    end
  end
end

function DeveloperEditScriptCtrl:AddItem()
  local curGroupIndex = self.model:GetSelectGroupIndex()
  local groupData = self.model:GetSelectGroupData(curGroupIndex)
  local cid = tostring(G_GetFromMapid() or ScriptSupportCtrl:getCurOwid())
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
    GetInst("UIManager"):Open("DeveloperEditScriptItem", param)
    if UIDisplayStatisticsForShowStartNew then
      UIDisplayStatisticsForShowStartNew("DeveloperEditScriptItem", {owid = cid})
    end
  else
    ShowGameTips(self.define.countLimitTips, self.define.countLimitTipsTime)
  end
end

function DeveloperEditScriptCtrl:ItemFucBtnClicked()
  local param = {
    groupIndex = self.model:GetSelectGroupIndex(),
    itemIndex = this:GetParentFrame():GetClientID(),
    editCtrl = self
  }
  SceneEditorUIInterface:OpenUI("FunctionSet", "miniui/miniworld/DeveloperFunctionSet", "FunctionSetAutoGen", param)
end

function DeveloperEditScriptCtrl:DeleteItem(param)
  self.model:DeleteItem(param.itemIndex)
  local curGroupIndex = param.groupIndex
  local stateList = self.model:GetStateList()
  self.view:UpdateItem(self.model:GetSelectGroupData(curGroupIndex), stateList, curGroupIndex)
end

function DeveloperEditScriptCtrl:GetItemName(param)
  local groupIndex = param.groupIndex
  local itemIndex = param.itemIndex
  if groupIndex and itemIndex then
    local allGroupData = self.model:GetGroupDataList()
    local groupData = allGroupData[groupIndex]
    local itemData = groupData[itemIndex]
    return itemData.title
  end
end

function DeveloperEditScriptCtrl:RenameItem(name, param)
  self.model:RenameItem(name, param.groupIndex, param.itemIndex)
  local allGroupData = self.model:GetGroupDataList()
  local curGroupIndex = param.groupIndex
  self.view:UpdateGroup(allGroupData, curGroupIndex)
  local stateList = self.model:GetStateList()
  self.view:UpdateItem(self.model:GetSelectGroupData(curGroupIndex), stateList, curGroupIndex)
end

function DeveloperEditScriptCtrl:EditItem(itemIndex)
  local curGroupIndex = self.model:GetSelectGroupIndex()
  local groupData = self.model:GetSelectGroupData(curGroupIndex)
  local itemData = groupData[index]
  local cid = tostring(G_GetFromMapid() or ScriptSupportCtrl:getCurOwid())
  local param = {}
  param.scriptCtrl = self
  param.groupIndex = curGroupIndex
  param.itemIndex = itemIndex
  param.curType = self.model:GetCurType()
  param.clearCoustomMod = self.model:GetClearCoustomMod()
  GetInst("UIManager"):Open("DeveloperEditScriptItem", param)
  if UIDisplayStatisticsForShowStartNew then
    UIDisplayStatisticsForShowStartNew("DeveloperEditScriptItem", {owid = cid})
  end
end

function DeveloperEditScriptCtrl:AddGroupBtnClicked()
  local allGroupData = self.model:GetGroupDataList()
  if #allGroupData < #self.define.groupBtnDefine.btnName then
    self.model:AddGroup()
    allGroupData = self.model:GetGroupDataList()
    local groupIndex = #allGroupData
    self:SelectGroup(groupIndex)
  else
    ShowGameTips(self.define.countLimitTips, self.define.countLimitTipsTime)
  end
end

function DeveloperEditScriptCtrl:GroupItemUpBtnClicked(bIsMoveUp)
  local groupIndex = this:GetParentFrame():GetClientID()
  if self.model:MoveUpDownGroupData(bIsMoveUp, groupIndex) then
    self:RefreshGroup()
  end
end

function DeveloperEditScriptCtrl:GroupItemChildUpBtnClicked(bIsMoveUp)
  local groupIndex = self.model:GetSelectGroupIndex()
  local itemIndex = this:GetParentFrame():GetClientID()
  if groupIndex and itemIndex and self.model:MoveUpDownItemData(bIsMoveUp, itemIndex) then
    self:RefreshItem()
  end
end

function DeveloperEditScriptCtrl:ItemSwitchBtnClicked()
  local itemIndex = this:GetParentFrame():GetClientID()
  local groupIndex = self.model:GetSelectGroupIndex()
  local stateList = self.model:GetStateList()
  local isUse = stateList[groupIndex].param[itemIndex].isUse
  self.model:SetUseState(not isUse, groupIndex, itemIndex)
  local allGroupData = self.model:GetGroupDataList()
  local curGroupIndex = groupIndex
  self.view:UpdateGroup(allGroupData, curGroupIndex)
  self.view:UpdateItem(self.model:GetSelectGroupData(curGroupIndex), stateList, curGroupIndex)
end

function DeveloperEditScriptCtrl:RefreshGroup()
  local allGroupData = self.model:GetGroupDataList()
  local groupIndex = self.model:GetSelectGroupIndex()
  local ItemOrderConfig = self.model:GetItemOrderConfit()
  self.view:UpdateGroup(allGroupData, groupIndex, ItemOrderConfig)
end

function DeveloperEditScriptCtrl:RefreshItem()
  local allGroupData = self.model:GetGroupDataList()
  local groupIndex = self.model:GetSelectGroupIndex()
  local allState = self.model:GetStateList()
  local ItemOrderConfig = self.model:GetItemOrderConfit()
  if groupIndex then
    self.view:UpdateItem(self.model:GetSelectGroupData(groupIndex), allState, groupIndex, ItemOrderConfig)
  else
    self.view:UpdateItem()
  end
end

function DeveloperEditScriptCtrl:ChildItemOkBtnClicked()
  local ItemOrderConfig = self.model:GetItemOrderConfit()
  self.model:SetOrderConfig(0, ItemOrderConfig.groupIndex, 0, 0, 0)
  self:RefreshGroup()
  self:RefreshItem()
end

function DeveloperEditScriptCtrl:ItemChildShowUpDownBtn(fucTypeDefine, fucType, param)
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

function DeveloperEditScriptCtrl:EnterItemCopyMode(param)
  local allGroupData = self.model:GetGroupDataList()
  self:RefreshGroup()
  self.view:ShowYellowTagTagForGroup(true, param.groupIndex, #allGroupData)
  self.view:ShowExitHandleModeBtn(true)
  self.view:ShowCoverBtn(true)
  self.model:SetHandleMode(self.define.handleMode.copy, param)
end

function DeveloperEditScriptCtrl:EnterOptionCopyMode(param)
end

function DeveloperEditScriptCtrl:ClickGroupCopyBtn(param)
end

function DeveloperEditScriptCtrl:EnterItemMoveMode(param)
  self:EnterItemCopyMode(param)
  self.model:SetHandleMode(self.define.handleMode.move, param)
end

function DeveloperEditScriptCtrl:EnterOptionMoveMode(param)
end

function DeveloperEditScriptCtrl:ExitHandleModeBtnClicked()
  local handleMode, handleParam = self.model:GetHandleMode()
  if handleMode == self.define.handleMode.copy or handleMode == self.define.handleMode.move then
    if not handleParam.itemInnerIndex then
      self:ExitItemCopyMode()
    else
      self:ExitOptionCopyMode()
    end
  end
end

function DeveloperEditScriptCtrl:ExitItemCopyMode()
  local allGroupData = self.model:GetGroupDataList()
  local handleMode, handleParam = self.model:GetHandleMode()
  self.view:ShowYellowTagTagForGroup(false, handleParam.groupIndex, #allGroupData)
  self.view:ShowExitHandleModeBtn(false)
  self.view:ShowCoverBtn(false)
  self.model:SetHandleMode(self.define.handleMode.normal)
end

function DeveloperEditScriptCtrl:ExitItemMoveMode()
  self:ExitItemCopyMode()
end

function DeveloperEditScriptCtrl:setOldModele()
  local allGroupData = self.model:GetGroupDataList()
  self.view:updateOldModleView(allGroupData)
end

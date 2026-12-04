local AIEditorEntranceCtrl = Class("AIEditorEntranceCtrl", ClassList.UIBaseCtrl)

function AIEditorEntranceCtrl:Create(param)
  return ClassList.AIEditorEntranceCtrl.new(param)
end

function AIEditorEntranceCtrl:Init(param)
  self.super:Init(param)
  self.define.MORE_OPTTYPE = {AVAILABLELIST = 1, BINDED = 2}
end

function AIEditorEntranceCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function AIEditorEntranceCtrl:Refresh()
  self.super:Refresh()
  self.model:ObtainBindedBTData()
  self:RefreshBindState()
  self:GetAvailableBTTree()
end

function AIEditorEntranceCtrl:Reset()
  self.super:Reset()
end

function AIEditorEntranceCtrl:Remove()
  self.super:Reset()
end

function AIEditorEntranceCtrl:FGUIHandleEvent(eventName)
end

function AIEditorEntranceCtrl:RefreshBindState()
  local bindedBtData = self.model:GetBindedBTData()
  if type(bindedBtData) == "table" and type(bindedBtData.uuid) == "string" then
    self:BTBindedStateSwitch(true)
    if GetIWorldConfig():getGameData("game_env") == 1 then
      self.view:SetBindedTitle(bindedBtData.Name .. "   " .. bindedBtData.uuid)
    else
      self.view:SetBindedTitle(bindedBtData.Name)
    end
  else
    self:BTBindedStateSwitch(false)
  end
end

function AIEditorEntranceCtrl:BTBindedStateSwitch(binded)
  if type(binded) ~= "boolean" then
    return
  end
  if not self.view.root then
    return
  end
  local bindStateControl = self.view.root:getController("bindSwitch")
  if not bindStateControl then
    return
  end
  local selectedIndex = 0
  if binded then
    selectedIndex = 1
  end
  bindStateControl:setSelectedIndex(selectedIndex)
end

function AIEditorEntranceCtrl:AvailableListVisible(visible)
  if type(visible) ~= "boolean" then
    return
  end
  if not self.view.root then
    return
  end
  local availableControl = self.view.root:getController("showAvailableListFrame")
  if not availableControl then
    return
  end
  local selectedIndex = 0
  if visible then
    selectedIndex = 1
  end
  availableControl:setSelectedIndex(selectedIndex)
end

function AIEditorEntranceCtrl:RenameFrameVisible(visible, renameItemIndex)
  if type(visible) ~= "boolean" then
    return
  end
  if not self.view.root then
    return
  end
  local renameControl = self.view.root:getController("showRenameFrame")
  if not renameControl then
    return
  end
  local selectedIndex = 0
  if visible then
    selectedIndex = 1
  end
  renameControl:setSelectedIndex(selectedIndex)
  if visible == false then
    return
  end
  local originalName = ""
  local OptType = self.model:GetMoreOptType()
  if OptType == self.define.MORE_OPTTYPE.AVAILABLELIST then
    local btList = self.model:GetAvailableBTList()
    if type(btList) ~= "table" then
      return
    end
    if renameItemIndex < 1 or renameItemIndex > #btList then
      return
    end
    local btTree = btList[renameItemIndex]
    originalName = btTree.Name
  elseif OptType == self.define.MORE_OPTTYPE.BINDED then
    local bindedBtData = self.model:GetBindedBTData()
    if type(bindedBtData) ~= "table" then
      return
    end
    if type(bindedBtData.Name) ~= "string" then
      return
    end
    originalName = bindedBtData.Name
  end
  self.view.widgets.renameEdit:setText(originalName)
  if type(renameItemIndex) == "number" and self.view.widgets.renameFrame then
    self.view.widgets.renameFrame:setCustomData(renameItemIndex)
  end
end

function AIEditorEntranceCtrl:DeleteConfirmFrameVisible(visible, deleteItemIndex)
  if type(visible) ~= "boolean" then
    return
  end
  if not self.view.root then
    return
  end
  local deleteConfirmControl = self.view.root:getController("showDeleteConfirmFrame")
  if not deleteConfirmControl then
    return
  end
  local selectedIndex = 0
  if visible then
    selectedIndex = 1
  end
  deleteConfirmControl:setSelectedIndex(selectedIndex)
  if visible == false then
    return
  end
  if type(deleteItemIndex) ~= "number" then
    return
  end
  if not self.view.widgets.btDeleteConfirmFrame then
    return
  end
  local btDataList = self.model:GetAvailableBTList()
  if type(btDataList) ~= "table" or #btDataList == 0 then
    return
  end
  if deleteItemIndex < 1 or deleteItemIndex > #btDataList then
    return
  end
  local btTree = btDataList[deleteItemIndex]
  if type(btTree.uuid) ~= "string" then
    return
  end
  local AILibDBManager = GetInst("AILibDBManager")
  if not AILibDBManager or type(AILibDBManager.CanDeleteProjectDirect) ~= "function" then
    return
  end
  local actorID = self.model:GetGameActorID()
  if not actorID then
    return
  end
  local ret = AILibDBManager:CanDeleteProjectDirect(btTree.uuid, actorID)
  if ret then
    self.view:ModifyConfirmTipContent(GetS(9400016))
  else
    self.view:ModifyConfirmTipContent(GetS(9400009))
  end
  self.view.widgets.btDeleteConfirmFrame:setCustomData(deleteItemIndex)
end

function AIEditorEntranceCtrl:MoreOptFrameVisible(visible)
  if type(visible) ~= "boolean" then
    return
  end
  if not self.view.root then
    return
  end
  local moreOptControl = self.view.root:getController("showMoreOptFrame")
  if not moreOptControl then
    return
  end
  local selectedIndex = 0
  if visible then
    selectedIndex = 1
  end
  moreOptControl:setSelectedIndex(selectedIndex)
end

function AIEditorEntranceCtrl:RefreshAvailableBTList()
  local btList = self.model:GetAvailableBTList()
  if type(btList) ~= "table" then
    return
  end
  self.view.widgets.availableBTList:setNumItems(#btList)
end

function AIEditorEntranceCtrl:RefreshMoreOptList(alignObj)
  local moreOptCfg
  local OptType = self.model:GetMoreOptType()
  if OptType == self.define.MORE_OPTTYPE.AVAILABLELIST then
    moreOptCfg = self.model:GetAvailableListMoreOptCfg()
  elseif OptType == self.define.MORE_OPTTYPE.BINDED then
    moreOptCfg = self.model:GetBindedMoreOptCfg()
  end
  if type(moreOptCfg) ~= "table" then
    return
  end
  self.view.widgets.moreOptList:setNumItems(#moreOptCfg)
  if not (alignObj and self.view.widgets.moreOptFrameRoot) or not self.view.widgets.moreOptList then
    return
  end
  local listHeight = self.view.widgets.moreOptList:getHeight()
  local globalPos = alignObj:localToGlobal({x = 0, y = 0})
  local nodePos = self.view.widgets.moreOptFrameRoot:globalToLocal(globalPos)
  nodePos.y = nodePos.y + alignObj:getHeight()
  local yLimit = self.view.widgets.moreOptFrameRoot:getHeight()
  local nodeMaxY = nodePos.y + listHeight
  if yLimit < nodeMaxY then
    nodePos.y = nodePos.y - listHeight
  end
  self.view.widgets.moreOptList:setPosition(nodePos.x, nodePos.y)
end

function AIEditorEntranceCtrl:GetAvailableBTTree()
  local AIEditorUIHelper = GetInst("AIEditorUIHelper")
  if not AIEditorUIHelper or type(AIEditorUIHelper.GetCurLib) ~= "function" then
    return
  end
  local curLib = AIEditorUIHelper:GetCurLib()
  if not curLib then
    return
  end
  local AIProjectManager = GetInst("AIProjectManager")
  if not AIProjectManager or type(AIProjectManager.GetLib) ~= "function" then
    return
  end
  local treeList = AIProjectManager:GetLib(curLib)
  if type(treeList) == "table" and #treeList ~= 0 then
    self.model:SetAvailableBTList(treeList)
  else
    self.model:ClearAvailableBTList()
  end
  local availableControl = self.view.root:getController("showAvailableListFrame")
  if not availableControl then
    return
  end
  if availableControl:getSelectedIndex() == 1 then
    self:RefreshAvailableBTList()
  end
end

function AIEditorEntranceCtrl:AvailableListItemRenderer(comp, idx, obj)
  if tolua.type(obj) ~= "miniui.GButton" then
    return
  end
  local btList = self.model:GetAvailableBTList()
  if type(btList) ~= "table" then
    return
  end
  if idx < 1 or idx > #btList then
    return
  end
  local btTree = btList[idx]
  if type(btTree.Name) ~= "string" then
    return
  end
  local titleCom = obj:getChild("title")
  if titleCom then
    titleCom:setText(btTree.Name)
  end
  local moreBtn = obj:getChild("more_btn")
  if tolua.type(moreBtn) ~= "miniui.GButton" then
    return
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(moreBtn, UIEventType_Click, function(obj, context)
    if self.AvailableListMoreOptClick then
      self:AvailableListMoreOptClick(obj, context, idx)
    end
  end)
end

function AIEditorEntranceCtrl:MoreOptListRenderer(comp, idx, obj)
  if tolua.type(obj) ~= "miniui.GButton" then
    return
  end
  local moreOptCfg
  local OptType = self.model:GetMoreOptType()
  if OptType == 1 then
    moreOptCfg = self.model:GetAvailableListMoreOptCfg()
  elseif OptType == 2 then
    moreOptCfg = self.model:GetBindedMoreOptCfg()
  end
  if type(moreOptCfg) ~= "table" then
    return
  end
  local moreOpt = moreOptCfg[idx]
  if idx < 1 or idx > #moreOptCfg then
    return
  end
  if type(moreOpt.name) ~= "string" then
    return
  end
  local title = obj:getChild("title")
  if title then
    title:setText(moreOpt.name)
  end
end

function AIEditorEntranceCtrl:RenameEditLostFocus(obj, context)
  local btNewName = self.view.widgets.renameEdit:getText()
end

function AIEditorEntranceCtrl:HideMoreOptFrameClick()
  self:MoreOptFrameVisible(false)
end

function AIEditorEntranceCtrl:BindBtnClick()
  self:AvailableListVisible(true)
  self:RefreshAvailableBTList()
end

function AIEditorEntranceCtrl:BindedBtnRightClick()
  local gameEnv = GetIWorldConfig():getGameData("game_env")
  if gameEnv ~= 1 then
    return
  end
  if GetClientInfo():isAndroid() or GetClientInfo():isApple() then
    return
  end
  local bindedBtData = self.model:GetBindedBTData()
  if not bindedBtData or type(bindedBtData.uuid) ~= "string" then
    return
  end
  GetClientInfo():clickCopy(bindedBtData.uuid)
end

function AIEditorEntranceCtrl:BindedBtnClick()
  local AIEditorInterface = GetInst("AIEditorInterface")
  if not AIEditorInterface then
    return
  end
  local bindedBtData = self.model:GetBindedBTData()
  if not bindedBtData or type(bindedBtData.uuid) ~= "string" then
    return
  end
  AIEditorInterface:EnterWorldAiTree({
    uuid = bindedBtData.uuid
  })
end

function AIEditorEntranceCtrl:AvailableListItemClick(obj, context)
  if tolua.type(obj) ~= "miniui.GList" then
    return
  end
  local index = self.view:GetGlistSelectedIndex(context, self.view.widgets.availableBTList)
  if index < 0 then
    return
  end
  local btList = self.model:GetAvailableBTList()
  if type(btList) ~= "table" or #btList == 0 then
    return
  end
  if index < 1 or index > #btList then
    return
  end
  local btTreeData = btList[index]
  if type(btTreeData.uuid) ~= "string" then
    return
  end
  local modFilePath = self.model:GetGameModFilePath()
  if not modFilePath then
    return
  end
  local AILibDBManager = GetInst("AILibDBManager")
  if not AILibDBManager or type(AILibDBManager.BindActor) ~= "function" or type(AILibDBManager.UnBindActor) ~= "function" then
    return
  end
  local gameActorID = self.model:GetGameActorID()
  if not gameActorID then
    return
  end
  local bindedBTData = self.model:GetBindedBTData()
  if bindedBTData and type(bindedBTData.uuid) == "string" then
    AILibDBManager:UnBindActor(bindedBTData.uuid, gameActorID, true)
  end
  local ret = AILibDBManager:BindActor(btTreeData.uuid, gameActorID, modFilePath)
  if not ret then
    return
  end
  self.model:SetBindedBTData(btTreeData)
  self:AvailableListVisible(false)
  self:RefreshBindState()
end

function AIEditorEntranceCtrl:MoreOptListItemClick(obj, context)
  if tolua.type(obj) ~= "miniui.GList" then
    return
  end
  local moreOptCfg
  local OptType = self.model:GetMoreOptType()
  if OptType == self.define.MORE_OPTTYPE.AVAILABLELIST then
    moreOptCfg = self.model:GetAvailableListMoreOptCfg()
  elseif OptType == self.define.MORE_OPTTYPE.BINDED then
    moreOptCfg = self.model:GetBindedMoreOptCfg()
  end
  if type(moreOptCfg) ~= "table" then
    return
  end
  local index = self.view:GetGlistSelectedIndex(context, self.view.widgets.moreOptList)
  if index < 0 then
    return
  end
  local moreOpt = moreOptCfg[index]
  if moreOpt.name == GetS(9400004) then
    self:MoreOptRenameItemClick(obj, context)
  elseif moreOpt.name == GetS(9400005) then
    self:MoreOptCopyItemClick(obj, context)
  elseif moreOpt.name == GetS(9400006) then
    self:MoreOptDeleteItemClick(obj, context)
  elseif moreOpt.name == GetS(9400012) then
    self:MoreOptReplaceItemClick(obj, context)
  elseif moreOpt.name == GetS(9400013) then
    self:MoreOptUnbindItemClick(obj, context)
  end
end

function AIEditorEntranceCtrl:AvailableListMoreOptClick(obj, context, idx)
  self.model:SetMoreOptType(self.define.MORE_OPTTYPE.AVAILABLELIST)
  self:MoreOptFrameVisible(true)
  self:RefreshMoreOptList(obj)
  self.view.widgets.moreOptList:setCustomData(idx)
  context:stopPropagation()
end

function AIEditorEntranceCtrl:BindedBTMoreOperateClick(obj, context)
  self.model:SetMoreOptType(self.define.MORE_OPTTYPE.BINDED)
  self:MoreOptFrameVisible(true)
  self:RefreshMoreOptList(obj)
  context:stopPropagation()
end

function AIEditorEntranceCtrl:CreateNewBTBtnClick(obj, context)
  local AIEditorUIHelper = GetInst("AIEditorUIHelper")
  if not AIEditorUIHelper or type(AIEditorUIHelper.CreateAndChooseProject) ~= "function" then
    return
  end
  local btTreeData = AIEditorUIHelper:CreateAndChooseProject()
  if type(btTreeData) ~= "table" or type(btTreeData.uuid) ~= "string" then
    return
  end
  local AILibDBManager = GetInst("AILibDBManager")
  if not AILibDBManager or type(AILibDBManager.BindActor) ~= "function" or type(AILibDBManager.UnBindActor) ~= "function" then
    return
  end
  local gameActorID = self.model:GetGameActorID()
  if not gameActorID then
    return
  end
  local modFilePath = self.model:GetGameModFilePath()
  if not modFilePath then
    return
  end
  local bindedBTData = self.model:GetBindedBTData()
  if bindedBTData and type(bindedBTData.uuid) == "string" then
    AILibDBManager:UnBindActor(bindedBTData.uuid, gameActorID, true)
  end
  local ret = AILibDBManager:BindActor(btTreeData.uuid, gameActorID, modFilePath)
  if not ret then
    return
  end
  self.model:SetBindedBTData(btTreeData)
  self:AvailableListVisible(false)
  self:RefreshBindState()
end

function AIEditorEntranceCtrl:AvailableListCloseBtnClick(obj, context)
  self:AvailableListVisible(false)
end

function AIEditorEntranceCtrl:ConfirmOKBtnClick(obj, context)
  if not self.view.widgets.btDeleteConfirmFrame then
    return
  end
  local selectedIndex = self.view.widgets.btDeleteConfirmFrame:getCustomData()
  local AIEditorUIHelper = GetInst("AIEditorUIHelper")
  if not AIEditorUIHelper or type(AIEditorUIHelper.GetCurLib) ~= "function" then
    return
  end
  local curLib = AIEditorUIHelper:GetCurLib()
  if not curLib then
    return
  end
  local availableList = self.model:GetAvailableBTList()
  if type(availableList) ~= "table" then
    return
  end
  if selectedIndex < 1 or selectedIndex > #availableList then
    return
  end
  local btTree = availableList[selectedIndex]
  if type(btTree) ~= "table" or type(btTree.uuid) ~= "string" then
    return
  end
  local AIProjectManager = GetInst("AIProjectManager")
  if not AIProjectManager or type(AIProjectManager.DeleteProject) ~= "function" then
    return
  end
  local ret = AIProjectManager:DeleteProject(curLib, btTree.uuid)
  self:DeleteConfirmFrameVisible(false)
  if not ret then
    return
  end
  self:GetAvailableBTTree()
end

function AIEditorEntranceCtrl:ConfirmCancelBtnClick(obj, context)
  self:DeleteConfirmFrameVisible(false)
end

function AIEditorEntranceCtrl:ConfirmCloseBtnClick(obj, context)
  self:DeleteConfirmFrameVisible(false)
end

function AIEditorEntranceCtrl:RenameOkBtnClick(obj, context)
  if not self.view.widgets.renameFrame or not self.view.widgets.renameEdit then
    return
  end
  local AIEditorUIHelper = GetInst("AIEditorUIHelper")
  if not AIEditorUIHelper or type(AIEditorUIHelper.GetCurLib) ~= "function" then
    return
  end
  local curLib = AIEditorUIHelper:GetCurLib()
  if not curLib then
    return
  end
  local AIProjectManager = GetInst("AIProjectManager")
  if not AIProjectManager or type(AIProjectManager.SetProjectName) ~= "function" then
    return
  end
  local btNewName = self.view.widgets.renameEdit:getText()
  if type(btNewName) ~= "string" then
    self:RenameFrameVisible(false)
    return
  end
  if #btNewName == 0 then
    self.view:ShowRenameEmptyTip()
    return
  end
  local OptType = self.model:GetMoreOptType()
  if OptType == self.define.MORE_OPTTYPE.AVAILABLELIST then
    local selectedIndex = self.view.widgets.renameFrame:getCustomData()
    local btList = self.model:GetAvailableBTList()
    if type(btList) ~= "table" then
      return
    end
    if selectedIndex < 1 or selectedIndex > #btList then
      return
    end
    local btTree = btList[selectedIndex]
    if type(btTree.Name) ~= "string" or type(btTree.uuid) ~= "string" then
      return
    end
    local isDuplicate = self.model:IsBTDuplicateName(btTree.uuid, btNewName)
    if isDuplicate then
      self.view:ShowRenameDuplicateTip()
      return
    end
    local ret = AIProjectManager:SetProjectName(curLib, btTree.uuid, btNewName)
    if not ret then
      return
    end
    btTree.Name = btNewName
    self:RefreshAvailableBTList()
    local bindedBtData = self.model:GetBindedBTData()
    if type(bindedBtData) ~= "table" or type(bindedBtData.Name) ~= "string" or type(bindedBtData.uuid) ~= "string" then
      return
    end
    if btTree.uuid == bindedBtData.uuid then
      bindedBtData.Name = btNewName
      self.view:SetBindedTitle(btNewName)
    end
  elseif OptType == self.define.MORE_OPTTYPE.BINDED then
    local bindedBtData = self.model:GetBindedBTData()
    if type(bindedBtData) ~= "table" or type(bindedBtData.Name) ~= "string" or type(bindedBtData.uuid) ~= "string" then
      return
    end
    local isDuplicate = self.model:IsBTDuplicateName(bindedBtData.uuid, btNewName)
    if isDuplicate then
      self.view:ShowRenameDuplicateTip()
      return
    end
    local ret = AIProjectManager:SetProjectName(curLib, bindedBtData.uuid, btNewName)
    if not ret then
      return
    end
    bindedBtData.Name = btNewName
    self.view:SetBindedTitle(btNewName)
  end
  self:RenameFrameVisible(false)
end

function AIEditorEntranceCtrl:RenameCloseBtnClick(obj, context)
  self:RenameFrameVisible(false)
end

function AIEditorEntranceCtrl:MoreOptCopyItemClick(obj, context)
  local AIProjectManager = GetInst("AIProjectManager")
  if not AIProjectManager or type(AIProjectManager.CopyProject) ~= "function" then
    return
  end
  local AIEditorUIHelper = GetInst("AIEditorUIHelper")
  if not AIEditorUIHelper or type(AIEditorUIHelper.GetCurLib) ~= "function" then
    return
  end
  local selectedIndex = obj:getCustomData()
  local btDataList = self.model:GetAvailableBTList()
  if type(btDataList) ~= "table" or #btDataList == 0 then
    return
  end
  if selectedIndex < 1 or selectedIndex > #btDataList then
    return
  end
  local btTree = btDataList[selectedIndex]
  if type(btTree.uuid) ~= "string" then
    return
  end
  local curLib = AIEditorUIHelper:GetCurLib()
  if not curLib then
    return
  end
  local btTreeCopy = AIProjectManager:CopyProject(curLib, btTree.uuid, nil)
  if type(btTreeCopy) ~= "table" or type(btTreeCopy.uuid) ~= "string" then
    return
  end
  self:GetAvailableBTTree()
end

function AIEditorEntranceCtrl:MoreOptReplaceItemClick(obj, context)
  self:BindBtnClick(obj, context)
end

function AIEditorEntranceCtrl:MoreOptUnbindItemClick(obj, context)
  local ret = self.model:UnBindBTTree()
  if not ret then
    return
  end
  self.model:ClearBindedBTData()
  self:BTBindedStateSwitch(false)
end

function AIEditorEntranceCtrl:MoreOptDeleteItemClick(obj, context)
  local selectedIndex = obj:getCustomData()
  self:DeleteConfirmFrameVisible(true, selectedIndex)
end

function AIEditorEntranceCtrl:MoreOptRenameItemClick(obj, context)
  local OptType = self.model:GetMoreOptType()
  if OptType == self.define.MORE_OPTTYPE.AVAILABLELIST then
    local selectedIndex = obj:getCustomData()
    self:RenameFrameVisible(true, selectedIndex)
  elseif OptType == self.define.MORE_OPTTYPE.BINDED then
    self:RenameFrameVisible(true)
  end
  self.view:RenameTipVisible(false)
end

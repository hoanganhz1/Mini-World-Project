local AIEditorEntranceView = Class("AIEditorEntranceView", ClassList.UIBaseView)

function AIEditorEntranceView:Create(param)
  return ClassList.AIEditorEntranceView.new(param)
end

function AIEditorEntranceView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(2301)
  end
end

function AIEditorEntranceView:InitAvailableListFrame()
  if not self.widgets.btAvailableListFrameRoot then
    return
  end
  self.widgets.btAvailableListFrame = self.widgets.btAvailableListFrameRoot:getChild("frame")
  if not self.widgets.btAvailableListFrame then
    return
  end
  self.widgets.createNewBTBtn = self.widgets.btAvailableListFrame:getChild("bind_btn")
  self.widgets.availableBTList = self.widgets.btAvailableListFrame:getChild("bt_list")
  self.widgets.topBar = self.widgets.btAvailableListFrame:getChild("top")
  if self.widgets.topBar then
    self.widgets.availableListCloseBtn = self.widgets.topBar:getChild("close_btn")
  end
end

function AIEditorEntranceView:InitDeleteConfirmFrame()
  if not self.widgets.btDeleteConfirmFrameRoot then
    return
  end
  self.widgets.btDeleteConfirmFrame = self.widgets.btDeleteConfirmFrameRoot:getChild("frame")
  if not self.widgets.btDeleteConfirmFrame then
    return
  end
  self.widgets.confirmCloseBtn = self.widgets.btDeleteConfirmFrame:getChild("close_btn")
  self.widgets.confirmTipContent = self.widgets.btDeleteConfirmFrame:getChild("tip_content")
  self.widgets.confirmOKBtn = self.widgets.btDeleteConfirmFrame:getChild("ok_btn")
  self.widgets.confirmCancelBtn = self.widgets.btDeleteConfirmFrame:getChild("cancel_btn")
end

function AIEditorEntranceView:ModifyConfirmTipContent(str)
  if type(str) ~= "string" then
    return
  end
  if not self.widgets.confirmTipContent then
    return
  end
  self.widgets.confirmTipContent:setText(str)
end

function AIEditorEntranceView:InitRenameFrame()
  if not self.widgets.renameFrameRoot then
    return
  end
  self.widgets.renameFrame = self.widgets.renameFrameRoot:getChild("frame")
  if not self.widgets.renameFrame then
    return
  end
  self.widgets.renameCloseBtn = self.widgets.renameFrame:getChild("close_btn")
  self.widgets.renameOkBtn = self.widgets.renameFrame:getChild("ok_btn")
  self.widgets.renameEdit = self.widgets.renameFrame:getChild("bt_name")
  self.widgets.renameDuplicateTip = self.widgets.renameFrame:getChild("duplicate_tip")
end

function AIEditorEntranceView:InitMoreOptFrame()
  if not self.widgets.moreOptFrameRoot then
    return
  end
  self.widgets.moreOptList = self.widgets.moreOptFrameRoot:getChild("list")
end

function AIEditorEntranceView:InitView()
  self.widgets.availableBTList:setVirtual()
  self.widgets.availableBTList:setNumItems(0)
  self.widgets.moreOptList:setVirtual()
  self.widgets.moreOptList:setNumItems(0)
end

function AIEditorEntranceView:SetBindedTitle(title)
  if type(title) ~= "string" then
    return
  end
  if not self.widgets.bindedBTName then
    return
  end
  self.widgets.bindedBTName:setText(title)
end

function AIEditorEntranceView:GetGlistSelectedIndex(context, glist)
  if not context then
    return -1
  end
  if type(context.getData) ~= "function" then
    return -1
  end
  local clickItem = tolua.cast(context:getData(), "miniui.GComponent")
  if not clickItem then
    return -1
  end
  if tolua.type(glist) ~= "miniui.GList" then
    return
  end
  local viewIndex = glist:getChildIndex(clickItem)
  if viewIndex < 0 or viewIndex >= glist:getNumItems() then
    return -1
  end
  local clickIndex = glist:childIndexToItemIndex(viewIndex)
  return clickIndex + 1
end

function AIEditorEntranceView:ShowRenameEmptyTip()
  if not self.widgets.renameDuplicateTip then
    return
  end
  self:RenameTipVisible(true)
  self.widgets.renameDuplicateTip:setText(GetS(9400015))
end

function AIEditorEntranceView:ShowRenameDuplicateTip()
  if not self.widgets.renameDuplicateTip then
    return
  end
  self:RenameTipVisible(true)
  self.widgets.renameDuplicateTip:setText(GetS(9400014))
end

function AIEditorEntranceView:RenameTipVisible(visible)
  if type(visible) ~= "boolean" then
    return
  end
  if not self.widgets.renameDuplicateTip then
    return
  end
  self.widgets.renameDuplicateTip:setVisible(visible)
end

local SceneEditorSelectAreaMainView = Class("SceneEditorSelectAreaMainView", ClassList.UIBaseView)

function SceneEditorSelectAreaMainView:Create(param)
  return ClassList.SceneEditorSelectAreaMainView.new(param)
end

function SceneEditorSelectAreaMainView:Init(param)
  self.super:Init(param)
end

function SceneEditorSelectAreaMainView:InitView()
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_BACKGROUND)
  self.root:SetFrameLevel(3)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self:InitBlockOperateMode()
  self.widgets.replaceList:setVirtual()
  self:SetReplaceListViewVisible(false)
end

function SceneEditorSelectAreaMainView:InitBlockOperateMode()
  local blockOperateMode = self.root:getController("operate_radio")
  if not blockOperateMode then
    return
  end
  local selectIndex = blockOperateMode:getSelectedIndex()
  if selectIndex == 0 then
    ClientGameMgr:getCurGame():setBlockOperateType(UGC_OPERATE_BLOCK_FILL)
    self:SetEditItemVisible(true)
    SceneEditorShowCenterTip(GetS(300324), false, nil, true)
  elseif selectIndex == 1 then
    ClientGameMgr:getCurGame():setBlockOperateType(UGC_OPERATE_BLOCK_REPLACE)
    self:SetEditItemVisible(true)
    SceneEditorShowCenterTip(GetS(300328), false, nil, true)
  elseif selectIndex == 2 then
    ClientGameMgr:getCurGame():setBlockOperateType(UGC_OPERATE_BLOCK_COPY)
    self:SetEditItemVisible(false)
    SceneEditorShowCenterTip(GetS(300329), false, nil, true)
  elseif selectIndex == 3 then
    ClientGameMgr:getCurGame():setBlockOperateType(UGC_OPERATE_BLOCK_MOVE)
    self:SetEditItemVisible(false)
    SceneEditorShowCenterTip(GetS(300330), false, nil, true)
  elseif selectIndex == 4 then
    ClientGameMgr:getCurGame():setBlockOperateType(UGC_OPERATE_BLOCK_REMOVE)
    self:SetEditItemVisible(false)
    SceneEditorShowCenterTip(GetS(300324), false, nil, true)
  end
end

function SceneEditorSelectAreaMainView:RefreshReplaceableList(replaceableTable)
  if not self.widgets.replaceList then
    return
  end
  if replaceableTable == nil then
    return
  end
  local tableSize = replaceableTable:size()
  self.widgets.replaceList:setNumItems(tableSize)
  if 1 < tableSize then
    self.widgets.replaceList:scrollToView(tableSize - 1)
  end
end

function SceneEditorSelectAreaMainView:SetReplaceListViewVisible(visible)
  if type(visible) ~= "boolean" then
    return
  end
  local replaceListViewControl = self.root:getController("replace_view")
  if replaceListViewControl then
    if visible then
      replaceListViewControl:setSelectedIndex(0)
    else
      replaceListViewControl:setSelectedIndex(1)
    end
  end
end

function SceneEditorSelectAreaMainView:GetListClickItemIndex(context)
  if not context then
    return -1
  end
  if not context.getData then
    return -1
  end
  local clickViewItem = tolua.cast(context:getData(), "miniui.GComponent")
  if not clickViewItem then
    return -1
  end
  local viewIndex = self.widgets.replaceList:getChildIndex(clickViewItem)
  if viewIndex < 0 or viewIndex >= self.widgets.replaceList:getNumItems() then
    return -1
  end
  local index = self.widgets.replaceList:childIndexToItemIndex(viewIndex)
  return index
end

function SceneEditorSelectAreaMainView:RefreshEditItem()
  local blockId = GetInst("SceneEditorUIDataCenter"):GetSelectAreaFillID()
  if self.widgets.itemEdit and blockId and 0 < blockId then
    local icon = self.widgets.itemEdit:getChild("icon")
    local title = self.widgets.itemEdit:getChild("title")
    local srcId = GetBlockSrcID(blockId)
    if IsDyeableBlockLua(srcId) and blockId == CurMainPlayer:getCurToolID() then
      local defaultid = GetDefaultBlockId2(srcId)
      MiniuiSetItemIcon(defaultid or srcId, icon)
      local tempr = 255
      local tempg = 255
      local tempb = 255
      local color = GetInst("ResourceLibDataManager"):GetBlockCacheColor(srcId)
      if color ~= -1 or color ~= 0 then
        tempb = color % 256
        tempg = color / 256 % 256
        tempr = color / 65536 % 256
      end
      icon:setColor({
        r = tempr,
        g = tempg,
        b = tempb
      })
    else
      icon:setColor({
        r = 255,
        g = 255,
        b = 255
      })
      MiniuiSetItemIcon(blockId, icon)
      local def = ModEditorMgr:getBlockItemDefById(blockId) or ModEditorMgr:getItemDefById(blockId) or ItemDefCsv:get(blockId)
      if def and title then
        title:setText(def.Name)
      end
    end
  end
end

function SceneEditorSelectAreaMainView:SetEditItemVisible(visible)
  if type(visible) ~= "boolean" then
    return false
  end
  if not self.widgets.itemEdit then
    return
  end
  self.widgets.itemEdit:setVisible(visible)
end

function SceneEditorSelectAreaMainView:SetUiVisibleByClickEdit(visible)
  if type(visible) ~= "boolean" then
    return
  end
  local blockOperateMode = self.root:getController("operate_radio")
  if not blockOperateMode then
    return
  end
  local selectIndex = blockOperateMode:getSelectedIndex()
  local isReplaceMode = selectIndex == 1
  if isReplaceMode and self.widgets.replaceList then
    self.widgets.replaceList:setVisible(visible)
  end
  if self.widgets.fillBtn then
    self.widgets.fillBtn:setVisible(visible)
  end
  if self.widgets.replaceBtn then
    self.widgets.replaceBtn:setVisible(visible)
  end
  if self.widgets.copyBtn then
    self.widgets.copyBtn:setVisible(visible)
  end
  if self.widgets.moveBtn then
    self.widgets.moveBtn:setVisible(visible)
  end
  if self.widgets.deleteBtn then
    self.widgets.deleteBtn:setVisible(visible)
  end
  if self.widgets.cancelBtn then
    self.widgets.cancelBtn:setVisible(visible)
  end
  if self.widgets.sureBtn then
    self.widgets.sureBtn:setVisible(visible)
  end
  local operateBg = self.root:getChild("operate_bg")
  if operateBg then
    operateBg:setVisible(visible)
  end
  local arrowImg = self.root:getChild("n10")
  if arrowImg then
    arrowImg:setVisible(visible)
  end
end

function SceneEditorSelectAreaMainView:SetBtnHighlight(index)
  self.widgets.fillBtn:setSelected(false)
  self.widgets.replaceBtn:setSelected(false)
  self.widgets.copyBtn:setSelected(false)
  self.widgets.moveBtn:setSelected(false)
  self.widgets.deleteBtn:setSelected(false)
  if index == 1 then
    self.widgets.fillBtn:setSelected(true)
  elseif index == 2 then
    self.widgets.replaceBtn:setSelected(true)
  elseif index == 3 then
    self.widgets.copyBtn:setSelected(true)
  elseif index == 4 then
    self.widgets.moveBtn:setSelected(true)
  elseif index == 5 then
    self.widgets.deleteBtn:setSelected(true)
  end
end

function SceneEditorSelectAreaMainView:SetSureAndCancelBtnEnable(bEnable)
  if self.widgets.cancelBtn then
    self.widgets.cancelBtn:setTouchable(bEnable)
    self.widgets.cancelBtn:setAlpha(bEnable and 1 or 0.5)
  end
  if self.widgets.sureBtn then
    self.widgets.sureBtn:setTouchable(bEnable)
    self.widgets.sureBtn:setAlpha(bEnable and 1 or 0.5)
  end
end

function SceneEditorSelectAreaMainView:SetAnimControlSelectedIndex(index)
  if type(index) ~= "number" then
    return
  end
  local animControl = self.root:getController("anim")
  if not animControl then
    return
  end
  animControl:setSelectedIndex(index)
end

function SceneEditorSelectAreaMainView:GetAnimControlSelectedIndex()
  local animControl = self.root:getController("anim")
  if not animControl then
    return -1
  end
  return animControl:getSelectedIndex()
end

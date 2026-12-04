local EditScriptView = ClassEx("EditScriptView", ClassList.UIBaseView)

function EditScriptView:Create(param)
  return ClassList.EditScriptView.new(param)
end

function EditScriptView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(2301)
  end
end

function EditScriptView:GetHandleNodes()
  self.groupList = self.root:getChild("GroupList")
  self.itemList = self.root:getChild("ItemList")
  self.itemEmptyBg = self.root:getChild("EmptyBg")
  self.itemEmptyTitle = self.root:getChild("EmptyTitle")
  self.sortOKBtn = self.root:getChild("OkBtn")
  self.exitHandleModeBtn = self.root:getChild("ExitHandleModeBtn")
  self.coverBtn = self.root:getChild("CoverBtn")
  self.addGroupBtn = self.root:getChild("AddGroupBtn")
end

function EditScriptView:UpdateGroupItem(obj, i, groupData, ItemOrderConfig, handleMode, selectedIdx, ctrl)
  obj:setTitle(groupData[i].groupname)
  local state = obj:getController("state")
  if handleMode == self.define.handleMode.copy or handleMode == self.define.handleMode.move then
    if selectedIdx == i then
      state:setSelectedIndex(3)
    else
      state:setSelectedIndex(1)
    end
  elseif ItemOrderConfig and ItemOrderConfig.fucTypeDefine and ItemOrderConfig.fucType == ItemOrderConfig.fucTypeDefine.group then
    if ItemOrderConfig.groupIndex == i then
      state:setSelectedIndex(2)
      local up = obj:getChild("up")
      up:addClickListener(function(context)
        ctrl:GroupUpBtnClicked(i, true)
        context:stopPropagation()
      end, 102)
      local down = obj:getChild("down")
      down:addClickListener(function(context)
        ctrl:GroupUpBtnClicked(i, false)
        context:stopPropagation()
      end, 103)
    else
      state:setSelectedIndex(1)
    end
  else
    state:setSelectedIndex(0)
    local func = obj:getChild("func")
    func:addClickListener(function(context)
      ctrl:GroupFucBtnClicked(i)
      context:stopPropagation()
    end, 101)
  end
end

function EditScriptView:UpdateSortBtn(ItemOrderConfig)
  if ItemOrderConfig and ItemOrderConfig.fucTypeDefine and (ItemOrderConfig.fucType == ItemOrderConfig.fucTypeDefine.group or ItemOrderConfig.fucType == ItemOrderConfig.fucTypeDefine.item) then
    self.sortOKBtn:setVisible(true)
    return
  end
  self.sortOKBtn:setVisible(false)
end

function EditScriptView:UpdateItem(obj, idx, itemDataList, isUse, ItemOrderConfig, ctrl)
  local state = obj:getController("state")
  if idx > #itemDataList then
    state:setSelectedIndex(1)
    return
  end
  local data = itemDataList[idx]
  local name = obj:getChild("Name")
  name:setText(data.title)
  local switch = obj:getChild("SwitchBtn")
  local select = switch:getController("select")
  if isUse then
    select:setSelectedIndex(1)
  else
    select:setSelectedIndex(0)
  end
  switch:addClickListener(function(context)
    ctrl:ItemSwitchBtnClicked(idx, switch)
    context:stopPropagation()
  end, 101)
  if ItemOrderConfig and ItemOrderConfig.fucTypeDefine and ItemOrderConfig.fucType == ItemOrderConfig.fucTypeDefine.item then
    if ItemOrderConfig.itemIndex == idx then
      state:setSelectedIndex(2)
      local UpBtn = obj:getChild("UpBtn")
      UpBtn:addClickListener(function(context)
        ctrl:ItemUpBtnClicked(idx, true)
        context:stopPropagation()
      end, 103)
      local DownBtn = obj:getChild("DownBtn")
      DownBtn:addClickListener(function(context)
        ctrl:ItemUpBtnClicked(idx, false)
        context:stopPropagation()
      end, 104)
    else
      state:setSelectedIndex(3)
    end
  else
    state:setSelectedIndex(0)
    local FucBtn = obj:getChild("FucBtn")
    FucBtn:addClickListener(function(context)
      ctrl:ItemFucBtnClicked(idx)
      context:stopPropagation()
    end, 102)
  end
end

function EditScriptView:setEmpty(isEmpty)
  self.itemEmptyBg:setVisible(isEmpty)
  self.itemEmptyTitle:setVisible(isEmpty)
  self.itemList:setVisible(not isEmpty)
end

function EditScriptView:ShowCoverBtn(isShow)
  self.coverBtn:setVisible(isShow)
end

function EditScriptView:ShowExitHandleModeBtn(isShow)
  if isShow then
    self.addGroupBtn:setVisible(false)
    self.exitHandleModeBtn:setVisible(true)
  else
    if self.define.m_boldmodle == true then
      self.addGroupBtn:setVisible(false)
    else
      self.addGroupBtn:setVisible(true)
    end
    self.exitHandleModeBtn:setVisible(false)
  end
end

function EditScriptView:UpdateItemName(name, index)
  local childIdx = self.itemList:itemIndexToChildIndex(index - 1)
  local obj = self.itemList:getChildAt(childIdx)
  if obj then
    local text = obj:getChild("Name")
    text:setText(name)
  end
end

function EditScriptView:UpdateGroupName(name, index)
  local childIdx = self.groupList:itemIndexToChildIndex(index - 1)
  local obj = self.groupList:getChildAt(childIdx)
  if obj then
    obj:setTitle(name)
  end
end

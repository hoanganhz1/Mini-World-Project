local VisualCodeTriggerBlock = ClassEx("VisualCodeTriggerBlock", ClassList.VisualCodeScriptNode)

function VisualCodeTriggerBlock:Init(data)
  self:OnInit()
  self:CreateNode(data.cfg)
  self:InitUiNode()
  self.isBlock = true
end

function VisualCodeTriggerBlock:OnInit()
  self.eventBlocks = {}
  self.conditionBlocks = {}
  self.actionBlocks = {}
  self.branch = {}
  self.branch[VisualCodeDef.triggerGroup.event] = "event"
  self.branch[VisualCodeDef.triggerGroup.condition] = "condition"
  self.branch[VisualCodeDef.triggerGroup.action] = "action"
  self.eventVirtualBlock = nil
  self.conditionVirtualBlock = nil
  self.actionVirtualBlock = nil
  self.lineWidth = VisualCodeDef.blockUIDef.LINEWIDTH
  self.pointHeight = 4
  self.beginX = 0
  self.blockBeginX = self.beginX + 32
  self.color = cc.c3b(9, 157, 221)
  self.visualCodeCreater = GetInst("VisualCodeCreater")
  self.tempChild = nil
  self.tempChildGroup = 0
  self.tempChildIdx = 0
  self.maxWidth = 0
  self.maxHeight = 0
  self.virtualBlockSelectedIndex = nil
  self.virtualBlockSelected = nil
end

function VisualCodeTriggerBlock:CreateNode(cfg)
  self.uiNode = UIPackage:createObject("ugc_visualcode", "triggerBlock")
  if self._parentUiNode then
    self._parentUiNode:addChild(self.uiNode)
  end
  self.eventBg = self.uiNode:getChild("event")
  self.actionBg = self.uiNode:getChild("action")
  self.conditionBg = self.uiNode:getChild("condition")
  self.conditionVirtualBlock = self.uiNode:getChild("conditionVirtualBlock")
  self.actionVirtualBlock = self.uiNode:getChild("actionVirtualBlock")
  self.eventVirtualBlock = self.uiNode:getChild("eventVirtualBlock")
  self.conditionVirtualBlock:setSortingOrder(1000)
  self.actionVirtualBlock:setSortingOrder(1000)
  self.eventVirtualBlock:setSortingOrder(1000)
  self.eventVirtualBlock:setIcon("ui://ugc_visualcode/event_add")
  self.eventTitle = self.uiNode:getChild("eventTitle")
  self.conditionTitle = self.uiNode:getChild("conditionTitle")
  self.actionTitle = self.uiNode:getChild("actionTitle")
  self.nameText = self.uiNode:getChild("name")
  self.eventTitle:setText(GetS(13012))
  self.conditionTitle:setText(GetS(13013))
  self.actionTitle:setText(GetS(13014))
  self.nameText:setText(GetS(300167))
  self.titleBg = self.uiNode:getChild("titleBg")
  self.titleBg:setPosition(0, 0)
  self.VirtualBlockInfo = {
    [VisualCodeDef.triggerGroup.event] = {
      virtualBlock = self.eventVirtualBlock,
      icon = "ui://ugc_visualcode/event_",
      iconEvent = "ui://ugc_visualcode/event_"
    },
    [VisualCodeDef.triggerGroup.condition] = {
      virtualBlock = self.conditionVirtualBlock,
      icon = "ui://ugc_visualcode/condition_"
    },
    [VisualCodeDef.triggerGroup.action] = {
      virtualBlock = self.actionVirtualBlock,
      icon = "ui://ugc_visualcode/action_"
    }
  }
  self:RegisterBlockAddEvent(self.eventVirtualBlock, "ui://ugc_visualcode/event_", "ui://ugc_visualcode/event_", VisualCodeDef.triggerGroup.event)
  self:RegisterBlockAddEvent(self.conditionVirtualBlock, "ui://ugc_visualcode/condition_", nil, VisualCodeDef.triggerGroup.condition)
  self:RegisterBlockAddEvent(self.actionVirtualBlock, "ui://ugc_visualcode/action_", nil, VisualCodeDef.triggerGroup.action)
  self:SetColor()
  if cfg.children then
    if cfg.children.event then
      self:CreateBlocks(self.eventBlocks, cfg.children.event, VisualCodeDef.triggerGroup.event)
    end
    if cfg.children.condition then
      self:CreateBlocks(self.conditionBlocks, cfg.children.condition, VisualCodeDef.triggerGroup.condition)
    end
    if cfg.children.action then
      self:CreateBlocks(self.actionBlocks, cfg.children.action, VisualCodeDef.triggerGroup.action)
    end
  end
  if self.cfg.switch == false then
    self:SetSwitchUI(false)
  end
  self:Refresh()
  if self.cfg.comments and self.cfg.comments.status ~= nil then
    local commentsInst = ClassList.CommentsNode.new()
    self:SetCommentsInst(commentsInst)
    commentsInst:InitData({
      id = self.id,
      typ = VisualCodeDef.CommentsType.blockComments,
      root = self:GetUiNode(),
      blockType = self:GetBlockType(),
      isPreview = self.previewData ~= nil
    })
    commentsInst:loadCommentsFromDB(self.cfg.comments)
  end
end

function VisualCodeTriggerBlock:RegisterBlockAddEvent(virtualBlock, icon, iconEvent, triggerGroup)
  if self.previewData then
    return
  end
  FuiRegEventAutoRecycle(virtualBlock, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
  end))
  FuiRegEventAutoRecycle(virtualBlock, UIEventType_TouchEnd, cc.handler(self, function(this, context)
    this:OpenSelected(virtualBlock, icon, iconEvent, triggerGroup)
  end))
end

function VisualCodeTriggerBlock:ClearVirtualBlockSelect()
  if self.virtualBlockSelected then
    self.virtualBlockSelected.virtualBlock:setIcon(self.virtualBlockSelected.icon .. "add")
    local pos = self.virtualBlockSelected.virtualBlock:getPosition()
    self.virtualBlockSelected.virtualBlock:setPosition(pos.x, pos.y)
  end
  self.virtualBlockSelected = nil
end

function VisualCodeTriggerBlock:OpenSelected(virtualBlock, icon, iconEvent, triggerGroup)
  local isSame = false
  if self.virtualBlockSelected then
    if self.virtualBlockSelected.virtualBlock ~= virtualBlock then
      self:ClearVirtualBlockSelect()
    else
      isSame = true
    end
  end
  local ricon = icon
  self.virtualBlockSelected = {
    virtualBlock = virtualBlock,
    icon = ricon,
    triggerGroup = triggerGroup,
    index = 1
  }
  if self.virtualBlockSelectedIndex then
    self.virtualBlockSelected.index = self.virtualBlockSelectedIndex.childIdx + 1
    if iconEvent then
      self.virtualBlockSelected.icon = iconEvent
      ricon = iconEvent
    else
    end
  end
  if not isSame then
    ricon = ricon .. "select"
    virtualBlock:setIcon(ricon)
    local pos = virtualBlock:getPosition()
    virtualBlock:setPosition(pos.x, pos.y)
  end
  local msg = {
    virtualBlock = virtualBlock,
    isTrigger = true,
    triggerGroup = triggerGroup
  }
  self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_TRIGGER_BLOCK_PARAMS, msg)
end

function VisualCodeTriggerBlock:SetColor()
  self.eventBg:setColor(cc.c3b(11, 165, 232))
  self.actionBg:setColor(cc.c3b(10, 147, 206))
  self.conditionBg:setColor(self.color)
  self.titleBg:setColor(cc.c3b(8, 124, 174))
end

function VisualCodeTriggerBlock:SetBgColor(color, titleColor)
  self.eventBg:setColor(color)
  self.actionBg:setColor(color)
  self.conditionBg:setColor(color)
  self.titleBg:setColor(color)
end

function VisualCodeTriggerBlock:SetSwitch(bSwitch)
  self.cfg.switch = bSwitch
  local VCWorkSpace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  VCWorkSpace:SetBlockSwitch(self.cfg.id, bSwitch)
  self:SetSwitchUI(bSwitch)
end

function VisualCodeTriggerBlock:GetSwitch()
  return self.cfg.switch
end

function VisualCodeTriggerBlock:SetSwitchUI(bSwitch)
  self:SetGrayed(not bSwitch)
  self:SetChildrenSwitchUI(self.eventBlocks, bSwitch)
  self:SetChildrenSwitchUI(self.conditionBlocks, bSwitch)
  self:SetChildrenSwitchUI(self.actionBlocks, bSwitch)
end

function VisualCodeTriggerBlock:SetGrayed(isGrayed)
  self.eventBg:setGrayed(isGrayed)
  self.actionBg:setGrayed(isGrayed)
  self.conditionBg:setGrayed(isGrayed)
  self.titleBg:setGrayed(isGrayed)
end

function VisualCodeTriggerBlock:SetChildrenSwitchUI(list, bSwitch)
  for i = 1, #list do
    list[i].block:SetSwitchUI(bSwitch and list[i].block:GetSwitch())
  end
end

function VisualCodeTriggerBlock:CreateBlocks(list, cfgs, groupIdx)
  if list and cfgs then
    for i = 1, #cfgs do
      local child = self.visualCodeCreater:CreateNodeByParam(self.uiNode, cfgs[i].block, self.isTemplate, self.isNew, self.previewData)
      if child then
        self:AddBlocks(list, child, i, cfgs[i].activate, groupIdx)
        child:SetParent(self)
      end
    end
  end
end

function VisualCodeTriggerBlock:AddBlocks(list, block, index, activate, groupIdx)
  if activate == nil then
    activate = true
  end
  local data = {
    activate = activate,
    block = block,
    groupIdx = groupIdx
  }
  data.check = UIPackage:createObject("ugc_visualcode", "check")
  data.check:setName("block_check_" .. (index or ""))
  data.check:setVisible(true)
  data.check:setSelected(not activate)
  data.block:SetSwitch(activate)
  data.block:SetSwitchUI(activate and self:GetSwitch())
  self.uiNode:addChild(data.check)
  if self.previewData then
    data.check:setTouchable(false)
  else
    FuiRegEventAutoRecycle(data.check, UIEventType_TouchBegin, cc.handler(self, function(this, context)
      context:stopPropagation()
    end))
    FuiRegEventAutoRecycle(data.check, UIEventType_Changed, cc.handler(self, function(this, context)
      if data and data.check then
        local isSelect = data.check:isSelected()
        this:SetCheckSelect(data, not isSelect)
      end
    end))
  end
  if index == nil then
    table.insert(list, data)
  else
    table.insert(list, index, data)
  end
  self:ResetBlock(block, false)
end

function VisualCodeTriggerBlock:SetCheckSelect(data, isSelect, index)
  local VCWorkSpace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  data.activate = isSelect
  data.block:SetSwitch(isSelect, isSelect and self:GetSwitch(), true)
  local groups = self:GetChildGroup()
  if index == nil then
    index = self:GetBlockIndex(data.block, groups[data.groupIdx])
  end
  if 0 < index then
    VCWorkSpace:SetTriggerBlockChildActivate(self.cfg.id, self:GetGroupName(data.groupIdx), index, isSelect)
  end
end

function VisualCodeTriggerBlock:GetBlockIndex(block, list)
  for i = 1, #list do
    if list[i].block == block then
      return i
    end
  end
  return 0
end

function VisualCodeTriggerBlock:GetActionBlockIsActive(block)
  for i = 1, #self.actionBlocks do
    if self.actionBlocks[i].block == block then
      return self.actionBlocks[i].activate
    end
  end
end

function VisualCodeTriggerBlock:Refresh()
  local topH = 56
  local btopH = 40
  local bgOffsetY = 0
  local maxWidth
  local eventHeight, conditionHeight, actionHeight = topH + btopH - bgOffsetY, 0, 0
  maxWidth = 0
  eventHeight, maxWidth = self:RefreshChildren(self.eventBlocks, eventHeight, self.eventVirtualBlock, VisualCodeDef.triggerGroup.event, maxWidth)
  local conditionBeginY = eventHeight + topH + btopH + btopH - bgOffsetY
  conditionHeight, maxWidth = self:RefreshChildren(self.conditionBlocks, conditionBeginY, self.conditionVirtualBlock, VisualCodeDef.triggerGroup.condition, maxWidth)
  local actionBeginY = conditionBeginY + conditionHeight + btopH - bgOffsetY
  actionHeight, maxWidth = self:RefreshChildren(self.actionBlocks, actionBeginY, self.actionVirtualBlock, VisualCodeDef.triggerGroup.action, maxWidth)
  self.eventBg:setSize(140, eventHeight + btopH)
  self.conditionBg:setSize(140, conditionHeight + btopH)
  self.actionBg:setSize(140, actionHeight + btopH)
  self.eventBg:setPosition(0, topH - bgOffsetY)
  self.conditionBg:setPosition(0, eventHeight + topH + btopH - bgOffsetY)
  self.actionBg:setPosition(0, conditionBeginY + conditionHeight - bgOffsetY)
  local titleOffsetY = 10
  local titleOffsetX = 50
  self.eventTitle:setPosition(titleOffsetX, titleOffsetY + topH)
  self.conditionTitle:setPosition(titleOffsetX, eventHeight + topH + btopH - bgOffsetY + titleOffsetY)
  self.actionTitle:setPosition(titleOffsetX, conditionBeginY + conditionHeight - bgOffsetY + titleOffsetY)
  self.maxWidth = 0 < maxWidth and maxWidth + 32 or 140
  self.maxHeight = self.eventBg:getSize().height + self.conditionBg:getSize().height + self.actionBg:getSize().height + topH
  if self.CommentsInst then
    self.CommentsInst:OnRefresh(maxWidth - 200, eventHeight)
  end
end

function VisualCodeTriggerBlock:RefreshChildren(children, beginY, virtualBlock, groupIdx, maxWidth)
  if children and beginY and virtualBlock then
    local lineinv = VisualCodeDef.blockUIDef.BLOCKINV
    local bx = self.blockBeginX
    local size = #children
    local allHeight = 0
    local virtualBlockHeight = 56
    if self.isSelected then
      beginY = beginY + lineinv
      allHeight = allHeight + virtualBlockHeight + lineinv
      virtualBlock:setPosition(bx + lineinv, beginY)
      beginY = beginY + virtualBlockHeight
    end
    if 0 < size then
      local height
      for i = 1, size do
        if groupIdx == self.tempChildGroup and i == self.tempChildIdx and self.tempChild then
          height = self.tempChild:GetLinkHeight()
          allHeight = allHeight + height
          self.tempChild:SetPosition(bx, beginY)
          beginY = beginY + height
        end
        if children[i].block then
          children[i].block:RefreshLink()
          height = children[i].block:GetLinkHeight()
          maxWidth = math.max(children[i].block:GetLinkWidth(), maxWidth)
          children[i].block:SetPosition(bx, beginY)
          allHeight = allHeight + height
          if children[i].check then
            children[i].check:setPosition(0, beginY + height / 2 - 16)
          end
          beginY = beginY + height
          if self.virtualBlockSelectedIndex and self.virtualBlockSelectedIndex.groupIdx == groupIdx and self.virtualBlockSelectedIndex.childIdx == i then
            allHeight = allHeight + virtualBlockHeight + lineinv
            beginY = beginY + lineinv
            virtualBlock:setPosition(bx + lineinv, beginY)
            virtualBlock:setVisible(true)
            beginY = beginY + virtualBlockHeight
          end
        end
      end
    end
    if not self.virtualBlockSelectedIndex then
      virtualBlock:setVisible(self.isSelected)
    end
    if self.tempChild and self.tempChildGroup == groupIdx and self.tempChildIdx == size + 1 then
      local height = self.tempChild:GetLinkHeight()
      allHeight = allHeight + height
      self.tempChild:SetPosition(bx, beginY)
    end
    if allHeight == 0 then
      allHeight = 24
    elseif groupIdx ~= VisualCodeDef.triggerGroup.action then
      allHeight = allHeight + 2
    end
    return allHeight, maxWidth
  end
end

function VisualCodeTriggerBlock:GetBranchTopWidth()
  return 108
end

function VisualCodeTriggerBlock:GetAllBlock(tab)
  if tab then
    table.insert(tab, self)
    local cfg = self:GetChildGroup()
    for groupIdx, list in pairs(cfg) do
      for childIdx, data in ipairs(list) do
        if data.block then
          table.insert(tab, data.block)
        end
      end
    end
  end
end

function VisualCodeTriggerBlock:GetAllInnerBlock()
  return {}
end

function VisualCodeTriggerBlock:GetRoot()
  return self
end

function VisualCodeTriggerBlock:RefreshLink(x, y)
  self:Refresh()
end

function VisualCodeTriggerBlock:AddChildBlock(block, groupIdx, childIdx)
  local cfg = self:GetChildGroup()
  self:AddBlocks(cfg[groupIdx], block, childIdx, true, groupIdx)
  self:GetUiNode():addChildAt(block:GetUiNode(), #self:GetUiNode():getChildren())
  block:SetParent(self)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  MainWorkspace:PlugToTrigger(self:GetId(), block:GetId(), self:GetGroupName(groupIdx), childIdx)
  self:Refresh()
end

function VisualCodeTriggerBlock:GetChildIdxByBlockId(blockId)
  local cfg = self:GetChildGroup()
  for groupIndex, list in pairs(cfg) do
    for childIdx, data in ipairs(list) do
      if data.block and data.block:GetId() == blockId then
        return groupIndex, childIdx, self:GetGroupName(groupIndex)
      end
    end
  end
end

function VisualCodeTriggerBlock:OnClick()
  if self.cfg then
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_BLOCK, {block = self})
  end
end

function VisualCodeTriggerBlock:SetTempChild(block, groupIdx, childIdx)
  if self.tempChild == block then
    return
  end
  if self.tempChild then
    self.tempChild:RemoveFromParent()
  end
  self.tempChild = block
  self.tempChildGroup = groupIdx
  self.tempChildIdx = childIdx
  if block and groupIdx and childIdx then
    block:GetUiNode():setSortingOrder(1000)
    self:GetUiNode():addChildAt(block:GetUiNode(), childIdx)
    if childIdx == 1 then
      block:PlayPreTempAnimation(self:GetBranchTopWidth())
    else
      local cfg = self:GetChildGroup()
      if cfg[groupIdx] and cfg[groupIdx][childIdx - 1] then
        local data = cfg[groupIdx][childIdx - 1]
        if data.block then
          local offset = data.block:GetEndWidth()
          block:PlayPreTempAnimation(data.block:GetWidth() - offset)
        end
      end
    end
  end
  self:OnRefreshBlockRoot()
  self:Refresh()
end

function VisualCodeTriggerBlock:GetChildGroup()
  local cfg = {
    [VisualCodeDef.triggerGroup.event] = self.eventBlocks,
    [VisualCodeDef.triggerGroup.condition] = self.conditionBlocks,
    [VisualCodeDef.triggerGroup.action] = self.actionBlocks
  }
  return cfg
end

function VisualCodeTriggerBlock:GetGroupName(groupIdx)
  local cfg = {
    [VisualCodeDef.triggerGroup.event] = "event",
    [VisualCodeDef.triggerGroup.condition] = "condition",
    [VisualCodeDef.triggerGroup.action] = "action"
  }
  return cfg[groupIdx]
end

function VisualCodeTriggerBlock:GetEventBlock()
  return self.eventBlocks
end

function VisualCodeTriggerBlock:GetConditionBlock()
  return self.conditionBlocks
end

function VisualCodeTriggerBlock:GetActionBlock()
  return self.actionBlocks
end

function VisualCodeTriggerBlock:OnSelectItem(block, isSelected, params, bSwitch)
  if block then
    if bSwitch ~= nil then
      local blockType = block:GetBlockType()
      local groupIdx = VisualCodeDef.triggerGroup.action
      if blockType == VSBlockType.Event then
        groupIdx = VisualCodeDef.triggerGroup.event
      elseif blockType == VSBlockType.Boolean then
        groupIdx = VisualCodeDef.triggerGroup.condition
      end
      local cfg = self:GetChildGroup()
      local childIdx = self:GetBlockIndex(block, cfg[groupIdx])
      local data = cfg[groupIdx][childIdx]
      if data then
        data.check:setSelected(not bSwitch)
        self:SetCheckSelect(data, bSwitch, childIdx)
      end
    else
      if isSelected then
        local blockType = block:GetBlockType()
        local groupIdx = VisualCodeDef.triggerGroup.action
        if blockType == VSBlockType.Event then
          groupIdx = VisualCodeDef.triggerGroup.event
          self.eventVirtualBlock:setIcon("ui://ugc_visualcode/event_add")
        elseif blockType == VSBlockType.Boolean then
          groupIdx = VisualCodeDef.triggerGroup.condition
          self.conditionVirtualBlock:setIcon("ui://ugc_visualcode/condition_add")
        else
          self.actionVirtualBlock:setIcon("ui://ugc_visualcode/action_add")
        end
        local cfg = self:GetChildGroup()
        local childIdx = self:GetBlockIndex(block, cfg[groupIdx])
        if 0 < childIdx then
          self.virtualBlockSelectedIndex = {groupIdx = groupIdx, childIdx = childIdx}
        end
      else
        self.virtualBlockSelectedIndex = nil
      end
      self:ClearVirtualBlockSelect()
      self:Refresh()
      self:OnRefreshBlockRoot()
    end
  elseif params then
    self:SetSelectedParams(params)
  end
end

function VisualCodeTriggerBlock:ResetBlock(block, isRemove)
  if block and block.SetInTriggerFn then
    if isRemove then
      block:SetInTriggerFn(nil)
      if self.virtualBlockSelectedIndex then
        self.virtualBlockSelectedIndex = nil
      end
      block:SetSwitch(true)
    else
      block:SetInTriggerFn(cc.handler(self, self.OnSelectItem))
    end
  end
end

function VisualCodeTriggerBlock:RemoveChild(child)
  if child then
    local cfg = self:GetChildGroup()
    local groupIdx, childIdx = self:GetChildIdxByBlockId(child:GetId())
    if not groupIdx then
      return
    end
    self:ResetBlock(child, true)
    local data = table.remove(cfg[groupIdx], childIdx)
    if data then
      if child:GetBlockType() == VSBlockType.Event then
        child:SetBg("ui://ugc_visualcode/event")
        if childIdx == 1 and self.eventBlocks[1] then
          self.eventBlocks[1].block:SetBg("ui://ugc_visualcode/event")
        end
      end
      if data.check then
        data.check:removeFromParent()
        data.check = nil
      end
      local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
      MainWorkspace:UnPlugFromTrigger(data.block:GetId(), self:GetGroupName(groupIdx))
      self:Refresh()
    end
  end
end

function VisualCodeTriggerBlock:GetLinkWidth()
  return self.maxWidth
end

function VisualCodeTriggerBlock:GetLinkHeight()
  return self.maxHeight
end

function VisualCodeTriggerBlock:SetIsSelected(isSelected)
  self:ClearVirtualBlockSelect()
  self.virtualBlockSelectedIndex = nil
  if self.isSelected ~= isSelected then
    if isSelected then
      self.eventVirtualBlock:setIcon("ui://ugc_visualcode/event_add")
      self.conditionVirtualBlock:setIcon("ui://ugc_visualcode/condition_add")
      self.actionVirtualBlock:setIcon("ui://ugc_visualcode/action_add")
    end
    self.isSelected = isSelected
    self:Refresh()
    self:PrepareTriggerRect()
    self:OnRefreshBlockRoot()
  end
end

function VisualCodeTriggerBlock:SetSelectedParams(params)
  if params and self.virtualBlockSelected and params.blockCfg then
    local triggerGroup = self.virtualBlockSelected.triggerGroup
    local cmdMG = GetInst("VisualCodeCmdManager")
    local cmdList = cmdMG:NewCmdBranch()
    local blockName = GetInst("VisualCodeUIHelper"):GetNewBlockName(params.blockCfg.blockType, params.blockCfg.ID)
    if blockName then
      params.blockCfg.UISetName = blockName
    end
    local blockId = VCGenUUIDString()
    cmdList:AddAndExecteSubCmd(cmdMG:NewBlock(params.blockCfg, blockId))
    cmdList:AddAndExecteSubCmd(cmdMG:BeTriggerChild(self:GetId(), blockId, triggerGroup, self.virtualBlockSelected.index or 1))
    cmdList:Commit()
    local block = self.visualCodeCreater:GetLuaNode(blockId)
    if block then
      block:OnClick()
      local info = self.VirtualBlockInfo[triggerGroup]
      self:OpenSelected(info.virtualBlock, info.icon, info.iconEvent, triggerGroup)
    end
    GetInst("VisualCodeUIHelper"):ReportAddCodeEvent(params.blockCfg)
  end
end

function VisualCodeTriggerBlock:PickUpCmdParam()
  local pickInfo = {}
  pickInfo.stageLayerPos = self:GetPosition()
  return pickInfo
end

function VisualCodeTriggerBlock:SyncStageLayerRect()
  local root = self:GetRoot()
  if root == self then
    local pos = self:GetPosition()
    local rect = self:GetBlockRect()
    local param = {
      {
        x = pos.x + rect.x,
        y = pos.y + rect.y
      },
      {
        x = pos.x + rect.x + rect.width,
        y = pos.y + rect.y + rect.height
      }
    }
    self.rangRect = param
    self._msgHandler:dispatcher(VisualCodeDef.msg.SYNC_BLOCK_RECT)
  else
    root:SyncStageLayerRect()
  end
end

function VisualCodeTriggerBlock:SetKeyVal(key, value)
  VisualCodeTriggerBlock.super.SetKeyVal(self, key, value)
  local cfg = {
    self.eventBlocks,
    self.conditionBlocks,
    self.actionBlocks
  }
  for _, list in ipairs(cfg) do
    for _, data in ipairs(list) do
      if data.block and data.block.SetKeyVal then
        data.block:SetKeyVal(key, value)
      end
    end
  end
end

function VisualCodeTriggerBlock:PrepareTriggerRect()
  VisualCodeTriggerBlock.super.PrepareTriggerRect(self)
  self.drgeTriggerInfo = {
    rect = {}
  }
  local iWidth, iHegiht = self:GetTriggerWidthHeight()
  local bgHeight = 40
  local eventRect = {
    {
      x = self.blockBeginX,
      y = bgHeight + 56
    },
    {
      x = self.blockBeginX + iWidth + 60,
      y = iHegiht + bgHeight + 56
    }
  }
  local eventSize = self.eventBg:getSize()
  local conditionRect = {
    {
      x = self.blockBeginX,
      y = eventSize.height + bgHeight + 56
    },
    {
      x = self.blockBeginX + iWidth + 60,
      y = eventSize.height + iHegiht + bgHeight + 56
    }
  }
  local conditionSize = self.conditionBg:getSize()
  local actionRect = {
    {
      x = self.blockBeginX,
      y = eventSize.height + conditionSize.height + bgHeight + 56
    },
    {
      x = self.blockBeginX + iWidth + 60,
      y = eventSize.height + conditionSize.height + iHegiht + bgHeight + 56
    }
  }
  local triggerChildRect = {
    [VisualCodeDef.triggerGroup.event] = eventRect,
    [VisualCodeDef.triggerGroup.condition] = conditionRect,
    [VisualCodeDef.triggerGroup.action] = actionRect
  }
  self.triggerInfo.triggerChildRect = triggerChildRect
  self:localToGlobal(self.triggerInfo.triggerChildRect)
  self._msgHandler:dispatcher(VisualCodeDef.msg.TO_STAGELAYER_POS, {
    tab = self.triggerInfo
  })
  local cfg = self:GetChildGroup()
  for _, list in pairs(cfg) do
    for _, data in ipairs(list) do
      if data.block and data.block.PrepareTriggerRect then
        data.block:PrepareTriggerRect()
      end
    end
  end
  self:RefreshBlockName()
end

function VisualCodeTriggerBlock:GlobalDrageTriggerRect()
  self.drgeTriggerInfo = self.drgeTriggerInfo or {
    rect = {}
  }
  self.drgeTriggerInfo.range = {
    {x = 0, y = 0},
    {x = 1, y = 1}
  }
end

function VisualCodeTriggerBlock:MergeWith(...)
  local cfg = self:GetChildGroup()
  for groupIdx, list in pairs(cfg) do
    for childIdx, data in ipairs(list) do
      if data.block then
        data.block:MergeWith(...)
      end
    end
  end
  return VisualCodeTriggerBlock.super.MergeWith(self, ...)
end

function VisualCodeTriggerBlock:CreateTempBlock(dragInfo)
  if not dragInfo then
    return
  end
  if dragInfo.mergeType == VisualCodeDef.merge.BE_TRIGGER_CHILD and nil == self.tempChild then
    local tmpNode = dragInfo.ctrlLuaBlock:GetTempNode()
    if tmpNode then
      self:SetTempChild(tmpNode, dragInfo.groupIdx, dragInfo.childIdx)
    else
      print("create tmp node return empty!!!")
    end
  end
end

function VisualCodeTriggerBlock:ClearTempBlock()
  self:SetTempChild(nil)
end

function VisualCodeTriggerBlock:RemoveNode()
  GetInst("VisualCodeCreater"):RemoveBlock(self:GetId())
  local cfg = self:GetChildGroup()
  for groupIdx, list in pairs(cfg) do
    for childIdx, data in ipairs(list) do
      if data.block then
        data.block:RemoveNode()
      end
    end
  end
end

function VisualCodeTriggerBlock:PopUp()
  local rootParent = self:GetUiNode():getParent()
  if rootParent then
    rootParent:childSortingOrderChanged(self:GetUiNode(), 0, 0)
  end
end

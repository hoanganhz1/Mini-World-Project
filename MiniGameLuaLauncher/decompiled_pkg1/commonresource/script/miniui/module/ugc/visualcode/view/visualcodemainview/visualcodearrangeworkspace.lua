local VisualCodeArrangeWorkSpace = ClassEx("VisualCodeArrangeWorkSpace")
local instance

function VisualCodeArrangeWorkSpace:GetInst()
  if instance == nil then
    instance = ClassList.VisualCodeArrangeWorkSpace.instance()
  end
  return instance
end

function VisualCodeArrangeWorkSpace:Init()
  self.addBlockBtnSel = false
  self.forceBlockId = nil
  self.updateEventTopblocks = {}
  self.updateNormalTopBlocks = {}
  self.eventNumberList = {}
  self._msgHandler = GetInst("VisualCodeMsgHandler")
end

function VisualCodeArrangeWorkSpace:CloseVisualCode()
  if self.updateHandle then
    GetInst("MiniUIScheduler"):unreg(self.updateHandle)
  end
  self.updateHandle = nil
  self._msgHandler:unregByEventTab(self._EventList)
  self.addBlockBtnSel = false
end

function VisualCodeArrangeWorkSpace:OpenVisualCode()
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  if not self.updateHandle then
    self.updateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
      self:OnRefreshEventBlocks()
      self:OnRefreshNormalBlocks()
    end, 0.016666666666666666, -1, 0.05, false)
  end
end

function VisualCodeArrangeWorkSpace:SetOperationUI(layer, mainView)
  self.stageLayer = layer
  self.blockNumber = mainView.widgets.BlockNumber
  self.addBlockBtn = self.stageLayer.root:getChild("AddEventBtn")
  self.addTemplateBtn = self.stageLayer.root:getChild("AddTemplate")
end

function VisualCodeArrangeWorkSpace:OnRefresh()
end

function VisualCodeArrangeWorkSpace:OnReset()
end

function VisualCodeArrangeWorkSpace:OnStart()
  FuiRegEventAutoRecycle(self.addBlockBtn, UIEventType_Click, cc.handler(self, self.AddBlockClick), 101)
  FuiRegEventAutoRecycle(self.addTemplateBtn, UIEventType_TouchEnd, cc.handler(self, self.AddTemplateClick), 101)
end

function VisualCodeArrangeWorkSpace:OnRemove()
  self.eventNumberList = {}
  self.addBlockBtnSel = false
end

function VisualCodeArrangeWorkSpace:QuitWorld()
  self.readMode = false
end

function VisualCodeArrangeWorkSpace:AddBlockClick()
  if self.addBlockBtnSel then
    self.addBlockBtn:setSelected(false)
    self.addBlockBtnSel = false
  else
    self.addBlockBtn:setSelected(true)
    self.addBlockBtnSel = true
  end
  self._msgHandler:dispatcher(VisualCodeDef.msg.OPEN_TEMPLATE_BOX, {idx = 0})
end

function VisualCodeArrangeWorkSpace:AddTemplateClick()
  self._msgHandler:dispatcher(VisualCodeDef.msg.GUIDE_NODE_CLICK)
end

function VisualCodeArrangeWorkSpace:EventTab()
  local switch = {
    [VisualCodeDef.msg.CANVAS_POSITION_MODIFY] = function(eventName, param)
      self:RefreshBlockNumber()
      self:RefreshAddBlockAndTemplateBtn()
    end,
    [VisualCodeDef.msg.CLOSE_BLOCK_TEMPLETE_LIST] = function(eventName, param)
      self.addBlockBtn:setSelected(false)
      self.addBlockBtnSel = false
    end,
    [VisualCodeDef.msg.SHOW_BEGIN_GUIDE] = function(eventName, param)
      if not GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
        return
      end
      self:RefreshBlockNumber()
      self:RefreshAddBlockAndTemplateBtn()
    end,
    [VisualCodeDef.msg.HIDE_BEGIN_GUIDE] = function(eventName, param)
      if not GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
        return
      end
      self:RefreshBlockNumber()
      self:RefreshAddBlockAndTemplateBtn()
    end,
    [VisualCodeDef.msg.REFRESH_ARRANGE_WORKSPACE] = function(eventName, param)
      if param and param.id then
        self.forceBlockId = param.id
      end
      self:RefreshAllEventBlocks()
    end,
    [VisualCodeDef.msg.DRAG_BLOCK_TOUCHBIGIN] = function(eventName, id)
      self.dragBlock = true
      self.dragBlockId = id
    end,
    [VisualCodeDef.msg.DRAG_BLOCK_TOUCHEND] = function(eventName, id)
      self.dragBlock = false
      if self.dragBlockId == id then
        self.dragBlockId = nil
      end
    end,
    [VisualCodeDef.msg.REVERT_BLOCK_ROOT_POSITION] = function(eventName, param)
      if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
        local deltaX = 0
        local deltaY = 0
        deltaX, deltaY = self.stageLayer:GetRootPosOffset(deltaX, deltaY)
        if self.stageLayer and self.stageLayer.root then
          local pos = self.stageLayer.root:getPosition()
          self.stageLayer:SetRootPos(deltaX + pos.x, deltaY + pos.y)
        end
      end
    end
  }
  return switch
end

function VisualCodeArrangeWorkSpace:PlaceBlockData(param)
  if not param.luaBlock or not param.dragInfo then
    return
  end
  if not self:IsArrangeMode() then
    return
  end
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local topBlockDB = MainWorkspace:GetTopBlockDB()
  if param.dragInfo.isNew then
    self:OnNewBlock(param)
  elseif param.dragInfo.isPickUp then
    self:OnPickUpBlock(param)
  end
  if param.dragInfo.mergeType == VisualCodeDef.merge.BE_DELETE then
    local blockType = param.luaBlock.cfg.type
    if blockType == VSBlockType.Event or blockType == VSBlockType.Function or blockType == VSBlockType.TriggerBlock then
      self:RefreshAllEventBlocks()
    end
    return
  end
end

function VisualCodeArrangeWorkSpace:GetBlockIdx(id)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local vcBlock = MainWorkspace:GetBlockById(id)
  if not vcBlock then
    return
  end
  if vcBlock.blockType == VSBlockType.Event or vcBlock.blockType == VSBlockType.Function or vcBlock.blockType == VSBlockType.TriggerBlock then
    local eventTopBlocks = MainWorkspace:GetEventTopBlock()
    for idx, blockId in ipairs(eventTopBlocks or {}) do
      if id == blockId then
        return idx
      end
    end
  end
end

function VisualCodeArrangeWorkSpace:PlaceBlockDataRevert(param, oldIdx)
  if not (param and param.info) or not param.info.luaBlock then
    return
  end
  local luaBlock = param.info.luaBlock
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  if param.info.dragInfo.isPickUp and param.info.dragInfo.pickInfo.mergeType ~= VisualCodeDef.merge.BE_DELETE and param.info.dragInfo.mergeType ~= VisualCodeDef.merge.BE_DELETE then
    local vcBlock = MainWorkspace:GetBlockById(luaBlock.id)
    if not vcBlock then
      return
    end
    if vcBlock.blockType ~= VSBlockType.Event and vcBlock.blockType ~= VSBlockType.Function and vcBlock.blockType ~= VSBlockType.TriggerBlock then
      MainWorkspace:InsertNormalTopBlock(luaBlock.id)
    else
      MainWorkspace:DelEventTopBlock(luaBlock.id)
      MainWorkspace:InsertEventTopBlockByIndex(luaBlock.id, oldIdx)
    end
  end
end

function VisualCodeArrangeWorkSpace:OnPickUpBlock(param)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local topBlockDB = MainWorkspace:GetTopBlockDB()
  local id = param.luaBlock.id
  
  local function AddOneTypeBlock(typ)
    if not (topBlockDB and id) or not typ then
      return
    end
    if not topBlockDB[id] then
      return
    end
    if typ == "event" then
      MainWorkspace:AddEventTopBlock(id)
    else
      MainWorkspace:AddNormalTopBlock(id)
    end
    local block = MainWorkspace:GetBlockById(param.luaBlock.id)
    if block then
      block:SetSyncPos(true)
    end
  end
  
  local vcBlock = MainWorkspace:GetBlockById(id)
  if not vcBlock then
    return
  end
  if param.dragInfo.pickInfo.mergeType == VisualCodeDef.merge.BE_PARAM or param.dragInfo.pickInfo.mergeType == VisualCodeDef.merge.BE_CHILD or param.dragInfo.pickInfo.mergeType == VisualCodeDef.merge.BE_NEXT or param.dragInfo.pickInfo.mergeType == VisualCodeDef.merge.BE_PRE or param.dragInfo.pickInfo.mergeType == VisualCodeDef.merge.BE_PARENT then
    AddOneTypeBlock("normal")
  elseif param.dragInfo.pickInfo.mergeType == VisualCodeDef.merge.BE_TRIGGER_CHILD then
    if vcBlock.blockType == VSBlockType.Event or vcBlock.blockType == VSBlockType.Function or vcBlock.blockType == VSBlockType.TriggerBlock then
      AddOneTypeBlock("event")
      self.forceBlockId = param.luaBlock.id
      self:RefreshEventBlocks(MainWorkspace:GetId())
    else
      AddOneTypeBlock("normal")
    end
  elseif param.dragInfo.pickInfo.mergeType ~= VisualCodeDef.merge.BE_DELETE and param.dragInfo.mergeType ~= VisualCodeDef.merge.BE_TRIGGER_CHILD then
    self:OnPlaceBlock(param)
    local typ = param.luaBlock.cfg.type
    if typ == VSBlockType.Event or typ == VSBlockType.Function or typ == VSBlockType.TriggerBlock then
      self.forceBlockId = param.luaBlock.id
      self:RefreshEventBlocks(MainWorkspace:GetId())
    end
  end
  if param.dragInfo.mergeType == VisualCodeDef.merge.BE_TRIGGER_CHILD then
  end
end

function VisualCodeArrangeWorkSpace:OnCreatePrefabBlocks(blockId)
  if not blockId then
    return
  end
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local vcBlock = MainWorkspace:GetBlockById(blockId)
  if vcBlock then
    if vcBlock.blockType ~= VSBlockType.Event and vcBlock.blockType ~= VSBlockType.Function and vcBlock.blockType ~= VSBlockType.TriggerBlock then
      MainWorkspace:AddNormalTopBlock(blockId)
    else
      MainWorkspace:AddEventTopBlock(blockId)
      self.forceBlockId = blockId
      self:RefreshEventBlocks(MainWorkspace:GetId())
    end
    if vcBlock then
      vcBlock:SetSyncPos(true)
    end
  end
end

function VisualCodeArrangeWorkSpace:OnPlaceBlock(param)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local ctrlId = param.luaBlock.id
  local vcBlock = MainWorkspace:GetBlockById(ctrlId)
  if not vcBlock then
    return
  end
  if vcBlock.blockType ~= VSBlockType.Event and vcBlock.blockType ~= VSBlockType.Function and vcBlock.blockType ~= VSBlockType.TriggerBlock then
    return
  end
  local eventTopBlocks = MainWorkspace:GetEventTopBlock()
  local beforeId
  for idx, id in ipairs(eventTopBlocks or {}) do
    if ctrlId ~= id then
      local curLuaNode = GetInst("VisualCodeCreater"):GetLuaNode(id)
      if curLuaNode then
        local pos = curLuaNode:GetPosition()
        if pos.y > param.dragInfo.stageLayerPos.y then
          MainWorkspace:DelEventTopBlock(ctrlId)
          break
        end
        beforeId = id
      end
    end
  end
  MainWorkspace:DelAllEventTopBlock(ctrlId)
  MainWorkspace:InsertEventTopBlock(ctrlId, beforeId)
end

function VisualCodeArrangeWorkSpace:OnNewBlock(param)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local topBlockDB = MainWorkspace:GetTopBlockDB()
  local id = param.luaBlock.id
  if param.dragInfo.mergeType == VisualCodeDef.merge.BE_CHILD or param.dragInfo.mergeType == VisualCodeDef.merge.BE_NEXT or param.dragInfo.mergeType == VisualCodeDef.merge.BE_PARAM then
    return
  end
  if topBlockDB[id] then
    local curLuaNode = GetInst("VisualCodeCreater"):GetLuaNode(param.luaBlock.id)
    if not curLuaNode then
      return
    end
    if curLuaNode.cfg.type ~= VSBlockType.Event and curLuaNode.cfg.type ~= VSBlockType.Function and curLuaNode.cfg.type ~= VSBlockType.TriggerBlock then
      MainWorkspace:AddNormalTopBlock(param.luaBlock.id)
      local block = MainWorkspace:GetBlockById(param.luaBlock.id)
      if block then
        block:SetSyncPos(true)
      end
      return
    end
    self.forceBlockId = param.luaBlock.id
    self:RefreshEventBlocks(MainWorkspace:GetId())
    local eventTopBlocks = MainWorkspace:GetEventTopBlock()
    if eventTopBlocks and #eventTopBlocks == 0 then
      MainWorkspace:InsertEventTopBlock(param.luaBlock.id, nil)
      local block = MainWorkspace:GetBlockById(param.luaBlock.id)
      if block then
        block:SetSyncPos(true)
      end
      return
    end
    local beforeId
    for idx, id in ipairs(eventTopBlocks or {}) do
      if id ~= param.luaBlock.id then
        local curLuaNode = GetInst("VisualCodeCreater"):GetLuaNode(id)
        if curLuaNode then
          local pos = curLuaNode:GetPosition()
          if pos.y > param.dragInfo.stageLayerPos.y then
            break
          end
        end
        beforeId = id
      end
    end
    MainWorkspace:InsertEventTopBlock(param.luaBlock.id, beforeId)
    local block = MainWorkspace:GetBlockById(param.luaBlock.id)
    if block then
      block:SetSyncPos(true)
    end
  end
end

function VisualCodeArrangeWorkSpace:ClassifyBlock(blockIds)
  if not blockIds then
    return {}, {}
  end
  local triggerBlocks = {}
  local eventBlocks = {}
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  for _, id in ipairs(blockIds) do
    local vcBlock = MainWorkspace:GetBlockById(id)
    if vcBlock then
      if vcBlock.blockType == VSBlockType.TriggerBlock then
        table.insert(triggerBlocks, id)
      else
        table.insert(eventBlocks, id)
      end
    end
  end
  return triggerBlocks, eventBlocks
end

function VisualCodeArrangeWorkSpace:ArrangeWorkSpace(cmdMG, cmdList, forceNormalBlocks)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local diffEventBlocks, diffNormalBlocks = MainWorkspace:LoadDiffBlocks()
  diffEventBlocks = MainWorkspace:SortOneTypeBlocks(diffEventBlocks)
  diffNormalBlocks = MainWorkspace:SortOneTypeBlocks(diffNormalBlocks)
  local triggerBlocks, eventBlocks = self:ClassifyBlock(diffEventBlocks)
  for _, id in ipairs(triggerBlocks or {}) do
    MainWorkspace:AddEventTopBlock(id)
  end
  for _, id in ipairs(eventBlocks or {}) do
    MainWorkspace:AddEventTopBlock(id)
  end
  for _, id in ipairs(diffNormalBlocks or {}) do
    MainWorkspace:AddNormalTopBlock(id)
  end
  local eventTopBlocks = MainWorkspace:GetEventTopBlock()
  local normalTopBlocks = MainWorkspace:GetNormalTopBlock()
  self:ArrangeBlocks(cmdList, cmdMG, eventTopBlocks, normalTopBlocks, nil, nil, eventTopBlocks)
  self.stageLayer:GetMidRect()
  self.stageLayer:NeedChangeSize(true)
  local eventTopBlocks = MainWorkspace:GetEventTopBlock()
  local normalTopBlocks = MainWorkspace:GetNormalTopBlock()
  local target = eventTopBlocks[1]
  if forceNormalBlocks and not target then
    target = normalTopBlocks[1]
  end
  if target then
    self.stageLayer:ForceBlock(target, nil, {notBlockAnimation = true})
  end
  self.stageLayer:SetBlockVisibleAtMoveStage()
  self:RefreshBlockNumber()
  self:RefreshAddBlockAndTemplateBtn()
end

function VisualCodeArrangeWorkSpace:ArrangeWorkSpaceRevert(forceNormalBlocks)
  self.stageLayer:GetMidRect()
  self.stageLayer:NeedChangeSize(true)
  local eventTopBlocks = MainWorkspace:GetEventTopBlock()
  local normalTopBlocks = MainWorkspace:GetNormalTopBlock()
  local target = eventTopBlocks[1]
  if forceNormalBlocks and not target then
    target = normalTopBlocks[1]
  end
  if target then
    self.stageLayer:ForceBlock(target, nil, {notBlockAnimation = true})
  end
  self.stageLayer:SetBlockVisibleAtMoveStage()
  self:RefreshBlockNumber()
  self:RefreshAddBlockAndTemplateBtn()
end

function VisualCodeArrangeWorkSpace:InitWorkSpace()
  if self:IsArrangeMode() then
    local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    local init = MainWorkspace:IsAlreadyArrange()
    if not init then
      MainWorkspace:SetAlreadyArrange(true)
    end
    local cmdMG = GetInst("VisualCodeCmdManager")
    local cmdList = cmdMG:NewCmdBranch()
    if not init then
      self:ArrangeWorkSpace(cmdMG, cmdList, true)
      return
    else
      local eventTopBlocks = MainWorkspace:GetEventTopBlock()
      local normalTopBlocks = MainWorkspace:GetNormalTopBlock()
      self:SetBlocksArrangePosition(cmdList, cmdMG, eventTopBlocks, normalTopBlocks)
      local diffEventBlocks, diffNormalBlocks = MainWorkspace:LoadDiffBlocks()
      diffEventBlocks = MainWorkspace:SortOneTypeBlocks(diffEventBlocks)
      diffNormalBlocks = MainWorkspace:SortOneTypeBlocks(diffNormalBlocks)
      local triggerBlocks, eventBlocks = self:ClassifyBlock(diffEventBlocks)
      diffEventBlocks = triggerBlocks
      for _, id in ipairs(eventBlocks) do
        table.insert(diffEventBlocks, id)
      end
      local eventBeforeId = eventTopBlocks[1]
      if eventTopBlocks and 0 < #eventTopBlocks then
        eventBeforeId = eventTopBlocks[#eventTopBlocks]
      end
      local copyBlocks = deep_copy_table(eventTopBlocks)
      for _, id in ipairs(diffEventBlocks or {}) do
        table.insert(copyBlocks, id)
      end
      self:ArrangeBlocks(cmdList, cmdMG, diffEventBlocks, {}, eventBeforeId, nil, copyBlocks)
      self:SetBlocksPosition(cmdList, cmdMG, {}, diffNormalBlocks)
      for _, id in ipairs(diffEventBlocks or {}) do
        MainWorkspace:AddEventTopBlock(id)
      end
      for _, id in ipairs(diffNormalBlocks or {}) do
        MainWorkspace:AddNormalTopBlock(id)
      end
      self.stageLayer:GetMidRect()
      self.stageLayer:NeedChangeSize(true)
      local eventTopBlocks = MainWorkspace:GetEventTopBlock()
      local normalTopBlocks = MainWorkspace:GetNormalTopBlock()
      local target = eventTopBlocks[1]
      if target then
        self.stageLayer:ForceBlock(target, nil, {notBlockAnimation = true})
      end
      self.stageLayer:SetBlockVisibleAtMoveStage()
      self:RefreshBlockNumber()
      self:RefreshAddBlockAndTemplateBtn()
    end
  end
end

function VisualCodeArrangeWorkSpace:RefreshAllEventBlocks()
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local topBlockDB = MainWorkspace:GetEventTopBlock()
  local firstId = topBlockDB[1]
  if firstId then
    self:RefreshEventBlocks(MainWorkspace:GetId())
  else
    self:RefreshBlockNumber()
    self:RefreshAddBlockAndTemplateBtn()
  end
end

function VisualCodeArrangeWorkSpace:GetTopBlockPosition(blockIds, offsetY)
  offsetY = offsetY or 50
  local nextPos = {x = 0, y = 0}
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local mapBlocks = {}
  local blocks = {}
  for idx, id in ipairs(blockIds or {}) do
    local curLuaNode = GetInst("VisualCodeCreater"):GetLuaNode(id)
    if curLuaNode then
      table.insert(blocks, {
        id = id,
        x = nextPos.x,
        y = nextPos.y
      })
      mapBlocks[id] = {
        id = id,
        x = nextPos.x,
        y = nextPos.y
      }
      nextPos.y = nextPos.y + curLuaNode:GetLinkHeight() + offsetY
    end
  end
  return blocks, mapBlocks
end

function VisualCodeArrangeWorkSpace:GetLinkBlockPosition(beforeId, currentId)
  if not currentId then
    return
  end
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local curLuaNode = GetInst("VisualCodeCreater"):GetLuaNode(currentId)
  if not curLuaNode then
    return
  end
  local x = 0
  local y = 0
  local isEvent = curLuaNode.cfg.type == VSBlockType.Event or curLuaNode.cfg.type == VSBlockType.Function or curLuaNode.cfg.type == VSBlockType.TriggerBlock
  if not beforeId then
    if isEvent then
      return x, y
    else
      local eventTopBlocks = MainWorkspace:GetEventTopBlock()
      if #eventTopBlocks == 0 then
        return x, y
      else
        local firstId = eventTopBlocks[1]
        local luaScript = GetInst("VisualCodeCreater"):GetLuaNode(firstId)
        if not luaScript then
          return
        end
        x = luaScript:GetLinkWidth() + 50
        return x, y
      end
    end
  end
  local beforeLuaNode = GetInst("VisualCodeCreater"):GetLuaNode(beforeId)
  if not beforeLuaNode then
    return
  end
  local offsetY = 50
  if not isEvent then
    offsetY = 30
  end
  local pos = beforeLuaNode:GetPosition()
  y = beforeLuaNode:GetLinkHeight() + pos.y + offsetY
  return pos.x, y
end

function VisualCodeArrangeWorkSpace:GetNormalBlockOffsetX(eventBlocks, normalBlocks)
  local height = 0
  for _, id in ipairs(normalBlocks or {}) do
    local luaScript = GetInst("VisualCodeCreater"):GetLuaNode(id)
    if luaScript then
      height = height + luaScript:GetLinkHeight() + 30
    end
  end
  local curHeight = 0
  local offsetX = 0
  for _, id in ipairs(eventBlocks or {}) do
    local luaScript = GetInst("VisualCodeCreater"):GetLuaNode(id)
    if luaScript then
      if height <= curHeight then
        break
      end
      local width = luaScript:GetLinkWidth() + 50
      if offsetX < width then
        offsetX = width
      end
      curHeight = curHeight + luaScript:GetLinkHeight() + 50
    end
  end
  return offsetX
end

function VisualCodeArrangeWorkSpace:GetFirstBlockPos()
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local topBlocks = MainWorkspace:GetEventTopBlock() or {}
  if 0 < #topBlocks then
    local id = topBlocks[1]
    local vcBlock = MainWorkspace:GetBlockById(id)
    if vcBlock then
      local x, y = vcBlock:GetArrangeBlockPostion()
      if x and y then
        return {x = x, y = y}
      end
    end
  end
  local diffEventBlocks, diffNormalBlocks = MainWorkspace:LoadDiffBlocks()
  diffEventBlocks = diffEventBlocks or {}
  if 0 < #diffEventBlocks then
    local id = diffEventBlocks[1]
    local vcBlock = MainWorkspace:GetBlockById(id)
    if vcBlock then
      local x, y = vcBlock:GetArrangeBlockPostion()
      if x and y then
        return {x = x, y = y}
      end
    end
  end
  return {x = 0, y = 0}
end

function VisualCodeArrangeWorkSpace:ArrangeBlocks(cmdList, cmdMG, eventBlocks, normalTopBlocks, eventBeforeId, normalBeforeId, allBlocks)
  if not cmdList or not cmdMG then
    return
  end
  local pos = self:GetFirstBlockPos()
  local blocks, mapBlocks = self:GetTopBlockPosition(allBlocks or {}, 50)
  for _, id in ipairs(eventBlocks or {}) do
    if mapBlocks[id] and id ~= self.dragBlockId then
      local block = mapBlocks[id]
      cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(block.id))
      cmdList:AddAndExecteSubCmd(cmdMG:BeTopBlock(block.id, pos.x + block.x, pos.y + block.y))
    end
  end
  local blocks, mapBlocks = self:GetTopBlockPosition(normalTopBlocks or {}, 30)
  local offsetX = self:GetNormalBlockOffsetX(allBlocks, normalTopBlocks)
  for _, id in ipairs(normalTopBlocks or {}) do
    if mapBlocks[id] then
      local block = mapBlocks[id]
      cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(id))
      cmdList:AddAndExecteSubCmd(cmdMG:BeTopBlock(id, pos.x + offsetX, pos.y + block.y))
    end
  end
end

function VisualCodeArrangeWorkSpace:ConvertToFreeMode()
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local eventTopBlocks = MainWorkspace:GetEventTopBlock() or {}
  local normalTopbBlocks = MainWorkspace:GetNormalTopBlock() or {}
  local topBlockDB = MainWorkspace:GetTopBlockDB() or {}
  self:SyncBlocksPosition(eventTopBlocks or {})
  self:SyncBlocksPosition(normalTopbBlocks or {})
  local triggerId
  for _, vcBlock in pairs(topBlockDB) do
    if vcBlock and vcBlock.blockType and vcBlock.blockType == VSBlockType.TriggerBlock then
      triggerId = vcBlock:GetId()
      break
    end
  end
  self.stageLayer:GetMidRect()
  self.stageLayer:NeedChangeSize(true)
end

function VisualCodeArrangeWorkSpace:SyncBlocksPosition(blockIds)
  local cmdMG = GetInst("VisualCodeCmdManager")
  local cmdList = cmdMG:NewCmdBranch()
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  for _, id in ipairs(blockIds) do
    local vcBlock = MainWorkspace:GetBlockById(id)
    if vcBlock then
      if vcBlock:GetSyncPos() then
        local x, y = vcBlock:GetArrangeBlockPostion()
        vcBlock:SetPos(x, y)
        vcBlock:SetSyncPos(false)
      end
      local x, y = vcBlock:GetPos()
      if x and y then
        cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(id))
        cmdList:AddAndExecteSubCmd(cmdMG:BeTopBlock(id, x, y))
      end
    end
  end
end

function VisualCodeArrangeWorkSpace:SetBlocksArrangePosition(cmdList, cmdMG, eventTopBlocks, normalTopBlocks)
  if not cmdList or not cmdMG then
    return
  end
  local beforeId
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  for idx, id in ipairs(eventTopBlocks or {}) do
    local vcBlock = MainWorkspace:GetBlockById(id)
    if vcBlock then
      local x, y = vcBlock:GetArrangeBlockPostion()
      if x and y then
        beforeId = id
        cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(id))
        cmdList:AddAndExecteSubCmd(cmdMG:BeTopBlock(id, x, y))
      end
    end
  end
  beforeId = nil
  for idx, id in ipairs(normalTopBlocks or {}) do
    local vcBlock = MainWorkspace:GetBlockById(id)
    if vcBlock then
      local x, y = vcBlock:GetArrangeBlockPostion()
      if x and y then
        beforeId = id
        cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(id))
        cmdList:AddAndExecteSubCmd(cmdMG:BeTopBlock(id, x, y))
      end
    end
  end
end

function VisualCodeArrangeWorkSpace:SetBlocksPosition(cmdList, cmdMG, eventTopBlocks, normalTopBlocks)
  if not cmdList or not cmdMG then
    return
  end
  local beforeId
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  for idx, id in ipairs(eventTopBlocks or {}) do
    local vcBlock = MainWorkspace:GetBlockById(id)
    if vcBlock then
      local x, y = vcBlock:GetArrangeBlockPostion()
      if x and y then
        beforeId = id
        cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(id))
        cmdList:AddAndExecteSubCmd(cmdMG:BeTopBlock(id, x, y))
      end
    end
  end
  beforeId = nil
  for idx, id in ipairs(normalTopBlocks or {}) do
    local vcBlock = MainWorkspace:GetBlockById(id)
    if vcBlock then
      local x, y = vcBlock:GetPos()
      if x and y then
        beforeId = id
        cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(id))
        cmdList:AddAndExecteSubCmd(cmdMG:BeTopBlock(id, x, y))
      end
    end
  end
end

function VisualCodeArrangeWorkSpace:GetBeforeId(blockId, gpos)
  if not blockId or not gpos then
    return
  end
  local idx = -1
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local eventTopBlocks = MainWorkspace:GetEventTopBlock() or {}
  for i = #eventTopBlocks, 1, -1 do
    local id = eventTopBlocks[i]
    if id ~= blockId then
      local curLuaNode = GetInst("VisualCodeCreater"):GetLuaNode(id)
      if curLuaNode then
        local pos = curLuaNode.uiNode:localToGlobal({x = 0, y = 0})
        if pos.y < gpos.y then
          return id
        end
      end
    end
  end
end

function VisualCodeArrangeWorkSpace:RefreshNormalBlocks(blockIds, workspaceId)
  if not blockIds or not workspaceId then
    return
  end
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local tmp = {}
  for _, id in ipairs(blockIds or {}) do
    local vcBlock = MainWorkspace:GetBlockById(id)
    if vcBlock and vcBlock.blockType ~= VSBlockType.Event and vcBlock.blockType ~= VSBlockType.Function and vcBlock.blockType ~= VSBlockType.TriggerBlock then
      table.insert(tmp, id)
    end
  end
  self.updateNormalTopBlocks = {blockIds = tmp, workspaceId = workspaceId}
end

function VisualCodeArrangeWorkSpace:RefreshEventBlocks(workspaceId)
  if not workspaceId then
    return
  end
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local eventTopBlocks = MainWorkspace:GetEventTopBlock()
  self.updateEventTopblocks = {workspaceId = workspaceId, blockIds = eventTopBlocks}
end

function VisualCodeArrangeWorkSpace:RefreshEventBlocksById(blockId, workspaceId)
  if self.updateEventTopblocks and self.updateEventTopblocks.blockIds then
    for _, id in ipairs(self.updateEventTopblocks.blockIds or {}) do
      if id == blockId then
        return
      end
    end
  end
  if not blockId or not workspaceId then
    return
  end
  local idx = -1
  local blocks = {}
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local eventTopBlocks = MainWorkspace:GetEventTopBlock()
  for i, id in ipairs(eventTopBlocks or {}) do
    if blockId == id then
      idx = i
    elseif -1 < idx then
      table.insert(blocks, id)
    end
  end
  if idx == -1 then
    self.updateEventTopblocks = {}
    return
  end
  self.updateEventTopblocks = {workspaceId = workspaceId, blockIds = blocks}
end

function VisualCodeArrangeWorkSpace:OnRefreshEventBlocks()
  if not (self.updateEventTopblocks and self.updateEventTopblocks.blockIds) or not self.updateEventTopblocks.workspaceId then
    return
  end
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  if not MainWorkspace or self.updateEventTopblocks.workspaceId ~= MainWorkspace:GetId() then
    self.updateEventTopblocks = {}
    return
  end
  local cmdMG = GetInst("VisualCodeCmdManager")
  local cmdList = cmdMG:NewCmdBranch()
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local eventTopBlocks = MainWorkspace:GetEventTopBlock()
  self:ArrangeBlocks(cmdList, cmdMG, self.updateEventTopblocks.blockIds or {}, {}, beforeId, nil, eventTopBlocks)
  if self.forceBlockId then
    self.stageLayer:ForceBlock(self.forceBlockId, nil, {notBlockAnimation = true})
  end
  self.stageLayer:SetBlockVisibleAtMoveStage()
  self.forceBlockId = nil
  self.updateEventTopblocks = {}
  self:RefreshBlockNumber()
  self:RefreshAddBlockAndTemplateBtn()
end

function VisualCodeArrangeWorkSpace:OnRefreshNormalBlocks()
  if not (self.updateNormalTopBlocks and self.updateNormalTopBlocks.blockIds) or not self.updateNormalTopBlocks.workspaceId then
    return
  end
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  if not MainWorkspace or self.updateNormalTopBlocks.workspaceId ~= MainWorkspace:GetId() then
    self.updateNormalTopBlocks = {}
    return
  end
  for _, id in ipairs(self.updateNormalTopBlocks.blockIds or {}) do
    local vcBlock = MainWorkspace:GetBlockById(id)
    if not vcBlock then
      self.updateNormalTopBlocks = {}
      return
    end
  end
  local cmdMG = GetInst("VisualCodeCmdManager")
  local cmdList = cmdMG:NewCmdBranch()
  self:ArrangeBlocks(cmdList, cmdMG, {}, self.updateNormalTopBlocks.blockIds or {}, nil, nil, {})
  self.updateNormalTopBlocks = {}
end

function VisualCodeArrangeWorkSpace:IsArrangeMode()
  local localMode = getkv("WorkspaceArrangeMode")
  local remoteMode = UGCGetInst("UGCRemoteConfig"):GetIsWorkSpaceArrangeMode()
  if localMode == nil then
    return remoteMode
  else
    return localMode
  end
end

function VisualCodeArrangeWorkSpace:SetArrangeMode(b)
  self.arrangeMode = b
  setkv("WorkspaceArrangeMode", b)
end

function VisualCodeArrangeWorkSpace:IsReadMode()
  return self.readMode
end

function VisualCodeArrangeWorkSpace:SetReadMode(b)
  self.readMode = b
end

function VisualCodeArrangeWorkSpace:RefreshBlockNumber()
  if not self:IsArrangeMode() then
    self.blockNumber:setVisible(false)
    return
  end
  self.blockNumber:setVisible(true)
  local blockParent = self.blockNumber:getChild("blockParent")
  if not blockParent then
    return
  end
  local childs = blockParent:getChildren()
  for _, child in ipairs(childs) do
    child:setVisible(false)
  end
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local topBlocks = MainWorkspace:GetEventTopBlock() or {}
  for index, id in ipairs(topBlocks) do
    local component = self.eventNumberList[index]
    if not component then
      component = UIPackage:createObject("ugc_visualcode", "eventNumber")
      self.eventNumberList[index] = component
      blockParent:addChild(component)
    end
    component:setVisible(true)
    local text = component:getChild("text")
    text:setText(tostring(index))
    local curLuaNode = GetInst("VisualCodeCreater"):GetLuaNode(id)
    if curLuaNode then
      local gpos = curLuaNode.uiNode:localToGlobal({x = 0, y = 0})
      local pos = blockParent:globalToLocal({
        x = 0,
        y = gpos.y
      })
      component:setPosition(25, pos.y)
    end
  end
  self:ApendBlockNumber()
end

function VisualCodeArrangeWorkSpace:ApendBlockNumber()
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local topBlocks = MainWorkspace:GetEventTopBlock() or {}
  local len = #topBlocks
  local blockParent = self.blockNumber:getChild("blockParent")
  if not blockParent then
    return
  end
  local component = self.eventNumberList[len + 1]
  if not component then
    component = UIPackage:createObject("ugc_visualcode", "eventNumber")
    self.eventNumberList[len + 1] = component
    blockParent:addChild(component)
  end
  component:setVisible(true)
  local text = component:getChild("text")
  text:setText(tostring(len + 1))
  if len == 0 then
    local gpos = blockParent:globalToLocal({x = 240, y = 60})
    component:setPosition(25, gpos.y)
  else
    local id = topBlocks[len]
    local curLuaNode = GetInst("VisualCodeCreater"):GetLuaNode(id)
    if curLuaNode then
      local height = curLuaNode:GetLinkHeight() + 50
      local gpos = curLuaNode.uiNode:localToGlobal({x = 0, y = height})
      local pos = blockParent:globalToLocal(gpos)
      component:setPosition(25, pos.y)
    end
  end
end

function VisualCodeArrangeWorkSpace:RefreshAddBlockAndTemplateBtn()
  self.addBlockBtn:setVisible(false)
  self.addTemplateBtn:setVisible(false)
  if not self:IsArrangeMode() then
    return
  end
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local topBlocks = MainWorkspace:GetEventTopBlock() or {}
  local normalTopBlocks = MainWorkspace:GetNormalTopBlock() or {}
  local topBlockDB = MainWorkspace:GetTopBlockDB() or {}
  local count = 0
  for key, value in pairs(topBlockDB) do
    count = count + 1
  end
  if #topBlocks == 0 and #normalTopBlocks == 0 and count == 0 then
    self.addTemplateBtn:setVisible(true)
    local pos = self.stageLayer.root:globalToLocal({x = 240, y = 60})
    self.addTemplateBtn:setPosition(pos.x, pos.y)
  else
    self.addBlockBtn:setVisible(true)
    if 0 < #topBlocks then
      local firstBlockPos = self:GetFirstBlockPos()
      local blocks, _ = self:GetTopBlockPosition(topBlocks, 50) or {}
      if 0 < #blocks then
        local block = blocks[#blocks]
        local curLuaNode = GetInst("VisualCodeCreater"):GetLuaNode(block.id)
        if curLuaNode then
          local height = curLuaNode:GetLinkHeight()
          local gpos = self.stageLayer.blockRoot:localToGlobal({
            x = firstBlockPos.x,
            y = firstBlockPos.y + block.y + height + 50
          })
          local pos = self.stageLayer.root:globalToLocal(gpos)
          self.addBlockBtn:setPosition(pos.x, pos.y)
        end
      end
    else
      local pos = self.stageLayer.root:globalToLocal({x = 240, y = 60})
      self.addBlockBtn:setPosition(pos.x, pos.y)
    end
  end
end

function VisualCodeArrangeWorkSpace:CopyBlock(id, beforeId)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local vcBlock = MainWorkspace:GetBlockById(id)
  if not vcBlock then
    return
  end
  local topBlockDB = MainWorkspace:GetTopBlockDB()
  if topBlockDB[id] then
    if vcBlock.blockType == VSBlockType.Event or vcBlock.blockType == VSBlockType.Function or vcBlock.blockType == VSBlockType.TriggerBlock then
      MainWorkspace:InsertEventTopBlock(id, beforeId)
      self.forceBlockId = id
      self:RefreshEventBlocks(MainWorkspace:GetId())
    else
      MainWorkspace:AddNormalTopBlock(id)
    end
    local block = MainWorkspace:GetBlockById(id)
    if block then
      block:SetSyncPos(true)
    end
  end
end

function VisualCodeArrangeWorkSpace:RecordFirstPos()
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local eventTopBlocks = MainWorkspace:GetEventTopBlock() or {}
  if #eventTopBlocks == 0 then
    return
  end
  local id = eventTopBlocks[1]
  local curLuaNode = GetInst("VisualCodeCreater"):GetLuaNode(id)
  if curLuaNode then
    self.firstPos = curLuaNode.uiNode:localToGlobal({x = 0, y = 0})
  end
end

function VisualCodeArrangeWorkSpace:ResetFirstPos()
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local eventTopBlocks = MainWorkspace:GetEventTopBlock() or {}
  if #eventTopBlocks == 0 then
    return
  end
  local id = eventTopBlocks[1]
  if self.firstPos then
    self.stageLayer:ForceBlock(id, {
      x = self.firstPos.x,
      y = self.firstPos.y
    }, {notBlockAnimation = true})
    self.firstPos = nil
  end
end

function VisualCodeArrangeWorkSpace:IsShowSelectExt()
  return self.addBlockBtnSel
end

function VisualCodeArrangeWorkSpace:Debug()
  if not self:IsArrangeMode() then
    return
  end
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local topBlockDB = MainWorkspace:GetTopBlockDB()
  local eventTopBlocks = MainWorkspace:GetEventTopBlock() or {}
  local normalTopBlocks = MainWorkspace:GetNormalTopBlock() or {}
  local allCount = 0
  for _, id in pairs(topBlockDB) do
    allCount = allCount + 1
  end
  if allCount ~= #eventTopBlocks + #normalTopBlocks then
    MiniLog(string.format(">>>> @todo allCount:%d eventTopBlocks:%d normalTopBlocks:%d", allCount, #eventTopBlocks, #normalTopBlocks))
    return
  end
  for idx, id in ipairs(eventTopBlocks) do
    if not topBlockDB[id] then
      MiniLog(string.format(">>>> @todo topBlockDB not find id:%s", id))
      return
    end
  end
  for idx, id in ipairs(normalTopBlocks) do
    if not topBlockDB[id] then
      MiniLog(string.format(">>>> @todo topBlockDB not find id:%s", id))
      return
    end
  end
end

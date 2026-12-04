local VisualCodeStageLayer = ClassEx("VisualCodeStageLayer")

function VisualCodeStageLayer:Create(param)
  return ClassList.VisualCodeStageLayer.new(param)
end

function VisualCodeStageLayer:Init(param)
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self.curShowWorkSpaceId = 0
  self.needReloadWorkSpace = false
  self.curScale = 1
  self.bgMaxScale = 1.5
  self.bgMinScale = 0.1
  self.touchPos = {}
  self.touchIds = {}
  self.isMultTouch = false
  self.isTouchBegin = false
  self.beginPos = nil
  self.rootPos = nil
  self.multTouchBeginScale = 1
  self.btnStepScale = 0.1
  self.workSpaceIsInit = false
  self.resetWorkSpaceRootPos = false
  self.recordMidLocalPos = nil
  self.recordTargetGlobalPos = nil
  self.waitForInitOk = {}
  self.rangeUpdated = false
  self.isNoBlock = true
  self._isRemove = false
  self.fullScreenSize = GetInst("VisualCodeInterface"):GetBaseSize()
  self.bgSize = {
    width = self.fullScreenSize.width,
    height = self.fullScreenSize.height
  }
  self.root = param.root
  self._canMouseWheel = true
  self.defaultMidRect = {
    minX = 0,
    minY = 0,
    maxX = 0,
    maxY = 0,
    siginWidth = 0,
    siginHeight = 0,
    contentWidth = self.bgSize.width,
    contentHeight = self.bgSize.height
  }
  self.midRect = self.defaultMidRect
  self.blockRoot = GComponent:create()
  self.root:addChild(self.blockRoot)
  self.blockRoot:setName("BlockRootNode")
  self.blockRoot:setPosition(self.bgSize.width / 2, self.bgSize.height / 2)
  local bg = self.root:getChild("n1")
  bg:setSize(math.pow(2, 31), math.pow(2, 31))
  GetInst("MiniUIEventDispatcher"):addEventListener(self.blockRoot, UIEventType_Exit, cc.handler(self, function(this)
    self:StopAdjustTimer(true)
  end), 103)
  GetInst("CommentsCreator"):SetGlobalCommentsRoot({
    blockParent = self.blockRoot,
    touchParent = param.touchNode
  })
end

function VisualCodeStageLayer:OnRefresh(params)
  if self.root and not tolua.isnull(self.root) and self.blockRoot and not tolua.isnull(self.blockRoot) then
    self._isRemove = false
    self:InitWorkSpace(params)
    self:RegisetEvent()
  end
end

function VisualCodeStageLayer:OnReset()
end

function VisualCodeStageLayer:SetScreenSize()
  if self.root and not tolua.isnull(self.root) and self.blockRoot and not tolua.isnull(self.blockRoot) then
    self.fullScreenSize = GetInst("VisualCodeInterface"):GetBaseSize()
    local oldCurScale = self.curScale
    if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
      local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
      oldCurScale = MainWorkspace:GetArrangeScale()
    end
    self.curScale = 1
    self:GetMidRect(true)
    self:SetRootScale(oldCurScale)
  end
end

function VisualCodeStageLayer:InitWorkSpace(params)
  if tolua.isnull(self.blockRoot) then
    return
  end
  self.workSpaceIsInit = false
  local visualCodeCreater = GetInst("VisualCodeCreater")
  GetInst("VisualCodeInterface"):SetWorkSpaceInit(false)
  visualCodeCreater:ResetBlockCount()
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  if not MainWorkspace then
    print("not found the main workSpace")
  end
  local tmpWorkSpaceId = MainWorkspace:GetId()
  MiniLog(string.format("[VisualCodeStageLayer:InitWorkSpace] %s %s", self.curShowWorkSpaceId, tmpWorkSpaceId))
  if self.curShowWorkSpaceId == tmpWorkSpaceId and not self.needReloadWorkSpace and not params.forceBlockId then
    GetInst("VisualCodeInterface"):SetWorkSpaceInit(true)
    self.workSpaceIsInit = true
    return
  end
  local x, y = MainWorkspace:GetPosition()
  local arrangeX, arrangeY = MainWorkspace:GetArrangePosition()
  local oldArrangeBlockX, oldArrangeBlockY = MainWorkspace:GetArrangeBlockRootPos()
  local oldBlockX, oldBlockY = MainWorkspace:GetBlockRootPos()
  self.curShowWorkSpaceId = tmpWorkSpaceId
  self.blockRoot:removeChildren()
  visualCodeCreater:Clear()
  GetInst("CommentsCreator"):Clear()
  GetInst("CommentsCreator"):LoadGlobalCommentsFromDB()
  local cfgs = GetInst("VisualCodeDataManager"):MakeCfg(MainWorkspace)
  GetInst("VisualCodeArrangeWorkSpace"):RefreshAddBlockAndTemplateBtn()
  threadpool:work(function()
    ShowLoadLoopFrame2(true, "VisualCodeStageLayer::InitWorkSpace", 10)
    threadpool:wait(0.01)
    local maxPos = math.pow(2, 30)
    local posX, poY = 300, 30
    GetInst("VisualCodeInterface"):SetPicPrepareDataTime(1)
    if tolua.isnull(self.blockRoot) then
      self:FinishWaitInitWork()
      HideLoadLoopFrame2()
      MiniLog("VisualCodeStageLayer self.blockRoot isnull ")
      return
    end
    self.blockRoot:setVisible(false)
    for key, cfg in pairs(cfgs) do
      if self._isRemove then
        return
      end
      local luaNode = visualCodeCreater:CreateNodeByParam(self.blockRoot, cfg)
      if luaNode then
        local height = luaNode:GetSize().height
        if cfg.x and maxPos < math.abs(cfg.x) then
          cfg.x = 0
          local block = MainWorkspace:GetBlockById(cfg.id)
          if block then
            block:SetPos(cfg.x, cfg.y)
          end
        end
        if cfg.y and maxPos < math.abs(cfg.y) then
          cfg.y = 0
          local block = MainWorkspace:GetBlockById(cfg.id)
          if block then
            block:SetPos(cfg.x, cfg.y)
          end
        end
        if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() and cfg.arrange then
          luaNode:SetPosition(cfg.arrange.x or cfg.x or 0, cfg.arrange.y or cfg.y or 0)
          luaNode:RefreshLink(cfg.arrange.x or cfg.y or 0, cfg.arrange.y or cfg.y or 0)
        else
          luaNode:SetPosition(cfg.x or 0, cfg.y or 0)
          luaNode:RefreshLink(cfg.x or 0, cfg.y or 0)
        end
        poY = poY + height + 20
        luaNode:SetKeyVal(VisualCodeDef.blockFlgKey.touchDrag, true)
        luaNode:PrepareTriggerRect()
        luaNode:SyncStageLayerRect()
        visualCodeCreater:WaitWhenSpaceInit()
        luaNode:OnRefreshBlockRoot()
      end
    end
    self.blockRoot:setVisible(true)
    MiniLog(string.format("workspace id = %s, block num = %d", tmpWorkSpaceId, table.num_pairs(cfgs)))
    self.workSpaceIsInit = true
    GetInst("VisualCodeInterface"):SetWorkSpaceInit(true)
    GetInst("VisualCodeInterface"):SetPicPrepareDataTime(nil)
    self:GetMidRect()
    self._msgHandler:dispatcher(VisualCodeDef.msg.CHANGE_GUIDE_POS, {pos1 = true})
    local scale = MainWorkspace:GetScale() or 1
    local globalScale = GetInst("VisualCodeInterface"):GetScale()
    if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
      local scale = MainWorkspace:GetArrangeScale() or 1
      self:SetRootScale(scale, nil)
    else
      self:SetRootScale(scale, nil)
    end
    local init = MainWorkspace:IsAlreadyArrange()
    if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
      if init then
        local eventTopBlocks = MainWorkspace:GetEventTopBlock() or {}
        local oldEventCount = #eventTopBlocks
        GetInst("VisualCodeArrangeWorkSpace"):InitWorkSpace()
        local eventTopBlocks = MainWorkspace:GetEventTopBlock() or {}
        local curEventCount = #eventTopBlocks
        local scale = MainWorkspace:GetArrangeScale() or 1
        local curBlockX, curBlockY = self:GetBlockRootPos()
        local diffX = (curBlockX - oldArrangeBlockX) * scale
        local diffY = (curBlockY - oldArrangeBlockY) * scale
        if oldEventCount == 0 and 0 < curEventCount then
        else
          arrangeX = arrangeX or 0
          arrangeY = arrangeY or 0
          self:SetRootPos(arrangeX - diffX, arrangeY - diffY)
        end
      else
        local scale = MainWorkspace:GetArrangeScale() or 1
        self:SetRootScale(scale, nil)
        GetInst("VisualCodeArrangeWorkSpace"):InitWorkSpace()
      end
    elseif oldBlockX and oldBlockY then
      local scale = MainWorkspace:GetScale() or 1
      local curBlockX, curBlockY = self:GetBlockRootPos()
      local diffX = (curBlockX - oldBlockX) * scale
      local diffY = (curBlockY - oldBlockY) * scale
      self:SetRootPos(x - diffX, y - diffY)
    elseif x and y then
      self:SetRootPos(x, y)
    elseif arrangeX and arrangeY and oldArrangeBlockX and oldArrangeBlockY then
      local scale = MainWorkspace:GetArrangeScale() or 1
      self:SetRootScale(scale)
      self:GetMidRect()
      local curBlockX, curBlockY = self:GetBlockRootPos()
      local diffX = curBlockX - oldArrangeBlockX
      local diffY = curBlockY - oldArrangeBlockY
      self:SetRootPos(arrangeX - diffX, arrangeY - diffY)
    else
      self:SetRootPos(x, y)
    end
    if MainWorkspace:GetModifyTime() == 0 then
      self:ArrangeWorkSpace(true)
      MainWorkspace:SetModifyTime(os.time())
      print("[VisualCodeStageLayer:InitWorkSpace] ArrangeWorkSpace")
    elseif params and params.forceBlockId then
      self:ForceBlock1(params.forceBlockId)
    else
      self:SetBlockVisibleAtMoveStage()
    end
    self:FinishWaitInitWork()
    HideLoadLoopFrame2()
  end)
end

function VisualCodeStageLayer:FinishWaitInitWork()
  for _, callBack in pairs(self.waitForInitOk) do
    if type(callBack) == "function" then
      callBack()
    end
  end
  self.waitForInitOk = {}
end

function VisualCodeStageLayer:InsertWaitInitWork(callBack)
  table.insert(self.waitForInitOk, callBack)
end

function VisualCodeStageLayer:GlobalPosToLocal(tab)
  if not tab then
    return
  end
  
  local function func(posTab)
    for key, value in pairs(posTab) do
      if type(value) == "table" then
        if value.x and value.y then
          posTab[key] = self.blockRoot:globalToLocal(value)
        else
          func(value)
        end
      end
    end
  end
  
  func(tab)
end

function VisualCodeStageLayer:SetCurrentWindowRect()
  local leftTop = self.blockRoot:globalToLocal({x = 0, y = -80})
  local rightBottom = self.blockRoot:globalToLocal({
    x = self.fullScreenSize.width,
    y = self.fullScreenSize.height + 80
  })
  local windowRect = {
    {
      x = leftTop.x,
      y = leftTop.y
    },
    {
      x = rightBottom.x,
      y = rightBottom.y
    }
  }
  GetInst("VisualCodeUIHelper"):SetWindowRect(windowRect)
end

function VisualCodeStageLayer:OnRemove()
  self._isRemove = true
  self._msgHandler:unregByEventTab(self._EventList)
  self:StopAdjustTimer()
  self:CancelMoveAnimation()
end

function VisualCodeStageLayer:AddBlock(block)
  if block then
    block:AddTo(self.blockRoot)
    local scale = GetInst("VisualCodeInterface"):GetScale()
    block:SetScale(scale, scale)
    block:SetKeyVal(VisualCodeDef.blockFlgKey.touchDrag, true)
  end
end

function VisualCodeStageLayer:DragBlockMove(luaBlock, dragInfo)
  luaBlock:GlobalDrageTriggerRect()
  local oldTargetLuaBlock = dragInfo.targetLuaBlock
  local oldextendParam = dragInfo.extendParam
  local oldMergeType = dragInfo.mergeType
  if dragInfo.mergeType ~= VisualCodeDef.merge.NONE and dragInfo.targetLuaBlock and (dragInfo.targetLuaBlock:GetBlockType() == VSBlockType.ConditionElse or dragInfo.targetLuaBlock:GetBlockType() == VSBlockType.Condition) then
    dragInfo.mergeType = VisualCodeDef.merge.NONE
  else
    oldTargetLuaBlock = nil
  end
  if dragInfo.mergeType and dragInfo.mergeType ~= VisualCodeDef.merge.NONE and dragInfo.mergeType ~= VisualCodeDef.merge.BE_DELETE and dragInfo.targetLuaBlock then
    dragInfo.targetLuaBlock:MergeHold(luaBlock, dragInfo)
  else
    local childrens = self.blockRoot:getChildren()
    for idx = #childrens, 1, -1 do
      local child = childrens[idx]
      local luaNode = child.luaScript
      if luaNode and luaNode:GetUiNode() and luaNode:GetUiNode():isVisible() then
        local range1 = luaNode.rangRect
        local range2 = luaBlock.drgeTriggerInfo and luaBlock.drgeTriggerInfo.range
        if range1 and range2 and luaBlock:TriggerRectCheck(range1, range2, 40) and luaNode:MergeWith(luaBlock, dragInfo) then
          if oldTargetLuaBlock and oldTargetLuaBlock.ClearTempBlock and (oldTargetLuaBlock ~= dragInfo.targetLuaBlock or oldMergeType ~= dragInfo.mergeType or oldextendParam ~= nil and oldextendParam ~= dragInfo.extendParam) then
            oldTargetLuaBlock:ClearTempBlock()
          end
          break
        end
      end
    end
  end
  if dragInfo.targetLuaBlock then
    if dragInfo.mergeType ~= VisualCodeDef.merge.NONE then
      if dragInfo.mergeType == VisualCodeDef.merge.BE_TRIGGER_CHILD and dragInfo.targetLuaBlockParent then
        dragInfo.targetLuaBlockParent:CreateTempBlock(dragInfo)
      elseif dragInfo.targetLuaBlock.CreateTempBlock then
        dragInfo.targetLuaBlock:CreateTempBlock(dragInfo)
      end
    else
      if dragInfo.targetLuaBlockParent and dragInfo.targetLuaBlockParent.ClearTempBlock then
        dragInfo.targetLuaBlockParent:ClearTempBlock()
      elseif dragInfo.targetLuaBlock.ClearTempBlock then
        dragInfo.targetLuaBlock:ClearTempBlock()
      end
      dragInfo.targetLuaBlockParent = nil
      dragInfo.targetLuaBlock = nil
    end
  end
end

function VisualCodeStageLayer:AcceptDragBlock(luaBlock, dragInfo)
  if dragInfo.mergeType and dragInfo.mergeType ~= VisualCodeDef.merge.NONE then
    local targetLuaBlock = GetInst("VisualCodeCreater"):GetLuaNode(dragInfo.targetBlockId)
    if luaBlock.ClearTempBlock then
      luaBlock:ClearTempBlock()
    end
    if targetLuaBlock.ClearTempBlock then
      targetLuaBlock:ClearTempBlock()
    end
    if dragInfo.mergeType == VisualCodeDef.merge.BE_NEXT then
      luaBlock:SetScale(1, 1)
      targetLuaBlock:SetNextNode(luaBlock)
      targetLuaBlock:AutoRefreshRoot()
      targetLuaBlock:SyncStageLayerRect()
      luaBlock:PopUp()
    elseif dragInfo.mergeType == VisualCodeDef.merge.BE_CHILD then
      luaBlock:SetScale(1, 1)
      targetLuaBlock:SetChild(luaBlock, dragInfo.extendParam)
      targetLuaBlock:AutoRefreshRoot()
      targetLuaBlock:SyncStageLayerRect()
      luaBlock:PopUp()
    elseif dragInfo.mergeType == VisualCodeDef.merge.BE_PARAM then
      luaBlock:SetScale(1, 1)
      targetLuaBlock:SetInnerBlock(luaBlock)
      targetLuaBlock:AutoRefreshRoot()
      if targetLuaBlock.SyncStageLayerRect then
        targetLuaBlock:SyncStageLayerRect()
      end
      luaBlock:PopUp()
    elseif dragInfo.mergeType == VisualCodeDef.merge.BE_TRIGGER_CHILD then
      luaBlock:SetScale(1, 1)
      targetLuaBlock:AddChildBlock(luaBlock, dragInfo.groupIdx, dragInfo.childIdx)
      targetLuaBlock:PrepareTriggerRect()
      targetLuaBlock:SyncStageLayerRect()
      luaBlock:PopUp()
    end
  else
    local localPos = dragInfo.stageLayerPos
    luaBlock:SetScale(1, 1)
    if luaBlock.ClearTempBlock then
      luaBlock:ClearTempBlock()
    end
    luaBlock:ChangeParent(self.blockRoot)
    luaBlock:SetPosition(localPos.x, localPos.y)
    luaBlock:PrepareTriggerRect()
    luaBlock:SyncStageLayerRect()
    luaBlock:PopUp()
    if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
      local isEvent = false
      local blockType = luaBlock:GetBlockType()
      if blockType == VSBlockType.Event or blockType == VSBlockType.Function or blockType == VSBlockType.TriggerBlock then
        isEvent = true
      end
      local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
      local topBlocks = MainWorkspace:GetEventTopBlock() or {}
      if isEvent and #topBlocks == 0 then
        local pos = luaBlock:GetParent():globalToLocal(VisualCodeDef.GlobalInitPos)
        GetInst("VCWorkSpaceMgr"):GetMainWorkspace():SetArrangeBlockPos(luaBlock:GetId(), pos.x, pos.y)
      else
        GetInst("VCWorkSpaceMgr"):GetMainWorkspace():SetArrangeBlockPos(luaBlock:GetId(), localPos.x, localPos.y)
      end
    else
      GetInst("VCWorkSpaceMgr"):GetMainWorkspace():SetBlockPos(luaBlock:GetId(), localPos.x, localPos.y)
    end
  end
end

function VisualCodeStageLayer:ClearAllBlock()
  local cmdMG = GetInst("VisualCodeCmdManager")
  local allBlock = GetInst("VisualCodeUIHelper"):GetAllBlocks()
  local cmdList = cmdMG:NewCmdBranch()
  for _, luaBlock in ipairs(allBlock) do
    local id = luaBlock:GetId()
    cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(id))
    cmdList:AddAndExecteSubCmd(cmdMG:BeDelete(id, true))
  end
  cmdList:Commit()
  self:GetMidRect()
  self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_FUNCTION_LIST)
  self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_EVENT_LIST)
end

function VisualCodeStageLayer:ArrangeWorkSpace(noAddCmdList)
  local childrens = self.blockRoot:getChildren()
  local childNum = #childrens
  if childNum == 0 then
    return
  end
  local eventList, triggerList, blockTab, eventPosRecord = {}, {}, {}, {}
  local maxWidthEvent, maxWidthTrigger = 0, 0
  local pos
  local weight = 0
  local posYWeight = 10000000
  local typeWeight = 1000000000000
  local weightCfg = {
    [VSBlockType.Boolean] = 1,
    [VSBlockType.Variable] = 2 * typeWeight,
    [VSBlockType.CustomVar] = 2 * typeWeight
  }
  for idx = 1, childNum do
    local child = childrens[idx]
    local luaNode = child.luaScript
    if luaNode then
      weight = 0
      local cfgType = luaNode.cfg.type
      if cfgType == VSBlockType.Event or cfgType == VSBlockType.Function then
        maxWidthEvent = math.max(luaNode:GetLinkWidth(), maxWidthEvent)
        table.insert(eventList, luaNode)
      elseif cfgType == VSBlockType.TriggerBlock then
        maxWidthTrigger = math.max(luaNode:GetLinkWidth(), maxWidthTrigger)
        table.insert(triggerList, luaNode)
      else
        weight = weightCfg[cfgType] or 3 * typeWeight
        table.insert(blockTab, luaNode)
      end
      pos = luaNode:GetPosition()
      eventPosRecord[luaNode:GetId()] = weight + pos.y * posYWeight + pos.x
    end
  end
  
  local function sortBlockList(luaBlockNodeA, luaBlockNodeB)
    return eventPosRecord[luaBlockNodeA:GetId()] < eventPosRecord[luaBlockNodeB:GetId()]
  end
  
  table.sort(blockTab, sortBlockList)
  table.sort(eventList, sortBlockList)
  table.sort(triggerList, sortBlockList)
  self.workSpaceIsInit = false
  local cmdMG = GetInst("VisualCodeCmdManager")
  local cmdList = cmdMG:NewCmdBranch()
  local cfg = {
    {
      triggerList,
      0,
      40
    },
    {
      eventList,
      maxWidthTrigger + 50,
      50
    },
    {
      blockTab,
      maxWidthEvent + maxWidthTrigger + 100,
      20
    }
  }
  for _, value in ipairs(cfg) do
    local posX, posY = value[2], 0
    for _, luaNode in ipairs(value[1]) do
      cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(luaNode:GetId()))
      cmdList:AddAndExecteSubCmd(cmdMG:BeTopBlock(luaNode:GetId(), posX, posY))
      local height = luaNode:GetLinkHeight()
      posY = posY + height + value[3]
    end
  end
  if not noAddCmdList then
    cmdList:Commit()
  end
  self.workSpaceIsInit = true
  self:GetMidRect()
  local target = cfg[1][1][1] or cfg[2][1][1] or cfg[3][1][1]
  if target then
    self:ForceBlock(target:GetId(), nil, {notBlockAnimation = true})
  end
  self:SetBlockVisibleAtMoveStage()
end

function VisualCodeStageLayer:PasteCopyBlocks(param, eventName, isOnlyPaste)
  local pos = param.gPos or {
    x = self.fullScreenSize.width / 2,
    y = self.fullScreenSize.height / 2
  }
  local copyInfo = param.blockCfgTab or GetInst("VisualCodeUIHelper"):GetCopyInfo()
  if copyInfo then
    local dataMgr = GetInst("VisualCodeDataManager")
    if copyInfo.blockData and #copyInfo.blockData > 0 then
      local cmdMG = GetInst("VisualCodeCmdManager")
      local cmdList = cmdMG:NewCmdBranch()
      local localPos = self.blockRoot:globalToLocal(pos)
      local oldPos = {
        x = copyInfo.blockData[1].x,
        y = copyInfo.blockData[1].y
      }
      if param.useOldPos then
        copyInfo.blockData[1].x = copyInfo.blockData[1].x + 100
        copyInfo.blockData[1].y = copyInfo.blockData[1].y + 100
      else
        copyInfo.blockData[1].x = localPos.x
        copyInfo.blockData[1].y = localPos.y
      end
      copyInfo.blockData[1].UISetName = GetInst("VisualCodeUIHelper"):GetNewBlockName(copyInfo.blockData[1].blockType, copyInfo.blockData[1].ID)
      local datas = dataMgr:CreateNewBlockGroupData(cmdList, copyInfo, false, true)
      if param.copyNewBlock and oldPos then
        local newPos = {
          x = copyInfo.blockData[1].x,
          y = copyInfo.blockData[1].y
        }
        cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdFunc.new({
          executeFunc = function()
            local info = GetInst("VisualCodeUIHelper"):GetCopyInfo()
            if info and info.blockData and info.blockData[1] then
              info.blockData[1].x = newPos.x
              info.blockData[1].y = newPos.y
            end
          end,
          revokeFunc = function()
            local info = GetInst("VisualCodeUIHelper"):GetCopyInfo()
            if info and info.blockData and info.blockData[1] then
              info.blockData[1].x = oldPos.x
              info.blockData[1].y = oldPos.y
            end
          end
        }))
      end
      if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
        local beforeId
        if not isOnlyPaste then
          if copyInfo.blockData[1] then
            beforeId = copyInfo.blockData[1].id
          end
        else
          beforeId = GetInst("VisualCodeArrangeWorkSpace"):GetBeforeId(datas[1].id, pos)
        end
        cmdList:AddAndExecteSubCmd(cmdMG:ArrangeModeCopyBlock(datas[1].id, beforeId))
      end
      cmdList:Commit()
      GetInst("UGCCommon"):UGCStandReportEvent("5010", "MINI_CODE_MAININTERFACE", "CodeCopy", "click")
    end
  end
  self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_EVENT_LIST)
end

function VisualCodeStageLayer:DeleteBlock(param)
  local blockId = param.blockId
  if not blockId then
    return
  end
  local cmdMG = GetInst("VisualCodeCmdManager")
  local cmdList = cmdMG:NewCmdBranch()
  local isEvent = false
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local vcBlock = MainWorkspace:GetBlockById(blockId)
  if vcBlock then
    local typ = vcBlock.blockType
    if typ == VSBlockType.Event or typ == VSBlockType.Function or typ == VSBlockType.TriggerBlock then
      isEvent = true
    end
  end
  if isEvent then
    local pickUpInfo = GetInst("VisualCodeCreater"):GetLuaNode(blockId):PickUpCmdParam()
    cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(blockId, pickUpInfo))
    cmdList:AddAndExecteSubCmd(cmdMG:BeDelete(blockId))
  else
    local pickUpInfo = GetInst("VisualCodeCreater"):GetLuaNode(blockId):PickUpCmdParam()
    cmdList:AddAndExecteSubCmd(cmdMG:PickUpNextNodeBefore(blockId, pickUpInfo))
    cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(blockId, pickUpInfo))
    cmdList:AddAndExecteSubCmd(cmdMG:PickUpNextNodeEnd(blockId, pickUpInfo))
    cmdList:AddAndExecteSubCmd(cmdMG:BeDelete(blockId))
  end
  cmdList:Commit()
  GetInst("UGCCommon"):UGCStandReportEvent("5010", "MINI_CODE_MAININTERFACE", "CodeDelete", "click")
end

function VisualCodeStageLayer:CreateTopBlock(param)
  param = param or {}
  if param.cfg and param.gPos then
    local cmdMG = GetInst("VisualCodeCmdManager")
    local cmdList = cmdMG:NewCmdBranch()
    local blockId = VCGenUUIDString()
    local pos = self.blockRoot:globalToLocal(param.gPos)
    local blockName = GetInst("VisualCodeUIHelper"):GetNewBlockName(param.cfg.blockType, param.cfg.ID)
    if blockName then
      param.cfg.UISetName = blockName
    end
    cmdList:AddAndExecteSubCmd(cmdMG:NewBlock(param.cfg, blockId))
    cmdList:AddAndExecteSubCmd(cmdMG:BeTopBlock(blockId, pos.x, pos.y))
    if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
      local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
      local eventTopBlocks = MainWorkspace:GetEventTopBlock() or {}
      local beforeId = eventTopBlocks[#eventTopBlocks]
      cmdList:AddAndExecteSubCmd(cmdMG:ArrangeModeCopyBlock(blockId, beforeId))
    end
    cmdList:Commit()
    local block = GetInst("VisualCodeCreater"):GetLuaNode(blockId)
    if block and (block:GetBlockType() == VSBlockType.ConditionElse or block:GetBlockType() == VSBlockType.Condition or block:GetBlockType() == VSBlockType.Action or block:GetBlockType() == VSBlockType.Event or block:GetBlockType() == VSBlockType.TriggerBlock) then
      block:OnClick()
      if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() and GetInst("VisualCodeArrangeWorkSpace"):IsShowSelectExt() and block.OpenSelectedExt then
        block:OpenSelectedExt()
      end
    end
    GetInst("VisualCodeUIHelper"):ReportAddCodeEvent(param.cfg)
  end
end

function VisualCodeStageLayer:CreateCustomFunction(param)
  local cfg = GetInst("VCFunctionMgr"):ConstructFunctionDef(param)
  local cmdMG = GetInst("VisualCodeCmdManager")
  local midPos = {
    x = self.fullScreenSize.width / 2,
    y = self.fullScreenSize.height / 2
  }
  local pos = self.blockRoot:globalToLocal(midPos)
  local blockId = VCGenUUIDString()
  cmdMG:NewBlock(cfg, blockId):Execute()
  cmdMG:BeTopBlock(blockId, pos.x, pos.y):Execute()
  if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
    local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    local eventTopBlocks = MainWorkspace:GetEventTopBlock() or {}
    local beforeId = eventTopBlocks[#eventTopBlocks]
    cmdMG:ArrangeModeCopyBlock(blockId, beforeId):Execute()
  end
  local luaNode = GetInst("VisualCodeCreater"):GetLuaNode(blockId)
  if luaNode then
    luaNode:OnClick()
  end
  self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_TEMPLETE_LIST)
end

function VisualCodeStageLayer:CreatePrefabBlocks(cfg)
  local cmdMG = GetInst("VisualCodeCmdManager")
  local midPos = {
    x = self.fullScreenSize.width / 2,
    y = self.fullScreenSize.height / 2
  }
  local pos = self.blockRoot:globalToLocal(midPos)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  if MainWorkspace then
    for key, value in pairs(MainWorkspace.topBlockDB) do
      local _, blockY = value:GetPos()
      local blockH = 400
      local luaNode = GetInst("VisualCodeCreater"):GetLuaNode(key)
      if luaNode and luaNode.rangRect and luaNode.rangRect[1] and luaNode.rangRect[2] and luaNode.rangRect[1].y and luaNode.rangRect[2].y then
        blockH = luaNode.rangRect[2].y - luaNode.rangRect[1].y
      end
      blockY = blockY + blockH
      if blockY > pos.y then
        pos.y = blockY + 10
      end
    end
  end
  local blockId = VCGenUUIDString()
  cmdMG:NewBlock(cfg, blockId):Execute()
  local targetLuaBlock = GetInst("VisualCodeCreater"):GetLuaNode(blockId)
  local size = targetLuaBlock and targetLuaBlock:GetSize() or {width = 0, height = 0}
  local x = size.width > 0 and pos.x - size.width / 2 or pos.x
  local y = pos.y
  cmdMG:BeTopBlock(blockId, x, y):Execute()
  local centreY = self.rootMinPosY + size.height / 2
  local curRootPos = self.root:getPosition()
  local deltaY = centreY - curRootPos.y
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.MOVE_LAYER, {deltaX = 0, deltaY = deltaY})
  if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
    GetInst("VisualCodeArrangeWorkSpace"):OnCreatePrefabBlocks(blockId)
  end
  self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_TEMPLETE_LIST)
end

function VisualCodeStageLayer:SaveCustomMessage(param)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local list = MainWorkspace:GetMsgRefers(param.id)
  if list then
    local visualCodeCreater = GetInst("VisualCodeCreater")
    for i = 1, #list do
      for j = 1, #list[i].args do
        local block = visualCodeCreater:GetLuaNode(list[i].args[j])
        if block and block.RefreshData then
          block:RefreshData(true)
        end
      end
    end
  end
end

function VisualCodeStageLayer:SaveCustomFunction(param)
  local VCWorkSpace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local list = VCWorkSpace:ModifyFunctionDef(param.funcBlockId, param.data)
  if list then
    local visualCodeCreater = GetInst("VisualCodeCreater")
    local dataManager = GetInst("VisualCodeDataManager")
    for index, blockCfg in ipairs(list) do
      local tab = blockCfg:ToTable()
      local uiCfg = dataManager:ChangeBlockCfg(tab)
      local block = visualCodeCreater:GetLuaNode(uiCfg.id)
      if block and block.RsetParams then
        block:RsetParams(uiCfg)
      end
    end
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.REFRESH_FUNCTION_LIST)
  end
end

function VisualCodeStageLayer:ChangeCustomFuncitonName(param)
  local blockId = param.blockId
  local newName = param.newName
  local data = GetInst("VCFunctionMgr"):GetFunctionArgList(blockId)
  if data then
    data[1].value = newName
    param.funcBlockId = blockId
    param.data = data
    self:SaveCustomFunction(param)
  end
  self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_EVENT_LIST, {
    blockId = param.blockId
  })
end

function VisualCodeStageLayer:DeleteSelectBlock()
  local help = GetInst("VisualCodeUIHelper")
  local luaBlock = help:GetCtrlBlockBySelectNode()
  if luaBlock then
    help:SetSelectedNode(luaBlock)
    self:DeleteBlock({
      blockId = luaBlock:GetId()
    })
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_SELECTOR)
  end
end

function VisualCodeStageLayer:SetRootScale(scale, targetPos)
  local retFlg = true
  if scale < self.bgMinScale then
    retFlg = false
    scale = self.bgMinScale
  end
  if scale > self.bgMaxScale + 0.005 then
    retFlg = false
    scale = self.bgMaxScale
  end
  if self.curScale ~= scale and scale >= self.bgMinScale and scale <= self.bgMaxScale + 0.005 then
    self:PosBeforeChange(targetPos)
    if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
    end
    self.curScale = scale
    self.root:setScale(scale, scale)
    GetInst("VisualCodeInterface"):SetScale(scale)
    local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
      MainWorkspace:SetArrangeScale(scale)
    else
      MainWorkspace:SetScale(scale)
    end
    self.rangeUpdated = false
    self:NeedChangeSize()
    self:RetorePos()
    self:ChangeTopBlockScale(scale)
  end
  return retFlg
end

function VisualCodeStageLayer:PosBeforeChange(targetPos)
  if not self.recordMidLocalPos then
    local gPos
    if targetPos then
      gPos = targetPos
    else
      local screenSize = GRoot:getInstance():getSize()
      gPos = {
        x = screenSize.width / 2,
        y = screenSize.height / 2
      }
    end
    self.recordTargetGlobalPos = gPos
    self.recordMidLocalPos = self.blockRoot:globalToLocal(gPos)
  end
end

function VisualCodeStageLayer:RetorePos()
  if self.recordMidLocalPos then
    local newGpos = self.blockRoot:localToGlobal(self.recordMidLocalPos)
    local parent = self.root:getParent()
    local oldPos = parent:globalToLocal(self.recordTargetGlobalPos)
    local newPos = parent:globalToLocal(newGpos)
    local dif = cc.pSub(oldPos, newPos)
    local pos = self.root:getPosition()
    self:SetRootPos(pos.x + dif.x, pos.y + dif.y)
    self.recordMidLocalPos = nil
  end
end

function VisualCodeStageLayer:SetBlockRootPos()
  self.blockRoot:setPosition(self.bgSize.width / 2, self.bgSize.height / 2)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
    MainWorkspace:SetArrangeBlockRootPos(self.bgSize.width / 2, self.bgSize.height / 2)
  else
    MainWorkspace:SetBlockRootPos(self.bgSize.width / 2, self.bgSize.height / 2)
  end
end

function VisualCodeStageLayer:GetBlockRootPos()
  local pos = self.blockRoot:getPosition()
  return pos.x, pos.y
end

function VisualCodeStageLayer:SetRootPos(oldEndPosX, oldEndPosY)
  if not oldEndPosX or not oldEndPosY then
    local pos = self.root:getPosition()
    oldEndPosX = pos.x
    oldEndPosY = pos.y
  end
  self:RangeCal()
  local endPosX = oldEndPosX
  local endPosY = oldEndPosY
  local minPosX = self.rootMinPosX
  if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() and self.curScale > 0.05 then
    minPosX = self.rootMinPosX - self.fullScreenSize.width
  end
  endPosX = oldEndPosX > self.rootMaxPosX and self.rootMaxPosX or oldEndPosX
  endPosX = minPosX > endPosX and minPosX or endPosX
  endPosY = oldEndPosY > self.rootMaxPosY and self.rootMaxPosY or oldEndPosY
  endPosY = endPosY < self.rootMinPosY and self.rootMinPosY or endPosY
  self.root:setPosition(endPosX, endPosY)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
    MainWorkspace:SetArrangePosition(endPosX, endPosY)
  else
    MainWorkspace:SetPosition(endPosX, endPosY)
  end
  self._msgHandler:dispatcher(VisualCodeDef.msg.CANVAS_POSITION_MODIFY)
  return oldEndPosX ~= endPosX or oldEndPosY ~= endPosY
end

function VisualCodeStageLayer:CalNewSize()
  local width = self.fullScreenSize.width / self.curScale * 2 + self.midRect.siginWidth * 2
  local height = self.fullScreenSize.height / self.curScale * 2 + self.midRect.siginHeight * 2
  return {
    width = math.ceil(width),
    height = math.ceil(height)
  }
end

function VisualCodeStageLayer:NeedChangeSize(reset)
  local newSize = self:CalNewSize()
  if newSize.width ~= self.bgSize.width or newSize.height ~= self.bgSize.height or reset then
    self.bgSize = newSize
    self:PosBeforeChange()
    self.root:setSize(newSize.width, newSize.height)
    self:SetBlockRootPos()
    self:RetorePos()
  end
end

function VisualCodeStageLayer:CalMidRect(newRect)
  if not (newRect and nil ~= newRect[1] and newRect[2]) or not newRect[1].x then
    return
  end
  self.midRect.siginWidth = math.max(self.midRect.siginWidth, math.abs(newRect[1].x), math.abs(newRect[2].x))
  self.midRect.siginHeight = math.max(self.midRect.siginHeight, math.abs(newRect[1].y), math.abs(newRect[2].y))
  self.midRect.minX = math.min(self.midRect.minX, newRect[1].x, newRect[2].x)
  self.midRect.minY = math.min(self.midRect.minY, newRect[1].y, newRect[2].y)
  self.midRect.maxX = math.max(self.midRect.maxX, newRect[1].x, newRect[2].x)
  self.midRect.maxY = math.max(self.midRect.maxY, newRect[1].y, newRect[2].y)
  self.midRect.contentWidth = math.abs(self.midRect.minX - self.midRect.maxX)
  self.midRect.contentHeight = math.abs(self.midRect.minY - self.midRect.maxY)
end

function VisualCodeStageLayer:GetMidRect(isSetScreen)
  if not self.workSpaceIsInit then
    return
  end
  self.midRect = {
    minX = math.pow(2, 31),
    minY = math.pow(2, 31),
    maxX = -math.pow(2, 31),
    maxY = -math.pow(2, 31),
    siginWidth = 0,
    siginHeight = 0,
    contentWidth = 0,
    contentHeight = 0
  }
  local childrens = self.blockRoot:getChildren()
  if 0 < #childrens then
    for idx = #childrens, 1, -1 do
      local uiNode = childrens[idx]
      if uiNode.luaScript and uiNode.luaScript.rangRect then
        self:CalMidRect(uiNode.luaScript.rangRect)
      end
      if uiNode.commentsScript and uiNode.commentsScript.id and uiNode.commentsScript.typ == VisualCodeDef.CommentsType.globalComments then
        local id = uiNode.commentsScript.id
        local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
        local pos = MainWorkspace:GetCommentsPosition(id) or {x = 0, y = 0}
        local size = MainWorkspace:GetCommentsSize(id) or {width = 0, height = 0}
        local rect = {
          {
            x = pos.x,
            y = pos.y
          },
          {
            x = pos.x + size.width,
            y = pos.y + size.height
          }
        }
        self:CalMidRect(rect)
      else
        local commentsNode = uiNode:getChild("commentsNode")
        if commentsNode and commentsNode.commentsScript and commentsNode.commentsScript.id and commentsNode.commentsScript.typ == VisualCodeDef.CommentsType.blockComments then
          local id = commentsNode.commentsScript.id
          local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
          local vcBlock = MainWorkspace:GetBlockById(id)
          local offsetPos = vcBlock:GetCommentsPosition() or {x = 0, y = 0}
          local parentPos = uiNode:getPosition()
          local pos = {
            x = offsetPos.x + parentPos.x,
            y = offsetPos.y + parentPos.y
          }
          local size = vcBlock:GetCommentsSize(id) or {width = 0, height = 0}
          local rect = {
            {
              x = pos.x,
              y = pos.y
            },
            {
              x = pos.x + size.width,
              y = pos.y + size.height
            }
          }
          self:CalMidRect(rect)
        end
      end
    end
  end
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local commentsArray = MainWorkspace:GetAllComments() or {}
  if 0 < #childrens or 0 < #commentsArray then
    self.isNoBlock = false
  else
    self.midRect = self.defaultMidRect
    self.isNoBlock = true
  end
  self.rangeUpdated = false
  if not isSetScreen then
    self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_BEGIN_GUIDE)
  end
  self:NeedChangeSize()
end

function VisualCodeStageLayer:RangeCal()
  if self.midRect.minX and self.midRect.maxX and not self.rangeUpdated then
    self.rangeUpdated = true
    local minPosX = (self.bgSize.width / 2 + self.midRect.maxX - self.fullScreenSize.width / 2 / self.curScale) * self.curScale
    local maxPosX = (self.bgSize.width / 2 + self.midRect.minX - self.fullScreenSize.width / 2 / self.curScale) * self.curScale
    local minPosY = (self.bgSize.height / 2 + self.midRect.maxY - self.fullScreenSize.height / 2 / self.curScale) * self.curScale
    local maxPosY = (self.bgSize.height / 2 + self.midRect.minY - self.fullScreenSize.height / 2 / self.curScale) * self.curScale
    if self.midRect.contentWidth <= self.fullScreenSize.width / 2 / self.curScale then
      minPosX = (self.bgSize.width / 2 + self.midRect.minX) * self.curScale
      maxPosX = (self.bgSize.width / 2 + self.midRect.maxX - self.fullScreenSize.width / self.curScale) * self.curScale
    end
    if self.midRect.contentHeight <= self.fullScreenSize.height / 2 / self.curScale then
      minPosY = (self.bgSize.height / 2 + self.midRect.minY) * self.curScale
      maxPosY = (self.bgSize.height / 2 + self.midRect.maxY - self.fullScreenSize.height / self.curScale) * self.curScale
    end
    self.rootMinPosX = -minPosX
    self.rootMaxPosX = -maxPosX
    self.rootMinPosY = -minPosY
    self.rootMaxPosY = -maxPosY
    self.rootViewWidth = math.abs(maxPosX - minPosX)
    self.rootViewHeight = math.abs(maxPosY - minPosY)
  end
end

function VisualCodeStageLayer:ChangeTopBlockScale(scale)
  local childrens = self.blockRoot:getChildren()
  if 0 < #childrens then
    for idx = #childrens, 1, -1 do
      local uiNode = childrens[idx]
      if uiNode.luaScript and uiNode.luaScript.SetBlockNameScale then
        uiNode.luaScript:SetBlockNameScale(scale)
      end
    end
  end
end

function VisualCodeStageLayer:ForceBlock(blockId, targetPos, exParams)
  if not blockId then
    return
  end
  exParams = exParams or {}
  local luaBlock = GetInst("VisualCodeCreater"):GetLuaNode(blockId)
  if luaBlock then
    local localPos = luaBlock:GetPosition()
    local gPos = luaBlock:GetParent():localToGlobal(localPos)
    local scaleX, scaleY = GetInst("VisualCodeInterface"):GetRootScale()
    scaleX = tonumber(string.format("%.1f", scaleX))
    scaleY = tonumber(string.format("%.1f", scaleY))
    targetPos = targetPos or {
      x = 240 * scaleX,
      y = 160 * scaleX
    }
    local diff = cc.pSub(targetPos, gPos)
    if exParams.offset then
      diff.x = diff.x + exParams.offset.x
      diff.y = diff.y + exParams.offset.y
    end
    local oldPos = self.root:getPosition()
    local gOldPos = self.root:getParent():localToGlobal(oldPos)
    local gNewPos = cc.pAdd(gOldPos, diff)
    local newPos = self.root:getParent():globalToLocal(gNewPos)
    if exParams.widthMoveAnimation then
      self:MoveAnimation(oldPos, newPos, blockId, exParams)
    else
      self:SetRootPos(newPos.x, newPos.y)
      self:SetBlockVisibleAtMoveStage()
      if not exParams.notBlockAnimation and luaBlock.PlayAnimation then
        luaBlock:PlayAnimation()
      end
    end
  end
end

function VisualCodeStageLayer:SetRootOffset()
  local rootPos = self.root:getPosition()
  local blockPos = self.blockRoot:localToGlobal({x = 0, y = 0})
  local offsetX = 240 - blockPos.x
  local offsetY = 160 - blockPos.y
  self:SetRootPos(rootPos.x + offsetX, rootPos.y + offsetY)
  self:SetBlockVisibleAtMoveStage()
end

function VisualCodeStageLayer:ForceBlock1(blockId, exParams)
  local size = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode():getSize()
  self:ForceBlock(blockId, {
    x = size.width / 2,
    y = size.height / 2
  }, exParams)
end

function VisualCodeStageLayer:CancelMoveAnimation()
  if self.animHandler then
    GetInst("MiniUIScheduler"):unreg(self.animHandler)
    self.animHandler = nil
  end
  if self.animHandler2 then
    GetInst("MiniUIScheduler"):unreg(self.animHandler2)
    self.animHandler2 = nil
  end
  if self.exitkey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.root, self.exitkey)
    self.exitkey = nil
  end
end

function VisualCodeStageLayer:MoveAnimation(srcPos, destPos, blockId, exParams)
  exParams = exParams or {}
  self:CancelMoveAnimation()
  local count = 15
  local interval = 0.01
  local totalTime = (count + 1) * interval
  local offsetX = (destPos.x - srcPos.x) / count
  local offsetY = (destPos.y - srcPos.y) / count
  local timeCount = 0
  self.animHandler = GetInst("MiniUIScheduler"):regGloabel(function()
    self:SetRootPos(srcPos.x + timeCount * offsetX, srcPos.y + timeCount * offsetY)
    timeCount = timeCount + 1
    self:SetBlockVisibleAtMoveStage()
  end, interval, count)
  self.animHandler2 = GetInst("MiniUIScheduler"):regGloabel(function()
    self:CancelMoveAnimation()
    self:SetRootPos(destPos.x, destPos.y)
    local luaBlock = GetInst("VisualCodeCreater"):GetLuaNode(blockId)
    if luaBlock and not exParams.notBlockAnimation and luaBlock.PlayAnimation then
      luaBlock:PlayAnimation()
    end
  end, totalTime)
  self.exitkey = GetInst("MiniUIEventDispatcher"):addEventListener(self.root, UIEventType_Exit, cc.handler(self, function(this)
    this:CancelMoveAnimation()
  end), 103)
end

function VisualCodeStageLayer:MoveLayer(deltaX, deltaY)
  if not deltaX or not deltaY then
    return
  end
  local deltaPos = {x = deltaX, y = deltaY}
  local oldPos = self.root:getPosition()
  local newPos = cc.pAdd(oldPos, deltaPos)
  self:SetRootPos(newPos.x, newPos.y)
  self:SetBlockVisibleAtMoveStage()
end

function VisualCodeStageLayer:touchBegin(context)
  self.touchIds = self.touchIds or {}
  self.touchPos = self.touchPos or {}
  self:StopAdjustTimer()
  local _input = context:getInput()
  local touchId = _input:getTouchId()
  local pos = _input:getPosition()
  if GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
    return
  end
  local flg = false
  for _, id in ipairs(self.touchIds) do
    if id == touchId then
      flg = true
      break
    end
  end
  if not flg then
    table.insert(self.touchIds, touchId)
  end
  self.touchPos[touchId] = {oldPos = pos, curPos = pos}
  if #self.touchIds > 1 then
    self:touchsEnd()
    if #self.touchIds == 2 then
      self.multTouchBeginScale = self.curScale
    end
  else
    self.rootPos = self.root:getPosition()
    self.beginPos = _input:getPosition()
    self.isTouchBegin = true
    self:moveStageAdjustTimer()
  end
  self.isMultTouch = #self.touchIds > 1
end

function VisualCodeStageLayer:touchsMove(context)
  local _input = context:getInput()
  local touchId = _input:getTouchId()
  local pos = _input:getPosition()
  if self.isMultTouch then
    if self.touchPos[touchId] then
      self.touchPos[touchId].curPos = pos
    end
    local touchModel = GetInst("VisualCodeUIHelper"):GetTouchModel()
    if touchModel == VisualCodeDef.TouchModel.Drag_Block then
      self.touchPos[touchId].oldPos = pos
      return
    end
    GetInst("VisualCodeUIHelper"):SetIsHasMove(true)
    GetInst("VisualCodeUIHelper"):SetTouchModel(VisualCodeDef.TouchModel.Canvas_Scale)
    self:calTouchScale()
    self:StopAdjustTimer()
  else
    if self.touchPos[touchId] then
      self.touchPos[touchId].oldPos = pos
      self.touchPos[touchId].curPos = pos
    end
    if not self.isTouchBegin then
      return
    end
    if GetInst("VisualCodeUIHelper"):GetTouchingBlockID() ~= -1 or GetInst("VisualCodeUIHelper"):GetTouchModel() == VisualCodeDef.TouchModel.Drag_Block or self.isNoBlock then
      return
    end
    local curPos = _input:getPosition()
    if self.beginPos and math.abs(curPos.x - self.beginPos.x) <= 4 and 4 >= math.abs(curPos.y - self.beginPos.y) then
      return
    end
    local deltaX = curPos.x - self.beginPos.x
    local deltaY = curPos.y - self.beginPos.y
    if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
      deltaX, deltaY = self:GetRootPosOffset(deltaX, deltaY)
    end
    self:SetRootPos(deltaX + self.rootPos.x, deltaY + self.rootPos.y)
    self.beginPos = curPos
    self.rootPos = self.root:getPosition()
  end
end

function VisualCodeStageLayer:touchsEnd(context)
  local has = false
  if context and context.getInput and self.touchPos and self.touchIds then
    local touchId = context:getInput():getTouchId()
    has = self.touchPos[touchId]
    self:RemoveTouchId(touchId)
  end
  if not self.isTouchBegin then
    return
  end
  if GetInst("VisualCodeUIHelper"):GetTouchModel() == VisualCodeDef.TouchModel.Drag_Block or self.isNoBlock then
    return
  end
  if context and has and self.beginPos then
    local curPos = context:getInput():getPosition()
    self:SetRootPos(curPos.x - self.beginPos.x + self.rootPos.x, curPos.y - self.beginPos.y + self.rootPos.y)
  end
  self.isTouchBegin = false
  self:StopAdjustTimer()
end

function VisualCodeStageLayer:RemoveTouchId(touchId)
  for index, id in ipairs(self.touchIds) do
    if id == touchId then
      table.remove(self.touchIds, index)
      break
    end
  end
  self.touchPos[touchId] = nil
  self.isMultTouch = #self.touchIds > 1
  if #self.touchIds == 0 then
    self.beginPos = nil
  end
  local curModel = GetInst("VisualCodeUIHelper"):GetTouchModel()
  if VisualCodeDef.TouchModel.Canvas_Scale == curModel and not self.isMultTouch then
    GetInst("VisualCodeUIHelper"):SetTouchModel(VisualCodeDef.TouchModel.None)
  end
end

function VisualCodeStageLayer:calTouchScale()
  if self.isMultTouch then
    local touchId1 = self.touchIds[1]
    local touchId2 = self.touchIds[2]
    if touchId1 and touchId2 then
      local touchP1 = self.touchPos[touchId1]
      local touchP2 = self.touchPos[touchId2]
      local oldDis = self:GetDistance(touchP1.oldPos, touchP2.oldPos)
      local newDis = self:GetDistance(touchP1.curPos, touchP2.curPos)
      local scaleDiff = newDis / oldDis - 1
      if 0 < scaleDiff then
        scaleDiff = scaleDiff * 0.3
      end
      local newScale = scaleDiff + self.multTouchBeginScale
      newScale = math.floor(newScale * 100)
      local smallScale = newScale % 5
      local bigScale = math.floor(newScale / 5)
      if smallScale ~= 0 and 0 < scaleDiff then
        bigScale = bigScale + 1
      end
      local endScale = bigScale * 5 / 100
      if not self:SetRootScale(endScale) then
        touchP1.oldPos = touchP1.curPos
        touchP2.oldPos = touchP2.curPos
        self.multTouchBeginScale = self.curScale
      end
    end
  end
end

function VisualCodeStageLayer:GetDistance(pos1, pos2)
  local pos = {
    x = pos2.x - pos1.x,
    y = pos2.y - pos1.y
  }
  return math.sqrt(pos.x * pos.x + pos.y * pos.y)
end

function VisualCodeStageLayer:SmallChangeScale(isBig, pos)
  if not self._canMouseWheel then
    return
  end
  local lCtrlIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_RCTRL)
  local rCtrlIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_LCTRL)
  local ctrlIsDown = lCtrlIsDown or rCtrlIsDown
  if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() and ctrlIsDown then
    GetInst("VisualCodeArrangeWorkSpace"):RecordFirstPos()
  end
  if ctrlIsDown then
    local dScale = isBig and 0.05 or -0.05
    self:SetRootScale(self.curScale + dScale, pos)
  else
    local offsetY = self.fullScreenSize.height / 7
    offsetY = isBig and offsetY or -offsetY
    local curPos = self.root:getPosition()
    if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
      local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
      local eventTopBlocks = MainWorkspace:GetEventTopBlock()
      local normalTopBlocks = MainWorkspace:GetNormalTopBlock()
      local scaleX, scaleY = GetInst("VisualCodeInterface"):GetRootScale()
      scaleX = tonumber(string.format("%.1f", scaleX))
      scaleY = tonumber(string.format("%.1f", scaleY))
      local initPos = VisualCodeDef.GlobalInitPos
      local pos = self.blockRoot:localToGlobal({x = 0, y = 0})
      local forceBlockId = eventTopBlocks[1]
      if forceBlockId then
        local block = GetInst("VisualCodeCreater"):GetLuaNode(forceBlockId)
        if block then
          pos = block.uiNode:localToGlobal({x = 0, y = 0})
        end
        if pos.y > initPos.y then
          offsetY = math.floor(initPos.y - pos.y)
        elseif 0 <= pos.y + offsetY - initPos.y then
          offsetY = math.ceil(math.abs(pos.y - initPos.y))
        end
      end
    end
    curPos.y = curPos.y + offsetY
    self:SetRootPos(curPos.x, curPos.y)
  end
  if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() and ctrlIsDown and not isBig then
    GetInst("VisualCodeArrangeWorkSpace"):ResetFirstPos()
  end
  self:SetBlockVisibleAtMoveStage()
end

function VisualCodeStageLayer:SetCanMouseWheel(flg)
  self._canMouseWheel = flg
end

function VisualCodeStageLayer:BtnChangeScale(isBig)
  local val = math.floor(self.curScale * 100 + 0.5)
  local tmpScale = val % 10
  local endScale = self.curScale + (isBig and self.btnStepScale or -self.btnStepScale)
  if tmpScale ~= 0 then
    local bigScale = math.floor(val / 10)
    endScale = (bigScale + (isBig and 1 or 0)) / 10
  end
  self:SetRootScale(endScale)
end

function VisualCodeStageLayer:StopAdjustTimer(notRest)
  if self._adjustTimer then
    GetInst("MiniUIScheduler"):unreg(self._adjustTimer)
    self._adjustTimer = nil
    if not notRest then
      self:ResetBlockVisible()
    end
    self:SetBlockVisibleAtMoveStage()
  end
end

function VisualCodeStageLayer:moveStageAdjustTimer()
  self:StopAdjustTimer()
  self._adjustTimer = GetInst("MiniUIScheduler"):regGloabel(function()
    self:SetBlockVisibleAtMoveStage()
  end, 0.05, -1, 0, false)
  self:SetBlockVisibleAtMoveStage()
end

function VisualCodeStageLayer:SetBlockVisibleAtMoveStage()
  if self._isRemove then
    return
  end
  self._hasChange = true
  local offset = 200
  local winSize = GRoot:getInstance():getSize()
  local baseScaleWidth = GetInst("VisualCodeInterface"):GetRootScale()
  baseScaleWidth = baseScaleWidth * self.curScale
  local midToRootPos = self.blockRoot:globalToLocal({
    x = winSize.width / 2,
    y = winSize.height / 2
  })
  local minx = midToRootPos.x - winSize.width / 2 / baseScaleWidth - offset
  local maxx = midToRootPos.x + winSize.width / 2 / baseScaleWidth + offset
  local miny = midToRootPos.y - winSize.height / 2 / baseScaleWidth - offset
  local maxy = midToRootPos.y + winSize.height / 2 / baseScaleWidth + offset
  local hideCount = 0
  local childrens = self.blockRoot:getChildren()
  for idx = #childrens, 1, -1 do
    local child = childrens[idx]
    local luaNode = child.luaScript
    if luaNode then
      local range = luaNode.rangRect
      local totalRange
      if range then
        totalRange = deep_copy_table(range)
      end
      local isOut = totalRange and (maxx < totalRange[1].x or maxy < totalRange[1].y or minx > totalRange[2].x or miny > totalRange[2].y)
      luaNode:setVisible(not isOut)
      if isOut then
        hideCount = hideCount + 1
      end
    end
  end
end

function VisualCodeStageLayer:ResetBlockVisible()
end

function VisualCodeStageLayer:RegisetEvent()
  local tag = 101
  FuiRegEventAutoRecycle(self.root, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    if GetInst("VisualCodeUIHelper"):GetTouchingBlockID() == -1 and not this.isNoBlock then
      this._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_EMPTY)
    end
    this:touchBegin(context)
    context:captureTouch()
    this._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_TEMPLETE_LIST)
    this._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_BEGIN_GUIDE)
  end), tag)
  FuiRegEventAutoRecycle(self.root, UIEventType_TouchMove, cc.handler(self, function(this, context)
    this:touchsMove(context)
  end), tag)
  FuiRegEventAutoRecycle(self.root, UIEventType_TouchEnd, cc.handler(self, function(this, context)
    this:touchsEnd(context)
  end), tag)
  FuiRegEventAutoRecycle(self.root, UIEventType_MouseWheel, cc.handler(self, function(this, context)
    local delta = context:getInput():getMouseWheelDelta()
    local pos = context:getInput():getPosition()
    this:SmallChangeScale(delta <= 0, pos)
  end), tag)
end

function VisualCodeStageLayer:EventTab()
  local switch = {
    [VisualCodeDef.msg.PLACE_BLOCK] = function(eventName, param)
      local luaBlock = param.luaBlock
      local dragInfo = param.dragInfo
      self:AcceptDragBlock(luaBlock, dragInfo)
    end,
    [VisualCodeDef.msg.TO_STAGELAYER_POS] = function(eventName, param)
      self:GlobalPosToLocal(param.tab)
    end,
    [VisualCodeDef.msg.DRAG_BLOCK_MOVING] = function(eventName, param)
      self:DragBlockMove(param.luaBlock, param.dragInfo)
    end,
    [VisualCodeDef.msg.SYNC_BLOCK_RECT] = function(eventName, param)
      self:GetMidRect()
    end,
    [VisualCodeDef.msg.SYNC_COMMENTS_RECT] = function(eventName, param)
      self:GetMidRect()
    end,
    [VisualCodeDef.msg.SMALL_BTN_CLICK] = function(eventName, param)
      self:BtnChangeScale(false)
    end,
    [VisualCodeDef.msg.BIG_BTN_CLICK] = function(eventName, param)
      self:BtnChangeScale(true)
    end,
    [VisualCodeDef.msg.ADD_BLOCK_TO_WORK] = function(eventName, param)
      self:AddBlock(param.block)
    end,
    [VisualCodeDef.msg.FORCE_BLOCK] = function(eventName, param)
      param = param or {}
      if self.workSpaceIsInit then
        self:ForceBlock1(param.blockId, param)
      else
        self:InsertWaitInitWork(function()
          self:ForceBlock1(param.blockId, param)
        end)
      end
    end,
    [VisualCodeDef.msg.MENU_BTN_CLEAR_WORKSPACE] = function(eventName, param)
      self:ClearAllBlock()
    end,
    [VisualCodeDef.msg.MENU_BTN_ARRANGE_WORKSPACE] = function(eventName, param)
      if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
        local cmdMG = GetInst("VisualCodeCmdManager")
        local cmdList = cmdMG:NewCmdBranch()
        cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdArrangeWorkSpace.new({
          cmdMG = cmdMG,
          cmdList = cmdList,
          forceNormalBlocks = true
        }))
        cmdList:Commit()
      else
        self:ArrangeWorkSpace()
      end
    end,
    [VisualCodeDef.msg.MENU_BTN_PASTE_BLOCK] = function(eventName, param)
      if GetInst("VisualCodeArrangeWorkSpace"):IsReadMode() then
        return
      end
      param = param or {}
      self:PasteCopyBlocks(param, eventName, true)
    end,
    [VisualCodeDef.msg.MENU_BTN_PASTE_BLOCK_CLIPBOARD] = function(eventName, param)
    end,
    [VisualCodeDef.msg.MENU_BTN_BLOCKS_TO_TEMPLATE] = function(eventName, param)
      GetInst("VisualCodeDataManager"):SaveBlockTmp(true, false)
    end,
    [VisualCodeDef.msg.MENU_BTN_COPY_AND_PASTE_BLOCK] = function(eventName, param)
      if GetInst("VisualCodeArrangeWorkSpace"):IsReadMode() then
        return
      end
      param = param or {}
      GetInst("VisualCodeUIHelper"):CopyBlock(param.blockId)
      self:PasteCopyBlocks(param, eventName, false)
    end,
    [VisualCodeDef.msg.MENU_BTN_DELETE_BLOCK] = function(eventName, param)
      self:DeleteBlock(param)
    end,
    [VisualCodeDef.msg.CLICK_TEMPLETE_BOX_BLOCK] = function(eventName, param)
      self:CreateTopBlock(param)
    end,
    [VisualCodeDef.msg.CLICK_TEMPLATE_SEARCH_BLOCK] = function(eventName, param)
      self:CreateTopBlock(param)
    end,
    [VisualCodeDef.msg.CREATE_CUSTOM_FUNCTION] = function(eventName, param)
      self:CreateCustomFunction(param)
    end,
    [VisualCodeDef.msg.SAVE_CUSTOM_FUNCTION] = function(eventName, param)
      self:SaveCustomFunction(param)
    end,
    [VisualCodeDef.msg.EDIT_BROADCAST] = function(eventName, param)
      self:SaveCustomMessage(param)
    end,
    [VisualCodeDef.msg.CREATE_PREFAB_BLOCKS] = function(eventName, param)
      if self.workSpaceIsInit then
        self:CreatePrefabBlocks(param)
      else
        self:InsertWaitInitWork(function()
          self:CreatePrefabBlocks(param)
        end)
      end
    end,
    [VisualCodeDef.msg.CHANGE_CUSTOM_BLOCK_NAME] = function(eventName, param)
      self:ChangeCustomFuncitonName(param)
    end,
    [VisualCodeDef.msg.NEW_BLOCK] = function(eventName, param)
      self:RemoveTouchId(param.touchId)
      self:StopAdjustTimer()
      self:SetCurrentWindowRect()
    end,
    [VisualCodeDef.msg.PICK_UP_BLOCK] = function(eventName, param)
      self:RemoveTouchId(param.touchId)
      self:StopAdjustTimer()
      self:SetCurrentWindowRect()
    end,
    [VisualCodeDef.msg.SWITCH_BLOCK] = function(eventName, param)
      local blockId = param.blockId
      if not blockId then
        return
      end
      local block = GetInst("VisualCodeCreater"):GetLuaNode(blockId)
      block:SetSwitch(not block:GetSwitch())
      self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_EVENT_LIST, param)
    end,
    [VisualCodeDef.msg.SWITCH_WORKSPACE] = function(eventName, param)
      local workSpaceId = param.workSpaceId
      if not workSpaceId then
        return
      end
      local actor = GetInst("VisualCodeUIHelper"):GetVCActor()
      if actor then
        local now = actor:GetWorkspaceActivate(workSpaceId)
        actor:SetWorkspaceActivate(workSpaceId, not now)
        if workSpaceId ~= self.curShowWorkSpaceId then
          actor:SelectWorkspace(workSpaceId)
          actor:SelectWorkspace(self.curShowWorkSpaceId)
          param.workSpaceId = self.curShowWorkSpaceId
          self.needReloadWorkSpace = true
        end
        param.noScroll = true
        self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_WORKSPACE, param)
      end
    end,
    [VisualCodeDef.msg.DELETE_CUSTOM_VAR] = function(eventName, param)
      local list = GetInst("VCVariableMgr"):OnDeleteFromLib(param.varID)
      if list then
        local visualCodeCreater = GetInst("VisualCodeCreater")
        for _, blockID in ipairs(list) do
          local block = visualCodeCreater:GetLuaNode(blockID)
          if block then
            local container = block:GetContainer()
            if container then
              block:PickUp()
            end
            block:RemoveFromParent()
            block:RemoveNode()
            local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
            MainWorkspace:DeleteBlockById(blockID)
          end
        end
      end
    end,
    [VisualCodeDef.msg.SAVE_CUSTOM_VAR] = function(eventName, param)
      local blocks = GetInst("VisualCodeCreater"):GetVarBlock(param.varID)
      for i = 1, #blocks do
        blocks[i]:SetIscloud(param.isCloud)
        blocks[i]:SetVarName(param.name)
      end
    end,
    [VisualCodeDef.msg.RENAME_BROADCAST] = function(eventName, param)
      local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
      local list = MainWorkspace:GetMsgRefers(param.id)
      if list then
        local visualCodeCreater = GetInst("VisualCodeCreater")
        for i = 1, #list do
          for j = 1, #list[i].args do
            local block = visualCodeCreater:GetLuaNode(list[i].args[j])
            if block and block.RefreshData then
              block:RefreshData()
            end
          end
        end
      end
    end,
    [VisualCodeDef.msg.DELETE_BROADCAST] = function(eventName, param)
      local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
      local list = MainWorkspace:GetMsgRefers(param.id)
      if list then
        local visualCodeCreater = GetInst("VisualCodeCreater")
        for i = 1, #list do
          for j = 1, #list[i].args do
            local block = visualCodeCreater:GetLuaNode(list[i].args[j])
            if block and block.ClearData then
              block:ClearData()
            end
          end
        end
      end
    end,
    [VisualCodeDef.msg.MOVE_LAYER] = function(eventName, param)
      self:MoveLayer(param.deltaX, param.deltaY)
    end,
    [VisualCodeDef.msg.DELETE_CURRENT_SELECT_BLOCK] = function(eventName, param)
      self:DeleteSelectBlock()
    end,
    [VisualCodeDef.msg.REFRESH_BEGIN_GUIDE_VISIBILITY] = function()
      self:RefreshGuideVisibility()
    end,
    [VisualCodeDef.msg.SET_STAGE_LAYER_MOUSE_WHEEL] = function(eventName, param)
      self:SetCanMouseWheel(param)
    end,
    [VisualCodeDef.msg.BLOCK_MASK_TOUCH_BEGIN] = function(eventName, context)
      self:touchBegin(context)
    end,
    [VisualCodeDef.msg.BLOCK_MASK_TOUCH_MOVE] = function(eventName, context)
      self:touchsMove(context)
    end,
    [VisualCodeDef.msg.BLOCK_MASK_TOUCH_END] = function(eventName, context)
      self:touchsEnd(context)
    end,
    [VisualCodeDef.msg.BLOCK_MASK_MOUSE_WHEEL] = function(eventName, context)
      local delta = context:getInput():getMouseWheelDelta()
      local pos = context:getInput():getPosition()
      self:SmallChangeScale(delta <= 0, pos)
    end
  }
  return switch
end

function VisualCodeStageLayer:RefreshGuideVisibility()
  local childrens = self.blockRoot:getChildren()
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local commentsArray = MainWorkspace:GetAllComments() or {}
  if 0 < #childrens or 0 < #commentsArray then
    self.isNoBlock = false
  else
    self.isNoBlock = true
  end
  self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_BEGIN_GUIDE)
end

function VisualCodeStageLayer:ResetWorkSpace(params)
  self:StopAdjustTimer()
  self:CancelMoveAnimation()
  self:InitWorkSpace(params)
end

function VisualCodeStageLayer:GetRootPosOffset(deltaX, deltaY)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local eventTopBlocks = MainWorkspace:GetEventTopBlock()
  local normalTopBlocks = MainWorkspace:GetNormalTopBlock()
  local scaleX, scaleY = GetInst("VisualCodeInterface"):GetRootScale()
  scaleX = tonumber(string.format("%.1f", scaleX))
  scaleY = tonumber(string.format("%.1f", scaleY))
  local initPos = VisualCodeDef.GlobalInitPos
  local pos = self.blockRoot:localToGlobal({x = 0, y = 0})
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local topBlocks = MainWorkspace:GetEventTopBlock() or {}
  if 0 < #topBlocks then
    local id = topBlocks[1]
    local vcBlock = MainWorkspace:GetBlockById(id)
    if vcBlock then
      local x, y = vcBlock:GetArrangeBlockPostion()
      if x and y then
        pos = self.blockRoot:localToGlobal({x = x, y = y})
      end
    end
  end
  pos.x = pos.x / scaleX
  pos.y = pos.y / scaleY
  pos.x = math.floor(pos.x)
  pos.y = math.floor(pos.y)
  if pos.x > initPos.x then
    deltaX = initPos.x - pos.x
  elseif pos.x + deltaX - initPos.x >= 0 then
    deltaX = math.abs(pos.x - initPos.x)
  end
  if pos.y > initPos.y then
    deltaY = initPos.y - pos.y
  elseif 0 <= pos.y + deltaY - initPos.y then
    deltaY = math.abs(pos.y - initPos.y)
  end
  return deltaX, deltaY
end

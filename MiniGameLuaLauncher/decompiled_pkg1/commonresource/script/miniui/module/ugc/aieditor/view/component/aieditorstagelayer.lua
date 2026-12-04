local AIEditorStageLayer = ClassEx("AIEditorStageLayer")

function AIEditorStageLayer:Create(param)
  return ClassList.AIEditorStageLayer.new(param)
end

function AIEditorStageLayer:Init(param)
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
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
  self.rangeUpdated = false
  self.ctrlRoot = param.root
  self.fullScreenSize = self.ctrlRoot:getSize()
  self.bgSize = {
    width = self.fullScreenSize.width,
    height = self.fullScreenSize.height
  }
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
  self._isRemove = false
  self._openProjectUUID = nil
  self._canMouseWheel = true
  self._workHasInit = false
  local content = GComponent:create()
  content:setName("stageLayerBlockRoot")
  content:setSize(self.bgSize.width, self.bgSize.height)
  content:setOpaque(true)
  self.ctrlRoot:addChild(content)
  self.root = content
  self.ctrlSize = self.ctrlRoot:getSize()
  self.lineRoot = GComponent:create()
  self.root:addChild(self.lineRoot)
  self.lineRoot:setName("LineRootNode")
  self.lineRoot:setPosition(self.bgSize.width / 2, self.bgSize.height / 2)
  self.lineRootLuaNode = ClassList.AIEditorLineRoot.new({
    root = self.lineRoot,
    parent = self.root
  })
  self.blockRoot = GComponent:create()
  self.root:addChild(self.blockRoot)
  self.blockRoot:setName("BlockRootNode")
  self.blockRoot:setPosition(self.bgSize.width / 2, self.bgSize.height / 2)
  GetInst("AIEditorCommentsCreator"):SetGlobalCommentsRoot({
    blockParent = self.blockRoot,
    touchParent = param.touchNode
  })
end

function AIEditorStageLayer:OnRefresh(params)
  self:InitWork(params)
  self:RegisetEvent()
end

function AIEditorStageLayer:OnReset()
end

function AIEditorStageLayer:Remove()
  self._isRemove = true
  self._msgHandler:unregByEventTab(self._EventList)
  self:TimeForRefreshRunsort(true)
end

function AIEditorStageLayer:ResetWorkSpace(params)
  self:TimeForRefreshRunsort(true)
  self:InitWork(params)
end

function AIEditorStageLayer:SetScreenSize()
  if self.root and not tolua.isnull(self.root) and self.blockRoot and not tolua.isnull(self.blockRoot) then
    self.fullScreenSize = self.ctrlRoot:getSize()
    self.rangeUpdated = false
    self:NeedChangeSize()
    self.ctrlSize = self.ctrlRoot:getSize()
  end
end

function AIEditorStageLayer:InitWork(params)
  local factory = GetInst("AIEditorFactory")
  local project = GetInst("AIProjectManager"):GetCurProject()
  if not project then
    MiniLog("not found the main workSpace")
    return
  end
  local newUUID = project:GetUUID()
  if newUUID == self._openProjectUUID then
    return
  end
  self._workHasInit = false
  self._openProjectUUID = newUUID
  self.blockRoot:removeChildren()
  self.lineRoot:removeChildren()
  self.lineRootLuaNode:CleanData()
  factory:CleanUp()
  GetInst("AIEditorCommentsCreator"):Clear()
  GetInst("AIEditorCommentsCreator"):LoadGlobalCommentsFromDB()
  local cfgs = GetInst("AIDataAdapter"):ConverProjectToUI(project)
  local pos = deep_copy_table(project:GetPosition())
  local x = pos.x
  local y = pos.y
  MiniLog("[AIEditorStageLayer:InitWork] newUUID, blockNum:", newUUID, table.num_pairs(cfgs), x, y)
  threadpool:work(function()
    GetInst("VisualCodeInterface"):SetPicPrepareDataTime(1)
    self.blockRoot:setVisible(false)
    self.lineRoot:setVisible(false)
    for key, cfg in pairs(cfgs or {}) do
      if self._isRemove then
        return
      end
      local luaNode = factory:CreateNode({
        parentNode = self.blockRoot,
        uiCfg = cfg
      })
      if luaNode then
        luaNode:SetPosition(cfg.x, cfg.y)
        luaNode:PrepareTriggerRect()
        luaNode:SyncStageLayerRect()
        luaNode:ShowChildrenLine()
      end
    end
    self.lineRoot:setVisible(true)
    self.blockRoot:setVisible(true)
    self._workHasInit = true
    GetInst("VisualCodeInterface"):SetPicPrepareDataTime(nil)
    self:GetMidRect()
    local scale = project:GetScale() or 1
    if GetInst("AIEditorFunction"):IsRunMode() then
      scale = 0.5
    end
    if scale ~= self.curScale then
      self:SetRootScale(scale)
    elseif not GetInst("AIEditorFunction"):IsRunMode() then
      GetInst("AIEditorInterface"):SetScale(scale)
    end
    if x ~= 0 and y ~= 0 then
      self:SetRootPos(x, y)
    end
    HideLoadLoopFrame2()
    self:TimeForRefreshRunsort()
    self.ctrlSize = self.ctrlRoot:getSize()
    if GetInst("AIEditorFunction"):IsRunMode() then
      self:MoveRootNode()
    end
  end)
end

function AIEditorStageLayer:MoveRootNode()
  local project = GetInst("AIProjectManager"):GetCurProject()
  if not project then
    MiniLog("not found the main workSpace")
    return
  end
  local root = project:GetRootNode()
  local rootUUid = root.uuid
  local targetLuaBlock = GetInst("AIEditorFactory"):GetLuaNode(rootUUid)
  if targetLuaBlock then
    local pos = targetLuaBlock:GetPosition()
    local gPos = self.blockRoot:localToGlobal(pos)
    local localPos = self.ctrlRoot:globalToLocal(gPos)
    local offset = {
      x = 30 - localPos.x,
      y = 78 - localPos.y
    }
    local oldPos = self.root:getPosition()
    self.root:setPosition(oldPos.x + offset.x, oldPos.y + offset.y)
  end
end

function AIEditorStageLayer:GlobalPosToLocal(tab)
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

function AIEditorStageLayer:DragBlockMove(luaBlock, dragInfo)
  if dragInfo.isBatchMove then
    return
  end
  luaBlock:GlobalDrageTriggerRect()
  if dragInfo.mergeType and dragInfo.mergeType ~= AIDefine.merge.None and dragInfo.mergeType ~= AIDefine.merge.Be_delete and dragInfo.targetLuaBlock then
    dragInfo.targetLuaBlock:MergeHold(luaBlock, dragInfo)
  else
    local childrens = self.blockRoot:getChildren()
    for idx = #childrens, 1, -1 do
      local child = childrens[idx]
      local luaNode = child.luaScript
      if luaNode and luaNode:GetUiNode() and luaNode:GetUiNode():isVisible() and luaNode:MergeWith(luaBlock, dragInfo) then
        break
      end
    end
  end
  if dragInfo.targetLuaBlock then
    if dragInfo.mergeType ~= AIDefine.merge.None then
      local luaNode = dragInfo.targetLuaBlock2 or dragInfo.targetLuaBlock
      if luaNode.CreateTempBlock then
        luaNode:CreateTempBlock(dragInfo)
      end
      self._msgHandler:dispatcher(AIDefine.msg.UPDATE_BLOCK_LINK_LINE, luaNode:GetUUID())
    else
      local luaNode = dragInfo.targetLuaBlock2 or dragInfo.targetLuaBlock
      if luaNode.ClearTempBlock then
        luaNode:ClearTempBlock()
      end
      dragInfo.targetLuaBlock2 = nil
      dragInfo.targetLuaBlock = nil
      self._msgHandler:dispatcher(AIDefine.msg.UPDATE_BLOCK_LINK_LINE, luaNode:GetUUID())
    end
  end
end

function AIEditorStageLayer:AcceptDragBlock(luaBlock, dragInfo)
  if dragInfo.mergeType and dragInfo.mergeType ~= AIDefine.merge.None then
    local targetLuaBlock = GetInst("AIEditorFactory"):GetLuaNode(dragInfo.targetBlockId2 or dragInfo.targetBlockId)
    if luaBlock.ClearTempBlock then
      luaBlock:ClearTempBlock()
    end
    if targetLuaBlock.ClearTempBlock then
      targetLuaBlock:ClearTempBlock()
    end
    if dragInfo.mergeType == AIDefine.merge.Be_param then
      luaBlock:SetScale(1, 1)
      targetLuaBlock:SetInnerBlock(luaBlock)
      targetLuaBlock:AutoRefreshRoot()
      if targetLuaBlock.RefreshUILayout then
        targetLuaBlock:RefreshUILayout()
      end
      if targetLuaBlock.SyncStageLayerRect then
        targetLuaBlock:SyncStageLayerRect()
      end
      luaBlock:PopUp()
    elseif dragInfo.mergeType == AIDefine.merge.Be_Decorator then
      luaBlock:SetScale(1, 1)
      targetLuaBlock:SetDecorator(luaBlock, dragInfo.index)
      if targetLuaBlock.RefreshUILayout then
        targetLuaBlock:RefreshUILayout()
      end
      targetLuaBlock:AutoRefreshRoot()
      targetLuaBlock:PrepareTriggerRect()
      targetLuaBlock:SyncStageLayerRect()
      luaBlock:PopUp()
    end
    self._msgHandler:dispatcher(AIDefine.msg.UPDATE_BLOCK_LINK_LINE, luaBlock:GetUUID())
    self._msgHandler:dispatcher(AIDefine.msg.UPDATE_BLOCK_LINK_LINE, targetLuaBlock:GetUUID())
    if luaBlock:IsNode() then
      self._msgHandler:dispatcher(AIDefine.msg.REFRESH_ALLNODE_RUNIDX)
    end
  else
    local localPos = dragInfo.stageLayerPos
    luaBlock:SetScale(1, 1)
    luaBlock:ClearTempBlock()
    luaBlock:ChangeParent(self.blockRoot)
    luaBlock:SetPosition(localPos.x, localPos.y)
    if luaBlock.RefreshUILayout then
      luaBlock:RefreshUILayout()
    end
    luaBlock:PrepareTriggerRect()
    luaBlock:SyncStageLayerRect()
    luaBlock:PopUp()
    self._msgHandler:dispatcher(AIDefine.msg.UPDATE_BLOCK_LINK_LINE, luaBlock:GetUUID())
    local project = GetInst("AIProjectManager"):GetCurProject()
    if project then
      local node = project:FindNodeFast(luaBlock:GetUUID())
      if node then
        project:SetNodePosition(node, localPos.x, localPos.y)
        local parentLuaNode = luaBlock.GetParentLuaNode and luaBlock:GetParentLuaNode()
        if parentLuaNode then
          local newIndex = parentLuaNode:GetChildNewIndex(luaBlock)
          if project:MoveNodeChild("children", parentLuaNode:GetUUID(), luaBlock:GetUUID(), newIndex) then
            parentLuaNode:MoveChild(luaBlock:GetUUID(), newIndex)
          end
        end
      else
        MiniLog("Error! not find the node in project")
      end
    end
    if luaBlock:IsNode() then
      self._msgHandler:dispatcher(AIDefine.msg.REFRESH_ALLNODE_RUNIDX)
    end
  end
end

function AIEditorStageLayer:LineLinkMove(params)
  params = params or {}
  local gPos = params.globalPos
  local linkInfo = params.linkInfo
  if not linkInfo or not gPos then
    return
  end
  local fun = GetInst("AIEditorFunction")
  local stageLayePos = self.blockRoot:globalToLocal(gPos)
  linkInfo.stageLayePos = stageLayePos
  if linkInfo.targetLuaNode then
    local rect = linkInfo.targetLuaNode:GetStageLayerRect()
    if not fun:PosInRect(stageLayePos, rect) then
      MiniLog("LineLinkMove linktarget out", linkInfo.beginUUID, linkInfo.targetLuaNode:GetUUID())
      linkInfo.targetLuaNode = nil
    end
  elseif linkInfo.beginLuaNode then
    local rect = linkInfo.beginLuaNode:GetStageLayerRect()
    if not fun:PosInRect(stageLayePos, rect) then
      MiniLog("LineLinkMove linkbegin out", linkInfo.beginLuaNode:GetUUID(), linkInfo.targetUUID)
      linkInfo.beginLuaNode = nil
    end
  else
    local childrens = self.blockRoot:getChildren()
    for idx = #childrens, 1, -1 do
      local child = childrens[idx]
      local luaNode = child.luaScript
      if luaNode and luaNode:GetUiNode() and luaNode:GetUiNode():isVisible() then
        local lingFlg = luaNode.IsLinkWidth and luaNode:IsLinkWidth(linkInfo.targetUUID or linkInfo.beginUUID)
        if not lingFlg then
          local lookTarget = linkInfo.findInput and luaNode.InputIsShow and luaNode:InputIsShow() and luaNode:GetUUID() ~= linkInfo.beginUUID
          local lookBegin = linkInfo.findOutput and luaNode.OutputIsShow and luaNode:OutputIsShow() and luaNode:GetUUID() ~= linkInfo.targetUUID
          if lookTarget or lookBegin then
            local range1 = luaNode:GetStageLayerRect()
            if range1 and fun:PosInRect(stageLayePos, range1) then
              if linkInfo.findInput then
                linkInfo.targetLuaNode = luaNode
              else
                linkInfo.beginLuaNode = luaNode
              end
              MiniLog("LineLinkMove link", linkInfo.beginUUID, luaNode:GetUUID())
              break
            end
          end
        end
      end
    end
  end
end

function AIEditorStageLayer:TimeForRefreshRunsort(isStop)
  if self._refreshNodeRunSortTimer then
    GetInst("MiniUIScheduler"):unreg(self._refreshNodeRunSortTimer)
    self._refreshNodeRunSortTimer = nil
  end
  if not isStop then
    self._refreshNodeRunSortTimer = GetInst("MiniUIScheduler"):regGloabel(function()
      self:RefreshAllNodeRunsort()
    end, 0.02, 1, 0, false)
  end
end

function AIEditorStageLayer:RefreshAllNodeRunsort()
  local project = GetInst("AIProjectManager"):GetCurProject()
  local rootNode = project:GetRootNode()
  local factory = GetInst("AIEditorFactory")
  local func
  
  function func(children, forceIndex)
    if not children then
      return
    end
    for _, v in pairs(children) do
      local uuid = v.uuid
      local luaNode = factory:GetLuaNode(uuid)
      if luaNode and luaNode._contentNode then
        luaNode:GetCfg().RunSort = forceIndex or v.RunSort
        luaNode._contentNode.cfg.RunSort = forceIndex or v.RunSort
        luaNode._contentNode:RefreshIndex()
      end
      func(v.Decorators, forceIndex)
      func(v.children, forceIndex)
    end
  end
  
  local rootLuaNode = factory:GetLuaNode(rootNode.uuid)
  if rootLuaNode._contentNode then
    rootLuaNode._contentNode:RefreshIndex()
  end
  func(rootNode.children)
  local topNodes = project:GetTopNodes() or {}
  func(topNodes, 0)
end

function AIEditorStageLayer:SetRootScale(scale, targetPos)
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
    self.curScale = scale
    self.root:setScale(scale, scale)
    if not GetInst("AIEditorFunction"):IsRunMode() then
      GetInst("AIEditorInterface"):SetScale(scale)
      local project = GetInst("AIProjectManager"):GetCurProject()
      project:SetScale(scale)
    end
    self.rangeUpdated = false
    self:NeedChangeSize()
    self:RetorePos()
    self._msgHandler:dispatcher(AIDefine.msg.STAGELAYER_SCALE_CHANGE)
  end
  return retFlg
end

function AIEditorStageLayer:PosBeforeChange(targetPos)
  if not self.recordMidLocalPos then
    if targetPos then
      self.recordTargetGlobalPos = targetPos
      self.recordMidLocalPos = self.blockRoot:globalToLocal(targetPos)
    else
      local ctrlSize = self.ctrlRoot:getSize()
      local gPos = self.ctrlRoot:localToGlobal({
        x = ctrlSize.width / 2,
        y = ctrlSize.height / 2
      })
      self.recordTargetGlobalPos = gPos
      self.recordMidLocalPos = self.blockRoot:globalToLocal(gPos)
    end
  end
end

function AIEditorStageLayer:RetorePos()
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

function AIEditorStageLayer:ChangeSizeRecodePos()
  if not self.recordMidLocalPos then
    local ctrlSize = self.ctrlSize
    local gPos = self.ctrlRoot:localToGlobal({
      x = ctrlSize.width / 2,
      y = ctrlSize.height / 2
    })
    self.nodeRootLocalPos = self.blockRoot:globalToLocal(gPos)
  end
end

function AIEditorStageLayer:RetoreChangeSizePos()
  if self.nodeRootLocalPos then
    local newGpos = self.blockRoot:localToGlobal(self.nodeRootLocalPos)
    local newPos = self.ctrlRoot:globalToLocal(newGpos)
    local ctrlSize = self.ctrlRoot:getSize()
    local needPos = {
      x = ctrlSize.width / 2,
      y = ctrlSize.height / 2
    }
    local dif = cc.pSub(needPos, newPos)
    local pos = self.root:getPosition()
    self:SetRootPos(pos.x + dif.x, pos.y + dif.y)
    self.nodeRootLocalPos = nil
  end
end

function AIEditorStageLayer:SetBlockRootPos()
  self.blockRoot:setPosition(self.bgSize.width / 2, self.bgSize.height / 2)
  self.lineRoot:setPosition(self.bgSize.width / 2, self.bgSize.height / 2)
end

function AIEditorStageLayer:SetRootPos(oldEndPosX, oldEndPosY)
  if not oldEndPosX or not oldEndPosY then
    local pos = self.root:getPosition()
    oldEndPosX = pos.x
    oldEndPosY = pos.y
  end
  self:RangeCal()
  local endPosX = oldEndPosX
  local endPosY = oldEndPosY
  endPosX = oldEndPosX > self.rootMaxPosX and self.rootMaxPosX or oldEndPosX
  endPosX = endPosX < self.rootMinPosX and self.rootMinPosX or endPosX
  endPosY = oldEndPosY > self.rootMaxPosY and self.rootMaxPosY or oldEndPosY
  endPosY = endPosY < self.rootMinPosY and self.rootMinPosY or endPosY
  self.root:setPosition(endPosX, endPosY)
  local project = GetInst("AIProjectManager"):GetCurProject()
  if project then
    project:SetPosition(endPosX, endPosY)
  end
  return oldEndPosX ~= endPosX or oldEndPosY ~= endPosY
end

function AIEditorStageLayer:CalNewSize()
  local width = self.fullScreenSize.width / self.curScale * 2 + self.midRect.siginWidth * 2
  local height = self.fullScreenSize.height / self.curScale * 2 + self.midRect.siginHeight * 2
  return {
    width = math.ceil(width),
    height = math.ceil(height)
  }
end

function AIEditorStageLayer:NeedChangeSize()
  local newSize = self:CalNewSize()
  if newSize.width ~= self.bgSize.width or newSize.height ~= self.bgSize.height then
    self.bgSize = newSize
    self:ChangeSizeRecodePos()
    self.root:setSize(newSize.width, newSize.height)
    self:SetBlockRootPos()
    self:RetoreChangeSizePos()
  end
end

function AIEditorStageLayer:CalMidRect(newRect)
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

function AIEditorStageLayer:GetMidRect(isSetScreen)
  if not self._workHasInit then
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
  local factory = GetInst("AIEditorFactory")
  local ids = GetInst("AIEditorUIHelper"):GetAllTopIds(true)
  for idx = #ids, 1, -1 do
    local uuid = ids[idx]
    local luaNode = factory:GetLuaNode(uuid)
    if luaNode then
      if luaNode.rangRect then
        self:CalMidRect(luaNode.rangRect)
      end
    else
      MiniLog("error ! not find luanode", uuid)
    end
  end
  self.rangeUpdated = false
  self:NeedChangeSize()
end

function AIEditorStageLayer:RangeCal()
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

function AIEditorStageLayer:touchBegin(context)
  self.touchIds = self.touchIds or {}
  self.touchPos = self.touchPos or {}
  self:StopAdjustTimer()
  local _input = context:getInput()
  local touchId = _input:getTouchId()
  local pos = _input:getPosition()
  if GetInst("AIEditorFunction"):GetMouseIsRightButton(context) then
    return
  end
  print("touch id begin:", touchId)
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

function AIEditorStageLayer:touchsMove(context)
  local _input = context:getInput()
  local touchId = _input:getTouchId()
  local pos = _input:getPosition()
  if self.isMultTouch then
    if self.touchPos[touchId] then
      self.touchPos[touchId].curPos = pos
    end
    local touchModel = GetInst("AIEditorUIHelper"):GetTouchModel()
    if touchModel == AIDefine.TouchModel.Drag_Block then
      self.touchPos[touchId].oldPos = pos
      return
    end
    GetInst("AIEditorUIHelper"):SetIsHasMove(true)
    GetInst("AIEditorUIHelper"):SetTouchModel(AIDefine.TouchModel.Canvas_Scale)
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
    if GetInst("AIEditorUIHelper"):GetTouchingBlockID() ~= -1 or GetInst("AIEditorUIHelper"):GetTouchModel() == AIDefine.TouchModel.Drag_Block then
      return
    end
    local curPos = _input:getPosition()
    if self.beginPos and math.abs(curPos.x - self.beginPos.x) <= 4 and 4 >= math.abs(curPos.y - self.beginPos.y) then
      return
    end
    local deltaX = curPos.x - self.beginPos.x
    local deltaY = curPos.y - self.beginPos.y
    self:SetRootPos(deltaX + self.rootPos.x, deltaY + self.rootPos.y)
    self.beginPos = curPos
    self.rootPos = self.root:getPosition()
  end
end

function AIEditorStageLayer:touchsEnd(context)
  local has = false
  if context and context.getInput and self.touchPos and self.touchIds then
    local touchId = context:getInput():getTouchId()
    has = self.touchPos[touchId]
    self:RemoveTouchId(touchId)
  end
  if not self.isTouchBegin then
    return
  end
  if GetInst("AIEditorUIHelper"):GetTouchModel() == AIDefine.TouchModel.Drag_Block then
    return
  end
  if context and has and self.beginPos then
    local curPos = context:getInput():getPosition()
    self:SetRootPos(curPos.x - self.beginPos.x + self.rootPos.x, curPos.y - self.beginPos.y + self.rootPos.y)
  end
  self.isTouchBegin = false
  self:StopAdjustTimer()
end

function AIEditorStageLayer:RemoveTouchId(touchId)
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
  local curModel = GetInst("AIEditorUIHelper"):GetTouchModel()
  if AIDefine.TouchModel.Canvas_Scale == curModel and not self.isMultTouch then
    GetInst("AIEditorUIHelper"):SetTouchModel(AIDefine.TouchModel.None)
  end
end

function AIEditorStageLayer:calTouchScale()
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

function AIEditorStageLayer:GetDistance(pos1, pos2)
  local pos = {
    x = pos2.x - pos1.x,
    y = pos2.y - pos1.y
  }
  return math.sqrt(pos.x * pos.x + pos.y * pos.y)
end

function AIEditorStageLayer:StopAdjustTimer(notRest)
end

function AIEditorStageLayer:moveStageAdjustTimer()
end

function AIEditorStageLayer:SetBlockVisibleAtMoveStage()
end

function AIEditorStageLayer:SmallChangeScale(isBig, pos)
  if not self._canMouseWheel then
    return
  end
  local lCtrlIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_RCTRL)
  local rCtrlIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_LCTRL)
  local ctrlIsDown = lCtrlIsDown or rCtrlIsDown
  if ctrlIsDown then
    local dScale = isBig and 0.05 or -0.05
    self:SetRootScale(self.curScale + dScale, pos)
  else
    local offsetY = self.fullScreenSize.height / 7
    offsetY = isBig and offsetY or -offsetY
    local curPos = self.root:getPosition()
    curPos.y = curPos.y + offsetY
    self:SetRootPos(curPos.x, curPos.y)
  end
  self:SetBlockVisibleAtMoveStage()
end

function AIEditorStageLayer:SetCanMouseWheel(flg)
  self._canMouseWheel = flg
end

function AIEditorStageLayer:ClearAllBlock()
  local cmdMG = GetInst("AIEditorCmdManager")
  local factory = GetInst("AIEditorFactory")
  local allBlock = GetInst("AIEditorUIHelper"):GetAllTopIds(true)
  local cmdList = cmdMG:NewCmdBranch()
  for _, uuid in ipairs(allBlock) do
    local luaBlock = factory:GetLuaNode(uuid)
    if luaBlock and luaBlock:GetCfg().Type ~= AIDefine.NodeType.Root and luaBlock.GetUnlinkCmd then
      local tmp = luaBlock:GetUnlinkCmd(nil, 0)
      cmdList:AddAndExecteSubCmd(tmp)
    end
  end
  for _, uuid in ipairs(allBlock) do
    local luaBlock = factory:GetLuaNode(uuid)
    if luaBlock and luaBlock:GetCfg().Type ~= AIDefine.NodeType.Root then
      cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(uuid))
      cmdList:AddAndExecteSubCmd(cmdMG:BeDelete(uuid, true))
    end
  end
  cmdList:Commit()
  self:GetMidRect()
end

function AIEditorStageLayer:UnlinkNode(param)
  local uuid = param.uuid
  local cmdMG = GetInst("AIEditorCmdManager")
  local factory = GetInst("AIEditorFactory")
  local luaBlock = factory:GetLuaNode(uuid)
  if luaBlock then
    local cmdList = luaBlock:GetUnlinkCmd(nil, 1)
    cmdList:Commit()
  end
end

function AIEditorStageLayer:DeleteNode(param)
  param.delete = 1
  local uuid = param.uuid
  local cmdMG = GetInst("AIEditorCmdManager")
  local factory = GetInst("AIEditorFactory")
  local luaBlock = factory:GetLuaNode(uuid)
  local cmdList = cmdMG:NewCmdBranch()
  if luaBlock.GetUnlinkCmd then
    local tmp = luaBlock:GetUnlinkCmd(nil, 1)
    cmdList:AddAndExecteSubCmd(tmp)
  end
  cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(uuid))
  cmdList:AddAndExecteSubCmd(cmdMG:BeDelete(uuid, false))
  cmdList:Commit()
  GetInst("AIEditorInterface"):StandReportEventEditor("AITREE_MAININTERFACE", "DelNode", "click", {standby1 = 1})
end

function AIEditorStageLayer:DeleteNodeAndChild(param)
  local uuid = param.uuid
  local cmdMG = GetInst("AIEditorCmdManager")
  local factory = GetInst("AIEditorFactory")
  local project = GetInst("AIProjectManager"):GetCurProject()
  local luaBlock = factory:GetLuaNode(uuid)
  local cmdList = cmdMG:NewCmdBranch()
  local func
  local uuids = {uuid}
  local aiNode = project:FindNodeFast(uuid)
  
  function func(chilren)
    for _, oneChild in ipairs(chilren or {}) do
      func(oneChild.children)
      table.insert(uuids, oneChild.uuid)
    end
  end
  
  func(aiNode.children)
  if luaBlock.GetUnlinkCmd then
    local tmp = luaBlock:GetUnlinkCmd(nil, -1)
    cmdList:AddAndExecteSubCmd(tmp)
  end
  for i = 1, #uuids do
    local tmpUUID = uuids[i]
    cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(tmpUUID))
    cmdList:AddAndExecteSubCmd(cmdMG:BeDelete(tmpUUID, false))
  end
  cmdList:Commit()
  GetInst("AIEditorInterface"):StandReportEventEditor("AITREE_MAININTERFACE", "DelNode", "click", {
    standby1 = param.delete or 2
  })
end

function AIEditorStageLayer:DeleteSelectBlock()
  local help = GetInst("AIEditorUIHelper")
  local luaBlock = help:GetCtrlBlockBySelectNode()
  if luaBlock and not luaBlock:IsAIRoot() then
    help:SetSelectedNode(luaBlock)
    self:DeleteNode({
      uuid = luaBlock:GetId()
    })
    self._msgHandler:dispatcher(AIDefine.msg.CLOSE_SELECTOR)
  end
end

function AIEditorStageLayer:UnLinkLine(param)
  local uuid = param.uuid
  local isInput = param.isInput
  local cmdMG = GetInst("AIEditorCmdManager")
  local factory = GetInst("AIEditorFactory")
  local luaBlock = factory:GetLuaNode(uuid)
  local cmdList = cmdMG:NewCmdBranch()
  if isInput then
    luaBlock:GetUnlinkCmd(cmdList, 0)
  else
    luaBlock:ClearOutputLineCmd(cmdList)
  end
  cmdList:Commit()
end

function AIEditorStageLayer:PasteCopyBlocks(param)
  local copyInfo = param.blockCfgTab or GetInst("AIEditorUIHelper"):GetCopyInfo()
  if not copyInfo then
    return
  end
  local dataAdapter = GetInst("AIDataAdapter")
  local factory = GetInst("AIEditorFactory")
  dataAdapter:PrepareCopyInfo(copyInfo)
  if copyInfo.varinfo and next(copyInfo.varinfo) then
    local project = GetInst("AIProjectManager"):GetCurProject()
    if project then
      local bcreatre = false
      for _, varinfo in pairs(copyInfo.varinfo) do
        local var = project:GetVariableByUUid(varinfo.uuid)
        if not var and project:CanNewVarlib(varinfo.Type) then
          project:CreateVariable(varinfo.Type, varinfo.name .. "01", varinfo.defaultval, varinfo.uuid)
          self._msgHandler:dispatcher(VisualCodeDef.msg.CREATE_CUSTOM_VAR, {
            varID = varinfo.uuid,
            paramID = varinfo.Type,
            name = varinfo.name .. "01"
          })
          bcreatre = true
        end
      end
      if bcreatre then
        project:SaveBlackBoard()
      end
    end
  end
  local cmdMG = GetInst("AIEditorCmdManager")
  local cmdList = cmdMG:NewCmdBranch()
  local pos = param.gPos or {
    x = self.fullScreenSize.width / 2,
    y = self.fullScreenSize.height / 2
  }
  local localPos = self.blockRoot:globalToLocal(pos)
  local index = copyInfo.index or 1
  local offset
  if param.gPos then
    offset = cc.pSub(localPos, copyInfo.blockData[1].Position)
  else
    offset = {
      x = 100 * index,
      y = 100 * index
    }
  end
  for _, tmpCfg in ipairs(copyInfo.blockData) do
    dataAdapter:OffsetCfgPosition(tmpCfg, offset)
    cmdList:AddAndExecteSubCmd(cmdMG:NewBlock(tmpCfg, tmpCfg.uuid))
    cmdList:AddAndExecteSubCmd(cmdMG:BeTopBlock(tmpCfg.uuid, tmpCfg.Position.x, tmpCfg.Position.y))
  end
  for _, tmpLinkInfo in ipairs(copyInfo.linkInfos) do
    cmdList:AddAndExecteSubCmd(ClassList.AIEditorCmdLink.new(tmpLinkInfo))
  end
  cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdFunc.new({
    executeFunc = function()
      local info = GetInst("AIEditorUIHelper"):GetCopyInfo()
      if info then
        info.index = info.index + 1
      end
    end,
    revokeFunc = function()
      local info = GetInst("AIEditorUIHelper"):GetCopyInfo()
      if info then
        info.index = info.index - 1
      end
    end
  }))
  cmdList:Commit()
  GetInst("AIEditorInterface"):StandReportEventEditor("AITREE_MAININTERFACE", "CopyNode", "click", {
    standby1 = 1 < #copyInfo.blockData and 2 or 1
  })
end

function AIEditorStageLayer:CreateTopBlock(param)
  param = param or {}
  if param.cfg and param.gPos then
    local cmdMG = GetInst("AIEditorCmdManager")
    local cmdList = cmdMG:NewCmdBranch()
    local uuid = GetInst("AIUUIDManager"):GenNodeUUID()
    local pos = self.blockRoot:globalToLocal(param.gPos)
    cmdList:AddAndExecteSubCmd(cmdMG:NewBlock(param.cfg, uuid))
    cmdList:AddAndExecteSubCmd(cmdMG:BeTopBlock(uuid, pos.x, pos.y))
    cmdList:Commit()
    local eventTab = {
      standby1 = param.cfg.ID or 10000,
      standby2 = param.cfg.BlockType
    }
    GetInst("AIEditorInterface"):StandReportEventEditor("AITREE_MAININTERFACE", "AddNode", "place", eventTab)
  end
end

function AIEditorStageLayer:MoveLayer(deltaX, deltaY)
  if not deltaX or not deltaY then
    return
  end
  local deltaPos = {x = deltaX, y = deltaY}
  local oldPos = self.root:getPosition()
  local newPos = cc.pAdd(oldPos, deltaPos)
  self:SetRootPos(newPos.x, newPos.y)
  self:SetBlockVisibleAtMoveStage()
end

function AIEditorStageLayer:RegisetEvent()
  local tag = 101
  self.root:setTouchable(true)
  self.root:addEventListener(UIEventType_TouchBegin, function(context)
    if GetInst("AIEditorUIHelper"):GetTouchingBlockID() == -1 then
      self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_EMPTY)
    end
    self:touchBegin(context)
    context:captureTouch()
    self._msgHandler:dispatcher(AIDefine.msg.CLOSE_BLOCK_TEMPLETE_LIST)
  end, tag)
  self.root:addEventListener(UIEventType_TouchMove, function(context)
    self:touchsMove(context)
  end, tag)
  self.root:addEventListener(UIEventType_TouchEnd, function(context)
    self:touchsEnd(context)
  end, tag)
  self.root:addEventListener(UIEventType_MouseWheel, function(context)
    local delta = context:getInput():getMouseWheelDelta()
    local pos = context:getInput():getPosition()
    self:SmallChangeScale(delta <= 0, pos)
  end, tag)
end

function AIEditorStageLayer:EventTab()
  local switch = {
    [AIDefine.msg.SCREEN_SIZE_CHANGE] = function(eventName, param)
      self:SetScreenSize()
    end,
    [AIDefine.msg.PLACE_BLOCK] = function(eventName, param)
      local luaBlock = param.luaBlock
      local dragInfo = param.dragInfo
      self:AcceptDragBlock(luaBlock, dragInfo)
    end,
    [AIDefine.msg.DRAG_BLOCK_MOVING] = function(eventName, param)
      self:DragBlockMove(param.luaBlock, param.dragInfo)
    end,
    [AIDefine.msg.TO_STAGELAYER_POS] = function(eventName, param)
      self:GlobalPosToLocal(param.tab)
    end,
    [AIDefine.msg.SYNC_BLOCK_RECT] = function(eventName, param)
      self:GetMidRect()
    end,
    [AIDefine.msg.SYNC_COMMENTS_RECT] = function(eventName, param)
      self:GetMidRect()
    end,
    [AIDefine.msg.MENU_BTN_CLEAR_WORKSPACE] = function(eventName, param)
      self:ClearAllBlock()
    end,
    [AIDefine.msg.MENU_BTN_UNLINK_NODE] = function(eventName, param)
      self:UnlinkNode(param)
    end,
    [AIDefine.msg.MENU_BTN_DELETE_NODE] = function(eventName, param)
      self:DeleteNode(param)
    end,
    [AIDefine.msg.MENU_BTN_DELETE_NODE_AND_CHILD] = function(eventName, param)
      self:DeleteNodeAndChild(param)
    end,
    [AIDefine.msg.DELETE_CURRENT_SELECT_BLOCK] = function(eventName, param)
      self:DeleteSelectBlock()
    end,
    [AIDefine.msg.MENU_BTN_UNLINK_LINE] = function(eventName, param)
      self:UnLinkLine(param)
    end,
    [AIDefine.msg.MENU_BTN_PASTE_BLOCK] = function(eventName, param)
      param = param or {}
      param.isMenuCopy = true
      self:PasteCopyBlocks(param)
    end,
    [AIDefine.msg.CLICK_TEMPLETE_BOX_BLOCK] = function(eventName, param)
      self:CreateTopBlock(param)
    end,
    [AIDefine.msg.SMALL_BTN_CLICK] = function(eventName, param)
      self:BtnChangeScale(false)
    end,
    [AIDefine.msg.BIG_BTN_CLICK] = function(eventName, param)
      self:BtnChangeScale(true)
    end,
    [AIDefine.msg.LINE_LINK_TO_POS] = function(eventName, param)
      self:LineLinkMove(param)
    end,
    [AIDefine.msg.REFRESH_ALLNODE_RUNIDX] = function(eventName, param)
      self:TimeForRefreshRunsort()
    end,
    [AIDefine.msg.DEBUG_VIEW_SIZE_CHANGE_END] = function(eventName, param)
      self.ctrlSize = self.ctrlRoot:getSize()
    end,
    [AIDefine.msg.BLOCK_MASK_TOUCH_BEGIN] = function(eventName, context)
      self:touchBegin(context)
    end,
    [AIDefine.msg.BLOCK_MASK_TOUCH_MOVE] = function(eventName, context)
      self:touchsMove(context)
    end,
    [AIDefine.msg.BLOCK_MASK_TOUCH_END] = function(eventName, context)
      self:touchsEnd(context)
    end,
    [AIDefine.msg.BLOCK_MASK_MOUSE_WHEEL] = function(eventName, context)
      local delta = context:getInput():getMouseWheelDelta()
      local pos = context:getInput():getPosition()
      self:SmallChangeScale(delta <= 0, pos)
    end,
    [AIDefine.msg.MOVE_LAYER] = function(eventName, param)
      self:MoveLayer(param.deltaX, param.deltaY)
    end,
    [AIDefine.msg.DELETE_CUSTOM_VAR] = function(eventName, param)
      if param.itemref then
        for _, refinfo in pairs(param.itemref) do
          for puuid, info in pairs(refinfo.info) do
            for i = 1, #info do
              local argid = info[i].argid
              local luaNode = GetInst("AIEditorFactory"):GetLuaNode(argid)
              if luaNode then
                local container = luaNode:GetContainer()
                if container then
                  luaNode:PickUp()
                end
                luaNode:RemoveFromParent()
                luaNode:RemoveNode()
                GetInst("AIProjectManager"):GetCurProject():DeleteNodeByUUID(argid)
              end
            end
          end
        end
      end
    end,
    [AIDefine.msg.SAVE_CUSTOM_VAR] = function(eventName, param)
      local paramid = param.paramID
      local varid = param.varID
      local project = GetInst("AIProjectManager"):GetCurProject()
      local itemqute = project:FindVarQuote(paramid, varid)
      if itemqute then
        for _, refinfo in pairs(itemqute) do
          for puuid, info in pairs(refinfo.info) do
            for i = 1, #info do
              local argid = info[i].argid
              local luaNode = GetInst("AIEditorFactory"):GetLuaNode(argid)
              if luaNode then
                if luaNode.cfg and luaNode.cfg.Name then
                  luaNode.cfg.Name = param.name
                end
                if luaNode.cfg and luaNode.cfg.params and luaNode.cfg.params[1] and luaNode.cfg.params[1][1] then
                  luaNode.cfg.params[1][1] = param.name
                end
                if luaNode.paramNodeList and luaNode.paramNodeList[1] and luaNode.paramNodeList[1][1] and luaNode.paramNodeList[1][1].cfg and luaNode.paramNodeList[1][1].cfg.value then
                  luaNode.paramNodeList[1][1].cfg.value = param.name
                end
                local node = project:FindNode(argid) or project:FindNodeFast(argid)
                if node then
                  node.Name = param.name
                  if node.messages and node.messages.msg then
                    node.messages.msg = param.name
                  end
                end
                luaNode:Refresh()
                luaNode:AutoRefreshRoot()
              end
            end
          end
        end
      end
    end,
    [AIDefine.msg.EDIT_BROADCAST] = function(eventName, param)
      self:ReferBlockCastBlock(false, param.id, param.name, param.argList)
    end,
    [AIDefine.msg.DELETE_BROADCAST] = function(eventName, param)
      self:ReferBlockCastBlock(true, param.id, param.name, param.argList)
    end,
    [AIDefine.msg.DELETE_BROADCAST_EVENTBLOCK] = function(eventName, param)
      local paramid = param.paramID
      local referid = param.refids[1]
      if referid then
        local msgid = utils.split(referid, "_")[2]
        local project = GetInst("AIProjectManager"):GetCurProject()
        local itemqute = project:FindVarQuote(paramid, msgid)
        if not next(itemqute) then
          local msginfo = GetInst("VCCustomMsgMgr"):GetMsgById(msgid)
          if msginfo then
            local reginfo = {}
            for _, v in pairs(param.refids) do
              table.insert(reginfo, {referId = v, del = true})
            end
            self:ReferBlockArgBlock(reginfo)
          end
        end
      end
    end
  }
  return switch
end

function AIEditorStageLayer:ReferBlockCastBlock(isdel, msgid, msgname, argList)
  local paramid = 1090
  local varid = msgid
  local project = GetInst("AIProjectManager"):GetCurProject()
  local itemqute = project:FindVarQuote(paramid, varid)
  if itemqute and next(itemqute) then
    local reginfo = {}
    for _, refinfo in pairs(itemqute) do
      for puuid, info in pairs(refinfo.info) do
        local parnode = project:FindNode(puuid) or project:FindNodeFast(puuid)
        if parnode and parnode.BlockType == 1 and parnode.messages and parnode.messages.args then
          for s = 1, #parnode.messages.args do
            if parnode.messages.args[s].referId and parnode.messages.args[s].referId ~= "" then
              local tmp = utils.split(parnode.messages.args[s].referId, "_")
              if tmp[1] == "msg" then
                if isdel then
                  reginfo[tmp[3]] = {
                    referId = parnode.messages.args[s].referId,
                    ref = false,
                    del = true
                  }
                else
                  reginfo[tmp[3]] = {
                    referId = parnode.messages.args[s].referId,
                    ref = true,
                    del = true
                  }
                end
              end
            end
          end
        end
        for i = 1, #info do
          local argid = info[i].argid
          local luaNode = GetInst("AIEditorFactory"):GetLuaNode(argid)
          if luaNode then
            if isdel then
              luaNode:ReSetMessageBlock("")
            else
              luaNode:ReSetMessageBlock(varid)
            end
          end
        end
      end
    end
    if reginfo then
      if not isdel then
        for i = 1, #argList do
          if reginfo[argList[i].id] then
            reginfo[argList[i].id].del = false
            reginfo[argList[i].id].value = msgname .. "_" .. argList[i].value
          end
        end
      end
      self:ReferBlockArgBlock(reginfo)
    end
  end
end

function AIEditorStageLayer:ReferBlockArgBlock(reginfo)
  if reginfo then
    local project = GetInst("AIProjectManager"):GetCurProject()
    for referid, vv in pairs(reginfo) do
      local itemqute = project:FindCustomArgQuote(vv.referId)
      for _, refinfo in pairs(itemqute) do
        for puuid, info in pairs(refinfo.info) do
          for i = 1, #info do
            local argid = info[i].argid
            local luaNode = GetInst("AIEditorFactory"):GetLuaNode(argid)
            if luaNode then
              if vv.del then
                local container = luaNode:GetContainer()
                if container then
                  luaNode:PickUp()
                end
                luaNode:RemoveFromParent()
                luaNode:RemoveNode()
                project:DeleteNodeByUUID(argid)
              else
                local cfgnode = project:FindNode(argid) or project:FindNodeFast(argid)
                if cfgnode then
                  if cfgnode.messages and cfgnode.messages.msg then
                    cfgnode.messages.msg = vv.value
                  end
                  if cfgnode.outerArg and cfgnode.outerArg.Desc then
                    cfgnode.outerArg.Desc = vv.value
                  end
                  if cfgnode.outerArg and cfgnode.outerArg.innerOutputer and cfgnode.outerArg.innerOutputer.messages and cfgnode.outerArg.innerOutputer.messages.msg then
                    cfgnode.outerArg.innerOutputer.messages.msg = vv.value
                  end
                end
                if luaNode.defCfg and luaNode.defCfg.name then
                  luaNode.defCfg.name = vv.value
                end
                if luaNode.defCfg and luaNode.defCfg.messages and luaNode.defCfg.messages.msg then
                  luaNode.defCfg.messages.msg = vv.value
                end
                if luaNode.cfg and luaNode.cfg.params and luaNode.cfg.params[1] and luaNode.cfg.params[1][1] then
                  luaNode.cfg.params[1][1] = vv.value
                end
                if luaNode.cfg and luaNode.cfg.name then
                  luaNode.cfg.name = vv.value
                end
                if luaNode.paramNodeList and luaNode.paramNodeList[1] and luaNode.paramNodeList[1][1] and luaNode.paramNodeList[1][1].cfg and luaNode.paramNodeList[1][1].cfg.value then
                  luaNode.paramNodeList[1][1].cfg.value = vv.value
                end
                luaNode:Refresh()
                luaNode:AutoRefreshRoot()
              end
            end
          end
        end
      end
    end
  end
end

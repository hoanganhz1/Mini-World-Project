local AIEditorNode = ClassEx("AIEditorNode", ClassList.AIEditorScriptNode)

function AIEditorNode:Init(data)
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self._parentUiNode = data.parentNode
  self.commentsInst = nil
  self._bgNode = nil
  self._inputNode = nil
  self._decoratorNodes = {}
  self._contentNode = nil
  self._outputNode = nil
  self._childScriptNodes = {}
  self._intputVisible = false
  self._parentLuaNode = nil
  self._tempDecoratorNode = nil
  self._tmpDecoratiorIdx = nil
  self.index = nil
  self.isBlock = true
  self:CreateUI()
  self:RefreshUILayout()
  if data.uiCfg.comments and data.uiCfg.comments.status ~= nil and not GetInst("AIEditorFunction"):IsRunMode() then
    local commentsInst = ClassList.AIEditorCommentsNode.new()
    self:SetCommentsInst(commentsInst)
    commentsInst:InitData({
      id = self.cfg.uuid,
      typ = VisualCodeDef.CommentsType.blockComments,
      root = self:GetUiNode(),
      blockType = self:GetBlockType(),
      isPreview = self.previewData ~= nil
    })
    commentsInst:loadCommentsFromDB(data.uiCfg.comments)
  end
end

function AIEditorNode:OnInit()
end

function AIEditorNode:CreateUI()
  local cfg = self:GetCfg()
  self.uiNode = UIPackage:createObject("ugc_aieditor", "baseNode")
  self.uiNode:setPivot(0, 0, true)
  self.uiNode:setName(string.format("%d_%s_%s", cfg.com or 1, cfg.type or "1", self:GetId() or ""))
  self.bgNode = self.uiNode:getChild("bgNode")
  self._inputNode = self.uiNode:getChild("input")
  self._outputNode = self.uiNode:getChild("output")
  self._select = self.uiNode:getChild("select")
  if self._parentUiNode and not self.uiNode:getParent() then
    self._parentUiNode:addChild(self.uiNode)
  end
  self:CreateInterface()
  self:CreateDecorator(cfg.Decorators)
  self:RefreshContent()
  self:CreateChildren(cfg.Children)
  AIEditorNode.super.CreateUI(self)
end

function AIEditorNode:CreateInterface()
  local intputVisible = true
  local outputVisible = true
  if self._isCfgNode or self.cfg.Type == AIDefine.NodeType.Root or self.cfg.BlockType == AIDefine.AIBlockType.Decorator then
    intputVisible = false
  end
  if self._isCfgNode or self.cfg.BlockType == AIDefine.AIBlockType.Event or self.cfg.BlockType == AIDefine.AIBlockType.Decorator or self.cfg.BlockType == AIDefine.AIBlockType.Condition or self.cfg.BlockType == AIDefine.AIBlockType.Action then
    outputVisible = false
  end
  if intputVisible then
    if not GetInst("AIEditorFunction"):IsRunMode() then
      self._inputNode:addEventListener(UIEventType_TouchBegin, function(context)
        if self.touchOutputBegin then
          return
        end
        self.touchInputBegin = true
        self.linkInfo = {}
        self.linkInfo.findOutput = true
        self.linkInfo.targetNode = self
        self.linkInfo.targetUUID = self:GetUUID()
        self.beginPos = context:getInput():getPosition()
        self.touchInputForMenu = true
        context:captureTouch()
        context:stopPropagation()
        self._touchIsRight = false
        if GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
          self._touchIsRight = true
          context:stopPropagation()
          return
        end
        if not GetClientInfo():isPC() and not self._isCfgNode then
          self:RegisterTouchBeginUpdate2(self.beginPos, true)
        end
      end)
      self._inputNode:addEventListener(UIEventType_TouchMove, function(context)
        if self.touchInputBegin then
          local curPos = context:getInput():getPosition()
          if math.abs(curPos.x - self.beginPos.x) >= 5 or 5 <= math.abs(curPos.y - self.beginPos.y) then
            self:UnRegisterTouchBeginUpdate2()
            if self.touchInputForMenu then
              self:LightInterface(true, true)
            end
            self.touchInputForMenu = false
            
            function self:moveFunc()
              self.touchOutputForMenu = false
              self._msgHandler:dispatcher(AIDefine.msg.LINE_LINK_TO_POS, {
                globalPos = curPos,
                linkInfo = self.linkInfo
              })
              self._msgHandler:dispatcher(AIDefine.msg.SHOW_LINE, self.linkInfo)
              self.beginPos = curPos
            end
          end
          self:TimerForMove()
        end
      end)
      self._inputNode:addEventListener(UIEventType_TouchEnd, function(context)
        self:UnRegisterTouchBeginUpdate2()
        self:TimerForMove(true)
        if not self.touchInputBegin then
          return
        end
        self:LightInterface(false)
        if self.touchInputForMenu then
          if self._touchIsRight then
            self:ShowUnlinkLineMenu(self.beginPos, true)
          end
        else
          self._msgHandler:dispatcher(AIDefine.msg.END_LINK_LINE, self.linkInfo)
        end
        self.beginPos = nil
        self.linkInfo = nil
        self._touchIsRight = false
        self.touchOutputBegin = false
      end)
    end
  else
    self._inputNode:setVisible(false)
  end
  if outputVisible then
    if not GetInst("AIEditorFunction"):IsRunMode() then
      self._outputNode:addEventListener(UIEventType_TouchBegin, function(context)
        self.touchOutputBegin = true
        self.linkInfo = {}
        self.linkInfo.findInput = true
        self.linkInfo.beginNode = self
        self.linkInfo.beginUUID = self:GetUUID()
        self.beginPos = context:getInput():getPosition()
        self.touchOutputForMenu = true
        context:captureTouch()
        context:stopPropagation()
        self._touchIsRight = false
        if GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
          self._touchIsRight = true
        end
        if not GetClientInfo():isPC() and not self._isCfgNode then
          self:RegisterTouchBeginUpdate2(self.beginPos, false)
        end
      end)
      self._outputNode:addEventListener(UIEventType_TouchMove, function(context)
        if self.touchOutputBegin then
          local curPos = context:getInput():getPosition()
          if math.abs(curPos.x - self.beginPos.x) >= 5 or 5 <= math.abs(curPos.y - self.beginPos.y) then
            self:UnRegisterTouchBeginUpdate2()
            if self.touchOutputForMenu then
              self:LightInterface(true, false)
            end
            self.touchOutputForMenu = false
            
            function self:moveFunc()
              self.touchOutputForMenu = false
              self._msgHandler:dispatcher(AIDefine.msg.LINE_LINK_TO_POS, {
                globalPos = curPos,
                linkInfo = self.linkInfo
              })
              self._msgHandler:dispatcher(AIDefine.msg.SHOW_LINE, self.linkInfo)
              self.beginPos = curPos
            end
          end
          self:TimerForMove()
        end
      end)
      self._outputNode:addEventListener(UIEventType_TouchEnd, function(context)
        self:UnRegisterTouchBeginUpdate2()
        self:TimerForMove(true)
        if not self.touchOutputBegin then
          return
        end
        self:LightInterface(false)
        if self.touchOutputForMenu then
          if self._touchIsRight then
            self:ShowUnlinkLineMenu(self.beginPos, false)
          end
        else
          self._msgHandler:dispatcher(AIDefine.msg.END_LINK_LINE, self.linkInfo)
        end
        self.beginPos = nil
        self.linkInfo = nil
        self._touchIsRight = false
        self.touchOutputBegin = false
      end)
    end
  else
    self._outputNode:setVisible(false)
  end
  self._intputVisible = intputVisible
  self._outputVisible = outputVisible
end

function AIEditorNode:CreateDecorator(cfg)
  for index, tmpUICfg in ipairs(cfg or {}) do
    local luaNode = GetInst("AIEditorFactory"):CreateNode({
      parentNode = self:GetUiNode(),
      uiCfg = tmpUICfg
    })
    if luaNode then
      luaNode:PrepareTriggerRect()
      luaNode:SyncStageLayerRect()
      luaNode:SetModifyNode(self)
      table.insert(self._decoratorNodes, luaNode)
    end
  end
end

function AIEditorNode:RefreshContent()
  local content = self.uiNode:getChild("content")
  self._contentNode = ClassList.AIEditorNodeContent.new({
    root = content,
    cfg = self:GetCfg(),
    isCfgNode = self._isCfgNode,
    parent = self
  })
  if self._isCfgNode then
    self._contentNode:HideOrderBg()
  end
end

function AIEditorNode:RefreshUILayout()
  local offsetHeight = 16
  local posY = offsetHeight
  local posX = 32
  local maxWidth = 0
  local tmpWidth = 0
  local hasInitTmp = false
  for i, v in ipairs(self._decoratorNodes) do
    v:RefreshUILayout()
    if self._tmpDecoratiorIdx == i then
      self._tempDecoratorNode:setPosition(posX, posY)
      tmpWidth = self._tempDecoratorNode:getWidth()
      maxWidth = math.max(tmpWidth, maxWidth)
      posY = posY + self._tempDecoratorNode:getHeight()
      hasInitTmp = true
    end
    tmpWidth = v:GetWidth()
    maxWidth = math.max(tmpWidth, maxWidth)
    v:SetPosition(posX, posY)
    posY = posY + v:GetHeight()
  end
  self._contentNode:RefreshUILayout()
  local contentHeight = self._contentNode:GetSize().height
  maxWidth = math.max(maxWidth, self._contentNode.uiNode:getWidth())
  if not hasInitTmp and self._tempDecoratorNode then
    self._tempDecoratorNode:setPosition(posX, posY)
    tmpWidth = self._tempDecoratorNode:getWidth()
    maxWidth = math.max(tmpWidth, maxWidth)
    posY = posY + self._tempDecoratorNode:getHeight()
    self._tempDecoratorNode:setWidth(maxWidth)
  end
  for i, v in ipairs(self._decoratorNodes) do
    if self._tmpDecoratiorIdx == i then
      self._tempDecoratorNode:setWidth(maxWidth)
    end
    v:SetWidth(maxWidth)
  end
  self._contentNode:SetWidth(maxWidth)
  self._contentNode:SetPosition(posX, posY)
  if self._isCfgNode then
    self._contentNode:SetPosition(0, 0)
    self.uiNode:setSize(maxWidth + 0, contentHeight)
  else
    local height = posY + contentHeight + offsetHeight
    self.uiNode:setSize(maxWidth + posX * 2, height)
  end
end

function AIEditorNode:SetTempDecoratorNode(fuiNode, index)
  if not fuiNode then
    if self._tempDecoratorNode then
      self._tempDecoratorNode:removeFromParent()
      self._tempDecoratorNode = nil
      self._tmpDecoratiorIdx = nil
    end
    self:RefreshUILayout()
    return
  end
  if self._tempDecoratorNode then
    self._tempDecoratorNode:RemoveFromParent()
  end
  self._tmpDecoratiorIdx = nil
  self._tempDecoratorNode = fuiNode
  if fuiNode then
    self._tmpDecoratiorIdx = index
    self.uiNode:addChild(fuiNode)
  end
  self:RefreshUILayout()
end

function AIEditorNode:LightInterface(light, isInput)
  if not light then
    self._inputNode:setIcon("ui://ugc_aieditor/img_interface")
    self._outputNode:setIcon("ui://ugc_aieditor/img_interface")
  elseif isInput then
    self._inputNode:setIcon("ui://ugc_aieditor/onTouch")
  else
    self._outputNode:setIcon("ui://ugc_aieditor/onTouch")
  end
end

function AIEditorNode:InputIsShow()
  return self._intputVisible
end

function AIEditorNode:OutputIsShow()
  return self._outputVisible
end

function AIEditorNode:GetDesc()
  return self.cfg.Desc
end

function AIEditorNode:SetDesc(desc)
  if self.cfg.Desc == desc then
    return
  end
  self.cfg.Desc = desc
  self._contentNode:SetDesc(desc)
  self:RefreshUILayout()
end

function AIEditorNode:SetBlockValue(val)
  self.cfg.Desc = val
  self._contentNode:SetBlockValue(val)
  self:RefreshUILayout()
  self:AutoRefreshRoot()
end

function AIEditorNode:CreateTempBlock(dragInfo)
  if not (dragInfo and dragInfo.ctrlLuaBlock) or dragInfo.targetLuaBlock ~= self and dragInfo.targetLuaBlock2 ~= self then
    return
  end
  if dragInfo.mergeType == AIDefine.merge.Be_Decorator and nil == self._tempDecoratorNode then
    local tmpNode = UIPackage:createObject("ugc_aieditor", "decoratorRangNode")
    if tmpNode then
      self:SetTempDecoratorNode(tmpNode, dragInfo.index)
    else
      print("create tmp node return empty!!!")
    end
  end
end

function AIEditorNode:ClearTempBlock()
  self:SetTempDecoratorNode(nil)
end

function AIEditorNode:UnRegisterTouchBeginUpdate2()
  if self.touchBeiginUpdateHandle2 then
    GetInst("MiniUIScheduler"):unreg(self.touchBeiginUpdateHandle2)
  end
  self.touchBeiginUpdateHandle2 = nil
end

function AIEditorNode:RegisterTouchBeginUpdate2(gPos, isInput)
  self:UnRegisterTouchBeginUpdate2()
  local dtime = 0
  self.touchBeiginUpdateHandle2 = GetInst("MiniUIScheduler"):regGloabel(function()
    dtime = dtime + 0.1
    if 0.6 < dtime then
      self:UnRegisterTouchBeginUpdate2()
      GetClientInfo():vibrate(20)
      if self:GetKeyVal(VisualCodeDef.blockFlgKey.varid) then
        self._touchBeginPos = nil
        self:ShowUnlinkLineMenu(gPos, isInput)
      end
    end
  end, 0.1, -1, 0.1, false)
end

function AIEditorNode:ShowUnlinkLineMenu(gPos, isInput)
  self._msgHandler:dispatcher(AIDefine.msg.SHOW_UNLINK_LINE, {
    pos = gPos,
    isInput = isInput,
    blockId = self:GetUUID()
  })
end

function AIEditorNode:TimerForMove(isStop)
  if isStop then
    if self.moveScheduler then
      if self.moveFunc then
        self:moveFunc()
      end
      GetInst("MiniUIScheduler"):unreg(self.moveScheduler)
      self.moveScheduler = nil
      self.moveFunc = nil
    end
  elseif not self.moveScheduler then
    self.moveScheduler = GetInst("MiniUIScheduler"):regGloabel(function()
      if self.moveFunc then
        self:moveFunc()
        self.moveFunc = nil
      end
    end, 0.05, 10000000, 0, false)
  end
end

function AIEditorNode:CreateChildren(children)
  if not children or #children == 0 then
    return
  end
  local selfCfg = self:GetCfg()
  local num = #children
  local x, y = selfCfg.x - ((num - 1) * 300 + 232) / 2 + 120, selfCfg.y + 250
  for index, tmpUICfg in ipairs(children) do
    tmpUICfg.x = tmpUICfg.x or x
    tmpUICfg.y = tmpUICfg.y or y
    local luaNode = GetInst("AIEditorFactory"):GetLuaNode(tmpUICfg.uuid)
    if not luaNode then
      luaNode = GetInst("AIEditorFactory"):CreateNode({
        parentNode = self._parentUiNode,
        uiCfg = tmpUICfg
      })
      if luaNode then
        luaNode:SetPosition(tmpUICfg.x, tmpUICfg.y)
        luaNode:PrepareTriggerRect()
        luaNode:SyncStageLayerRect()
        luaNode:SetParentLuaNode(self)
        x = x + 300
        table.insert(self._childScriptNodes, luaNode)
      end
    else
      table.insert(self._childScriptNodes, luaNode)
    end
  end
end

function AIEditorNode:ShowChildrenLine()
  for i, luaNode in ipairs(self._childScriptNodes) do
    local linkInfo = {
      beginUUID = self:GetUUID(),
      targetUUID = luaNode:GetUUID()
    }
    self._msgHandler:dispatcher(AIDefine.msg.SHOW_LINE, linkInfo)
    luaNode:ShowChildrenLine()
  end
end

function AIEditorNode:AddChild(uuid, index)
  local luaNode = GetInst("AIEditorFactory"):GetLuaNode(uuid)
  luaNode:SetParentLuaNode(self)
  if index then
    table.insert(self._childScriptNodes, index, luaNode)
  else
    table.insert(self._childScriptNodes, luaNode)
  end
end

function AIEditorNode:removeChild(uuid)
  for i, luaNode in ipairs(self._childScriptNodes) do
    if luaNode:GetUUID() == uuid then
      table.remove(self._childScriptNodes, i)
      luaNode:SetParentLuaNode(nil)
    end
  end
end

function AIEditorNode:MoveChild(uuid, toIndex)
  local oldIndex, luaNode = self:FindChild(uuid)
  if toIndex == oldIndex then
    return
  end
  local deleteIndex = toIndex > oldIndex and oldIndex or oldIndex + 1
  table.insert(self._childScriptNodes, toIndex, luaNode)
  table.remove(self._childScriptNodes, deleteIndex)
end

function AIEditorNode:FindChild(uuid)
  for i, luaNode in ipairs(self._childScriptNodes) do
    if luaNode:GetUUID() == uuid then
      return i, luaNode
    end
  end
end

function AIEditorNode:GetChildNewIndex(luaNode)
  local pos = luaNode:GetPosition()
  local index = 1
  local tmpPos
  for i, childNode in ipairs(self._childScriptNodes) do
    tmpPos = childNode:GetPosition()
    if childNode:GetUUID() == luaNode:GetUUID() then
      index = index + 1
    elseif pos.y < tmpPos.y then
      break
    else
      index = index + 1
    end
  end
  index = index or #self._childScriptNodes
  return index
end

function AIEditorNode:SetParentLuaNode(luaNode)
  self._parentLuaNode = luaNode
end

function AIEditorNode:GetParentLuaNode()
  return self._parentLuaNode
end

function AIEditorNode:IsLinked()
  return self._parentLuaNode or #self._childScriptNodes > 0
end

function AIEditorNode:IsLinkWidth(uuid)
  local parentFlg = false
  if self._parentLuaNode then
    parentFlg = self._parentLuaNode:GetUUID() == uuid
  end
  local childFlg = false
  if not parentFlg then
    for _, luaNode in ipairs(self._childScriptNodes) do
      if luaNode:GetUUID() == uuid then
        childFlg = true
        break
      end
    end
  end
  return parentFlg or childFlg
end

function AIEditorNode:SetDecorator(luaNode, index)
  local project = GetInst("AIProjectManager"):GetCurProject()
  if luaNode then
    luaNode:ChangeParent(self.uiNode)
    project:SetDecoratorParentByUUID(luaNode:GetUUID(), self:GetUUID(), index)
    self:AddDecorator(luaNode, index)
  elseif index and self._decoratorNodes[index] then
    project:SetDecoratorParentByUUID(self._decoratorNodes[index]:GetUUID(), nil)
    self:RemoveDecorator(self._decoratorNodes[index])
  end
end

function AIEditorNode:AddDecorator(luaNode, index)
  self:RemoveDecorator(luaNode)
  index = index or #self._decoratorNodes + 1
  if index <= #self._decoratorNodes and 0 < index then
    table.insert(self._decoratorNodes, index, luaNode)
  else
    table.insert(self._decoratorNodes, luaNode)
  end
  luaNode:SetModifyNode(self)
end

function AIEditorNode:RemoveDecorator(LuaNode)
  local index = self:GetDescoratorIndex(LuaNode)
  if index then
    table.remove(self._decoratorNodes, index)
  end
end

function AIEditorNode:GetDescoratorIndex(luaNode)
  for index, tmpNode in ipairs(self._decoratorNodes) do
    if tmpNode:GetUUID() == luaNode:GetUUID() then
      return index
    end
  end
end

function AIEditorNode:EnterBatchMove()
  self._isBatchMoving = true
  for _, childNode in ipairs(self._childScriptNodes) do
    childNode:EnterBatchMove()
  end
  self.uiNode:getChild("batchMove"):setVisible(true)
end

function AIEditorNode:ExitBatchMove()
  self._isBatchMoving = false
  for _, childNode in ipairs(self._childScriptNodes) do
    childNode:ExitBatchMove()
  end
  self.uiNode:getChild("batchMove"):setVisible(false)
end

function AIEditorNode:OnBatchMove(offset)
  for _, childNode in ipairs(self._childScriptNodes) do
    local pos = childNode:GetPosition()
    childNode:SetPosition(pos.x + offset.x, pos.y + offset.y)
    childNode:GetDragInputOutPutRect()
    childNode:OnBatchMove(offset)
  end
  self._msgHandler:dispatcher(AIDefine.msg.UPDATE_BLOCK_LINK_LINE, self:GetUUID())
end

function AIEditorNode:GetBatchChildrenPos(ret)
  ret = ret or {}
  for index, childNode in ipairs(self._childScriptNodes) do
    ret[childNode:GetUUID()] = childNode:GetPosition()
    childNode:GetBatchChildrenPos(ret)
  end
  return ret
end

function AIEditorNode:GetNodeHeight()
  return self.uiNode:getSize().height
end

function AIEditorNode:PickUp()
end

function AIEditorNode:GetBlockRect()
  local pos = self:GetPosition()
  local size = self.bgNode:getSize()
  local rect = {
    x = pos.x,
    y = pos.y,
    width = size.width,
    height = size.height,
    right = size.width + pos.x,
    bom = size.height + pos.y
  }
  return rect
end

function AIEditorNode:PickUpCmdParam()
  local pickInfo = {}
  pickInfo.uuid = self:GetUUID()
  pickInfo.stageLayerPos = self:GetPosition()
  if self._isBatchMoving then
    pickInfo.children = {}
    for _, childNode in ipairs(self._childScriptNodes) do
      table.insert(pickInfo.children, childNode:PickUpCmdParam())
    end
  end
  return pickInfo
end

function AIEditorNode:SetIsSelected(isSelected, controlIndex)
  self.isSelected = isSelected
  self._select:setVisible(isSelected)
  if type(controlIndex) ~= "number" or controlIndex < 0 or 3 < controlIndex then
    controlIndex = 1
  end
  if not self.uiNode or type(self.uiNode.getController) ~= "function" then
    return
  end
  local styleControl = self.uiNode:getController("changeStyleControl")
  if styleControl then
    styleControl:setSelectedIndex(controlIndex)
  end
end

function AIEditorNode:SyncStageLayerRect()
  local root = self:GetRoot()
  if root == self then
    local rect = self:GetBlockRect()
    rect = self:GetBlockCommnetsRect(rect)
    local param = {
      {
        x = rect.x,
        y = rect.y
      },
      {
        x = rect.x + rect.width,
        y = rect.y + rect.height
      }
    }
    self.rangRect = param
    self._msgHandler:dispatcher(AIDefine.msg.SYNC_BLOCK_RECT)
  else
    root:SyncStageLayerRect()
  end
end

function AIEditorNode:GetStageLayerRect()
  return self.rangRect
end

function AIEditorNode:IsNode()
  return true
end

function AIEditorNode:GetInputRect()
  if self.dragMoveRect and self.dragMoveRect.dragInputRect then
    return self.dragMoveRect.dragInputRect
  end
  local pos = self:GetPosition()
  local selfRect = self.rangRect
  local inPos = self._inputNode:getPosition()
  local size = self._inputNode:getSize()
  local ret = {
    {
      x = selfRect[1].x,
      y = selfRect[1].y + inPos.y
    },
    {
      x = selfRect[1].x + size.width,
      y = selfRect[2].y - inPos.y
    }
  }
  return ret
end

function AIEditorNode:GetOutPutRect()
  if self.dragMoveRect and self.dragMoveRect.dragOutputRect then
    return self.dragMoveRect.dragOutputRect
  end
  local pos = self:GetPosition()
  local selfRect = self.rangRect
  local size = self._outputNode:getSize()
  local outPos = self._outputNode:getPosition()
  return {
    {
      x = selfRect[2].x - size.width,
      y = selfRect[1].y + outPos.y
    },
    {
      x = selfRect[2].x,
      y = selfRect[2].y - outPos.y
    }
  }
end

function AIEditorNode:GetDragInputOutPutRect()
  local outPos = self._inputNode:getPosition()
  local size = self._inputNode:getSize()
  local selfSize = self.uiNode:getSize()
  local tab = {}
  tab.dragInputRect = {
    {
      x = 0,
      y = outPos.y
    },
    {
      x = size.width,
      y = selfSize.height - outPos.y
    }
  }
  tab.dragOutputRect = {
    {
      x = selfSize.width - size.width,
      y = outPos.y
    },
    {
      x = selfSize.width,
      y = selfSize.height - outPos.y
    }
  }
  self:localToGlobal(tab)
  self._msgHandler:dispatcher(AIDefine.msg.TO_STAGELAYER_POS, {tab = tab})
  self.dragMoveRect = tab
  return tab.dragInputRect, tab.dragOutputRect
end

function AIEditorNode:PrepareTriggerRect()
  AIEditorNode.super.PrepareTriggerRect(self)
  self.dragMoveRect = nil
  local BlockType = self.cfg.BlockType
  if self.cfg.Type == AIDefine.NodeType.Root then
    return
  end
  local xOffset = 48
  local hitYBegin = 8
  local hitHeight = 40
  local size = self.uiNode:getSize()
  local rect = {
    {x = xOffset, y = hitYBegin},
    {
      x = size.width - xOffset,
      y = hitYBegin + hitHeight
    }
  }
  self.triggerInfo.decoateRect = rect
  self:localToGlobal(self.triggerInfo)
  self._msgHandler:dispatcher(AIDefine.msg.TO_STAGELAYER_POS, {
    tab = self.triggerInfo
  })
  if self._decoratorNodes then
    for _, node in ipairs(self._decoratorNodes) do
      node:PrepareTriggerRect()
    end
  end
  self._contentNode:PrepareTriggerRect()
end

function AIEditorNode:MergeWith(...)
  if self._decoratorNodes then
    for _, value in ipairs(self._decoratorNodes) do
      if value:MergeWith(...) then
        return true
      end
    end
  end
  if self._contentNode and self._contentNode:MergeWith(...) then
    return true
  end
  return AIEditorNode.super.MergeWith(self, ...)
end

function AIEditorNode:RemoveNode()
  if self._decoratorNodes then
    for _, value in ipairs(self._decoratorNodes) do
      value:RemoveNode()
    end
  end
  self._contentNode:RemoveNode()
  GetInst("AIEditorFactory"):RemoveLuaNode(self:GetUUID())
end

function AIEditorNode:GetUnlinkCmd(cmdList, childLayer)
  local cmdMG = GetInst("AIEditorCmdManager")
  cmdList = cmdList or cmdMG:NewCmdBranch()
  if 0 < childLayer or childLayer <= -1 then
    local num = #self._childScriptNodes
    for i = num, 1, -1 do
      local tmpChildNode = self._childScriptNodes[i]
      tmpChildNode:GetUnlinkCmd(cmdList, childLayer - 1)
    end
  end
  if self._parentLuaNode then
    local linkInfo = {
      beginUUID = self._parentLuaNode:GetUUID(),
      targetUUID = self:GetUUID()
    }
    cmdList:AddAndExecteSubCmd(ClassList.AIEditorCmdunLink.new(linkInfo))
  end
  return cmdList
end

function AIEditorNode:ClearOutputLineCmd(cmdList)
  local num = #self._childScriptNodes
  for i = num, 1, -1 do
    local tmpChildNode = self._childScriptNodes[i]
    tmpChildNode:GetUnlinkCmd(cmdList, 0)
  end
end

function AIEditorNode:RefreshParams(cfg)
  if self._contentNode then
    self._contentNode:RsetParams(cfg)
    self:RefreshUILayout()
  end
end

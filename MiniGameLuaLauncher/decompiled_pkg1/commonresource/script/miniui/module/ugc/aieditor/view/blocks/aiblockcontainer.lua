local AIBlockContainer = ClassEx("AIBlockContainer", ClassList.AIEditorScriptNode)

function AIBlockContainer:Init(data)
  self.owner = nil
  self.innerBlock = nil
  self.size = nil
  self.checkSpecialBlockFn = nil
  self.factory = GetInst("AIEditorFactory")
  self:OnInit()
  self:CreateUI(data.uiCfg)
end

function AIBlockContainer:OnInit()
end

function AIBlockContainer:GetRoot()
  if not self.owner then
    return
  end
  return self.owner:GetRoot()
end

function AIBlockContainer:Refresh()
  if self.innerBlock then
    local width, height = self.innerBlock:Refresh()
    self:SetSize(width, height)
    if self.isSelected and self.SetIsSelected then
      self:SetIsSelected(true, true)
    end
    return width, height
  end
end

function AIBlockContainer:CreateUI(cfg)
  if cfg.innerOutputer then
    local data = {
      parentNode = self.uiNode,
      uiCfg = cfg.innerOutputer,
      isCfgNode = self._isCfgNode
    }
    local block = self.factory:CreateNode(data)
    if block then
      self:SetInnerBlock(block)
    end
  end
  AIBlockContainer.super.CreateUI(self, cfg)
  self:Refresh()
end

function AIBlockContainer:IsHasBlock()
  return self.innerBlock ~= nil
end

function AIBlockContainer:GetInnerBlock()
  return self.innerBlock
end

function AIBlockContainer:OnShowBlock()
  self.oldSize = self:GetSize()
end

function AIBlockContainer:OnHideBlock()
  self:SetSize(self.oldSize.width, self.oldSize.height)
end

function AIBlockContainer:SetOwner(owner)
  self.owner = owner
end

function AIBlockContainer:SetInnerBlock(block)
  if block == nil and self.innerBlock == nil then
    return
  end
  local project = GetInst("AIProjectManager"):GetCurProject()
  if block then
    self.innerBlock = block
    project:NodeInsertTo(block:GetId(), self:GetId())
    block:ChangeParent(self:GetUiNode())
    block:SetContainer(self)
    local size = block:GetSize()
    block:SetPosition(0, 0)
    self:OnShowBlock()
    self:SetSize(size.width, size.height)
  else
    if self.innerBlock then
      project:NodeInsertTo(self.innerBlock:GetId())
    end
    self.innerBlock = block
    self:OnHideBlock()
  end
end

function AIBlockContainer:SetLocalData(value, valuetype)
  local project = GetInst("AIProjectManager"):GetCurProject()
  local arg = project:FindNodeFast(self:GetUUID())
  if arg then
    arg:SetArgValue(value, valuetype)
  end
end

function AIBlockContainer:SetSelectedParams(params)
  local cmdMG = GetInst("AIEditorCmdManager")
  local cmdList = cmdMG:NewCmdBranch()
  if params then
    local innerBlock = self.innerBlock
    if innerBlock then
      cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(innerBlock:GetId()))
      cmdList:AddAndExecteSubCmd(cmdMG:BeDelete(innerBlock:GetId()))
    end
    if params.blockCfg then
      local blockId = GetInst("AIUUIDManager"):GenNodeUUID()
      cmdList:AddAndExecteSubCmd(cmdMG:NewBlock(params.blockCfg, blockId))
      cmdList:AddAndExecteSubCmd(cmdMG:BeParam(self:GetId(), blockId))
      if self.setDataCallback then
        local cmds = self.setDataCallback(params.blockCfg)
        if cmds then
          for _, cmd in ipairs(cmds) do
            cmdList:AddAndExecteSubCmd(cmd)
          end
        end
      end
      local eventTab = {
        standby1 = params.blockCfg.ID or 10000,
        standby2 = params.blockCfg.BlockType
      }
      GetInst("AIEditorInterface"):StandReportEventEditor("AITREE_MAININTERFACE", "AddNode", "place", eventTab)
      return true, cmdList
    end
  end
  return false, cmdList
end

function AIBlockContainer:SyncStageLayerRect()
  if self.owner then
    self.owner:SyncStageLayerRect()
  end
end

function AIBlockContainer:PrepareTriggerRect()
  AIBlockContainer.super.PrepareTriggerRect(self)
  local size = self:GetSize()
  local xOffset = self:GetTriggerOffsetX()
  local iWidth, iHegiht = self:GetTriggerWidthHeight()
  local rect = {
    self.uiNode:localToGlobal({x = 0, y = 0}),
    self.uiNode:localToGlobal({
      x = 0 + iWidth,
      y = size.height
    })
  }
  self.triggerInfo.contentRect = rect
  self._msgHandler:dispatcher(AIDefine.msg.TO_STAGELAYER_POS, {
    tab = self.triggerInfo
  })
  if self.innerBlock then
    self.innerBlock:PrepareTriggerRect()
  end
end

function AIBlockContainer:MergeWith(...)
  if self.innerBlock and self.innerBlock:MergeWith(...) then
    return true
  end
  return AIBlockContainer.super.MergeWith(self, ...)
end

function AIBlockContainer:RemoveNode()
  GetInst("AIEditorFactory"):RemoveLuaNode(self:GetId())
  if self.innerBlock then
    self.innerBlock:RemoveNode()
  end
end

function AIBlockContainer:SetCheckSpecialBlockFn(fn)
  self.checkSpecialBlockFn = fn
end

function AIBlockContainer:CheckSpecialParamsType(triggerBlock)
  if self.checkSpecialBlockFn then
    return self.checkSpecialBlockFn(triggerBlock, self)
  end
  return true
end

function AIBlockContainer:SetSetDataCallback(fn)
  self.setDataCallback = fn
end

function AIBlockContainer:OnClick()
  if self.cfg then
    local msg = {
      block = self,
      paramid = self.cfg.paramid,
      valuetype = self.cfg.valuetype,
      value = self:GetValue(),
      leftorright = self.cfg.leftorright
    }
    if self.checkSpecialBlockFn then
      local data = self.checkSpecialBlockFn(nil, self)
      if type(data) == "table" then
        for key, value in pairs(data) do
          msg[key] = value
        end
      elseif type(data) == "string" then
        ShowGameTips(data)
        return
      end
    end
    if self.owner then
      msg.blockCfgID = self.owner:GetBlockCfgID()
    end
    if self.innerBlock then
      msg.value = nil
    end
    self._msgHandler:dispatcher(AIDefine.msg.CLICK_BLOCK_PARAMS, msg)
  end
end

function AIBlockContainer:GetCheck()
  return self.cfg.check
end

function AIBlockContainer:GetValue()
  return self.cfg.value
end

function AIBlockContainer:GetIsEmpty()
  return self.cfg.valuetype == nil or self.cfg.enumid == nil and self.cfg.value == nil
end

function AIBlockContainer:GetValueType()
  return self.cfg.valuetype
end

function AIBlockContainer:IsCanTouchDrag()
  return false
end

function AIBlockContainer:GetClearDataCmd()
  if self.cfg.value == nil then
    return nil
  end
  local cfg = self.cfg
  local oldValue = {}
  oldValue.valuetype = cfg.valuetype
  oldValue.value = cfg.enumid or cfg.value
  oldValue.paramid = cfg.paramid
  local param = {}
  param.uuid = self:GetUUID()
  param.oldValue = oldValue
  param.newValue = {
    valuetype = oldValue.valuetype,
    value = nil
  }
  return ClassList.AIEditorCmdSetParam.new(param)
end

function AIBlockContainer:GetClearInnerBlockCmd()
  if self.innerBlock == nil then
    return nil
  end
  local innerBlock = self.innerBlock
  if innerBlock then
    local cmdMG = GetInst("AIEditorCmdManager")
    return cmdMG:PickUpBlock(innerBlock:GetId()), cmdMG:BeDelete(innerBlock:GetId())
  end
end

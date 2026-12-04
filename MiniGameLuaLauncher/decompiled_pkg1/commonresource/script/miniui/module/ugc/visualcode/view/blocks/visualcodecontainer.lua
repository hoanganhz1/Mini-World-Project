local VisualCodeContainer = ClassEx("VisualCodeContainer", ClassList.VisualCodeScriptNode)

function VisualCodeContainer:Init(data)
  self.owner = nil
  self.innerBlock = nil
  self.size = nil
  self.checkSpecialBlockFn = nil
  self.visualCodeCreater = GetInst("VisualCodeCreater")
  self:OnInit()
  self:CreateNode(data.cfg)
  self:InitUiNode()
end

function VisualCodeContainer:OnInit()
end

function VisualCodeContainer:GetRoot()
  if not self.owner then
    return
  end
  return self.owner:GetRoot()
end

function VisualCodeContainer:RefreshRoot()
  local root = self:GetRoot()
  if root then
    root:RefreshLink()
    root:OnRefreshBlockRoot()
  end
end

function VisualCodeContainer:Refresh()
  if self.innerBlock then
    local width, height = self.innerBlock:Refresh()
    self:SetSize(width, height)
    if self.isSelected and self.SetIsSelected then
      self:SetIsSelected(true, true)
    end
    if self.owner and not self.innerBlock:GetInvalid() then
      self.innerBlock:SetInvalid(self.owner:GetInvalid(), true)
    end
    return width, height
  end
end

function VisualCodeContainer:CreateNode(cfg)
  if cfg.innerBlock then
    local visualCodeCreater = GetInst("VisualCodeCreater")
    local block = visualCodeCreater:CreateNodeByParam(self.uiNode, cfg.innerBlock, self.isTemplate, self.isNew, self.previewData)
    if block then
      self:SetInnerBlock(block)
    end
  end
  self:Refresh()
end

function VisualCodeContainer:IsHasBlock()
  return self.innerBlock ~= nil
end

function VisualCodeContainer:GetInnerBlock()
  return self.innerBlock
end

function VisualCodeContainer:OnShowBlock()
  self.oldSize = self:GetSize()
end

function VisualCodeContainer:OnHideBlock()
  self:SetSize(self.oldSize.width, self.oldSize.height)
end

function VisualCodeContainer:SetOwner(owner)
  self.owner = owner
  if self.innerBlock then
    self.innerBlock:SetSwitchUI(self.owner:GetSwitchUI())
  end
end

function VisualCodeContainer:SetInnerBlock(block)
  if block == nil and self.innerBlock == nil then
    return
  end
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  if block then
    if self.owner then
      block:SetSwitchUI(self.owner:GetSwitchUI())
    end
    self.innerBlock = block
    MainWorkspace:BlockPlugRow(block:GetId(), self:GetId())
    block:ChangeParent(self:GetUiNode())
    block:SetContainer(self)
    local size = block:GetSize()
    block:SetPosition(0, 0)
    self:OnShowBlock()
    self:SetSize(size.width, size.height)
  else
    if self.innerBlock then
      MainWorkspace:BlockUnPlugRow(self.innerBlock:GetId())
      self.innerBlock:SetSwitchUI(true)
    end
    self.innerBlock = block
    self:OnHideBlock()
  end
end

function VisualCodeContainer:SetLocalData(value, enumid, valuetype)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  MainWorkspace:SetBlockValue(self:GetId(), value, enumid, valuetype)
end

function VisualCodeContainer:SetSelectedParams(params)
  local cmdMG = GetInst("VisualCodeCmdManager")
  local cmdList = cmdMG:NewCmdBranch()
  if params then
    local innerBlock = self.innerBlock
    if innerBlock then
      cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(innerBlock:GetId()))
      cmdList:AddAndExecteSubCmd(cmdMG:BeDelete(innerBlock:GetId()))
    end
    if params.blockCfg then
      local blockId = VCGenUUIDString()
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
      GetInst("VisualCodeUIHelper"):ReportAddCodeEvent(params.blockCfg)
      return true, cmdList
    end
  end
  return false, cmdList
end

function VisualCodeContainer:SyncStageLayerRect()
  if self.owner then
    self.owner:SyncStageLayerRect()
  end
end

function VisualCodeContainer:PrepareTriggerRect()
  VisualCodeContainer.super.PrepareTriggerRect(self)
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
  self._msgHandler:dispatcher(VisualCodeDef.msg.TO_STAGELAYER_POS, {
    tab = self.triggerInfo
  })
  if self.innerBlock then
    self.innerBlock:PrepareTriggerRect()
  end
end

function VisualCodeContainer:MergeWith(...)
  if self.innerBlock and self.innerBlock:MergeWith(...) then
    return true
  end
  return VisualCodeContainer.super.MergeWith(self, ...)
end

function VisualCodeContainer:RemoveNode()
  GetInst("VisualCodeCreater"):RemoveBlock(self:GetId())
  if self.innerBlock then
    self.innerBlock:RemoveNode()
  end
end

function VisualCodeContainer:SetCheckSpecialBlockFn(fn)
  self.checkSpecialBlockFn = fn
end

function VisualCodeContainer:CheckSpecialParamsType(triggerBlock)
  if self.checkSpecialBlockFn then
    return self.checkSpecialBlockFn(triggerBlock, self)
  end
  return true
end

function VisualCodeContainer:SetSetDataCallback(fn)
  self.setDataCallback = fn
end

function VisualCodeContainer:OnClick()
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
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_BLOCK_PARAMS, msg)
  end
end

function VisualCodeContainer:GetCheck()
  return self.cfg.check
end

function VisualCodeContainer:GetValue()
  return self.cfg.value
end

function VisualCodeContainer:GetIsEmpty()
  return self.cfg.valuetype == nil or self.cfg.enumid == nil and self.cfg.value == nil
end

function VisualCodeContainer:GetValueType()
  return self.cfg.valuetype
end

function VisualCodeContainer:IsCanTouchDrag()
  return false
end

function VisualCodeContainer:GetClearDataCmd()
  if self.cfg.value == nil then
    return nil
  end
  local cfg = self.cfg
  local oldValue = {}
  oldValue.valuetype = cfg.valuetype
  oldValue.value = cfg.enumid or cfg.value
  oldValue.paramid = cfg.paramid
  local param = {}
  param.id = self.cfg.id
  param.oldValue = oldValue
  param.newValue = {
    valuetype = oldValue.valuetype,
    value = nil
  }
  return ClassList.VisualCodeCmdSetParam.new(param)
end

function VisualCodeContainer:GetClearInnerBlockCmd()
  if self.innerBlock == nil then
    return nil
  end
  local innerBlock = self.innerBlock
  if innerBlock then
    local cmdMG = GetInst("VisualCodeCmdManager")
    return cmdMG:PickUpBlock(innerBlock:GetId()), cmdMG:BeDelete(innerBlock:GetId())
  end
end

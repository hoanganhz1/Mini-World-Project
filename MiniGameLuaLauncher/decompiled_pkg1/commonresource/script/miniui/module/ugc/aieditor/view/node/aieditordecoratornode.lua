local AIEditorDecoratorNode = ClassEx("AIEditorDecoratorNode", ClassList.AIEditorNode)

function AIEditorDecoratorNode:Init(data)
  self._bgNode = nil
  self.index = nil
  self._modifyNode = nil
end

function AIEditorDecoratorNode:OnInit()
end

function AIEditorDecoratorNode:CreateUI()
  local cfg = self:GetCfg()
  self.uiNode = UIPackage:createObject("ugc_aieditor", "decoratorNode")
  self.uiNode:setPivot(0, 0, true)
  self.uiNode:setName(string.format("%d_%s_%s", cfg.com or 1, cfg.type or "1", self:GetId() or ""))
  self._select = self.uiNode:getChild("select")
  if self._parentUiNode and not self.uiNode:getParent() then
    self._parentUiNode:addChild(self.uiNode)
  end
  self:CreateInterface()
  self:RefreshContent()
  AIEditorDecoratorNode.super.super.CreateUI(self)
  if cfg.tmp and cfg.tmp.width and cfg.tmp.height then
    self:SetSize(cfg.tmp.width, cfg.tmp.height)
  end
end

function AIEditorDecoratorNode:CreateInterface()
  self._intputVisible = false
  self._outputVisible = false
end

function AIEditorDecoratorNode:RefreshUILayout()
  self._contentNode:RefreshUILayout()
  local size = self._contentNode:GetSize()
  self.uiNode:setSize(size.width, size.height)
end

function AIEditorDecoratorNode:SetModifyNode(luaNode)
  self._modifyNode = luaNode
end

function AIEditorDecoratorNode:GetModifyNode()
  return self._modifyNode
end

function AIEditorDecoratorNode:SetSize(width, height)
  self.uiNode:setSize(width, height)
  self._contentNode:SetSize(width, height)
end

function AIEditorDecoratorNode:SetWidth(width)
  self.uiNode:setWidth(width)
  self._contentNode:SetWidth(width)
end

function AIEditorDecoratorNode:IsDecoratorNode()
  return true
end

function AIEditorDecoratorNode:PickUp()
  if self._modifyNode then
    self._modifyNode:SetDecorator(nil, self._modifyNode:GetDescoratorIndex(self))
    self._modifyNode:AutoRefreshRoot()
    self._modifyNode:PrepareTriggerRect()
    self._modifyNode:SyncStageLayerRect()
    self._msgHandler:dispatcher(AIDefine.msg.UPDATE_BLOCK_LINK_LINE, self._modifyNode:GetUUID())
    self._modifyNode = nil
  end
end

function AIEditorDecoratorNode:GetBlockRect()
  local pos = self:GetPosition()
  local size = self.uiNode:getSize()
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

function AIEditorDecoratorNode:PickUpCmdParam()
  local pickInfo = {}
  if self._modifyNode then
    pickInfo.targetBlockId = self._modifyNode:GetUUID()
    pickInfo.mergeType = AIDefine.merge.Be_Decorator
    pickInfo.index = self._modifyNode:GetDescoratorIndex(self)
  else
    pickInfo.stageLayerPos = self:GetPosition()
    pickInfo.stageLayerPos = self:GetPosition()
  end
  return pickInfo
end

function AIEditorDecoratorNode:GetStageLayerRect()
  return self.rangRect
end

function AIEditorDecoratorNode:PrepareTriggerRect()
  AIEditorDecoratorNode.super.super.PrepareTriggerRect(self)
  if not self._modifyNode then
    return
  end
  local xOffset = 16
  local hitYBegin = 8
  local hitHeight = 40
  local size = self.uiNode:getSize()
  local rect = {
    {
      x = xOffset,
      y = size.height - hitHeight + hitYBegin
    },
    {
      x = size.width - xOffset,
      y = size.height + hitYBegin
    }
  }
  self.triggerInfo.nextDecoateRect = rect
  self:localToGlobal(self.triggerInfo)
  self._msgHandler:dispatcher(AIDefine.msg.TO_STAGELAYER_POS, {
    tab = self.triggerInfo
  })
  self.triggerInfo.myIdx = self._modifyNode:GetDescoratorIndex(self)
  self.triggerInfo.modifyNode = self._modifyNode
end

function AIEditorDecoratorNode:GlobalDrageTriggerRect()
  self.drgeTriggerInfo = self.drgeTriggerInfo or {
    rect = {}
  }
  if not self.drgeTriggerInfo.rectInit then
    local selfSize = self.uiNode:getSize()
    local rect = {
      {x = 0, y = 0},
      {
        x = selfSize.width,
        y = selfSize.height
      }
    }
    self.drgeTriggerInfo.rectInit = true
    self.drgeTriggerInfo.rect.inDecoateRect = rect
    self.drgeTriggerInfo.originRect = table.clone(self.drgeTriggerInfo.rect)
  end
  self.drgeTriggerInfo.rect = table.clone(self.drgeTriggerInfo.originRect)
  self:localToGlobal(self.drgeTriggerInfo.rect)
  self._msgHandler:dispatcher(AIDefine.msg.TO_STAGELAYER_POS, {
    tab = self.drgeTriggerInfo.rect
  })
end

function AIEditorDecoratorNode:GetDragInputOutPutRect()
end

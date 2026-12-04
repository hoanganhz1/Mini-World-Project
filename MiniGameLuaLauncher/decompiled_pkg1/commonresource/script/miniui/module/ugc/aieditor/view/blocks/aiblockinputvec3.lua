local AIBlockInputVec3 = ClassEx("AIBlockInputVec3", ClassList.AIBlockContainer)

function AIBlockInputVec3:Init()
end

function AIBlockInputVec3:OnInit()
end

function AIBlockInputVec3:CreateUI(cfg)
  local blockCfg = {}
  blockCfg.type = VSBlockType.Variable
  blockCfg.params = cfg.params
  blockCfg.com = VisualCodeDef.COM.BLOCK
  self.uiNode = GComponent:create()
  self.uiNode:setName(cfg.name or "")
  self.uiNode:setPivot(0, 0, true)
  if self._parentUiNode then
    self._parentUiNode:addChild(self.uiNode)
  end
  self.posBlockNode = GetInst("AIEditorFactory"):CreateNode({
    parentNode = self.uiNode,
    uiCfg = blockCfg
  })
  self.posBlockNode:SetContainer(self)
  self.posBlockNode:SetPosition(0, 0)
  AIBlockInputVec3.super.CreateUI(self, cfg)
end

function AIBlockInputVec3:Refresh()
  if self.innerBlock then
    return AIBlockInputVec3.super.Refresh(self)
  else
    local width, height = self.posBlockNode:Refresh()
    self:SetSize(width, height)
    return width, height
  end
end

function AIBlockInputVec3:OnShowBlock()
  AIBlockInputVec3.super.OnShowBlock(self)
  self.posBlockNode:GetUiNode():setVisible(false)
end

function AIBlockInputVec3:OnHideBlock()
  AIBlockInputVec3.super.OnHideBlock(self)
  self.posBlockNode:GetUiNode():setVisible(true)
end

function AIBlockInputVec3:PrepareTriggerRect()
  AIBlockInputVec3.super.PrepareTriggerRect(self)
  if self.posBlockNode then
    self.posBlockNode:PrepareTriggerRect()
  end
end

local VisualCodeInputVec3 = ClassEx("VisualCodeInputVec3", ClassList.VisualCodeContainer)

function VisualCodeInputVec3:Init()
end

function VisualCodeInputVec3:OnInit()
end

function VisualCodeInputVec3:CreateNode(cfg)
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
  self.posBlockNode = GetInst("VisualCodeCreater"):CreateNodeByParam(self.uiNode, blockCfg)
  self.posBlockNode:SetContainer(self)
  self.posBlockNode:SetPosition(0, 0)
  VisualCodeInputVec3.super.CreateNode(self, cfg)
end

function VisualCodeInputVec3:Refresh()
  if self.innerBlock then
    return VisualCodeInputVec3.super.Refresh(self)
  else
    local width, height = self.posBlockNode:Refresh()
    self:SetSize(width, height)
    return width, height
  end
end

function VisualCodeInputVec3:OnShowBlock()
  VisualCodeInputVec3.super.OnShowBlock(self)
  self.posBlockNode:GetUiNode():setVisible(false)
end

function VisualCodeInputVec3:OnHideBlock()
  VisualCodeInputVec3.super.OnHideBlock(self)
  self.posBlockNode:GetUiNode():setVisible(true)
end

function VisualCodeInputVec3:PrepareTriggerRect()
  VisualCodeInputVec3.super.PrepareTriggerRect(self)
  if self.posBlockNode then
    self.posBlockNode:PrepareTriggerRect()
  end
end

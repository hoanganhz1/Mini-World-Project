local VisualCodeField = ClassEx("VisualCodeField", ClassList.VisualCodeScriptNode)

function VisualCodeField:Init(data)
  self:CreateNode(data.cfg)
  self:InitUiNode()
end

function VisualCodeField:OnExit()
end

function VisualCodeField:MergeWith()
  return false
end

function VisualCodeField:CreateNode(cfg)
  self.uiNode = GBasicTextField:create()
  self.uiNode:setText(cfg.value)
  self.uiNode:setFontSize(20)
  self.uiNode:setColor({
    r = 255,
    g = 255,
    b = 255
  })
  self.uiNode:setPivot(0, 0, true)
  if self._parentUiNode then
    self._parentUiNode:addChild(self.uiNode)
  end
end

function VisualCodeField:SetText(text)
  self.uiNode:setText(text)
end

function VisualCodeField:SetTextColor(color)
  self.uiNode:setColor(color)
end

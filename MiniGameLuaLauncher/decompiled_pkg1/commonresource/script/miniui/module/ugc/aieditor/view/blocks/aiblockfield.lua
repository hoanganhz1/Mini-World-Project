local AIBlockField = ClassEx("AIBlockField", ClassList.AIEditorScriptNode)

function AIBlockField:Init(data)
  self:CreateUI(data.uiCfg)
end

function AIBlockField:OnExit()
end

function AIBlockField:MergeWith()
  return false
end

function AIBlockField:CreateUI(cfg)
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
  AIBlockField.super.CreateUI(self, cfg)
end

function AIBlockField:SetText(text)
  self.uiNode:setText(text)
end

function AIBlockField:SetTextColor(color)
  self.uiNode:setColor(color)
end

function AIBlockField:Refresh()
  self.uiNode:setText(self.cfg.value)
  self.super.Refresh(self)
end

local VisualCodeInputBoolean = ClassEx("VisualCodeInputBoolean", ClassList.VisualCodeContainer)

function VisualCodeInputBoolean:Init()
end

function VisualCodeInputBoolean:CreateNode(cfg)
  self.uiNode = UIPackage:createObject("ugc_visualcode", "inputBoolean")
  self.uiNode:setName(cfg.name or "")
  self.uiNode:setPivot(0, 0, true)
  self.inputBg = self.uiNode:getChild("bg")
  VisualCodeInputBoolean.super.CreateNode(self, cfg)
end

function VisualCodeInputBoolean:OnShowBlock()
  VisualCodeInputBoolean.super.OnShowBlock(self)
  self.inputBg:setVisible(false)
end

function VisualCodeInputBoolean:OnHideBlock()
  VisualCodeInputBoolean.super.OnHideBlock(self)
  self.inputBg:setVisible(true)
  self:SetIsSelected(false)
end

function VisualCodeInputBoolean:SetIsSelected(isSelected)
  if self:IsHasBlock() then
    return
  end
  if self.isSelected ~= isSelected then
    local size = self:GetSize()
    if isSelected then
      self.inputBg:setIcon("ui://ugc_visualcode/bool_select")
      self.inputBg:setSize(size.width + 8, self.bgHeight + 8)
      self.inputBg:setPosition(-9, -4)
    else
      self.inputBg:setIcon("ui://ugc_visualcode/1")
      self.inputBg:setSize(size.width, self.bgHeight)
      self.inputBg:setPosition(0, 0)
    end
  end
end

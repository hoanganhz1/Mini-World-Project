local VisualCodeSelectorLeftCommon = ClassEx("VisualCodeSelectorLeftCommon")

function VisualCodeSelectorLeftCommon:Init(param)
  if not param.root then
    return
  end
  self.mainPanel = param.root
  self.result = nil
end

function VisualCodeSelectorLeftCommon:OnShow()
  if self.mainPanel then
    self.mainPanel:setVisible(true)
  end
end

function VisualCodeSelectorLeftCommon:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
end

function VisualCodeSelectorLeftCommon:OnRemove()
end

function VisualCodeSelectorLeftCommon:LinkUI()
  self.widgets = {}
end

function VisualCodeSelectorLeftCommon:GetResult()
  return self.result
end

function VisualCodeSelectorLeftCommon:RegisterEvent()
end

function VisualCodeSelectorLeftCommon:UnRegisterEvent()
end

function VisualCodeSelectorLeftCommon:ListMobileAdjust(list)
  if not list then
    return
  end
  GetInst("UGCCommon"):SetScrollPaneAndroidParam(list)
end

function VisualCodeSelectorLeftCommon:GetRightTopPos()
  local parent = self.mainPanel:getParent()
  if not parent then
    return nil
  end
  local rightBG = parent:getChild("rightBG")
  if not rightBG then
    return nil
  end
  local rbSize = rightBG:getSize()
  local pos = parent:getPosition()
  pos.x = pos.x - rbSize.width
  return pos
end

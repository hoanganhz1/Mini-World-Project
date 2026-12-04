local AIEditorSelectorLeftCommon = ClassEx("AIEditorSelectorLeftCommon")

function AIEditorSelectorLeftCommon:Init(param)
  if not param.root then
    return
  end
  self.mainPanel = param.root
  self.result = nil
end

function AIEditorSelectorLeftCommon:OnShow()
  if self.mainPanel then
    self.mainPanel:setVisible(true)
  end
end

function AIEditorSelectorLeftCommon:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
end

function AIEditorSelectorLeftCommon:OnRemove()
end

function AIEditorSelectorLeftCommon:LinkUI()
  self.widgets = {}
end

function AIEditorSelectorLeftCommon:GetResult()
  return self.result
end

function AIEditorSelectorLeftCommon:RegisterEvent()
end

function AIEditorSelectorLeftCommon:UnRegisterEvent()
end

function AIEditorSelectorLeftCommon:ListMobileAdjust(list)
  if not list then
    return
  end
  GetInst("UGCCommon"):SetScrollPaneAndroidParam(list)
end

function AIEditorSelectorLeftCommon:GetRightTopPos()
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

local RSParamSelectorLeftCommon = ClassEx("RSParamSelectorLeftCommon")

function RSParamSelectorLeftCommon:Init(param)
  if not param.root then
    return
  end
  self.mainPanel = param.root
  self.result = nil
end

function RSParamSelectorLeftCommon:OnShow()
  if self.mainPanel then
    self.mainPanel:setVisible(true)
  end
end

function RSParamSelectorLeftCommon:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
end

function RSParamSelectorLeftCommon:OnRemove()
end

function RSParamSelectorLeftCommon:LinkUI()
  self.widgets = {}
end

function RSParamSelectorLeftCommon:GetResult()
  return self.result
end

function RSParamSelectorLeftCommon:RegisterEvent()
end

function RSParamSelectorLeftCommon:UnRegisterEvent()
end

function RSParamSelectorLeftCommon:ListMobileAdjust(list)
  if not list then
    return
  end
  GetInst("UGCCommon"):SetScrollPaneAndroidParam(list)
end

function RSParamSelectorLeftCommon:GetRightTopPos()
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

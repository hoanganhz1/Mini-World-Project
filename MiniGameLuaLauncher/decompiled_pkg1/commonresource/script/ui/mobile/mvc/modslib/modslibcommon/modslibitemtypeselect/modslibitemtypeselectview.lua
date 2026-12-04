local ModsLibItemTypeSelectView = Class("ModsLibItemTypeSelectView", ClassList.UIBaseView)

function ModsLibItemTypeSelectView:Create(param)
  return ClassList.ModsLibItemTypeSelectView.new(param)
end

function ModsLibItemTypeSelectView:Init()
  self.widget = {}
  self.widget.title = self:GetChild("TitleFrameName")
  self.widget.title:SetText(GetS(4590))
  self.widget.box = self:GetChild("Box")
  self:LayoutList()
end

function ModsLibItemTypeSelectView:LayoutList(curIndex)
  local btnCount = #self.define.TypeBtnConfig
  for i = 1, self.define.maxTypeBtnCount do
    local typeBtn = self:GetChild("Type" .. i, self.widget.box)
    local icon = self:GetChild("Icon", typeBtn)
    local checked = self:GetChild("Checked", typeBtn)
    if i <= btnCount then
      local node = self.define.TypeBtnConfig[i]
      typeBtn:Show()
      icon:SetTexUV(node.Icon)
      if curIndex and curIndex == i then
        checked:Show()
      else
        checked:Hide()
      end
    else
      typeBtn:Hide()
    end
  end
end

function ModsLibItemTypeSelectView:Layout()
  self.widget.box:UpdateLayout()
end

function ModsLibItemTypeSelectView:UpdateCheckedState(curIndex)
  local btnCount = #self.define.TypeBtnConfig
  for i = 1, self.define.maxTypeBtnCount do
    local typeBtn = self:GetChild("Type" .. i, self.widget.box)
    local checked = self:GetChild("Checked", typeBtn)
    if i <= btnCount then
      if curIndex == i then
        checked:Show()
      else
        checked:Hide()
      end
    end
  end
end

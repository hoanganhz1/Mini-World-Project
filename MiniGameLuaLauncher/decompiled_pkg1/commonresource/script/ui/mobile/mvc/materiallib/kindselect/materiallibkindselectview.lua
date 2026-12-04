local MaterialLibKindSelectView = Class("MaterialLibKindSelectView", ClassList.UIBaseView)

function MaterialLibKindSelectView:Create(param)
  return ClassList.MaterialLibKindSelectView.new(param)
end

function MaterialLibKindSelectView:Init()
  getglobal("MaterialLibKindSelectTitleFrameName"):SetText(GetS(16243))
  self:InitKindBtns()
  self:UpdateBtns(1)
end

function MaterialLibKindSelectView:InitKindBtns()
  self.m_btns = {}
  for i, v in ipairs(self.define.kinds) do
    local planeName = "MaterialLibKindSelectKindPlane"
    local btn = UIFrameMgr:CreateFrameByTemplate("Button", "MaterialLibKindSelectKindBtn" .. i, "MaterialLibKindBtnTemplate", planeName)
    btn:SetClientID(v.kind)
    if btn then
      self:GetChild("Icon", btn):SetSize(v.width, v.height)
      self:GetChild("Icon", btn):SetTexUV(v.pic)
      self:GetChild("Name", btn):SetText(GetS(v.nameId))
      local w = btn:GetWidth()
      local x = self.define.startX + (w + self.define.space) * (i - 1)
      btn:SetPoint("topleft", planeName, "topleft", x, 60)
      table.insert(self.m_btns, btn)
    end
  end
end

function MaterialLibKindSelectView:UpdateBtns(index)
  if not self.m_btns then
    return
  end
  for _, v in ipairs(self.m_btns) do
    local id = v:GetClientID()
    if id == index then
      self:GetChild("Select", v):Show()
    else
      self:GetChild("Select", v):Hide()
    end
  end
end

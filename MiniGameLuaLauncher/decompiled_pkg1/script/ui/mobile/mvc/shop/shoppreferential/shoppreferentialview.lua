local ShopPreferentialView = Class("ShopPreferentialView", ClassList.UIBaseView)

function ShopPreferentialView:Create(param)
  return ClassList.ShopPreferentialView.new(param)
end

function ShopPreferentialView:Init()
end

function ShopPreferentialView:UpdateSelectType(selectType)
end

function ShopPreferentialView:UpdateTab(curTabType)
  for i, v in pairs(self.define.tabs) do
    local btn, name, normal, checked
    btn = self:GetChild("Btn" .. i, self.root)
    name = self:GetChild("Name", btn)
    normal = self:GetChild("Normal", btn)
    checked = self:GetChild("Checked", btn)
    name:SetText(GetS(self.define.tabs[i].nameID))
    if v.bHide == false then
      if i == curTabType then
        normal:Hide()
        checked:Show()
        name:SetTextColor(self.define.tabs[i].cColor[1], self.define.tabs[i].cColor[2], self.define.tabs[i].cColor[3])
      else
        normal:Show()
        checked:Hide()
        name:SetTextColor(self.define.tabs[i].nColor[1], self.define.tabs[i].nColor[2], self.define.tabs[i].nColor[3])
      end
    else
      btn:Hide()
    end
  end
  self:TabBtnUpdate("ShopPreferentialBtn", self.define.tabs, "ShopPreferentialBg", "topleft", nil)
end

function ShopPreferentialView:TabBtnUpdate(preUIName, infoList, relativeTo, relativePoint, topOffset)
  if preUIName and infoList and "table" == type(infoList) then
    local x = topOffset or 10
    for i = 1, #infoList do
      local btnUI = preUIName .. i
      if not HasUIFrame(btnUI) then
        break
      end
      local btn = getglobal(btnUI)
      if btn:IsShownSelf() and relativeTo and HasUIFrame(relativeTo) then
        btn:SetPoint(relativePoint, relativeTo, relativePoint, x, -44)
        x = x + 163
      end
    end
  end
end

return ShopPreferentialView

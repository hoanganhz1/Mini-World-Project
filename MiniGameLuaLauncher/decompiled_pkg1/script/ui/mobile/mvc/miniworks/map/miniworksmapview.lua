local MiniWorksMapView = Class("MiniWorksMapView", ClassList.UIBaseView)

function MiniWorksMapView:Create(param)
  return ClassList.MiniWorksMapView.new(param)
end

function MiniWorksMapView:Init()
  self.topframe = getglobal("MiniWorksMapTopFrame")
  self.emptyframe = getglobal("MiniWorksMapTipsFrame")
end

function MiniWorksMapView:InitTopFrame()
  local tab, name
  for i = 1, #self.define.tabs do
    tab = getglobal("MiniWorksMapTopFrameSwitchBtn" .. i)
    if tab then
      tab:SetPoint("topleft", "MiniWorksMapTopFrame", "topleft", (tab:GetWidth() + 10) * (i - 1), 0)
      name = self:GetChild("Name", tab)
      if name then
        name:SetText(GetS(self.define.tabs[i].nameID))
      end
    end
  end
end

function MiniWorksMapView:UpdateTab(curTabType)
  local btn, pic, name
  for i = 1, #self.define.tabs do
    btn = self:GetChild("SwitchBtn" .. i, self.topframe)
    pic = self:GetChild("Pic", btn)
    name = self:GetChild("Name", btn)
    if i == curTabType then
      btn:SetHeight(49)
      pic:SetTexUV("tab_up_h")
      name:SetTextColor(76, 76, 76)
    else
      btn:SetHeight(46)
      pic:SetTexUV("tab_up_n")
      name:SetTextColor(191, 228, 227)
    end
  end
end

function MiniWorksMapView:ShowEmptyFrame(bshow)
  if bshow then
    self.emptyframe:Show()
  else
    self.emptyframe:Hide()
  end
end

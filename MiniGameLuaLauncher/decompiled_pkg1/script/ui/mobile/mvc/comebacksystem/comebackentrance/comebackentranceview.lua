local ComeBackEntranceView = Class("ComeBackEntranceView", ClassList.UIBaseView)

function ComeBackEntranceView:Create(param)
  print("ComeBackEntranceView | Create")
  return ClassList.ComeBackEntranceView.new(param)
end

function ComeBackEntranceView:Init(param)
  self.title = self:GetChild("TitleFrameName")
  self.title:SetText(GetS(35854))
  self.title:SetPoint("left", "ComeBackEntranceTitleFrame", "left", 94, 2)
  self.Time = self:GetChild("TitleFrameTime")
  self.tabsPlane = self:GetChild("TabsPlane")
  self.tabGroup = {}
  for i = 1, 3 do
    local tabBtn = self:GetChild("Tabstab" .. i)
    tabBtn:SetPoint("top", "ComeBackEntranceTabsPlane", "top", 0, (i - 1) * 100)
    table.insert(self.tabGroup, tabBtn)
  end
end

function ComeBackEntranceView:Refresh()
  self:UpdateTabs()
end

function ComeBackEntranceView:UpdateTabs()
  local tabInfo = self.define.tabInfo
  local tabCount = #self.tabGroup
  for i = 1, tabCount do
    local tab = self.tabGroup[i]
    local btnName = self:GetChild("Name", tab)
    local checked = self:GetChild("Checked", tab)
    btnName:SetText(tabInfo[i].TabBtnStrId)
    checked:Hide()
    tab:Show()
    tab:Enable(false)
  end
  self:GetChild("TabsPlane"):SetHeight(5 < tabCount and tabCount * 100 or 520)
end

function ComeBackEntranceView:SelectTabsByIndex(curTabIndex)
  for i = 1, #self.tabGroup do
    local tab = self.tabGroup[i]
    local btnName = self:GetChild("Name", tab)
    local checked = self:GetChild("Checked", tab)
    if i == curTabIndex then
      checked:Show()
      tab:Enable(false)
    else
      checked:Hide()
      tab:Enable(true)
    end
  end
end

function ComeBackEntranceView:SetComeBackTime(str)
  self.Time:SetText(str)
end

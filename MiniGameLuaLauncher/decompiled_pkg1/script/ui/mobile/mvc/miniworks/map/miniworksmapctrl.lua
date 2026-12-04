local MiniWorksMapCtrl = Class("MiniWorksMapCtrl", ClassList.UIBaseCtrl)

function MiniWorksMapCtrl:Create(param)
  return ClassList.MiniWorksMapCtrl.new(param)
end

function MiniWorksMapCtrl:Init(param)
  self.define.title = GetS(3815)
  self.define.tabType = {
    none = 0,
    commend = 1,
    choice = 2,
    player = 3,
    other = 4,
    activity = 5
  }
  self.define.tabs = {
    {
      index = 1,
      tag = "MiniWorksMapCommend",
      bHide = false,
      nameID = 191
    },
    {
      index = 2,
      tag = "MiniWorksMapChoice",
      bHide = false,
      nameID = 3816
    },
    {
      index = 3,
      tag = "MiniWorksMapPlayer",
      bHide = false,
      nameID = 3817
    },
    {
      index = 4,
      tag = "MiniWorksMapReview",
      bHide = true,
      nameID = 3870
    },
    {
      index = 5,
      tag = "MiniWorksMapActivity",
      bHide = true,
      nameID = 6063
    }
  }
end

function MiniWorksMapCtrl:Start()
  self.view:InitTopFrame()
end

function MiniWorksMapCtrl:Refresh()
end

function MiniWorksMapCtrl:Reset()
end

function MiniWorksMapCtrl:Show()
end

function MiniWorksMapCtrl:Hide()
end

function MiniWorksMapCtrl:FilterBtnClicked()
end

function MiniWorksMapCtrl:SortBtnClicked()
end

function MiniWorksMapCtrl:RefreshBtnClicked()
end

function MiniWorksMapCtrl:TabBtnClicked()
  local tabType = this:GetClientID()
  local curTabType = self.model:GetCurTabType()
  if tabType ~= curTabType then
    self:ChangeTab(tabType)
  end
end

function MiniWorksMapCtrl:ChangeTab(tabType)
  local tabOpenList = self.model:GetTabOpenList()
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    local curTabTag = self.define.tabs[curTabType].tag
    GetInst("UIManager"):Hide(curTabTag)
    local curTabCtrl = GetInst("UIManager"):GetCtrl(curTabTag)
    if curTabCtrl and curTabCtrl.Hide then
      curTabCtrl:Hide()
    end
  end
  self.model:SetCurTabType(tabType)
  self.view:UpdateTab(tabType)
  if tabType ~= self.define.tabType.none then
    local tabTag = self.define.tabs[tabType].tag
    if not tabOpenList[tabType] then
      GetInst("UIManager"):Open(tabTag, {shopCtrl = self})
      self.model:AddTabToOpenList(tabType)
    else
      GetInst("UIManager"):Show(tabTag)
      local curTabCtrl = GetInst("UIManager"):GetCtrl(tabTag)
      if curTabCtrl and curTabCtrl.Show then
        curTabCtrl:Show()
      end
    end
  end
end

function MiniWorksMapCtrl:RefreshCurView(viewRefresher, param)
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    local curTabTag = self.define.tabs[curTabType].tag
    local curCtrl = GetInst("UIManager"):GetCtrl(curTabTag)
  end
end

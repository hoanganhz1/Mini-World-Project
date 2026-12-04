local ShopGashaponCtrl = Class("ShopGashaponCtrl", ClassList.UIBaseCtrl)

function ShopGashaponCtrl:Create(param)
  return ClassList.ShopGashaponCtrl.new(param)
end

function ShopGashaponCtrl:Init(param)
  self.define.tabType = {
    none = 0,
    ShopPrizeDraw = 1,
    ShopMountsMall = 2
  }
  self.define.tabs = {
    {
      index = 1,
      tag = "ShopMountsMall"
    },
    {
      index = 2,
      tag = "ShopPrizeDraw"
    }
  }
  self.define.prizeDrawTabs = false
end

function ShopGashaponCtrl:Start()
  self:ShowPrizeDraw()
end

function ShopGashaponCtrl:Hide()
  self:ChangeTab(0)
end

function ShopGashaponCtrl:GetTagByTabType(tabType)
  for i, v in pairs(self.define.tabs) do
    if tabType == v.index then
      return v.tag
    end
  end
  return ""
end

function ShopGashaponCtrl:ShowPrizeDraw()
  local Config = GetInst("ShopConfig"):GetCfgByKey("prizeDraw")
  if not Config then
    self.define.prizeDrawTabs = true
    return
  end
  if Config.Gashapon and Config.Gashapon == 1 and check_apiid_ver_conditions(Config) then
    self.define.prizeDrawTabs = false
  else
    self.define.prizeDrawTabs = true
    return
  end
end

function ShopGashaponCtrl:MountsMallTabBtnClicked()
  local tabType = 1
  local curTabType = self.model:GetCurTabType()
  if tabType ~= curTabType then
    self:ChangeTab(tabType)
  end
end

function ShopGashaponCtrl:PrizeDrawTabBtnClicked()
  if self.define.prizeDrawTabs then
    ShowGameTipsWithoutFilter(GetS(100264))
    return
  end
  local tabType = 2
  local curTabType = self.model:GetCurTabType()
  if tabType ~= curTabType then
    self:ChangeTab(tabType)
  end
end

function ShopGashaponCtrl:ChangeTab(tabType)
  local tabOpenList = self.model:GetTabOpenList()
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    local curTabTag = self:GetTagByTabType(curTabType)
    GetInst("UIManager"):Close(curTabTag)
    local curTabCtrl = GetInst("UIManager"):GetCtrl(curTabTag)
    if curTabCtrl and curTabCtrl.Hide then
      curTabCtrl:Hide()
    end
  end
  self.model:SetCurTabType(tabType)
  if tabType ~= self.define.tabType.none then
    local tabTag = self:GetTagByTabType(tabType)
    if not tabOpenList[tabType] then
      GetInst("UIManager"):Open(tabTag)
      self.model:AddTabToOpenList(tabType)
    else
      GetInst("UIManager"):Show(tabTag)
      local curTabCtrl = GetInst("UIManager"):GetCtrl(tabTag)
      if curTabCtrl and curTabCtrl.Show then
        curTabCtrl:Show()
      end
    end
    GetInst("UIManager"):Close("ShopGashapon")
  end
end

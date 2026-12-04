local ShopPreferentialCtrl = Class("ShopPreferentialCtrl", ClassList.UIBaseCtrl)

function ShopPreferentialCtrl:Create(param)
  return ClassList.ShopPreferentialCtrl.new(param)
end

function ShopPreferentialCtrl:Init(param)
  self.define.tabType = {
    none = 0,
    gift = 1,
    item = 2,
    sprayPaint = 3
  }
  self.define.tabs = {
    {
      index = 1,
      tag = "ShopGift",
      bHide = false,
      nameID = 30058,
      nColor = {
        191,
        228,
        227
      },
      cColor = {
        76,
        76,
        76
      }
    },
    {
      index = 2,
      tag = "ShopItem",
      bHide = false,
      nameID = 3128,
      nColor = {
        191,
        228,
        227
      },
      cColor = {
        76,
        76,
        76
      }
    },
    {
      index = 3,
      tag = "ShopSprayPaint",
      bHide = false,
      nameID = 30613,
      nColor = {
        191,
        228,
        227
      },
      cColor = {
        76,
        76,
        76
      }
    }
  }
  self.shopGift = getglobal("ShopGift")
  self.shopItem = getglobal("ShopItem")
  self.paintInfo = nil
end

function ShopPreferentialCtrl:Start()
  self:ShowGiftTab()
end

function ShopPreferentialCtrl:ShowGiftTab()
  local id = self:GetIdByTabType(self.define.tabType.gift)
  local giftConfig = GetInst("ShopConfig"):GetCfgByKey("giftConfig")
  if giftConfig and giftConfig.totalSwitch and giftConfig.totalSwitch == 1 then
    self.define.tabs[id].bHide = false
  else
    self.define.tabs[id].bHide = true
  end
end

function ShopPreferentialCtrl:GetIdByTabType(tabType)
  for i, v in pairs(self.define.tabs) do
    if tabType == v.index then
      return i
    end
  end
  return 0
end

function ShopPreferentialCtrl:Refresh()
  self:ReportShopPreferentViewEvent()
  local incomingParam = self.model:GetIncomingParam()
  local tabType = self.model:GetCurTabType()
  for k, v in ipairs(self.define.tabs) do
    if v.bHide == false then
      tabType = v.index
      break
    end
  end
  if incomingParam and incomingParam.tabType then
    tabType = incomingParam.tabType
  end
  self:ChangeTab(tabType)
end

function ShopPreferentialCtrl:Reset()
end

function ShopPreferentialCtrl:ClearCache()
  self.model:SetCurTabType(self.define.tabType.gift)
end

function ShopPreferentialCtrl:ChangeTab(tabType)
  if not self:CanChangeTab(tabType) then
    return
  end
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    local curTabTag = self:GetTagByTabType(curTabType)
    GetInst("UIManager"):Hide(curTabTag)
    local curTabCtrl = GetInst("UIManager"):GetCtrl(curTabTag)
    if curTabCtrl and curTabCtrl.Hide then
      curTabCtrl:Hide()
    end
  end
  self.model:SetCurTabType(tabType)
  self.view:UpdateTab(tabType)
  local tabOpenList = self.model:GetTabOpenList()
  if tabType ~= self.define.tabType.none then
    local tabTag = self:GetTagByTabType(tabType)
    if tabType ~= self.define.tabType.sprayPaint then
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
    else
      GetInst("UIManager"):Open("ShopSprayPaint")
      self.model:AddTabToOpenList(tabType)
    end
  end
end

function ShopPreferentialCtrl:TypeBtnClicked()
  local tabType = this:GetClientID()
  local curTabType = self.model:GetCurTabType()
  if tabType == self.define.tabType.gift then
    standReportEvent("22", "SHOP_PREFERENCE_FRAME", "GiftPackTab", "click")
  elseif tabType == self.define.tabType.item then
    standReportEvent("22", "SHOP_PREFERENCE_FRAME", "PronTab", "click")
  elseif tabType == self.define.tabType.sprayPaint then
    standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "GraffitiTab", "click")
  end
  if tabType ~= curTabType then
    self:ChangeTab(tabType)
  end
end

function ShopPreferentialCtrl:Hide()
  local tabOpenList = self.model:GetTabOpenList()
  for k, v in pairs(tabOpenList) do
    local tabTag = self:GetTagByTabType(k)
    GetInst("UIManager"):Hide(tabTag)
    local tabCtrl = GetInst("UIManager"):GetCtrl(tabTag)
    if tabCtrl and tabCtrl.Hide then
      tabCtrl:Hide()
    end
  end
  self:ClearCache()
end

function ShopPreferentialCtrl:Show()
  if self.define.tabs[1].bHide == true then
    self:ChangeTab(self.define.tabType.item)
  else
    self:ChangeTab(self.define.tabType.gift)
  end
end

function ShopPreferentialCtrl:GetTagByTabType(tabType)
  for i, v in pairs(self.define.tabs) do
    if tabType == v.index then
      return v.tag
    end
  end
  return ""
end

function ShopPreferentialCtrl:CanChangeTab(tabType)
  local flag = true
  if tabType == self.define.tabType.none then
    flag = false
  elseif tabType == self.define.tabType.gift then
    local giftConfig = GetInst("ShopConfig"):GetCfgByKey("giftConfig")
    if not giftConfig then
      flag = false
    end
    statisticsInGameToStr(42080, -1, get_userset_lang())
  end
  if not flag then
    ShowGameTips(GetS(4085))
  end
  return flag
end

function ShopPreferentialCtrl:ReportShopPreferentViewEvent()
  standReportEvent("22", "SHOP_PREFERENCE_FRAME", "-", "view")
  standReportEvent("22", "SHOP_PREFERENCE_FRAME", "GiftPackTab", "view")
  standReportEvent("22", "SHOP_PREFERENCE_FRAME", "PronTab", "view")
  standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "GraffitiTab", "view")
end

return ShopPreferentialCtrl

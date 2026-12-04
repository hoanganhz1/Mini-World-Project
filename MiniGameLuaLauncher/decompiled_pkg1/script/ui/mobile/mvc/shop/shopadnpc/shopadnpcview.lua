local ShopAdNpcView = Class("ShopAdNpcView", ClassList.UIBaseView)

function ShopAdNpcView:Create(param)
  return ClassList.ShopAdNpcView.new(param)
end

function ShopAdNpcView:Init()
  self.title = getglobal("ShopAdNpcTitleFrameName")
  self.title:SetText(GetS(70561))
  self.GoodListBkg = getglobal("ShopAdNpcGoodListBkg")
  self.RrfreshTime = getglobal("ShopAdNpcRefreshTime")
  self.ResetTime = getglobal("ShopAdNpcResetTime")
  self.TipFrame = getglobal("ShopAdNpcTipFrame")
  self.TipBkg = getglobal("ShopAdNpcTipFrameTipBkg")
  self.Content = getglobal("ShopAdNpcTipFrameContent")
  self.RewardDetail = getglobal("ShopAdNpcRewardDetail")
  self.RefreshGoodConfirm = getglobal("ShopAdNpcRefreshGoodConfirm")
  self.RefreshGoodConfirm_Price = getglobal("ShopAdNpcRefreshGoodConfirmBuyGoodBtnPrice")
  self.RefreshGoodConfirm_PriceIcon = getglobal("ShopAdNpcRefreshGoodConfirmBuyGoodBtnPriceIcon")
  self.RefreshBtn = getglobal("ShopAdNpcRefreshBtn")
  self.HelpBtn = getglobal("ShopAdNpcHelpBtn")
  self.GoodListUI = getglobal("ShopAdNpcGoodList")
  local congif = self.define.ProgressReward
  self.RewardGroup = {}
  self.RewardProcessBar = getglobal("ShopAdNpcProcessBar")
  self.RewardProcessBar:SetSize(16, congif.Bar_Height)
  self.RewardProcessBarProcess = getglobal("ShopAdNpcProcessBarProcess")
  self.RewardProcessBarProcess:SetSize(12, 0)
  congif.Space_Width = (congif.Bar_Height - 4 * congif.Cell_Width) / 5
  for i = 1, 5 do
    local tabBtn = getglobal("ShopAdNpcProgressReward" .. i)
    local posX = congif.Space_Width * -i + congif.Cell_Width * (1 - i)
    tabBtn:SetPoint("bottom", "ShopAdNpcProcessBar", "bottom", 0, posX)
    self.RewardGroup[i] = {
      Item = tabBtn,
      Icon = self:GetChild("Icon", tabBtn),
      Check = self:GetChild("Check", tabBtn),
      Score = self:GetChild("Score", tabBtn),
      ReceivedBkg = self:GetChild("ReceivedBkg", tabBtn),
      ReceivedTip = self:GetChild("ReceivedTip", tabBtn)
    }
  end
  self.ActivityLayout = getglobal("ShopAdNpcActivityLayout")
  self.ActivityTipFrame = getglobal("ShopAdNpcActivityTipFrame")
  self.ActivityIconNum = getglobal("ShopAdNpcActivityLayoutActivityIconTipActivityIconNum")
  self.ActivityRefreshTime = getglobal("ShopAdNpcActivityLayoutActivityRefreshTime")
  self.ActivityRefreshTime:SetText(GetS(86008, 9.16, 10.7))
  self.ActivityIconName = getglobal("ShopAdNpcActivityLayoutActivityIconTipActivityIconName")
  self.ActivityIconName:SetText(GetS(86011) .. ": ")
  self.ActivityTitle = getglobal("ShopAdNpcActivityTipFrameActivityTitle")
  self.ActivityTitle:SetText(GetS(86009))
  self.ActivityContent = getglobal("ShopAdNpcActivityTipFrameActivityContent")
  self.ActivityContent:SetText(GetS(86010))
  self.tabGroup = {}
end

function ShopAdNpcView:ResetTabGroup(bCelebration)
  for i = 1, 6 do
    local tabBtn = getglobal("ShopAdNpcTabstab" .. i)
    self.tabGroup[i] = {
      Btn = tabBtn,
      Name = self:GetChild("Name", tabBtn),
      Normal = self:GetChild("Normal", tabBtn),
      Checked = self:GetChild("Checked", tabBtn)
    }
    if bCelebration then
      if i == 6 then
        tabBtn:SetPoint("top", "ShopAdNpcTabsPlane", "top", 0, 0)
      else
        tabBtn:SetPoint("top", "ShopAdNpcTabsPlane", "top", 0, i * 80)
      end
    else
      if i == 6 then
        tabBtn:Hide()
      end
      tabBtn:SetPoint("top", "ShopAdNpcTabsPlane", "top", 0, (i - 1) * 80)
    end
    self.tabGroup[i].Name:SetText(self.define.btnConfig[i].nameTxt)
  end
end

function ShopAdNpcView:ResetUI()
  for i = 1, 6 do
    self:UpdateTabBtnUI(nil, i)
  end
end

function ShopAdNpcView:SetAutoRefreshGoodTime(refreshTime)
  self.RrfreshTime:SetText(GetS(70562) .. refreshTime)
  standReportEvent(407, "ADVERTISERS_NEW_TOP", "Refresh", "view", {standby1 = refreshTime})
end

function ShopAdNpcView:UpdateTabBtnUI(curIndex, lastIndex)
  if curIndex and self.tabGroup[curIndex] then
    self.tabGroup[curIndex].Btn:Disable()
    self.tabGroup[curIndex].Normal:Hide()
    self.tabGroup[curIndex].Checked:Show()
  end
  if lastIndex and self.tabGroup[lastIndex] then
    self.tabGroup[lastIndex].Btn:Enable()
    self.tabGroup[lastIndex].Normal:Show()
    self.tabGroup[lastIndex].Checked:Hide()
  end
  if curIndex == 6 then
    self:isActivityList(true)
    self.define.ConstConfig.GoodCell_Rows = 5
    self.define.ConstConfig.GoodList_Width = 811
  else
    self:isActivityList(false)
    self.define.ConstConfig.GoodCell_Rows = 4
    self.define.ConstConfig.GoodList_Width = 606
  end
end

function ShopAdNpcView:RefreshActivityIconNum(itemNum, symbol)
  local num = 0
  if itemNum then
    local IconNum = tonumber(self.ActivityIconNum:GetText())
    local itemNum = itemNum * symbol
    num = IconNum and IconNum + itemNum or ClientBackpack:getItemCountInNormalPack(11904)
  else
    num = ClientBackpack:getItemCountInNormalPack(11904)
  end
  self.ActivityIconNum:SetText(tostring(num))
end

function ShopAdNpcView:isActivityList(bActivity)
  if bActivity then
    self.RrfreshTime:Hide()
    self.ResetTime:Hide()
    self.RewardProcessBar:Hide()
    self.RefreshBtn:Hide()
    self.HelpBtn:Hide()
    self.RewardDetail:Hide()
    for i = 1, 5 do
      local tabBtn = getglobal("ShopAdNpcProgressReward" .. i)
      tabBtn:Hide()
    end
    self.GoodListBkg:SetSize(800, 418)
    self.ActivityLayout:Show()
  else
    self.RrfreshTime:Show()
    self.ResetTime:Show()
    self.RewardProcessBar:Show()
    self.RefreshBtn:Show()
    self.HelpBtn:Show()
    self.RewardDetail:Show()
    for i = 1, 5 do
      local tabBtn = getglobal("ShopAdNpcProgressReward" .. i)
      tabBtn:Show()
    end
    self.GoodListBkg:SetSize(646, 418)
    self.ActivityLayout:Hide()
  end
end

function ShopAdNpcView:UpdateListView()
  local config = self.define.ConstConfig
  self.GoodListUI:initData(config.GoodList_Width, config.GoodList_Height, config.GoodCell_Cols, config.GoodCell_Rows)
  self.GoodListUI:setCurOffsetY(0)
end

function ShopAdNpcView:GoodList_ResetCellItemData(cell, goodInfo, state, index, isOpenAd)
  local Item = self:GetChild("Item", cell)
  local Icon = self:GetChild("Icon", Item)
  local Name = self:GetChild("Name", Item)
  local Count = self:GetChild("Count", Item)
  local BuyBtn = self:GetChild("BuyBtn", cell)
  local PriceIcon = self:GetChild("PriceIcon", BuyBtn)
  local Price = self:GetChild("Price", BuyBtn)
  local AdIcon = self:GetChild("AdIcon", BuyBtn)
  local AdFree = self:GetChild("AdFree", BuyBtn)
  local Line = self:GetChild("Line", BuyBtn)
  if goodInfo then
    BuyBtn:SetClientID(index)
    BuyBtn:SetClientUserData(1, goodInfo.ID)
    cell:SetClientID(index)
    cell:SetClientUserData(1, goodInfo.ID)
    print("ResetCellItemData ClientID = " .. cell:GetClientUserData(1))
    SetItemIcon(Icon, goodInfo.ItemId)
    if goodInfo.ItemNum then
      Count:SetText(goodInfo.ItemNum)
      Count:Show()
    else
      Count:Hide()
    end
    local itemDef = DefMgr:getItemDef(goodInfo.ItemId)
    if itemDef and itemDef.Desc then
      Name:SetText(itemDef.Name)
    end
    if goodInfo.PriceType == 4 then
      PriceIcon:SetTexture(self.define.PriceType[goodInfo.PriceType].icon, true)
    elseif goodInfo.PriceType >= 0 then
      PriceIcon:SetTexUV(self.define.PriceType[goodInfo.PriceType].icon)
    end
    PriceIcon:Show()
    Price:Show()
    Price:SetText(goodInfo.Price)
    if goodInfo.IsAdGood ~= 0 and isOpenAd then
      AdIcon:Show()
      AdFree:Show()
      Line:Show()
      PriceIcon:SetPoint("left", BuyBtn:GetName(), "left", 8, 0)
      if goodInfo.IsAdGood == 2 then
        PriceIcon:Hide()
        Price:Hide()
        Line:Hide()
        AdIcon:SetPoint("center", BuyBtn:GetName(), "center", -20, 0)
      else
        AdIcon:SetPoint("center", BuyBtn:GetName(), "center", 5, 0)
      end
    else
      AdIcon:Hide()
      AdFree:Hide()
      Line:Hide()
      PriceIcon:SetPoint("center", BuyBtn:GetName(), "center", -15, 0)
    end
  end
  if not state or 0 < state then
    Item:Enable()
    BuyBtn:Enable()
  else
    Item:Disable()
    BuyBtn:Disable()
  end
end

function ShopAdNpcView:UpdateProgressRewardUI(serverData, curGodGoodCount, refreshTime)
  if serverData and curGodGoodCount then
    local index, progress, lastLevel = 0, 0, 0
    for i = 1, 5 do
      SetItemIcon(self.RewardGroup[i].Icon, serverData[i].itemid)
      self:ResetProgressRewardCellUI(i, serverData[i].status)
      local progress = ""
      if curGodGoodCount >= serverData[i].count then
        index = i
        progress = serverData[i].count .. "/" .. serverData[i].count
      else
        progress = curGodGoodCount .. "/" .. serverData[i].count
      end
      self.RewardGroup[i].Score:SetText(progress)
      local eventTb = {
        standby1 = serverData[i].status,
        standby2 = serverData[i].itemid,
        standby3 = progress
      }
      standReportEvent(407, "ADVERTISERS_NEW_RIGHT_PROGRESS", "Reward" .. i, "view", eventTb)
    end
    if serverData[index + 1] then
      lastLevel = serverData[index] and serverData[index].count or 0
      progress = (curGodGoodCount - lastLevel) / (serverData[index + 1].count - lastLevel)
    end
    local congif = self.define.ProgressReward
    local length = (congif.Space_Width + congif.Cell_Width) * index
    length = length + progress * congif.Space_Width
    if length < 0 then
      length = 0
    end
    if length > congif.Bar_Height then
      length = congif.Bar_Height
    end
    self.RewardProcessBarProcess:SetHeight(length)
  end
  local now = os.time()
  if refreshTime and refreshTime >= now then
    local day = os.date("%d", refreshTime - now)
    self.ResetTime:SetText(GetS(70563, tonumber(day)))
    standReportEvent(407, "ADVERTISERS_NEW_RIGHT_PROGRESS", "-", "view", {
      standby1 = tonumber(day)
    })
  end
end

function ShopAdNpcView:ResetProgressRewardCellUI(index, status)
  if index and self.RewardGroup[index] and status then
    local curItem = self.RewardGroup[index]
    if status == self.define.RewardBtnStatus.NotReach then
      curItem.Check:Hide()
      curItem.Score:Show()
      curItem.ReceivedBkg:Hide()
      curItem.ReceivedTip:Hide()
      curItem.Item:Enable()
    elseif status == self.define.RewardBtnStatus.CanReceive then
      curItem.Check:Show()
      curItem.Score:Show()
      curItem.ReceivedBkg:Hide()
      curItem.ReceivedTip:Hide()
      curItem.Item:Enable()
    elseif status == self.define.RewardBtnStatus.Received then
      curItem.Check:Hide()
      curItem.Score:Hide()
      curItem.ReceivedBkg:Show()
      curItem.ReceivedTip:Show()
      curItem.Item:Disable(false)
    end
  end
end

function ShopAdNpcView:GetTipFrameUI()
  return self.TipFrame, self.TipBkg, self.Content
end

function ShopAdNpcView:GetActivityTipFrameUI()
  return self.ActivityTipFrame
end

function ShopAdNpcView:GetRefreshGoodConfirmUI()
  return self.RefreshGoodConfirm
end

function ShopAdNpcView:UpdateRefreshGoodConfirmUI(price, priceIcon)
  self.RefreshGoodConfirm_Price:SetText(price)
  self.RefreshGoodConfirm_PriceIcon:SetTexUV(priceIcon)
end

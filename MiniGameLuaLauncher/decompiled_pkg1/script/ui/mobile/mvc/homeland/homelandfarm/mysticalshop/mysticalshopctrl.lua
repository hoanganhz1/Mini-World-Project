local MysticalShopCtrl = Class("MysticalShopCtrl", ClassList.UIBaseCtrl)

function MysticalShopCtrl:Create(param)
  return ClassList.MysticalShopCtrl.new(param)
end

function MysticalShopCtrl:Init(param)
  self.define.maxItem = 25
  self.define.lineMaxItem = 5
  self.define.listViewCfg = {
    width = 751,
    height = 560,
    cellCountOfRow = 5,
    startOffsetX = 10,
    offsetX = 150,
    offsetY = 10,
    cellWidth = 146,
    cellHeight = 174
  }
end

function MysticalShopCtrl:Start()
  self:InitTabData()
  self:Register()
end

function MysticalShopCtrl:Refresh()
  local businessManInfo = GetInst("HomeLandDataManager"):GetBusinessManInfo()
  self.view:SetBusinessInfo(businessManInfo)
  self.model:Reset()
  self.model:SetPriceRatio(businessManInfo and businessManInfo.PriceRatio and businessManInfo.PriceRatio - 100 or 0)
  local curTabType = self.model:GetCurSecondTab()
  if not self.model:GetItemListData(curTabType) then
    local function callback(subType, listData, manorcoin)
      if subType and listData then
        table.sort(listData, function(first, second)
          if first == nil then
            return false
          end
          if second == nil then
            return true
          end
          if first.can_sell_num > 0 and second.can_sell_num > 0 then
            if first.goods_num > second.goods_num then
              return true
            end
          elseif first.can_sell_num == 0 or second.can_sell_num == 0 then
            return first.can_sell_num > second.can_sell_num
          end
          return false
        end)
        local ctrl = GetInst("UIManager"):GetCtrl("MysticalShop")
        ctrl.model:SetItemListData(subType, listData)
        ctrl.view:InitItemListView(listData)
        ctrl:ItemClicked(1)
        ctrl.model:SetCurCellIndex(1)
      end
      if manorcoin then
        self.model:SetCurManorCoin(manorcoin)
        self.view:SetManorCoinText(manorcoin)
      end
    end
    
    GetInst("HomeLandService"):ReqFarmShopItemList(1, 1, curTabType, callback)
  else
    local data = self.model:GetItemListData(self.model:GetCurSecondTab())
    self.view:InitItemListView(data)
    self:ItemClicked(1)
    self.model:SetCurCellIndex(1)
  end
  self.view:SetMiniCoinText(AccountManager:getAccountData():getMiniCoin())
  if GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin() == nil then
    self.view:SetManorCoinText(GetInst("HomeLandDataManager"):GetMasterHomeCoin())
  end
  standReportEvent("619", "MINI_MY_HOMELAND_MYSTERIOUSBUSINESSMAN", "-", "view", {
    standby1 = (businessManInfo.NpcID == 39201 and {"1"} or {"2"})[1]
  })
end

function MysticalShopCtrl:Update()
  self.view:ScaleAdjust()
end

function MysticalShopCtrl:Reset()
end

function MysticalShopCtrl:Register()
  self:AddGameEvent()
end

function MysticalShopCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniCoinChange, context)
    arg1 = GameEventType.MiniCoinChange
    self:HandleEvent()
  end)
end

function MysticalShopCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  if eventName == "GIE_MINICOIN_CHANGE" then
    self.view:ShowMiniCoinAnim()
    self.view:SetMiniCoinText(AccountManager:getAccountData():getMiniCoin())
  end
end

function MysticalShopCtrl:UpdateManorCoin(coin_items)
  self.view:ShowManorCoinAnim()
  if GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin() == nil then
    if coin_items and 0 < #coin_items then
      for _, data in ipairs(coin_items) do
        if data.id == 10013 then
          self.model:ChangeCurManorCoin(data.num)
        end
      end
    end
    self.view:SetManorCoinText(self.model:GetCurManorCoin())
  else
    self.view:SetManorCoinText(GetInst("HomeLandDataManager"):GetMasterHomeCoin())
  end
end

function MysticalShopCtrl:InitTabData()
  local firstTabDataList = GetInst("HomeLandConfig"):GetTabTypeLabelInfo(GetInst("HomeLandConfig").define.interfaceIdCfg.MysticalShop)
  self.model:SetCurFirstTab(firstTabDataList[1].id)
  local secondTabDataList = GetInst("HomeLandConfig"):GetSubTypeLabelInfo(GetInst("HomeLandConfig").define.interfaceIdCfg.MysticalShop, firstTabDataList[1].id)
  self.model:SetCurSecondTab(secondTabDataList[1].id)
end

function MysticalShopCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function MysticalShopCtrl:MiniCoinBtnClicked()
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.recharge)
end

function MysticalShopCtrl:ItemClicked(setCellIndex)
  local index = setCellIndex or this:GetClientID() + 1
  local listData = self.model:GetItemListData(self.model:GetCurSecondTab())
  if listData and listData[index] then
    if not listData[index].Def then
      local def = ItemDefCsv:get(listData[index].ItemID)
      if def then
        listData[index].Def = def
      end
    end
    local ownNum = listData[index].goods_num
    self.view:UpdateDetailFrame(listData[index], ownNum, self.model:GetPriceRatio())
    self.view:SetItemCellSelect(self.model:GetCurCellIndex(), false)
    self.view:SetItemCellSelect(index, true)
    self.model:SetCurCellIndex(index)
  end
end

function MysticalShopCtrl:UpdateItemCell(index)
  local listData = self.model:GetItemListData(self.model:GetCurSecondTab())
  if listData and listData[index + 1] and not listData[index + 1].Def then
    local def = ItemDefCsv:get(listData[index + 1].ItemID)
    if def then
      listData[index + 1].Def = def
    end
  end
  return self.view:UpdateItemCell(index, listData, self.model:GetCurCellIndex())
end

function MysticalShopCtrl:GetItemCellCount()
  local listData = self.model:GetItemListData(self.model:GetCurSecondTab()) or {}
  return #listData
end

function MysticalShopCtrl:GetItemCellSize(index)
  local def = self.define.listViewCfg
  local cellIndex = math.mod(index, def.cellCountOfRow)
  def.width = self.view:GetItemListView():GetRealWidth2()
  def.offsetX = math.modf(def.width / def.cellCountOfRow)
  def.startOffsetX = math.modf((def.width + def.offsetX - def.cellWidth - def.offsetX * def.cellCountOfRow) / 2)
  return def.startOffsetX + def.offsetX * cellIndex, def.offsetY, def.cellWidth, def.cellHeight
end

function MysticalShopCtrl:SubtractBtnClicked()
  local listData = self.model:GetItemListData(self.model:GetCurSecondTab())
  if not listData or not next(listData) then
    return
  end
  local cellData = listData[self.model:GetCurCellIndex()]
  self.view:UpdateEdit(-1, cellData, self.model:GetPriceRatio())
end

function MysticalShopCtrl:AddBtnClicked()
  local listData = self.model:GetItemListData(self.model:GetCurSecondTab())
  if not listData or not next(listData) then
    return
  end
  local cellData = listData[self.model:GetCurCellIndex()]
  self.view:UpdateEdit(1, cellData, self.model:GetPriceRatio())
end

function MysticalShopCtrl:SaleBtnClicked()
  local listData = self.model:GetItemListData(self.model:GetCurSecondTab())
  if not listData or not next(listData) then
    return
  end
  local cellData = listData[self.model:GetCurCellIndex()]
  
  local function callback(ret, userdata)
    ShowGameTipsWithoutFilter(GetS(41489))
    self:UpdateManorCoin(ret.data.coin_items)
    local hasEmpty, leftNum, canSellNum = self.model:UpdateItemList(self.model:GetCurSecondTab(), userdata.sid, -userdata.num)
    if hasEmpty then
      local data = self.model:GetItemListData(self.model:GetCurSecondTab())
      self.view:InitItemListView(self.model:GetItemListData(self.model:GetCurSecondTab()))
      self:ItemClicked(1)
      self.model:SetCurCellIndex(1)
    else
      cellData.goods_num = leftNum
      cellData.can_sell_num = canSellNum
      self.view:UpdateItemRefInfo(cellData, self.model:GetPriceRatio(), self.model:GetCurCellIndex())
    end
  end
  
  local num = self.view:GetCurEditNum()
  if 0 < num then
    local manorUin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin() or AccountManager:getUin()
    resetLogIdAndSceneId()
    GetInst("HomeLandService"):ReqFarmShopSellItem(1, self.model:GetCurSecondTab(), cellData.ItemID, num, manorUin, callback)
  end
end

function MysticalShopCtrl:Edit_OnFinishChar()
  local listData = self.model:GetItemListData(self.model:GetCurSecondTab())
  if not listData or not next(listData) then
    return
  end
  local cellData = listData[self.model:GetCurCellIndex()]
  self.view:UpdateEdit(0, cellData, self.model:GetPriceRatio())
end

function MysticalShopCtrl:Edit_OnFocusLost()
  local listData = self.model:GetItemListData(self.model:GetCurSecondTab())
  if not listData or not next(listData) then
    return
  end
  local cellData = listData[self.model:GetCurCellIndex()]
  self.view:UpdateEdit(0, cellData, self.model:GetPriceRatio())
end

function MysticalShopListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MysticalShop"):UpdateItemCell(index)
end

function MysticalShopListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MysticalShop"):GetItemCellCount()
end

function MysticalShopListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MysticalShop"):GetItemCellSize(index)
end

function MysticalShopListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

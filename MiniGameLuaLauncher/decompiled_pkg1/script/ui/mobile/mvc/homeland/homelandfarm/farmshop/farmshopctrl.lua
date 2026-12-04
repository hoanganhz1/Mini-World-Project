local FarmShopCtrl = Class("FarmShopCtrl", ClassList.UIBaseCtrl)

function FarmShopCtrl:Create(param)
  return ClassList.FarmShopCtrl.new(param)
end

function FarmShopCtrl:Init(param)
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
  self.define.secondTabTextColor = {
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
  self.define.firstTab = {buyTab = 1, sellTab = 2}
  self.define.secondTab = {
    cropsSeed = 5001,
    animalEgg = 5002,
    crops = 5003,
    manure = 5004,
    animal = 5005,
    forage = 5009,
    seasoning = 6004,
    food = 6001,
    resource = 7001,
    material = 7002
  }
  self.define.seedOwnNumLimit = {
    [62014] = 10000
  }
  self.define.inputLimit = 10000
  self.enableEscapeClose = true
end

function FarmShopCtrl:Start()
  self:Register()
end

function FarmShopCtrl:Refresh()
  self:InitTabData()
  self.view:InitFirstTab(self.model:GetFirstTabDataList())
  local param = self.model:GetIncomingParam()
  self.view:SetTitleText(GetInst("HomeLandConfig").define.shopNameCfg[param.id])
  local def = MonsterCsv:get(GetOpenDialogueByItemID())
  if def and def.Icon then
    self.view:UpdateIcon(def.Icon)
  end
  self:FirstTabBtnClicked(self.view:GetFirstTabFirstBtn():GetClientID(), false)
  self.view:SetMiniCoinText(AccountManager:getAccountData():getMiniCoin())
  self.view:SetManorCoinText(GetInst("HomeLandDataManager"):GetMasterHomeCoin())
  self:DoGuideTask()
  if self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.FarmStore then
    local params = {}
    standReportEvent("626", "MINI_MY_HOMELAND_FARM_SHOP_TOP", "-", "view")
    params.standby1 = AccountManager:getAccountData():getMiniCoin()
    standReportEvent("626", "MINI_MY_HOMELAND_FARM_SHOP_TOP", "MiniCoin", "view", params)
    params.standby1 = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
    standReportEvent("626", "MINI_MY_HOMELAND_FARM_SHOP_TOP", "HomelandCoin", "view", params)
    standReportEvent("626", "MINI_MY_HOMELAND_FARM_SHOP_TOP", "Close", "view")
    standReportEvent("626", "MINI_MY_HOMELAND_FARM_SHOP_TAB", "-", "view")
    standReportEvent("626", "MINI_MY_HOMELAND_FARM_SHOP_TAB", "AllTab", "view")
    standReportEvent("626", "MINI_MY_HOMELAND_FARM_SHOP_BUY_1", "-", "view")
    standReportEvent("626", "MINI_MY_HOMELAND_FARM_SHOP_BUY_1", "Seed", "view")
    standReportEvent("626", "MINI_MY_HOMELAND_FARM_SHOP_BUY_2", "-", "view")
    standReportEvent("626", "MINI_MY_HOMELAND_FARM_SHOP_SELL_1", "-", "view")
  elseif self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.RanchStore then
    local params = {}
    standReportEvent("627", "MINI_MY_HOMELAND_RANCH_SHOP_TOP", "-", "view")
    params.standby1 = AccountManager:getAccountData():getMiniCoin()
    standReportEvent("627", "MINI_MY_HOMELAND_RANCH_SHOP_TOP", "MiniCoin", "view", params)
    params.standby1 = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
    standReportEvent("627", "MINI_MY_HOMELAND_RANCH_SHOP_TOP", "HomelandCoin", "view", params)
    standReportEvent("627", "MINI_MY_HOMELAND_RANCH_SHOP_TOP", "Close", "view")
    standReportEvent("627", "MINI_MY_HOMELAND_RANCH_SHOP_TAB", "-", "view")
    standReportEvent("627", "MINI_MY_HOMELAND_RANCH_SHOP_TAB", "AllTab", "view")
    standReportEvent("627", "MINI_MY_HOMELAND_RANCH_SHOP_BUY_1", "-", "view")
    standReportEvent("627", "MINI_MY_HOMELAND_RANCH_SHOP_BUY_1", "Egg", "view")
    standReportEvent("627", "MINI_MY_HOMELAND_RANCH_SHOP_BUY_2", "-", "view")
    standReportEvent("627", "MINI_MY_HOMELAND_RANCH_SHOP_SELL_1", "-", "view")
  elseif self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.CookStore then
    local params = {}
    standReportEvent("628", "MINI_MY_HOMELAND_COOKING_SHOP_TOP", "-", "view")
    params.standby1 = AccountManager:getAccountData():getMiniCoin()
    standReportEvent("628", "MINI_MY_HOMELAND_COOKING_SHOP_TOP", "MiniCoin", "view", params)
    params.standby1 = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
    standReportEvent("628", "MINI_MY_HOMELAND_COOKING_SHOP_TOP", "HomelandCoin", "view", params)
    standReportEvent("628", "MINI_MY_HOMELAND_COOKING_SHOP_TOP", "Close", "view")
    standReportEvent("628", "MINI_MY_HOMELAND_COOKING_SHOP_TAB", "-", "view")
    standReportEvent("628", "MINI_MY_HOMELAND_COOKING_SHOP_TAB", "AllTab", "view")
    standReportEvent("628", "MINI_MY_HOMELAND_COOKING_SHOP_BUY_1", "-", "view")
    standReportEvent("628", "MINI_MY_HOMELAND_COOKING_SHOP_BUY_1", "Flavoring", "view")
    standReportEvent("628", "MINI_MY_HOMELAND_COOKING_SHOP_BUY_2", "-", "view")
  elseif self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.SmithStore then
    local params = {}
    standReportEvent("633", "MINI_MY_HOMELAND_CRAFTMAN_SHOP_TOP", "-", "view")
    params.standby1 = AccountManager:getAccountData():getMiniCoin()
    standReportEvent("633", "MINI_MY_HOMELAND_CRAFTMAN_SHOP_TOP", "MiniCoin", "view", params)
    params.standby1 = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
    standReportEvent("633", "MINI_MY_HOMELAND_CRAFTMAN_SHOP_TOP", "HomelandCoin", "view", params)
    standReportEvent("633", "MINI_MY_HOMELAND_CRAFTMAN_SHOP_TOP", "Close", "view")
    standReportEvent("633", "MINI_MY_HOMELAND_CRAFTMAN_SHOP_TAB", "-", "view")
    standReportEvent("633", "MINI_MY_HOMELAND_CRAFTMAN_SHOP_TAB", "AllTab", "view")
    standReportEvent("633", "MINI_MY_HOMELAND_CRAFTMAN_SHOP_BUY_1", "-", "view")
    standReportEvent("633", "MINI_MY_HOMELAND_CRAFTMAN_SHOP_BUY_1", "Material", "view")
    standReportEvent("633", "MINI_MY_HOMELAND_CRAFTMAN_SHOP_BUY_2", "-", "view")
  end
end

function FarmShopCtrl:Update()
  self.view:ScaleAdjust()
end

function FarmShopCtrl:Reset()
  self.model:SetIncomingParam({})
  self.model:Reset()
end

function FarmShopCtrl:Register()
  self:RegisterEvent("GIE_MINICOIN_CHANGE")
end

function FarmShopCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  if eventName == "GIE_MINICOIN_CHANGE" then
    self.view:ShowMiniCoinAnim()
    self.view:SetMiniCoinText(AccountManager:getAccountData():getMiniCoin())
  end
end

function FarmShopCtrl:UpdateManorCoin()
  self.view:ShowManorCoinAnim()
  self.view:SetManorCoinText(GetInst("HomeLandDataManager"):GetMasterHomeCoin())
end

function FarmShopCtrl:InitTabData()
  local param = self.model:GetIncomingParam()
  local firstTabDataList = GetInst("HomeLandConfig"):GetTabTypeLabelInfo(param.id)
  self.model:SetFirstTabDataList(firstTabDataList)
  local secondTabDataList
  for id, v in ipairs(firstTabDataList) do
    secondTabDataList = GetInst("HomeLandConfig"):GetSubTypeLabelInfo(param.id, id)
    self.model:SetSecondTabDataList(id, secondTabDataList)
  end
end

function FarmShopCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  if self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.FarmStore then
    standReportEvent("626", "MINI_MY_HOMELAND_FARM_SHOP_TOP", "Close", "click")
  elseif self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.RanchStore then
    standReportEvent("627", "MINI_MY_HOMELAND_RANCH_SHOP_TOP", "Close", "click")
  elseif self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.CookStore then
    standReportEvent("628", "MINI_MY_HOMELAND_COOKING_SHOP_TOP", "Close", "click")
  elseif self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.SmithStore then
    standReportEvent("633", "MINI_MY_HOMELAND_CRAFTMAN_SHOP_TOP", "Close", "click")
  end
end

function FarmShopCtrl:MiniCoinBtnClicked()
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.recharge)
  local params = {}
  params.standby1 = AccountManager:getAccountData():getMiniCoin()
  if self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.FarmStore then
    standReportEvent("626", "MINI_MY_HOMELAND_FARM_SHOP_TOP", "MiniCoin", "click", params)
  elseif self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.RanchStore then
    standReportEvent("627", "MINI_MY_HOMELAND_RANCH_SHOP_TOP", "MiniCoin", "click", params)
  elseif self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.CookStore then
    standReportEvent("628", "MINI_MY_HOMELAND_COOKING_SHOP_TOP", "MiniCoin", "click", params)
  elseif self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.SmithStore then
    standReportEvent("633", "MINI_MY_HOMELAND_CRAFTMAN_SHOP_TOP", "MiniCoin", "click", params)
  end
end

function FarmShopCtrl:FirstTabBtnClicked(setTabType, defalutSub)
  local tabType = setTabType or this:GetClientID()
  local curTabType = self.model:GetCurFirstTab()
  local params = {}
  params.standby1 = tabType
  if self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.FarmStore then
    standReportEvent("626", "MINI_MY_HOMELAND_FARM_SHOP_TAB", "AllTab", "click", params)
    if tabType == 2 then
      standReportEvent("626", "MINI_MY_HOMELAND_FARM_SHOP_SELL_1", "Crops", "view")
      standReportEvent("626", "MINI_MY_HOMELAND_FARM_SHOP_SELL_2", "-", "view")
    end
  elseif self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.RanchStore then
    standReportEvent("627", "MINI_MY_HOMELAND_RANCH_SHOP_TAB", "AllTab", "click", params)
    if tabType == 2 then
      standReportEvent("627", "MINI_MY_HOMELAND_RANCH_SHOP_SELL_1", "Meat", "view")
      standReportEvent("627", "MINI_MY_HOMELAND_RANCH_SHOP_SELL_2", "-", "view")
    end
  elseif self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.CookStore then
    standReportEvent("628", "MINI_MY_HOMELAND_COOKING_SHOP_TAB", "AllTab", "click", params)
    if tabType == 2 then
      standReportEvent("628", "MINI_MY_HOMELAND_RANCH_SHOP_SELL_1", "-", "view")
      standReportEvent("628", "MINI_MY_HOMELAND_RANCH_SHOP_SELL_1", "Food", "view")
      standReportEvent("628", "MINI_MY_HOMELAND_RANCH_SHOP_SELL_2", "-", "view", params)
    end
  elseif self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.SmithStore then
    standReportEvent("633", "MINI_MY_HOMELAND_CRAFTMAN_SHOP_TAB", "AllTab", "click", params)
  end
  if tabType ~= curTabType then
    self.model:SetCurFirstTab(tabType)
    self.view:UpdateFirstTab(tabType, self.model:GetFirstTabData(tabType))
    self.view:InitSecondTab(self.model:GetSecondTabDataList(tabType))
    if defalutSub then
      self:SecondTabBtnClicked(defalutSub)
    else
      self:SecondTabBtnClicked(self.view:GetSecondTabFirstBtn():GetClientID())
    end
  end
end

function FarmShopCtrl:SecondTabBtnClicked(setTabType)
  local function callback(subType, listData)
    self.model:SetItemListData(subType, listData)
    
    local ctrl = GetInst("UIManager"):GetCtrl("FarmShop")
    ctrl.view:SetItemCellSelect(self.model:GetCurCellIndex(), false)
    ctrl.view:InitItemListView(self.model:GetItemListData(subType))
    ctrl:ItemClicked(1)
    ctrl.model:SetCurCellIndex(1)
    ctrl.view:UpdateDesText(subType, self.model:GetIncomingParam().id, listData, self.model:GetCurFirstTab(), self.model:GetSpecialGoodsList())
  end
  
  local tabType = setTabType or this:GetClientID()
  local curTabType = self.model:GetCurSecondTab()
  if tabType ~= curTabType then
    self.model:SetCurSecondTab(tabType)
    self.view:UpdateSecondTab(tabType)
    local listData = self.model:GetItemListData(tabType)
    local friendUin
    if not IsMyHomeMap() then
      friendUin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
    end
    GetInst("HomeLandService"):ReqFarmShopItemList(0, self.model:GetCurFirstTab() - 1, tabType, callback, friendUin)
  end
  self.view:SetNullTitle(GetS(41498))
  if self.define.secondTab.cropsSeed == tabType then
    standReportEvent("626", "MINI_MY_HOMELAND_FARM_SHOP_BUY_1", "Seed", "click")
  elseif self.define.secondTab.crops == tabType then
    standReportEvent("626", "MINI_MY_HOMELAND_FARM_SHOP_SELL_1", "Crops", "click")
  elseif self.define.secondTab.animalEgg == tabType then
    standReportEvent("627", "MINI_MY_HOMELAND_RANCH_SHOP_BUY_1", "Egg", "click")
  elseif self.define.secondTab.animal == tabType then
    standReportEvent("627", "MINI_MY_HOMELAND_RANCH_SHOP_SELL_1", "Meat", "click")
  elseif self.define.secondTab.food == tabType then
    standReportEvent("628", "MINI_MY_HOMELAND_COOKING_SHOP_BUY_1", "Food", "click")
    self.view:SetNullTitle(GetS(41525))
  elseif self.define.secondTab.resource == tabType then
    standReportEvent("628", "MINI_MY_HOMELAND_COOKING_SHOP_BUY_1", "Flavoring", "click")
  elseif self.define.secondTab.material == tabType then
    standReportEvent("633", "MINI_MY_HOMELAND_CRAFTMAN_SHOP_BUY_1", "Material", "click")
  end
end

function FarmShopCtrl:ItemRealClicked()
  self:ItemClicked()
  if self:IsDoingGuidTask() then
    local curSecondType = self.model:GetCurSecondTab()
    local listData = self.model:GetItemListData(curSecondType) or {}
    local index = this:GetClientID() + 1
    local data = listData[index]
    if data then
      self.isCurSelectTouch = data.ItemID == self.curTaskItemId
      if self.isCurSelectTouch then
        HomeLandGuideTaskCall("HideLightEffect", nil, this:GetName())
      end
    end
  end
end

function FarmShopCtrl:ItemClicked(setCellIndex, btnObj)
  local btn = this or btnObj
  local index = setCellIndex or btn:GetClientID() + 1
  local curSecondType = self.model:GetCurSecondTab()
  local listData = self.model:GetItemListData(curSecondType)
  if listData and listData[index] then
    self.curSelectItemId = listData[index].ItemID
    if not listData[index].Def then
      local def = ItemDefCsv:get(listData[index].ItemID)
      if def then
        listData[index].Def = def
      end
    end
    local ownNum = listData[index].goods_num or GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(listData[index].ItemID)
    self.view:UpdateDetailFrame(listData[index], ownNum, self.model:GetCurFirstTab(), curSecondType)
    self.view:SetItemCellSelect(self.model:GetCurCellIndex(), false)
    self.view:SetItemCellSelect(index, true)
    self.model:SetCurCellIndex(index)
    if self:IsDoingGuidTask() then
      local data = listData[index]
      if data then
        self.curSelectItemId = not self.isCurSelectTouch and data.ItemID or self.curTaskItemId
      end
    end
  end
end

function FarmShopCtrl:UpdateItemCell(index)
  local listData = self.model:GetItemListData(self.model:GetCurSecondTab()) or {}
  if listData and listData[index + 1] and not listData[index + 1].Def then
    local def = ItemDefCsv:get(listData[index + 1].ItemID)
    if def then
      listData[index + 1].Def = def
    end
  end
  local cell = self.view:UpdateItemCell(self.model:GetCurFirstTab(), index, listData, self.model:GetCurCellIndex())
  if self:IsDoingGuidTask() then
    HomeLandGuideTaskCall("AddSelectEffect", cell, listData[index + 1], self.curTaskId, self.curSelectItemId, self.curTaskItemId, 190, 230, true)
  end
  return cell
end

function FarmShopCtrl:GetItemCellCount()
  local curSecondType = self.model:GetCurSecondTab()
  local listData = self.model:GetItemListData(curSecondType) or {}
  return #listData
end

function FarmShopCtrl:GetItemCellSize(index)
  local def = self.define.listViewCfg
  local cellIndex = math.mod(index, def.cellCountOfRow)
  def.width = self.view:GetItemListView():GetRealWidth2()
  def.offsetX = math.modf(def.width / def.cellCountOfRow)
  def.startOffsetX = math.modf((def.width + def.offsetX - def.cellWidth - def.offsetX * def.cellCountOfRow) / 2)
  return def.startOffsetX + def.offsetX * cellIndex, def.offsetY, def.cellWidth, def.cellHeight
end

function FarmShopCtrl:SubtractBtnClicked()
  local curFirstType = self.model:GetCurFirstTab()
  local curSecondType = self.model:GetCurSecondTab()
  local listData = self.model:GetItemListData(curSecondType)
  if not listData or not next(listData) then
    return
  end
  local cellData = listData[self.model:GetCurCellIndex()]
  self.view:UpdateEdit(-1, curFirstType, cellData)
end

function FarmShopCtrl:AddBtnClicked()
  local curFirstType = self.model:GetCurFirstTab()
  local curSecondType = self.model:GetCurSecondTab()
  local listData = self.model:GetItemListData(curSecondType)
  if not listData or not next(listData) then
    return
  end
  local cellData = listData[self.model:GetCurCellIndex()]
  self.view:UpdateEdit(1, curFirstType, cellData)
end

function FarmShopCtrl:FreshShopListData(uin, itemid, num)
  local hasEmpty, leftNum = self.model:UpdateItemList(uin, self.model:GetCurSecondTab(), itemid, -num)
  if hasEmpty then
    local data = self.model:GetItemListData(self.model:GetCurSecondTab())
    self.view:SetItemCellSelect(self.model:GetCurCellIndex(), false)
    self.view:InitItemListView(data)
    self:ItemClicked(1)
    self.model:SetCurCellIndex(1)
    self.view:UpdateDesText(self.model:GetCurSecondTab(), self.model:GetIncomingParam().id, data, self.model:GetCurFirstTab(), self.model:GetSpecialGoodsList())
  else
    local data = self.model:GetItemListData(self.model:GetCurSecondTab())
    self.view:UpdateItemNum(leftNum, self.model:GetCurCellIndex(), self.model:GetCurFirstTab(), data[self.model:GetCurCellIndex()])
    self.view:UpdateDesText(self.model:GetCurSecondTab(), self.model:GetIncomingParam().id, data, self.model:GetCurFirstTab(), self.model:GetSpecialGoodsList())
    if self.model:GetCurCellIndex() <= #data then
      local ownNum = data[self.model:GetCurCellIndex()].goods_num or GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(data[self.model:GetCurCellIndex()].ItemID)
      self.view:UpdateDetailFrame(data[self.model:GetCurCellIndex()], ownNum, self.model:GetCurFirstTab(), self.model:GetCurSecondTab())
    end
  end
end

function FarmShopCtrl:SaleBtnClicked()
  local curSecondType = self.model:GetCurSecondTab()
  local listData = self.model:GetItemListData(curSecondType)
  if not listData or not next(listData) then
    return
  end
  local cellData = listData[self.model:GetCurCellIndex()]
  
  local function callback(ret, userdata)
    ShowGameTipsWithoutFilter(GetS(41489))
    self:UpdateManorCoin()
    HomelandCallModuleScript("HomelandNpcModule", "sellHomeLandFarmShopCell", userdata.uin, userdata.itemid, userdata.num)
  end
  
  local num = self.view:GetCurEditNum()
  if 0 < num then
    local manorUin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin() or AccountManager:getUin()
    resetLogIdAndSceneId()
    GetInst("HomeLandService"):ReqFarmShopSellItem(0, curSecondType, cellData.ItemID, num, manorUin, callback)
    local params = {}
    params.standby1 = cellData.ItemID
    params.standby2 = num
    params.standby3 = 1
    if self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.FarmStore then
      standReportEvent("626", "MINI_MY_HOMELAND_FARM_SHOP_SELL_2", "CropsSell", "click", params)
    elseif self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.RanchStore then
      standReportEvent("627", "MINI_MY_HOMELAND_RANCH_SHOP_SELL_2", "MeatSell", "click", params)
    elseif self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.CookStore then
      if not cellData.up_price then
        params.standby3 = 0
      end
      standReportEvent("628", "MINI_MY_HOMELAND_COOKING_SHOP_SELL_2", "FoodSell", "click", params)
    end
  end
end

function FarmShopCtrl:BuyBtnClicked()
  local curSecondType = self.model:GetCurSecondTab()
  local listData = self.model:GetItemListData(curSecondType)
  if not listData or not next(listData) then
    return
  end
  local cellData = listData[self.model:GetCurCellIndex()]
  
  local function callback(data)
    ShowGameTipsWithoutFilter(GetS(41487))
    self:UpdateManorCoin()
    local ownNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(cellData.ItemID)
    self.view:UpdateItemNum(ownNum, self.model:GetCurCellIndex(), self.model:GetCurFirstTab())
    self.view:SetCurEditNum(1, self.model:GetCurFirstTab(), cellData)
  end
  
  local num = self.view:GetCurEditNum()
  if 0 < num then
    local enough, costName = self:CheckEnoughCoin(cellData, num)
    if enough then
      local params = {}
      params.standby1 = cellData.ItemID
      params.standby2 = num
      params.standby3 = 1
      if self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.FarmStore then
        standReportEvent("626", "MINI_MY_HOMELAND_FARM_SHOP_BUY_2", "SeedBuy", "click", params)
      elseif self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.RanchStore then
        standReportEvent("627", "MINI_MY_HOMELAND_RANCH_SHOP_BUY_2", "EggBuy", "click", params)
      elseif self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.CookStore then
        standReportEvent("628", "MINI_MY_HOMELAND_COOKING_SHOP_BUY_2", "FlavoringBuy", "click", params)
      elseif self.model:GetIncomingParam().id == GetInst("HomeLandConfig").define.interfaceIdCfg.SmithStore then
        standReportEvent("633", "MINI_MY_HOMELAND_CRAFTMAN_SHOP_BUY_2", "MaterialBuy", "click", params)
      end
      if cellData.CostType == GetInst("HomeLandConfig").define.costTypeCfg.MiniCoin then
        local itemDef = cellData.Def or ItemDefCsv:get(cellData.ItemID)
        local itemName = ""
        if itemDef then
          itemName = itemDef.Name
        end
        local costNum = cellData.CostNum * num
        local msg = GetS(41491, costName, costNum, itemName)
        MessageBox(5, msg, function(btn)
          if btn == "left" then
            if GetClientInfo():getNetworkState() == 0 then
              ShowGameTips(GetS(9287))
              return
            end
            resetLogIdAndSceneId()
            GetInst("HomeLandService"):ReqFarmShopBuyItem(0, curSecondType, cellData.ItemID, num, callback)
          end
        end)
      else
        local ownNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(cellData.ItemID)
        if self.define.seedOwnNumLimit[cellData.ItemID] and ownNum + num > self.define.seedOwnNumLimit[cellData.ItemID] then
          ShowGameTipsWithoutFilter(GetS(41575))
          return
        end
        if GetClientInfo():getNetworkState() == 0 then
          ShowGameTips(GetS(9287))
          return
        end
        resetLogIdAndSceneId()
        GetInst("HomeLandService"):ReqFarmShopBuyItem(0, curSecondType, cellData.ItemID, num, callback)
      end
    end
  end
end

function FarmShopCtrl:CheckEnoughCoin(cellData, buyNum)
  local costType = cellData.CostType
  local costNum = cellData.CostNum
  buyNum = buyNum or 0
  if costType ~= 0 then
    local preText, curNum = "", 0
    if costType == 1 then
      preText = GetS(74)
      curNum = AccountManager:getAccountData():getMiniCoin()
    elseif costType == 2 then
      preText = GetS(41016)
      curNum = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
    elseif costType == 3 then
      preText = GetS(372)
      curNum = AccountManager:getAccountData():getMiniBean()
    elseif costType == 4 then
      preText = GetS(23042)
      curNum = AccountManager:getAccountData():getADPoint()
    elseif costType == 5 and cellData.CostItemID then
      local def = cellData.Def or ItemDefCsv:get(cellData.CostItemID)
      preText = ""
      if def then
        preText = def.Name
      end
      curNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(cellData.CostItemID)
    end
    if curNum >= costNum * buyNum then
      return true, preText
    else
      ShowGameTipsWithoutFilter(GetS(41486, preText))
      return false, preText
    end
  end
  return true, ""
end

function FarmShopCtrl:Edit_OnFinishChar()
  local curFirstType = self.model:GetCurFirstTab()
  local curSecondType = self.model:GetCurSecondTab()
  local listData = self.model:GetItemListData(curSecondType)
  if not listData or not next(listData) then
    return
  end
  local cellData = listData[self.model:GetCurCellIndex()]
  self.view:UpdateEdit(0, curFirstType, cellData)
end

function FarmShopCtrl:Edit_OnFocusLost()
  local curFirstType = self.model:GetCurFirstTab()
  local curSecondType = self.model:GetCurSecondTab()
  local listData = self.model:GetItemListData(curSecondType)
  if not listData or not next(listData) then
    return
  end
  local cellData = listData[self.model:GetCurCellIndex()]
  self.view:UpdateEdit(0, curFirstType, cellData)
end

function FarmShopCtrl:ScrollViewDidScroll()
end

function FarmShopListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("FarmShop"):UpdateItemCell(index)
end

function FarmShopListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("FarmShop"):GetItemCellCount()
end

function FarmShopListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("FarmShop"):GetItemCellSize(index)
end

function FarmShopListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function FarmShopListView_scrollViewDidScroll(tableview)
  GetInst("UIManager"):GetCtrl("FarmShop"):ScrollViewDidScroll()
end

function FarmShopCtrl:DoGuideTask()
  if not IsMyHomeMap() then
    return
  end
  HomeLandGuideTaskCall("HideLightEffect", 3)
  HomeLandGuideTaskCall("HideLightEffect", 5)
  if HomeLandGuideTaskCall("IsGuideTaskEnd") or self.model:GetIncomingParam().id ~= GetInst("HomeLandConfig").define.interfaceIdCfg.FarmStore then
    return
  end
  self.curSelectItemId = nil
  self.isCurSelectTouch = nil
  self.curTaskId = nil
  self.curTaskItemId = nil
  local ctrl = GetInst("UIManager"):GetCtrl("FarmShop")
  local task = HomeLandGuideTaskCall("getCurTaskInfo")
  local taskid3 = 3
  local taskid5 = 5
  local task = HomeLandGuideTaskCall("getCurTaskInfo")
  if not task then
    return
  end
  
  local function getTaskItemCountAndCellData()
    local curSecondType = self.model:GetCurSecondTab()
    local listData = self.model:GetItemListData(curSecondType)
    if not listData or not next(listData) then
      return nil
    end
    local cellData = listData[self.model:GetCurCellIndex()]
    local total = task:getCompleteTimes() or 0
    local progress = task:getProgressNum() or 0
    return {
      total - progress,
      cellData
    }
  end
  
  if task:getTaskId() == taskid5 and task:isInExecution() then
    local function effectFunc1()
      self.curTaskId = taskid5
      
      self.curTaskItemId = 62431
      local parentName = "FarmShopFirstTabPanelBtn2"
      local effect = HomeLandGuideTaskCall("CreateLighgtEffect", parentName, parentName, function(effectObj)
        ctrl:FirstTabBtnClicked(getglobal(parentName):GetClientID(), self.define.secondTab[defaultSub])
        threadpool:delay(0.1, function()
          if GetInst("UIManager"):GetCtrl("FarmShop"):GetItemCellCount() > 12 then
            ctrl.view.listView:scrollToBottom()
          end
          HomeLandGuideTaskCall("HideLightEffect", nil, parentName)
          local parentName2 = "FarmShopDetailPanelSaleBtn"
          local effect = HomeLandGuideTaskCall("CreateLighgtEffect", parentName2, parentName2, function(effectObj)
            GetInst("UIManager"):GetCtrl("FarmShop"):SaleBtnClicked()
            HomeLandGuideTaskCall("HideLightEffect", nil, parentName2)
          end, taskid5)
          effect:SetSize(240, 70)
          local t = getTaskItemCountAndCellData()
          if t then
            self.view:SetCurEditNum(t[1] or 0, self.model:GetCurFirstTab(), t[2])
          end
        end)
      end, taskid5)
      effect:SetSize(190, 90)
    end
    
    threadpool:delay(0.2, function()
      effectFunc1()
    end)
  elseif task:getTaskId() == taskid3 and task:isInExecution() then
    self.curTaskId = taskid3
    self.curTaskItemId = 62014
    threadpool:delay(0.2, function()
      local t = getTaskItemCountAndCellData()
      if t then
        self.view:SetCurEditNum(t[1] or 1, self.model:GetCurFirstTab(), t[2])
      end
      local parentName = "FarmShopDetailPanelBuyBtn"
      local effect = HomeLandGuideTaskCall("CreateLighgtEffect", parentName, parentName, function(effectObj)
        GetInst("UIManager"):GetCtrl("FarmShop"):BuyBtnClicked()
      end, taskid3)
      effect:SetSize(240, 70)
    end)
  end
end

function FarmShopCtrl:OnMouseFinished()
end

function FarmShopCtrl:IsDoingGuidTask()
  if HomeLandGuideTaskCall("IsDoingGuidTask", 3) or HomeLandGuideTaskCall("IsDoingGuidTask", 5) then
    return true
  end
  return false
end

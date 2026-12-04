local HomelandShopBlockCtrl = Class("HomelandShopBlockCtrl", ClassList.UIBaseCtrl)

function HomelandShopBlockCtrl:Create(param)
  return ClassList.HomelandShopBlockCtrl.new(param)
end

function HomelandShopBlockCtrl:Init(param)
  self.define.BoxColumn = 4
  self.define.subTypeMaxNum = 5
  self.define.reportSubName = {
    "All",
    "Block",
    "Materials",
    "Decoration",
    "Environment"
  }
  self.define.pageIndex = "7"
end

function HomelandShopBlockCtrl:Start()
  local function callbackItemClick(index)
    self:SortByType(index)
    
    self:DoSubTypeSelect()
  end
  
  local param = {
    callbackItemClick = callbackItemClick,
    DropBtnUI = "HomelandShopBlockTypeSelect",
    list = {
      GetS(41003),
      GetS(41002)
    }
  }
  GetInst("CommDropDownListCtrl"):Register(param)
  local info = GetInst("HomeLandConfig"):GetSubTypeLabelInfo(GetInst("HomeLandConfig").define.interfaceIdCfg.HomeShop, 7)
  local subTypeIdList = {}
  local subTypeNameList = {}
  local allIds = {}
  local allText = GetS(3820)
  for k, v in ipairs(info or {}) do
    table.insert(allIds, v.id)
    table.insert(subTypeIdList, {
      v.id
    })
    table.insert(subTypeNameList, GetS(v.nameid))
  end
  table.insert(subTypeIdList, 1, allIds)
  table.insert(subTypeNameList, 1, allText)
  self.model:SetByKey("subTypeIdList", subTypeIdList)
  self.model:SetByKey("subTypeNameList", subTypeNameList)
end

function HomelandShopBlockCtrl:Update()
  self.view:ScaleAdjust()
end

function HomelandShopBlockCtrl:Refresh()
  self:DoSubTypeSelect()
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_BLOCK_1", "-", "view")
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_BLOCK_1", "Order", "view", {
    standby1 = tostring(self.model:GetByKey("curSortType"))
  })
  for k, v in pairs(self.define.reportSubName or {}) do
    standReportEvent("615", "MINI_MY_HOMELAND_SHOP_BLOCK_1", v, "view")
  end
end

function HomelandShopBlockCtrl:Reset()
end

function HomelandShopBlockCtrl:Show()
end

function HomelandShopBlockCtrl:TypeSelectOnClick()
  local tSize = {w = 216, h = 46}
  GetInst("CommDropDownListCtrl"):Open("HomelandShopBlockTypeSelect", self.model:GetByKey("curSortType"), tSize)
end

function HomelandShopBlockCtrl:SortByType(index)
  local curIndex = self.model:GetByKey("curSortType")
  if curIndex == index then
    return
  end
  self.model:SetByKey("curSortType", index)
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_FURNITURE_1", "Order", "click", {
    standby1 = tostring(self.model:GetByKey("curSortType"))
  })
end

function HomelandShopBlockCtrl:DoSubTypeSelect()
  local subType = self.model:GetByKey("curSelectSubType")
  local itemIdx = self.model:GetByKey("curSelectItemIdx")
  self.view:UpdateSubTypeSelectState(subType, self.model:GetByKey("subTypeNameList"))
  local data = self.model:getShowDataAfterSort()
  self.view:UpdateSubTypeSelectInfo(itemIdx, data)
  self.model:SetByKey("curShowDetailData", data[itemIdx])
end

function HomelandShopBlockCtrl:SubTypeTabBtnTemplate_OnClick()
  local subTypeIndex = this:GetClientID()
  if subTypeIndex == self.model:GetByKey("curSelectSubType") then
    return
  end
  self.model:SetByKey("curSelectSubType", subTypeIndex)
  self.model:SetByKey("curSelectItemIdx", 1)
  self:DoSubTypeSelect()
  if self.define.reportSubName[subTypeIndex] then
    standReportEvent("615", "MINI_MY_HOMELAND_SHOP_BLOCK_1", self.define.reportSubName[subTypeIndex], "click")
  end
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_BLOCK_3", "-", "view")
end

function HomelandShopBlockCtrl:SubtractBtnClicked()
  local showData = self.model:getShowDataAfterSort()
  local itemIdx = self.model:GetByKey("curSelectItemIdx")
  local data = showData[itemIdx]
  self.view:UpdateEditAndTotalPrice(-1, data, itemIdx)
end

function HomelandShopBlockCtrl:AddBtnClicked()
  local showData = self.model:getShowDataAfterSort()
  local itemIdx = self.model:GetByKey("curSelectItemIdx")
  local data = showData[itemIdx]
  self.view:UpdateEditAndTotalPrice(1, data, itemIdx)
end

function HomelandShopBlockCtrl:Edit_OnFocusLost()
  local showData = self.model:getShowDataAfterSort()
  local itemIdx = self.model:GetByKey("curSelectItemIdx")
  local data = showData[itemIdx]
  self.view:UpdateEditAndTotalPrice(0, data, itemIdx)
end

function HomelandShopBlockCtrl:BuyBlockItemBtn_OnClick()
  local itemIdx = this:GetParentFrame():GetClientID()
  local parentName = this:GetParentFrame():GetName()
  local data = self.model:GetByKey("curShowDetailData")
  local shopType = GetInst("HomeLandConfig").define.TraderTypeCfg.Block
  local subType = data.ItemType
  local itemId = data.ItemID
  local num = self.view:GetCurEditNum()
  if parentName and not string.find(parentName, "Detail") and itemIdx and itemIdx + 1 ~= self.model:GetByKey("curSelectItemIdx") then
    self:SelectItemBtn_OnClicked(itemIdx)
    data = self.model:GetByKey("curShowDetailData")
    subType = data.ItemType
    itemId = data.ItemID
    num = self.view:GetCurEditNum()
  end
  
  local function callback(ret, userdata)
    local itemDef = ItemDefCsv:get(itemId)
    if not itemDef then
      return
    end
    ShowGameTips(GetS(41579, num, itemDef.Name))
    self.view:UpdateOwnNum(itemId)
    GetInst("UIManager"):GetCtrl("HomelandShop"):UpdateManorCoin()
    GetInst("UIManager"):GetCtrl("HomelandShop"):SetRefreshFlag(true)
  end
  
  if GetClientInfo():getNetworkState() == 0 then
    ShowGameTips(GetS(9287))
    return
  end
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_BLOCK_3", "BlockDetailbutton", "click", {
    standby1 = tostring(data.ItemID),
    standby2 = tostring(num),
    standby3 = self.define.pageIndex
  })
  GetInst("HomeLandService"):ReqFarmShopBuyItem(shopType, subType, itemId, num, callback)
end

function HomelandShopBlockCtrl:BuyBlockItemBtn_OnClickEx()
  local itemIdx = this:GetParentFrame():GetClientID()
  local parentName = this:GetParentFrame():GetName()
  local data = self.model:GetByKey("curShowDetailData")
  local shopType = GetInst("HomeLandConfig").define.TraderTypeCfg.Block
  local subType = data.ItemType
  local itemId = data.ItemID
  local num = 1
  if parentName and not string.find(parentName, "Detail") and itemIdx and itemIdx + 1 ~= self.model:GetByKey("curSelectItemIdx") then
    self:SelectItemBtn_OnClicked(itemIdx)
    data = self.model:GetByKey("curShowDetailData")
    subType = data.ItemType
    itemId = data.ItemID
    num = 1
  end
  
  local function callback(ret, userdata)
    local itemDef = ItemDefCsv:get(itemId)
    if not itemDef then
      return
    end
    ShowGameTips(GetS(41579, num, itemDef.Name))
    self.view:UpdateOwnNum(itemId)
    GetInst("UIManager"):GetCtrl("HomelandShop"):UpdateManorCoin()
    GetInst("UIManager"):GetCtrl("HomelandShop"):SetRefreshFlag(true)
  end
  
  if GetClientInfo():getNetworkState() == 0 then
    ShowGameTips(GetS(9287))
    return
  end
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_BLOCK_3", "BlockPriceButton", "click", {
    standby1 = tostring(data.ItemID),
    standby2 = "1",
    standby3 = self.define.pageIndex
  })
  GetInst("HomeLandService"):ReqFarmShopBuyItem(shopType, subType, itemId, num, callback)
end

function HomelandShopBlockCtrl:FocusUnLockItemId(unLockItemId)
  local curShowData = self.model:getShowDataAfterSort()
  local itemIdx = -1
  if unLockItemId then
    for i = 1, #curShowData do
      if curShowData[i].ItemID == unLockItemId then
        itemIdx = i
        break
      end
    end
  end
  if itemIdx ~= -1 then
    local data = curShowData[itemIdx]
    local oldItemIdx = self.model:GetByKey("curSelectItemIdx")
    if data then
      self.model:SetByKey("curSelectItemIdx", itemIdx)
    end
    if itemIdx + 1 ~= oldItemIdx then
      self.view:UpdateSelectItem(itemIdx + 1, data)
    else
      self.view:UpdateItemSelectState(itemIdx + 1, true)
    end
    self.model:SetByKey("curShowDetailData", data)
    self.view:ListviewscrollTo(itemIdx)
  end
end

function HomelandShopBlockCtrl:UnlockBtn_OnClick()
  local data = self.model:GetByKey("curShowDetailData")
  if not data or not next(data) then
    return
  end
  local id = data.ItemID or 0
  local isMiniBean = false
  local itemUnlockData = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemUnlockDef", id, true)
  if not itemUnlockData then
    ShowGameTips(GetS(4028))
    return
  end
  itemUnlockData = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemUnlockDef", id)
  if not itemUnlockData then
    return
  end
  local costId = itemUnlockData.CostItemID or 0
  local costNum = itemUnlockData.CostNum or 0
  local costType = itemUnlockData.CostType or 0
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_BLOCK_3", "BlockUnlock", "click", {
    standby1 = tostring(costId),
    standby2 = tostring(costNum),
    standby3 = self.define.pageIndex
  })
  local costItemList = {}
  local ok = true
  local lessNum = 0
  if itemUnlockData.CostPlace == 1 then
    if costType ~= 0 then
      if costType == 5 then
        local hasNum = AccountManager:getAccountData():getAccountItemNum(costId)
        if costNum <= hasNum then
          ok = true
          table.insert(costItemList, {
            itemId = costId,
            sid = 0,
            num = costNum,
            costType = 5
          })
        else
          ok = false
          lessNum = costNum - hasNum
          if 0 < hasNum then
            table.insert(costItemList, {
              itemId = costId,
              sid = 0,
              num = hasNum,
              costType = 5
            })
          end
        end
      else
        table.insert(costItemList, {
          itemId = costId,
          sid = 0,
          num = costNum,
          costType = costType
        })
      end
    end
  elseif itemUnlockData.CostPlace == 0 and costType ~= 0 then
    if costType == 5 then
      ok, costItemList, lessNum = GetInst("HomeLandDataManager"):GetBackpackCostList(costId, costNum)
    else
      table.insert(costItemList, {
        itemId = costId,
        sid = 0,
        num = costNum,
        costType = costType
      })
    end
  end
  
  local function callback(ret, userdata)
    local t_GetItems = {
      {id = id}
    }
    SetGameRewardFrameInfo(GetS(4892), t_GetItems, "")
    if getglobal("MItemTipsFrame"):IsShown() then
      getglobal("MItemTipsFrame"):Hide()
    end
    GetMusicManager():PlaySound2D("sounds/ui/info/book_unlock.ogg", 1)
    self.view:UpdateViewAfterUnlockItem(id, self.model:GetByKey("curSelectItemIdx"))
    GetInst("UIManager"):GetCtrl("HomelandShop"):UpdateManorCoin()
    GetInst("UIManager"):GetCtrl("HomelandShop"):SetRefreshFlag(true)
  end
  
  if not ok then
    local lackNum = lessNum * itemUnlockData.ReplaceItemNum
    local needItemDef = ItemDefCsv:get(itemUnlockData.CostItemID)
    local replaceDef = ItemDefCsv:get(itemUnlockData.ReplaceItemID)
    if replaceDef ~= nil then
      local text = GetS(670, needItemDef.Name, lessNum, replaceDef.Name)
      StoreMsgBox(7, text, GetS(609), itemUnlockData.CostItemID, lackNum, costNum, itemUnlockData.ReplaceItemID)
      getglobal("StoreMsgboxFrame"):SetClientString("\230\150\176\229\174\182\229\155\173\233\129\147\229\133\183\228\184\141\232\182\179\232\167\163\233\148\129\230\150\185\229\157\151")
    end
  else
    GetInst("HomeLandService"):ReqBuildingBagUnlock(id, isMiniBean, itemUnlockData.CostPlace, costItemList, callback)
  end
end

function HomelandShopBlockCtrl:DoReplaceReqBuildingBagUnlock(unlockId)
  local id = unlockId
  if not id then
    local data = self.model:GetByKey("curShowDetailData")
    if not data or not next(data) then
      return
    end
    id = data.ItemID
  end
  local isMiniBean = true
  local itemUnlockData = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemUnlockDef", id, true)
  if not itemUnlockData then
    ShowGameTips(GetS(4028))
    return
  end
  itemUnlockData = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemUnlockDef", id)
  if not itemUnlockData then
    return
  end
  local costId = itemUnlockData.CostItemID or 0
  local costNum = itemUnlockData.CostNum or 0
  local costType = itemUnlockData.CostType or 0
  local costItemList = {}
  local ok = true
  local lessNum = 0
  if itemUnlockData.CostPlace == 1 then
    if costType ~= 0 then
      if costType == 5 then
        local hasNum = AccountManager:getAccountData():getAccountItemNum(costId)
        if costNum <= hasNum then
          ok = true
          table.insert(costItemList, {
            itemId = costId,
            sid = 0,
            num = costNum,
            costType = 5
          })
        else
          ok = false
          lessNum = costNum - hasNum
          if 0 < hasNum then
            table.insert(costItemList, {
              itemId = costId,
              sid = 0,
              num = hasNum,
              costType = 5
            })
          end
        end
      else
        table.insert(costItemList, {
          itemId = costId,
          sid = 0,
          num = costNum,
          costType = costType
        })
      end
    end
  elseif itemUnlockData.CostPlace == 0 and costType ~= 0 then
    if costType == 5 then
      ok, costItemList, lessNum = GetInst("HomeLandDataManager"):GetBackpackCostList(costId, costNum)
    else
      table.insert(costItemList, {
        itemId = costId,
        sid = 0,
        num = costNum,
        costType = costType
      })
    end
  end
  if not ok then
    local costTypeCfg = GetInst("HomeLandConfig").define.costTypeCfg
    local costTypeIdCfg = GetInst("HomeLandConfig").define.costTypeIdCfg
    local lackNum = lessNum * itemUnlockData.ReplaceItemNum
    if costType == costTypeCfg.MiniBean then
      getglobal("BeanConvertFrame"):Show()
      return
    elseif costType == costTypeCfg.Tool and itemUnlockData.ReplaceItemID == costTypeIdCfg.MiniBeanId then
      local state = CheckMiniBean(lackNum)
      if state == 0 then
        getglobal("BeanConvertFrame"):Show()
        return
      elseif 1 < state then
        return
      end
    end
    table.insert(costItemList, {
      itemId = itemUnlockData.ReplaceItemID,
      sid = 0,
      num = lackNum,
      costType = GetInst("HomeLandConfig"):GetCostTypeByCostId(itemUnlockData.ReplaceItemID)
    })
  end
  
  local function callback(ret, userdata)
    local t_GetItems = {
      {id = id}
    }
    SetGameRewardFrameInfo(GetS(4892), t_GetItems, "")
    if getglobal("MItemTipsFrame"):IsShown() then
      getglobal("MItemTipsFrame"):Hide()
    end
    GetMusicManager():PlaySound2D("sounds/ui/info/book_unlock.ogg", 1)
    self.view:UpdateViewAfterUnlockItem(id, self.model:GetByKey("curSelectItemIdx"))
    GetInst("UIManager"):GetCtrl("HomelandShop"):UpdateManorCoin()
    GetInst("UIManager"):GetCtrl("HomelandShop"):SetRefreshFlag(true)
  end
  
  GetInst("HomeLandService"):ReqBuildingBagUnlock(id, isMiniBean, itemUnlockData.CostPlace, costItemList, callback)
end

function HomelandShopBlockCtrl:SelectItemBtn_OnClicked(idx)
  local itemIdx = idx or this:GetClientID()
  local curShowData = self.model:getShowDataAfterSort()
  local data = curShowData[itemIdx + 1]
  local oldItemIdx = self.model:GetByKey("curSelectItemIdx")
  if data then
    self.model:SetByKey("curSelectItemIdx", itemIdx + 1)
  end
  local subType = self.model:GetByKey("curSelectSubType")
  self.view:UpdateItemSelectState(oldItemIdx, false)
  self.view:UpdateCellOnePrice(curShowData[oldItemIdx], oldItemIdx, 1)
  if itemIdx + 1 ~= oldItemIdx then
    self.view:UpdateSelectItem(itemIdx + 1, data)
  else
    self.view:UpdateItemSelectState(itemIdx + 1, true)
  end
  self.model:SetByKey("curShowDetailData", data)
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_BLOCK_3", "BlockPic", "click", {
    standby1 = tostring(data.ItemID),
    standby2 = self.define.pageIndex
  })
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_BLOCK_3", "BlockObtain", "view", {
    standby1 = tostring(data.ItemID),
    standby2 = self.define.pageIndex
  })
end

function HomelandShopBlockCtrl:OwnNumLayer_OnClick()
  local data = self.model:GetByKey("curShowDetailData")
  if not data then
    return
  end
  local itemDef = ItemDefCsv:get(data.ItemID)
  if itemDef then
    local ownNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(data.ItemID)
    ShowGameTipsWithoutFilter(GetS(41574, itemDef.Name, ownNum))
  end
end

function HomelandShopBlockCtrl:HomelandShopBlockBox_tableCellAtIndex(tableView, index)
  local showData = self.model:getShowDataAfterSort()
  local data = showData[index + 1]
  local itemIdx = self.model:GetByKey("curSelectItemIdx")
  return self.view:HomelandShopListview_UI(index, itemIdx, data)
end

function HomelandShopBlockCtrl:HomelandShopBlockBox_numberOfCellsInTableView(tableView)
  return #(self.model:getShowDataAfterSort() or {})
end

function HomelandShopBlockCtrl:HomelandShopBlockBox_tableCellSizeForIndex(tableView, index)
  local colidx = math.mod(index, self.define.BoxColumn)
  return colidx * 175, 20, 155, 201
end

function HomelandShopBlockCtrl:HomelandShopBlockBox_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

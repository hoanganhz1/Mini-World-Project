local HomelandShopBlueprintCtrl = Class("HomelandShopBlueprintCtrl", ClassList.UIBaseCtrl)

function HomelandShopBlueprintCtrl:Create(param)
  return ClassList.HomelandShopBlueprintCtrl.new(param)
end

function HomelandShopBlueprintCtrl:Init(param)
  self.define.BoxColumn = 4
end

function HomelandShopBlueprintCtrl:Start()
  local info = GetInst("HomeLandConfig"):GetSubTypeLabelInfo(GetInst("HomeLandConfig").define.interfaceIdCfg.HomeShop, 2)
  local subTypeIdList = {}
  for k, v in ipairs(info or {}) do
    table.insert(subTypeIdList, v.id)
  end
  self.model:SetByKey("subTypeIdList", subTypeIdList)
end

function HomelandShopBlueprintCtrl:Refresh()
  local data = self.model:GetCurShowData()
  self.view:UpdateListview(data)
  local curSelectItemIdx = self.model:GetByKey("curSelectItemIdx")
  self:SelectItemBtn_OnClicked(curSelectItemIdx - 1)
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_BLUEPRINT", "-", "view")
end

function HomelandShopBlueprintCtrl:Reset()
end

function HomelandShopBlueprintCtrl:Show()
end

function HomelandShopBlueprintCtrl:BuyItemBtn_OnClick()
  local itemIdx = this:GetParentFrame():GetClientID()
  self:SelectItemBtn_OnClicked(itemIdx)
  local data = self.model:GetByKey("curShowDetailData")
  local shopType = GetInst("HomeLandConfig").define.TraderTypeCfg.Blueprint
  local subType = data.ItemType
  local itemid = data.ItemID
  local num = 1
  
  local function callback(ret, userdata)
    local itemDef = ItemDefCsv:get(itemid)
    ShowGameTips(itemDef.Name .. "x1 " .. GetS(627))
    self.view:UpdateBtnStatus(itemIdx, itemid)
    GetInst("UIManager"):GetCtrl("HomelandShop"):UpdateManorCoin()
    GetInst("UIManager"):GetCtrl("HomelandShop"):SetRefreshFlag(true)
    standReportEvent("615", "MINI_MY_HOMELAND_SHOP_BLUEPRINT", "Price", "click", {
      standby1 = tostring(data.ItemID),
      standby2 = "0"
    })
  end
  
  if GetClientInfo():getNetworkState() == 0 then
    ShowGameTips(GetS(9287))
    return
  end
  resetLogIdAndSceneId()
  GetInst("HomeLandService"):ReqFarmShopBuyItem(shopType, subType, itemid, num, callback)
end

function HomelandShopBlueprintCtrl:SelectItemBtn_OnClicked(idx)
  local itemIdx = idx or this:GetClientID()
  local curShowData = self.model:GetCurShowData()
  local data = curShowData[itemIdx + 1]
  local oldItemIdx = self.model:GetByKey("curSelectItemIdx")
  if data then
    self.model:SetByKey("curSelectItemIdx", itemIdx + 1)
  end
  self.view:UpdateItemSelectState(oldItemIdx, false)
  self.view:UpdateSelectItem(itemIdx + 1, data)
  self.model:SetByKey("curShowDetailData", data)
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_BLUEPRINT", "BluePrint", "click", {
    standby1 = tostring(data.ItemID)
  })
end

function HomelandShopBlueprintCtrl:HomelandShopBlueprintBox_tableCellAtIndex(tableView, index)
  local showData = self.model:GetCurShowData() or {}
  local data = showData[index + 1]
  local itemIdx = self.model:GetByKey("curSelectItemIdx")
  return self.view:HomelandShopListview_UI(index, itemIdx, data)
end

function HomelandShopBlueprintCtrl:HomelandShopBlueprintBox_numberOfCellsInTableView(tableView)
  return #(self.model:GetCurShowData() or {})
end

function HomelandShopBlueprintCtrl:HomelandShopBlueprintBox_tableCellSizeForIndex(tableView, index)
  local colidx = math.mod(index, self.define.BoxColumn)
  return colidx * 175, 20, 155, 236
end

function HomelandShopBlueprintCtrl:HomelandShopBlueprintBox_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

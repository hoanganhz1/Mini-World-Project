local HomelandShopSeriesFurnitureCtrl = Class("HomelandShopSeriesFurnitureCtrl", ClassList.UIBaseCtrl)

function HomelandShopSeriesFurnitureCtrl:Create(param)
  return ClassList.HomelandShopSeriesFurnitureCtrl.new(param)
end

function HomelandShopSeriesFurnitureCtrl:Init(param)
  self.define.BoxColumn = 1
  self.define.BuyBtnNum = 3
  self.define.drawDeltaTime = 2
  self.lastDrawTime = 0
end

function HomelandShopSeriesFurnitureCtrl:Reset()
end

function HomelandShopSeriesFurnitureCtrl:Refresh()
  self.model:Reset()
  local data = self.model:GetCurShowData()
  self.view:UpdateListview(data)
  for k, v in ipairs(data) do
    standReportEvent("615", "MINI_MY_HOMELAND_SHOP_FURDRAW", "RightTab", "view", {
      standby1 = tostring(v.SeriesID),
      standby2 = tostring(v.Tag)
    })
  end
  local curSelectItemIdx = self.model:GetByKey("curSelectItemIdx")
  self:SelectItemBtn_OnClicked(curSelectItemIdx - 1)
end

function HomelandShopSeriesFurnitureCtrl:Show()
end

function HomelandShopSeriesFurnitureCtrl:Hide()
  self.view:HideDetailInfo()
  self.view:HideDetailCheckAll()
end

function HomelandShopSeriesFurnitureCtrl:BuyBtn_OnClick(curClickIdx)
  local seatid = curClickIdx or this:GetClientID()
  local data = self.model:GetByKey("curShowDetailData")
  local seriesid = data.SeriesID
  self.curClickIdx = seatid
  local buyNum = data["Seat" .. seatid .. "_BuyNum"]
  local costId = data["Seat" .. seatid .. "_ItemID"]
  local costNum = data["Seat" .. seatid .. "_CostNum"]
  local costType = data["Seat" .. seatid .. "_CostType"]
  local costItemList = {}
  if costType ~= 5 then
    if GetInst("HomeLandDataManager") and not GetInst("HomeLandDataManager"):CheckCostEnought(costType, costNum, 4) then
      return
    end
    costId = GetInst("HomeLandConfig"):GetCostTypeIdByCostType(costType)
    table.insert(costItemList, {
      itemId = costId,
      sid = 0,
      num = costNum,
      costType = costType
    })
  else
    local ok, costList = GetInst("HomeLandDataManager"):GetBackpackCostList(costId, costNum)
    if not ok then
      ShowGameTips(GetS(609))
      return
    end
    for k, v in pairs(costList or {}) do
      table.insert(costItemList, {
        itemId = costId,
        sid = v.sid,
        num = v.num,
        costType = costType
      })
    end
  end
  
  local function callback(ret, userdata)
    if ret.ret == 0 then
      ret.data.viewData = {
        name = "MINI_MY_HOMELAND_SHOP_FURDRAW",
        id = data.SeriesID,
        tag = data.Tag
      }
      GetInst("UIManager"):Open("HomelandShopOpenBox", ret.data)
      GetInst("UIManager"):GetCtrl("HomelandShopOpenBox"):UpdateTips(ret.data.times, data.AddUpNum, false)
    end
    self.model:SetTimesBySeriesID(userdata.seriesid, ret.data.times)
    local data = self.model:GetByKey("curShowDetailData")
    self.view:UpdateTips(ret.data.times, data.AddUpNum)
    GetInst("UIManager"):GetCtrl("HomelandShop"):UpdateManorCoin()
    GetInst("UIManager"):GetCtrl("HomelandShop"):SetRefreshFlag(true)
  end
  
  if GetClientInfo():getNetworkState() == 0 then
    ShowGameTips(GetS(146))
    return
  end
  if self.lastDrawTime + self.define.drawDeltaTime > os.time() then
    ShowGameTips(GetS(41500))
    return
  end
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_FURDRAW", "Buy", "click", {
    standby1 = tostring(data.SeriesID),
    standby2 = tostring(data.Tag)
  })
  self.lastDrawTime = os.time()
  GetInst("HomeLandService"):ReqTryDraw(seriesid, seatid, costItemList, buyNum, callback)
end

function HomelandShopSeriesFurnitureCtrl:SelectItemBtn_OnClicked(idx)
  local itemIdx = idx or this:GetClientID()
  local curShowData = self.model:GetCurShowData()
  local data = curShowData[itemIdx + 1]
  self.model:SetByKey("curShowDetailData", data)
  self.model:SetByKey("hadSetDetail", false)
  self.model:SetByKey("hadSetCheckAllDetail", false)
  self.view:HideDetailInfo()
  self.view:HideDetailCheckAll()
  self.view:UpdateItemSelectState(itemIdx + 1, true)
  local oldItemIdx = self.model:GetByKey("curSelectItemIdx")
  if oldItemIdx and itemIdx + 1 ~= oldItemIdx then
    self.view:UpdateItemSelectState(oldItemIdx, false)
  end
  self.model:SetByKey("curSelectItemIdx", itemIdx + 1)
  local times = self.model:GetTimesBySeriesID(data.SeriesID)
  self.view:UpdateSelectItem(itemIdx + 1, data, times)
  if not times then
    local function callback(ret, userdata)
      local times = ret.data[userdata.seriesid].times or 0
      
      self.model:SetTimesBySeriesID(userdata.seriesid, times)
      self.view:UpdateTips(times, data.AddUpNum)
    end
    
    GetInst("HomeLandService"):ReqDrawInfo(data.SeriesID, callback)
  end
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_FURDRAW", "-", "view", {
    standby1 = tostring(data.SeriesID),
    standby2 = tostring(data.Tag)
  })
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_FURDRAW", "RightTab", "click", {
    standby1 = tostring(data.SeriesID),
    standby2 = tostring(data.Tag)
  })
end

function HomelandShopSeriesFurnitureCtrl:HelpBtn_OnClicked()
  if not self.model:GetByKey("hadSetDetail") then
    self.model:SetByKey("hadSetDetail", true)
    local data = self.model:GetByKey("curShowDetailData")
    self.view:UpdateDescDetail(data)
  end
  self.view:ShowDetailInfo()
end

function HomelandShopSeriesFurnitureCtrl:CheckAllBtn_OnClick()
  if not self.model:GetByKey("hadSetCheckAllDetail") then
    self.model:SetByKey("hadSetCheckAllDetail", true)
    local data = self.model:GetByKey("curShowDetailData")
    local checkAllData = self.model:GetCheckAllInfoBySeriesID(data.SeriesID)
    if not checkAllData then
      checkAllData = {}
      checkAllData.title = GetS(1222)
      local packIdList = {}
      for i = 1, 3 do
        table.insert(packIdList, data["Grade" .. i .. "_PackID"])
      end
      local rewardList = {}
      for k, v in pairs(packIdList) do
        if v ~= 0 then
          local cnt = DefMgr:getHomePackDef(v)
          for i = 1, cnt do
            local awardPackDef = DefMgr:getHomePackAwardDefByIndex(v, i)
            if awardPackDef then
              for j = 1, 20 do
                if 0 < awardPackDef.Item_ID[j - 1] then
                  local itemId = awardPackDef.Item_ID[j - 1]
                  rewardList[itemId] = true
                end
              end
            end
          end
        end
      end
      local content = ""
      local itemDef
      for k, v in pairs(rewardList) do
        itemDef = ItemDefCsv:get(k)
        if itemDef then
          if content == "" then
            content = itemDef.Name
          else
            content = content .. "," .. itemDef.Name
          end
        end
      end
      checkAllData.content = content
      self.model:SetCheckAllInfoBySeriesID(data.SeriesID, checkAllData)
    end
    self.view:UpdateCheckAllInfo(checkAllData.title, checkAllData.content)
  end
  self.view:ShowCheckAllInfo()
end

function HomelandShopSeriesFurnitureCtrl:HomelandShopSeriesFurnitureBox_tableCellAtIndex(tableView, index)
  local showData = self.model:GetCurShowData() or {}
  local data = showData[index + 1]
  local itemIdx = self.model:GetByKey("curSelectItemIdx")
  return self.view:HomelandShopListview_UI(index, itemIdx, data)
end

function HomelandShopSeriesFurnitureCtrl:HomelandShopSeriesFurnitureBox_numberOfCellsInTableView(tableView)
  return #(self.model:GetCurShowData() or {})
end

function HomelandShopSeriesFurnitureCtrl:HomelandShopSeriesFurnitureBox_tableCellSizeForIndex(tableView, index)
  local colidx = math.mod(index, self.define.BoxColumn)
  return 0 + colidx * 252, 10, 252, 137
end

function HomelandShopSeriesFurnitureCtrl:HomelandShopSeriesFurnitureBox_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

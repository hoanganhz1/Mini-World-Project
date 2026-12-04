local HomelandShopPetCtrl = Class("HomelandShopPetCtrl", ClassList.UIBaseCtrl)

function HomelandShopPetCtrl:Create(param)
  return ClassList.HomelandShopPetCtrl.new(param)
end

function HomelandShopPetCtrl:Init(param)
  self.define.BoxColumn = 1
  self.define.BuyBtnNum = 3
  self.define.drawDeltaTime = 2
  self.lastDrawTime = 0
end

function HomelandShopPetCtrl:UpdateCell()
  for index, cell in pairs(self.view.cells) do
    local showData = self.model:GetCurShowData() or {}
    local data = showData[index]
    local itemIdx = cell:GetClientID()
    local times = self.model:GetTimesBySeriesID(data.SeriesID)
    self.view:UpdateListviewPartCellInfo(index, data, _, cell, times)
  end
end

function HomelandShopPetCtrl:Refresh()
  getglobal("HomelandShopPet"):setUpdateTime(0.03333333333333333)
  self.model:Reset()
  local data = self.model:GetCurShowData()
  self.view:UpdateListview(data)
  for k, v in ipairs(data) do
    standReportEvent("615", "MINI_MY_HOMELAND_SHOP_PETSDRAW", "RightTab", "view", {
      standby1 = tostring(v.SeriesID),
      standby2 = tostring(v.Tag)
    })
  end
  for index, cell in pairs(self.view.cells) do
    local showData = self.model:GetCurShowData() or {}
    local data = showData[index]
    local itemIdx = cell:GetClientID()
    local times = self.model:GetTimesBySeriesID(data.SeriesID)
    if not times then
      local function callback(ret, userdata)
        local times = ret.data[userdata.seriesid].times or 0
        
        self.model:SetTimesBySeriesID(userdata.seriesid, times)
        self.view:UpdateListviewPartCellInfo(index, data, _, cell, times)
      end
      
      GetInst("HomeLandService"):ReqDrawInfo(data.SeriesID, callback)
    end
  end
  local curSelectItemIdx = self.model:GetByKey("curSelectItemIdx")
  self:SelectItemBtn_OnClicked(curSelectItemIdx - 1)
end

function HomelandShopPetCtrl:Reset()
  getglobal("HomelandShopPet"):setUpdateTime(0.3333333333333333)
end

function HomelandShopPetCtrl:Show()
end

function HomelandShopPetCtrl:Hide()
  self.view:HideDetailInfo()
  self.view:HideDetailCheckAll()
end

function HomelandShopPetCtrl:BuyBtn_OnClick(curClickIdx)
  local seatid = curClickIdx or this:GetClientID()
  local data = self.model:GetByKey("curShowDetailData")
  local seriesid = data.SeriesID
  self.curClickIdx = seatid
  local buyNum = data["Seat" .. seatid .. "_BuyNum"]
  local costId = data["Seat" .. seatid .. "_ItemID"]
  local costNum = data["Seat" .. seatid .. "_CostNum"]
  local costType = data["Seat" .. seatid .. "_CostType"]
  if not costNum then
    print("HomelandShopPetCtrl:BuyBtn_OnClick costNum is nil")
    return
  end
  local costItemList = {}
  if costType ~= 5 then
    if GetInst("HomeLandDataManager") and not GetInst("HomeLandDataManager"):CheckCostEnought(costType, costNum, 5) then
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
    ret.data.viewData = {
      name = "MINI_MY_HOMELAND_SHOP_PETSDRAW",
      id = data.SeriesID,
      tag = data.Tag
    }
    GetInst("UIManager"):Open("HomelandShopOpenBox", ret.data)
    GetInst("UIManager"):GetCtrl("HomelandShopOpenBox"):UpdateTips(ret.data.times, data.AddUpNum, true)
    self.model:SetTimesBySeriesID(userdata.seriesid, ret.data.times)
    local data = self.model:GetByKey("curShowDetailData")
    self:UpdateCell()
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
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_PETSDRAW", "Buy", "click", {
    standby1 = tostring(data.SeriesID),
    standby2 = tostring(data.Tag)
  })
  self.lastDrawTime = os.time()
  GetInst("HomeLandService"):ReqTryDraw(seriesid, seatid, costItemList, buyNum, callback)
end

local function clamp(v, minValue, maxValue)
  return math.max(minValue, math.min(v, maxValue))
end

function HomelandShopPetCtrl:SelectItemBtn_OnClicked(idx)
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
  self.model:SetByKey("curSelectItemIdx", itemIdx)
  local times = self.model:GetTimesBySeriesID(data.SeriesID)
  self.view:UpdateSelectItem(itemIdx + 1, data, times)
  local slidePlane = getglobal("HomelandShopPetContentListPlane")
  local offset = slidePlane:GetAnchorOffsetX()
  local idx = self.model:GetByKey("curSelectItemIdx")
  local centerOffset = 191 - idx * 383
  self.scrollPlane = true
  self.centterOffSet = centerOffset
  self.motion = (centerOffset - offset) / 5
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_PETSDRAW", "-", "view", {
    standby1 = tostring(data.SeriesID),
    standby2 = tostring(data.Tag)
  })
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_PETSDRAW", "RightTab", "click", {
    standby1 = tostring(data.SeriesID),
    standby2 = tostring(data.Tag)
  })
end

function HomelandShopPetCtrl:HelpBtn_OnClicked()
  if not self.model:GetByKey("hadSetDetail") then
    self.model:SetByKey("hadSetDetail", true)
    local data = self.model:GetByKey("curShowDetailData")
    self.view:UpdateDescDetail(data)
  end
  self.view:ShowDetailInfo()
  self.view.detailInfo:SetPoint("center", this:GetName(), "center", 183, -154)
end

function HomelandShopPetCtrl:OnUpdate()
  if self.scrollPlane then
    local slidePlane = getglobal("HomelandShopPetContentListPlane")
    local offset = slidePlane:GetAnchorOffsetX()
    offset = offset + self.motion
    if math.abs(offset - self.centterOffSet) < 10 then
      self.scrollPlane = false
    end
    getglobal("HomelandShopPetContentListPlane"):SetAnchorOffset(offset, 0)
    getglobal("HomelandShopPetContentList"):setCurOffsetX(offset)
    self:ListViewOnMove()
  end
end

function HomelandShopPetCtrl:CheckAllBtn_OnClick()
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

function HomelandShopPetCtrl:ScaleIconFrame(frame, scale)
  local icon = getglobal(frame:GetName() .. "Icon")
  icon:SetWidth(710 * scale)
  icon:SetHeight(398 * scale)
  local title = getglobal(frame:GetName() .. "Title")
  title:SetWidth(250 * scale)
  title:SetHeight(40 * scale)
  local desc = getglobal(frame:GetName() .. "Desc")
  desc:SetWidth(263 * scale)
  desc:SetHeight(50 * scale)
  local tips = getglobal(frame:GetName() .. "Tips")
  tips:SetWidth(500 * scale)
  tips:SetHeight(24 * scale)
  local tag = getglobal(frame:GetName() .. "Tag")
  tag:SetWidth(114 * scale)
  tag:SetHeight(40 * scale)
  local tagName = getglobal(frame:GetName() .. "TagName")
  tagName:SetWidth(100 * scale)
  tagName:SetHeight(36 * scale)
  local helpBtn = getglobal(frame:GetName() .. "HelpBtn")
  helpBtn:SetWidth(28 * scale)
  helpBtn:SetHeight(28 * scale)
end

function HomelandShopPetCtrl:ListViewOnMove()
  local slidePlane = getglobal("HomelandShopPetContentListPlane")
  for key, value in pairs(self.view.cells) do
    local frame = value
    local pos = frame:GetAnchorOffsetX() + slidePlane:GetAnchorOffsetX()
    local diff = math.abs(math.floor(pos / 361))
    local icon = getglobal(frame:GetName() .. "Icon")
    if 18 <= pos and pos < 379 then
      frame:SetFrameLevel(1201)
      local scale = 1
      if pos < 196 then
        scale = pos * 0.001 + 0.982
      elseif 198 < pos then
        scale = pos * -0.001 + 1.379
      else
        scale = 1.26
      end
      self:ScaleIconFrame(frame, scale)
      local itemIdx = value:GetClientID()
      local curShowData = self.model:GetCurShowData()
      local data = curShowData[itemIdx + 1]
      self.view:UpdateBuyBtn(data)
      getglobal(frame:GetName() .. "MaskBg"):Hide()
    else
      frame:SetFrameLevel(1200 - diff)
      self:ScaleIconFrame(frame, 1)
      getglobal(frame:GetName() .. "MaskBg"):Show()
    end
  end
end

function HomelandShopPetCtrl:HomelandShopPetList_tableCellAtIndex(tableView, index)
  local showData = self.model:GetCurShowData() or {}
  local data = showData[index + 1]
  local itemIdx = tableView:GetClientID()
  local times = self.model:GetTimesBySeriesID(data.SeriesID)
  return self.view:HomelandShopPetListview_UI(index, itemIdx, data, times)
end

function HomelandShopPetCtrl:HomelandShopPetList_numberOfCellsInTableView()
  return #(self.model:GetCurShowData() or {})
end

function HomelandShopPetCtrl:HomelandShopPetList_tableCellSizeForIndex(tableView, index)
  return 25 + index * 361, 50, 361, 0
end

function HomelandShopPetCtrl:HomelandShopPetList_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

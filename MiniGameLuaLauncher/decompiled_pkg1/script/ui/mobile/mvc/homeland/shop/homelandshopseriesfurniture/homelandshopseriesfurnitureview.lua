local HomelandShopSeriesFurnitureView = Class("HomelandShopSeriesFurnitureView", ClassList.UIBaseView)

function HomelandShopSeriesFurnitureView:Create(param)
  return ClassList.HomelandShopSeriesFurnitureView.new(param)
end

function HomelandShopSeriesFurnitureView:Init()
  self.content = getglobal("HomelandShopSeriesFurnitureContent")
  self.contentName = getglobal("HomelandShopSeriesFurnitureContentName")
  self.contentTime = getglobal("HomelandShopSeriesFurnitureContentTime")
  self.contentIcon = getglobal("HomelandShopSeriesFurnitureContentIcon")
  self.contentInfo = getglobal("HomelandShopSeriesFurnitureContentBottomInfo")
  self.tips = getglobal("HomelandShopSeriesFurnitureContentTips")
  self.checkAll = getglobal("HomelandShopSeriesFurnitureContentCheckAll")
  for i = 1, self.define.BuyBtnNum do
    self["buyBtn" .. i] = getglobal("HomelandShopSeriesFurnitureContentBuyBtn" .. i)
    self["buyBtn" .. i .. "Name"] = getglobal("HomelandShopSeriesFurnitureContentBuyBtn" .. i .. "Name")
    self["buyBtn" .. i .. "PriceIcon"] = getglobal("HomelandShopSeriesFurnitureContentBuyBtn" .. i .. "PriceIcon")
    self["buyBtn" .. i .. "PriceNum"] = getglobal("HomelandShopSeriesFurnitureContentBuyBtn" .. i .. "PriceNum")
    self["buyBtn" .. i .. "DiscountBkg"] = getglobal("HomelandShopSeriesFurnitureContentBuyBtn" .. i .. "DiscountBkg")
    self["buyBtn" .. i .. "DiscountNum"] = getglobal("HomelandShopSeriesFurnitureContentBuyBtn" .. i .. "DiscountNum")
  end
  self.detailInfo = getglobal("HomelandShopSeriesFurnitureContentDetailInfo")
  self.detailInfoLine = getglobal("HomelandShopSeriesFurnitureContentDetailInfoLine")
  self.detailInfoTitle2 = getglobal("HomelandShopSeriesFurnitureContentDetailInfoTitle2")
  for i = 1, 5 do
    self["detailInfoTips" .. i] = getglobal("HomelandShopSeriesFurnitureContentDetailInfoTips" .. i)
  end
  self.detailCheckAll = getglobal("HomelandShopSeriesFurnitureContentCheckAllTips")
  self.detailCheckAllTitle = getglobal("HomelandShopSeriesFurnitureContentCheckAllTipsTitle")
  self.detailCheckAllContent = getglobal("HomelandShopSeriesFurnitureContentCheckAllTipsText")
  self.detailCheckAllBkg = getglobal("HomelandShopSeriesFurnitureContentCheckAllTipsBkg")
  self.detailCheckAlllBkg2 = getglobal("HomelandShopSeriesFurnitureContentCheckAllTipsBkg2")
  self.listview = getglobal("HomelandShopSeriesFurnitureBox")
end

function HomelandShopSeriesFurnitureView:UpdateListview(data)
  if not data then
    self.content:Hide()
  end
  local row = math.ceil(#(data or {}) / self.define.BoxColumn)
  local listWidth = self.listview:GetRealWidth2()
  local listHeight = self.listview:GetRealHeight2()
  self.listview:initData(listWidth, listHeight, row, self.define.BoxColumn, false)
end

function HomelandShopSeriesFurnitureView:HomelandShopListview_UI(index, itemIdx, data)
  local index = index + 1
  local templateName = "HomelandShopSeriesFurnitureItemTemplate"
  local cell, uiIndex = self.listview:dequeueCell(0)
  if cell == nil then
    local tableViewName = self.listview:GetName()
    local itemName = tableViewName .. "Btn" .. uiIndex
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, tableViewName)
  end
  cell:Show()
  self:UpdateListviewPartCellInfo(index, data, itemIdx, cell)
  return cell
end

function HomelandShopSeriesFurnitureView:UpdateListviewPartCellInfo(index, data, itemIdx, cell)
  if not data then
    cell:Hide()
    return
  end
  local icon = self:GetChild("Icon", cell)
  local check = self:GetChild("Check", cell)
  local tagImg = self:GetChild("Tag", cell)
  local tagName = self:GetChild("TagName", cell)
  if index == itemIdx then
    check:Show()
  else
    check:Hide()
  end
  icon:SetTexture(getHomeLandRelTexturePath(data.Cover))
  local homeLandConfigInst = GetInst("HomeLandConfig")
  local tName = homeLandConfigInst:GetTagNameByTag(data.Tag)
  tagImg:Hide()
  if tName == "" then
    tagName:Hide()
  else
    tagName:Show()
    tagName:SetText(tName)
    tagImg:Show()
    if data.Tag == homeLandConfigInst.define.SellTagCfg.Limit then
      tagImg:SetTexUV("label_shop_time")
    elseif data.Tag == homeLandConfigInst.define.SellTagCfg.Discount then
      tagImg:SetTexUV("label_shop_sale")
    elseif data.Tag == homeLandConfigInst.define.SellTagCfg.Hot then
      tagImg:SetTexUV("label_shop_hot")
    elseif data.Tag == homeLandConfigInst.define.SellTagCfg.Activity then
      tagImg:SetTexUV("label_shop_green")
    end
  end
end

function HomelandShopSeriesFurnitureView:UpdateSelectItem(itemIdx, data, times)
  self:UpdateItemSelectState(itemIdx, true)
  self:UpdateDetail(data, times)
end

function HomelandShopSeriesFurnitureView:UpdateItemSelectState(itemIdx, show)
  local cell = self.listview:cellAtIndex(itemIdx - 1)
  if cell then
    local check = self:GetChild("Check", cell)
    if show then
      check:Show()
    else
      check:Hide()
    end
  end
end

function HomelandShopSeriesFurnitureView:UpdateTimeStr(data)
  if data.BeginTime == 0 or data.EndTime == 0 then
    self.contentTime:Hide()
    return
  end
  self.contentTime:Show()
  local curTime = os.time()
  local beginStr = os.date("%Y.%m.%d", data.BeginTime)
  local endStr = os.date("%Y.%m.%d", data.EndTime)
  local timeStr = GetS(41061) .. beginStr .. "-" .. endStr
  if curTime < data.BeginTime then
    timeStr = timeStr .. GetS(41062)
  elseif curTime >= data.BeginTime and curTime <= data.EndTime then
    local delta = data.EndTime - curTime
    if 86400 <= delta then
      local d = math.modf(delta / 86400)
      timeStr = timeStr .. GetS(41063, d)
    elseif 3600 <= delta then
      local h = math.modf(delta / 3600)
      timeStr = timeStr .. GetS(41064, h)
    elseif 60 <= delta then
      local m = math.modf(delta / 60)
      timeStr = timeStr .. GetS(41065, m)
    else
      timeStr = timeStr .. GetS(41066, delta)
    end
  else
    timeStr = timeStr .. GetS(41067)
  end
  self.contentTime:SetText(timeStr)
end

function HomelandShopSeriesFurnitureView:UpdateDetail(data, times)
  if not data then
    self.content:Hide()
    return
  end
  self.content:Show()
  self.contentIcon:SetTexture(getHomeLandRelTexturePath(data.Cover))
  self.contentName:SetText(GetS(data.SeriesName))
  self.contentInfo:SetText(GetS(data.SeriesDesc))
  if times then
    self:UpdateTips(times, data.AddUpNum or 0)
  end
  self.checkAll:SetText("#L#c3D4546" .. GetS(41069) .. "#n")
  self:UpdateTimeStr(data)
  self:UpdateBuyBtn(data)
end

function HomelandShopSeriesFurnitureView:UpdateTips(times, addUpNum)
  local preNum = addUpNum - 1
  local txt = ""
  local quality = GetInst("HomeLandConfig").define.QualityCfg.Rare
  local c = GetInst("HomeLandConfig"):GetQualityColor(quality)
  if addUpNum == preNum then
    txt = GetS(41578, c .. GetS(41006))
  else
    txt = GetS(41068, "#c0aaa1a" .. addUpNum .. "#n", "#cef2d2d" .. times .. "#n", addUpNum)
  end
  self.tips:SetText(txt, 61, 69, 70)
end

function HomelandShopSeriesFurnitureView:UpdateBuyBtn(data)
  local btnData = {}
  for i = 1, 3 do
    if data["Seat" .. i .. "_BuyNum"] ~= 0 then
      local tmp = {}
      tmp.BuyNum = data["Seat" .. i .. "_BuyNum"]
      tmp.CostType = data["Seat" .. i .. "_CostType"]
      tmp.ItemID = data["Seat" .. i .. "_ItemID"]
      tmp.CostNum = data["Seat" .. i .. "_CostNum"]
      tmp.Discount = data["Seat" .. i .. "_Discount"]
      table.insert(btnData, tmp)
    end
  end
  for i = 1, self.define.BuyBtnNum do
    if btnData[i] then
      self["buyBtn" .. i]:Show()
      self["buyBtn" .. i .. "Name"]:SetText(GetS(41070, btnData[i].BuyNum))
      homelandFrameCostIconDeal(self["buyBtn" .. i .. "PriceIcon"], btnData[i].CostType, btnData[i].ItemID)
      self["buyBtn" .. i .. "PriceNum"]:SetText(btnData[i].CostNum)
      local textw = self["buyBtn" .. i .. "PriceNum"]:GetTextExtentWidth(self["buyBtn" .. i .. "PriceNum"]:GetText())
      self["buyBtn" .. i .. "PriceIcon"]:SetPoint("bottom", self["buyBtn" .. i]:GetName(), "bottom", -textw / 2 - 1, -16)
      self["buyBtn" .. i .. "PriceNum"]:SetPoint("left", self["buyBtn" .. i .. "PriceIcon"]:GetName(), "right", 2, 0)
      if btnData[i].Discount == 0 then
        self["buyBtn" .. i .. "DiscountBkg"]:Hide()
        self["buyBtn" .. i .. "DiscountNum"]:Hide()
      else
        self["buyBtn" .. i .. "DiscountBkg"]:Show()
        self["buyBtn" .. i .. "DiscountNum"]:Show()
        self["buyBtn" .. i .. "DiscountNum"]:SetText(GetS(41071, math.modf(btnData[i].Discount / 10)))
      end
      if data.EndTime == 0 or os.time() < data.EndTime then
        self["buyBtn" .. i]:Enable()
        self["buyBtn" .. i]:SetGray(false)
      else
        self["buyBtn" .. i]:SetGray(true)
        self["buyBtn" .. i]:Disable()
      end
    else
      self["buyBtn" .. i]:Hide()
    end
  end
  if #btnData == 1 then
    self.buyBtn1:SetPoint("bottomleft", "HomelandShopSeriesFurnitureContent", "bottomleft", 283, -24)
  elseif #btnData == 2 then
    self.buyBtn1:SetPoint("bottomleft", "HomelandShopSeriesFurnitureContent", "bottomleft", 103, -24)
    self.buyBtn2:SetPoint("bottomleft", "HomelandShopSeriesFurnitureContent", "bottomleft", 463, -24)
  elseif #btnData == 3 then
    self.buyBtn1:SetPoint("bottomleft", "HomelandShopSeriesFurnitureContent", "bottomleft", 15, -24)
    self.buyBtn2:SetPoint("bottomleft", "HomelandShopSeriesFurnitureContent", "bottomleft", 283, -24)
    self.buyBtn3:SetPoint("bottomleft", "HomelandShopSeriesFurnitureContent", "bottomleft", 551, -24)
  end
end

function HomelandShopSeriesFurnitureView:ShowDetailInfo()
  if self.detailInfo:IsShown() then
    self.detailInfo:Hide()
  else
    self.detailInfo:Show()
  end
end

function HomelandShopSeriesFurnitureView:UpdateDescDetail(data)
  self.detailInfoTips1:SetText(GetS(41139))
  self.detailInfoTips2:SetText(GetS(39996))
  self.detailInfoTips3:SetText(GetS(39997))
  self.detailInfoTips4:SetText(GetS(39998))
  self.detailInfoTips5:SetText(GetS(39999))
  self.detailInfoTitle2:SetText(GetS(41482) .. ":")
end

function HomelandShopSeriesFurnitureView:HideDetailInfo()
  self.detailInfo:Hide()
end

function HomelandShopSeriesFurnitureView:ShowCheckAllInfo()
  if self.detailCheckAll:IsShown() then
    self.detailCheckAll:Hide()
  else
    self.detailCheckAll:Show()
  end
end

function HomelandShopSeriesFurnitureView:HideDetailCheckAll()
  self.detailCheckAll:Hide()
end

function HomelandShopSeriesFurnitureView:UpdateCheckAllInfo(title, content)
  self.detailCheckAllTitle:SetText(title)
  self.detailCheckAllContent:SetText(content, 224, 220, 202)
  local height = self.detailCheckAllContent:GetTotalHeight() / UIFrameMgr:GetScreenScaleY()
  self.detailCheckAllBkg:SetHeight(height + 64)
  self.detailCheckAlllBkg2:SetHeight(height + 12)
end

function HomelandShopSeriesFurnitureBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandShopSeriesFurniture"):HomelandShopSeriesFurnitureBox_tableCellAtIndex(tableView, index)
end

function HomelandShopSeriesFurnitureBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("HomelandShopSeriesFurniture"):HomelandShopSeriesFurnitureBox_numberOfCellsInTableView(tableView)
end

function HomelandShopSeriesFurnitureBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandShopSeriesFurniture"):HomelandShopSeriesFurnitureBox_tableCellSizeForIndex(tableView, index)
end

function HomelandShopSeriesFurnitureBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("HomelandShopSeriesFurniture"):HomelandShopSeriesFurnitureBox_tableCellWillRecycle(tableView, cell)
end

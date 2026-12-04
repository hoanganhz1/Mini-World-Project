local HomelandShopDunHuangView = Class("HomelandShopDunHuangView", ClassList.UIBaseView)

function HomelandShopDunHuangView:Create(param)
  return ClassList.HomelandShopDunHuangView.new(param)
end

function HomelandShopDunHuangView:Init()
  self.content = getglobal("HomelandShopDunHuangContent")
  self.contentName = getglobal("HomelandShopDunHuangContentName")
  self.contentTime = getglobal("HomelandShopDunHuangContentTime")
  self.contentIcon = getglobal("HomelandShopDunHuangContentIcon")
  self.contentInfo = getglobal("HomelandShopDunHuangContentBottomInfo")
  self.tips = getglobal("HomelandShopDunHuangContentTips")
  self.checkAll = getglobal("HomelandShopDunHuangContentCheckAll")
  for i = 1, self.define.BuyBtnNum do
    self["buyBtn" .. i] = getglobal("HomelandShopDunHuangContentBuyBtn" .. i)
    self["buyBtn" .. i .. "Name"] = getglobal("HomelandShopDunHuangContentBuyBtn" .. i .. "Name")
    self["buyBtn" .. i .. "PriceIcon"] = getglobal("HomelandShopDunHuangContentBuyBtn" .. i .. "PriceIcon")
    self["buyBtn" .. i .. "PriceNum"] = getglobal("HomelandShopDunHuangContentBuyBtn" .. i .. "PriceNum")
    self["buyBtn" .. i .. "DiscountBkg"] = getglobal("HomelandShopDunHuangContentBuyBtn" .. i .. "DiscountBkg")
    self["buyBtn" .. i .. "DiscountNum"] = getglobal("HomelandShopDunHuangContentBuyBtn" .. i .. "DiscountNum")
  end
  self.detailInfo = getglobal("HomelandShopDunHuangContentDetailInfo")
  self.detailInfoLine = getglobal("HomelandShopDunHuangContentDetailInfoLine")
  self.detailInfoTitle2 = getglobal("HomelandShopDunHuangContentDetailInfoTitle2")
  for i = 1, 5 do
    self["detailInfoTips" .. i] = getglobal("HomelandShopDunHuangContentDetailInfoTips" .. i)
  end
  self.detailCheckAll = getglobal("HomelandShopDunHuangContentCheckAllTips")
  self.detailCheckAllTitle = getglobal("HomelandShopDunHuangContentCheckAllTipsTitle")
  self.detailCheckAllContent = getglobal("HomelandShopDunHuangContentCheckAllTipsText")
  self.detailCheckAllBkg = getglobal("HomelandShopDunHuangContentCheckAllTipsBkg")
  self.detailCheckAlllBkg2 = getglobal("HomelandShopDunHuangContentCheckAllTipsBkg2")
  self.listview = getglobal("HomelandShopDunHuangBox")
end

function HomelandShopDunHuangView:UpdateListview(data)
  if not data then
    self.content:Hide()
  end
  local row = math.ceil(#(data or {}) / self.define.BoxColumn)
  local listWidth = self.listview:GetRealWidth2()
  local listHeight = self.listview:GetRealHeight2()
  self.listview:initData(listWidth, listHeight, row, self.define.BoxColumn, false)
end

function HomelandShopDunHuangView:HomelandShopListview_UI(index, itemIdx, data)
  local index = index + 1
  local templateName = "HomelandShopDunHuangItemTemplate"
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

function HomelandShopDunHuangView:UpdateListviewPartCellInfo(index, data, itemIdx, cell)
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

function HomelandShopDunHuangView:UpdateSelectItem(itemIdx, data, times)
  self:UpdateItemSelectState(itemIdx, true)
  self:UpdateDetail(data, times)
end

function HomelandShopDunHuangView:UpdateItemSelectState(itemIdx, show)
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

function HomelandShopDunHuangView:UpdateTimeStr(data)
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

function HomelandShopDunHuangView:UpdateDetail(data, times)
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

function HomelandShopDunHuangView:UpdateTips(times, addUpNum)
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

function HomelandShopDunHuangView:UpdateBuyBtn(data)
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
    self.buyBtn1:SetPoint("bottomleft", "HomelandShopDunHuangContent", "bottomleft", 283, -24)
  elseif #btnData == 2 then
    self.buyBtn1:SetPoint("bottomleft", "HomelandShopDunHuangContent", "bottomleft", 103, -24)
    self.buyBtn2:SetPoint("bottomleft", "HomelandShopDunHuangContent", "bottomleft", 463, -24)
  elseif #btnData == 3 then
    self.buyBtn1:SetPoint("bottomleft", "HomelandShopDunHuangContent", "bottomleft", 15, -24)
    self.buyBtn2:SetPoint("bottomleft", "HomelandShopDunHuangContent", "bottomleft", 283, -24)
    self.buyBtn3:SetPoint("bottomleft", "HomelandShopDunHuangContent", "bottomleft", 551, -24)
  end
end

function HomelandShopDunHuangView:ShowDetailInfo()
  if self.detailInfo:IsShown() then
    self.detailInfo:Hide()
  else
    self.detailInfo:Show()
  end
end

function HomelandShopDunHuangView:UpdateDescDetail(data)
  self.detailInfoTips1:SetText(GetS(39987))
  self.detailInfoTips2:SetText(GetS(39988))
  self.detailInfoTips3:SetText(GetS(39989))
  self.detailInfoTips4:SetText(GetS(39990))
  self.detailInfoTips5:SetText(GetS(39991))
  self.detailInfoTitle2:SetText(GetS(41482) .. ":")
end

function HomelandShopDunHuangView:HideDetailInfo()
  self.detailInfo:Hide()
end

function HomelandShopDunHuangView:ShowCheckAllInfo()
  if self.detailCheckAll:IsShown() then
    self.detailCheckAll:Hide()
  else
    self.detailCheckAll:Show()
  end
end

function HomelandShopDunHuangView:HideDetailCheckAll()
  self.detailCheckAll:Hide()
end

function HomelandShopDunHuangView:UpdateCheckAllInfo(title, content)
  self.detailCheckAllTitle:SetText(title)
  self.detailCheckAllContent:SetText(content, 224, 220, 202)
  local height = self.detailCheckAllContent:GetTotalHeight() / UIFrameMgr:GetScreenScaleY()
  self.detailCheckAllBkg:SetHeight(height + 64)
  self.detailCheckAlllBkg2:SetHeight(height + 12)
end

function HomelandShopDunHuangBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandShopDunHuang"):HomelandShopDunHuangBox_tableCellAtIndex(tableView, index)
end

function HomelandShopDunHuangBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("HomelandShopDunHuang"):HomelandShopDunHuangBox_numberOfCellsInTableView(tableView)
end

function HomelandShopDunHuangBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandShopDunHuang"):HomelandShopDunHuangBox_tableCellSizeForIndex(tableView, index)
end

function HomelandShopDunHuangBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("HomelandShopDunHuang"):HomelandShopDunHuangBox_tableCellWillRecycle(tableView, cell)
end

local HomelandShopPetView = Class("HomelandShopPetView", ClassList.UIBaseView)

function HomelandShopPetView:Create(param)
  return ClassList.HomelandShopPetView.new(param)
end

function HomelandShopPetView:Init()
  self.content = getglobal("HomelandShopPetContent")
  self.contentName = getglobal("HomelandShopPetContentName")
  self.contentTime = getglobal("HomelandShopPetContentTime")
  self.contentIcon = getglobal("HomelandShopPetContentIcon")
  self.contentInfo = getglobal("HomelandShopPetContentBottomInfo")
  self.tips = getglobal("HomelandShopPetContentTips")
  self.checkAll = getglobal("HomelandShopPetContentCheckAll")
  for i = 1, self.define.BuyBtnNum do
    self["buyBtn" .. i] = getglobal("HomelandShopPetContentBuyBtn" .. i)
    self["buyBtn" .. i .. "Name"] = getglobal("HomelandShopPetContentBuyBtn" .. i .. "Name")
    self["buyBtn" .. i .. "PriceIcon"] = getglobal("HomelandShopPetContentBuyBtn" .. i .. "PriceIcon")
    self["buyBtn" .. i .. "PriceNum"] = getglobal("HomelandShopPetContentBuyBtn" .. i .. "PriceNum")
    self["buyBtn" .. i .. "DiscountBkg"] = getglobal("HomelandShopPetContentBuyBtn" .. i .. "DiscountBkg")
    self["buyBtn" .. i .. "DiscountNum"] = getglobal("HomelandShopPetContentBuyBtn" .. i .. "DiscountNum")
  end
  self.detailInfo = getglobal("HomelandShopPetContentDetailInfo")
  self.detailInfoLine = getglobal("HomelandShopPetContentDetailInfoLine")
  self.detailInfoTitle2 = getglobal("HomelandShopPetContentDetailInfoTitle2")
  for i = 1, 5 do
    self["detailInfoTips" .. i] = getglobal("HomelandShopPetContentDetailInfoTips" .. i)
  end
  self.detailCheckAll = getglobal("HomelandShopPetContentCheckAllTips")
  self.detailCheckAllTitle = getglobal("HomelandShopPetContentCheckAllTipsTitle")
  self.detailCheckAllContent = getglobal("HomelandShopPetContentCheckAllTipsText")
  self.detailCheckAllBkg = getglobal("HomelandShopPetContentCheckAllTipsBkg")
  self.detailCheckAlllBkg2 = getglobal("HomelandShopPetContentCheckAllTipsBkg2")
  self.listview = getglobal("HomelandShopPetBox")
  self.petListView = getglobal("HomelandShopPetContentList")
  self.petListView:setBoundBack(false)
end

function HomelandShopPetView:UpdateListview(data)
  if not data then
    self.content:Hide()
  end
  local row = math.ceil(#(data or {}) / self.define.BoxColumn)
  local listWidth = self.listview:GetRealWidth2()
  local listHeight = self.listview:GetRealHeight2()
  local col = math.ceil(#(data or {}))
  listWidth = self.petListView:GetRealWidth2()
  listHeight = self.petListView:GetRealHeight2()
  self.petListView:setPaddingY(50)
  self.petListView:initData(listWidth, listHeight, 1, col, false)
  self.petListView:setSlidingPlaneSize(col * 361 + 725, 500)
  self.petListView:setEnableState(false)
end

function HomelandShopPetView:HomelandShopListview_UI(index, itemIdx, data)
  local index = index + 1
  local templateName = "HomelandShopPetItemTemplate"
  local cell, uiIndex = self.listview:dequeueCell(0)
  if cell == nil then
    local tableViewName = self.listview:GetName()
    local itemName = tableViewName .. "Btn" .. uiIndex
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, tableViewName)
  end
  cell:Show()
  return cell
end

function HomelandShopPetView:UpdateListviewPartCellInfo(index, data, itemIdx, cell, times)
  if not data then
    cell:Hide()
    return
  end
  local icon = self:GetChild("Icon", cell)
  local check = self:GetChild("Check", cell)
  local tagImg = self:GetChild("Tag", cell)
  local tagName = self:GetChild("TagName", cell)
  if index == itemIdx then
    if check then
      check:Show()
    end
  elseif check then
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
  if not data.AddUpNum then
    return
  end
  local addUpNum = data.AddUpNum
  local preNum = addUpNum - 1
  local txt = ""
  local quality = GetInst("HomeLandConfig").define.QualityCfg.Precious
  local c = GetInst("HomeLandConfig"):GetQualityColor(quality)
  if times then
    if addUpNum == preNum then
      txt = GetS(41578, c .. GetS(41007))
    else
      txt = GetS(41099, "#c0aaa1a" .. addUpNum .. "#n", "#cef2d2d" .. times .. "#n", addUpNum)
    end
  end
  local tips = self:GetChild("Tips", cell)
  if tips then
    tips:SetText(txt, 255, 255, 255)
  end
  self:GetChild("Desc", cell):SetAutoWrap(true)
  self:GetChild("Title", cell):SetText(GetS(data.SeriesName))
  self:GetChild("Desc", cell):SetText(GetS(data.SeriesDesc))
end

function HomelandShopPetView:UpdateSelectItem(itemIdx, data, times)
  self:UpdateItemSelectState(itemIdx, true)
  self:UpdateDetail(data, times)
end

function HomelandShopPetView:UpdateItemSelectState(itemIdx, show)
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

function HomelandShopPetView:UpdateTimeStr(data)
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

function HomelandShopPetView:UpdateDetail(data, times)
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

function HomelandShopPetView:UpdateTips(times, addUpNum)
  local preNum = addUpNum - 1
  local txt = ""
  local quality = GetInst("HomeLandConfig").define.QualityCfg.Precious
  local c = GetInst("HomeLandConfig"):GetQualityColor(quality)
  if addUpNum == preNum then
    txt = GetS(41578, c .. GetS(41007))
  else
    txt = GetS(41099, "#c0aaa1a" .. addUpNum .. "#n", "#cef2d2d" .. times .. "#n", addUpNum)
  end
  self.tips:SetText(txt, 61, 69, 70)
end

function HomelandShopPetView:UpdateBuyBtn(data)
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
    self.buyBtn1:SetPoint("bottomleft", "HomelandShopPetContent", "bottomleft", 283, -24)
  elseif #btnData == 2 then
    self.buyBtn1:SetPoint("bottomleft", "HomelandShopPetContent", "bottomleft", 269, -24)
    self.buyBtn2:SetPoint("bottomleft", "HomelandShopPetContent", "bottomleft", 618, -24)
  elseif #btnData == 3 then
    self.buyBtn1:SetPoint("bottomleft", "HomelandShopPetContent", "bottomleft", 15, -24)
    self.buyBtn2:SetPoint("bottomleft", "HomelandShopPetContent", "bottomleft", 283, -24)
    self.buyBtn3:SetPoint("bottomleft", "HomelandShopPetContent", "bottomleft", 551, -24)
  end
end

function HomelandShopPetView:ShowDetailInfo()
  if self.detailInfo:IsShown() then
    self.detailInfo:Hide()
  else
    self.detailInfo:Show()
  end
end

function HomelandShopPetView:UpdateDescDetail(data)
  self.detailInfoTips1:SetText(GetS(40000))
  self.detailInfoTips2:SetText(GetS(39992))
  self.detailInfoTips3:SetText(GetS(39993))
  self.detailInfoTips4:SetText(GetS(39994))
  self.detailInfoTips5:SetText(GetS(39995))
  self.detailInfoTitle2:SetText(GetS(41482) .. ":")
end

function HomelandShopPetView:HideDetailInfo()
  self.detailInfo:Hide()
end

function HomelandShopPetView:ShowCheckAllInfo()
  if self.detailCheckAll:IsShown() then
    self.detailCheckAll:Hide()
  else
    self.detailCheckAll:Show()
  end
end

function HomelandShopPetView:HideDetailCheckAll()
  self.detailCheckAll:Hide()
end

function HomelandShopPetView:UpdateCheckAllInfo(title, content)
  self.detailCheckAllTitle:SetText(title)
  self.detailCheckAllContent:SetText(content, 224, 220, 202)
  local height = self.detailCheckAllContent:GetTotalHeight() / UIFrameMgr:GetScreenScaleY()
  self.detailCheckAllBkg:SetHeight(height + 64)
  self.detailCheckAlllBkg2:SetHeight(height + 12)
end

function HomelandShopPetView:HomelandShopPetListview_UI(index, itemIdx, data, times)
  local index = index + 1
  local templateName = "HomelandShopPetListItemTemplate"
  local cell, uiIndex = self.petListView:dequeueCell(0)
  if cell == nil then
    local tableViewName = self.petListView:GetName()
    local itemName = tableViewName .. "Btn" .. uiIndex
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, tableViewName)
  end
  cell:Show()
  self.cells = self.cells or {}
  self.cells[index] = cell
  self:GetChild("Mask", cell):SetClientID(index - 1)
  self:UpdateListviewPartCellInfo(index, data, itemIdx, cell, times)
  return cell
end

function HomelandShopPetBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandShopPet"):HomelandShopPetBox_tableCellAtIndex(tableView, index)
end

function HomelandShopPetBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("HomelandShopPet"):HomelandShopPetBox_numberOfCellsInTableView(tableView)
end

function HomelandShopPetBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandShopPet"):HomelandShopPetBox_tableCellSizeForIndex(tableView, index)
end

function HomelandShopPetBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("HomelandShopPet"):HomelandShopPetBox_tableCellWillRecycle(tableView, cell)
end

function HomelandShopPetContentList_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandShopPet"):HomelandShopPetList_tableCellAtIndex(tableView, index)
end

function HomelandShopPetContentList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("HomelandShopPet"):HomelandShopPetList_numberOfCellsInTableView(tableView)
end

function HomelandShopPetContentList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandShopPet"):HomelandShopPetList_tableCellSizeForIndex(tableView, index)
end

function HomelandShopPetContentList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("HomelandShopPet"):HomelandShopPetList_tableCellWillRecycle(tableView, cell)
end

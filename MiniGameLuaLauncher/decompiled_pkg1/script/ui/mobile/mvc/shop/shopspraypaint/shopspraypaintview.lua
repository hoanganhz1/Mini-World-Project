local ShopSprayPaintView = Class("ShopSprayPaintView", ClassList.UIBaseView)

function ShopSprayPaintView:Create(param)
  return ClassList.ShopSprayPaintView.new(param)
end

function ShopSprayPaintView:Init()
  self.switchBtn = getglobal("ShopSprayPaintPage1SwitchBtn")
  self.page2Null = getglobal("ShopSprayPaintPage2Null")
  self.listView = getglobal("ShopSprayPaintListView")
  self.Content = getglobal("ShopSprayPaintTipLayerContent")
  self.contentDesc = getglobal("ShopSprayPaintTipLayerContentDesc")
end

function ShopSprayPaintView:UpdateView(data)
  self.Content:SetSize(260, 500)
  self.contentDesc:SetSize(240, 480)
  self.contentDesc:SetText(GetS(30615), 240, 240, 240)
end

function ShopSprayPaintView:GetListView()
  return self.listView
end

function ShopSprayPaintView:UpdateSwitchBtn(bSelNotBuy)
  local switchBtn = getglobal("ShopSprayPaintPage1SwitchBtn")
  if switchBtn then
    local checkImg = getglobal("ShopSprayPaintPage1SwitchBtnCheck")
    if bSelNotBuy then
      checkImg:Show()
    else
      checkImg:Hide()
    end
  end
end

function ShopSprayPaintView:ShowNullPage(isShow)
  if isShow then
    self.page2Null:Show()
  else
    self.page2Null:Hide()
  end
end

function ShopSprayPaintView:ShowSprayPaintShop()
  self:GetChild("Page" .. 1, self.root):Show()
end

function ShopSprayPaintView:HideSprayPaintShop()
  self:GetChild("Page" .. 1, self.root):Hide()
end

function ShopSprayPaintView:ShowOwnedSprayPaint()
  self:GetChild("Page" .. 2, self.root):Show()
end

function ShopSprayPaintView:HideOwnedSprayPaint()
  self:GetChild("Page" .. 2, self.root):Hide()
end

function ShopSprayPaintView:UpdateCell(cell, itemdata, index, isSelOwned)
  local iconBtn = self:GetChild("IconBtn", cell)
  local icon = self:GetChild("IconBtnIcon", cell)
  iconBtn:SetClientUserData(0, index)
  SetItemIcon(icon, itemdata.item_id)
  local costIcon = self:GetChild("IconBtnCostIcon", cell)
  costIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
  if itemdata.cost_type == 0 then
    costIcon:SetTexUV("icon_bean")
  elseif itemdata.cost_type == 2 then
    costIcon:SetTexUV("icon_coin")
  end
  local cost = self:GetChild("IconBtnCost", cell)
  cost:SetText("x" .. itemdata.cost_num)
  local name = self:GetChild("IconBtnName", cell)
  name:SetText(ItemDefCsv:get(itemdata.item_id).Name)
  local qualityTbl = {
    "ui/mobile/texture0/bigtex/board_wall_grey.png",
    "ui/mobile/texture0/bigtex/board_wall_bule.png",
    "ui/mobile/texture0/bigtex/board_wall_purple.png",
    "ui/mobile/texture0/bigtex/board_wall_orange.png"
  }
  local iconBkg = self:GetChild("IconBkg", cell)
  iconBkg:SetTexture(qualityTbl[itemdata.quality])
  local tagBg = self:GetChild("IconBtnTagBg", cell)
  local tagName = self:GetChild("IconBtnTagName", cell)
  if not isSelOwned and itemdata.tag == 1 and 0 < itemdata.sell_endTime - AccountManager:getSvrTime() then
    tagBg:Show()
    tagName:Show()
    local time = itemdata.sell_endTime - AccountManager:getSvrTime()
    local day = os.date("%d", time)
    tagName:SetText(GetS(21615, day))
  else
    tagBg:Hide()
    tagName:Hide()
  end
  local desc = self:GetChild("IconBtnDesc", cell)
  if itemdata.ownedTime and itemdata.ownedTime == -1 then
    desc:SetText(GetS(8008))
    desc:SetTextColor(0, 151, 137)
    desc:Show()
    costIcon:Hide()
    cost:Hide()
  elseif not isSelOwned and itemdata.tag == 1 and 0 > itemdata.sell_endTime - AccountManager:getSvrTime() then
    desc:SetText(GetS(6063))
    desc:SetTextColor(88, 88, 88)
    desc:Show()
    costIcon:Hide()
    cost:Hide()
  else
    desc:Hide()
    costIcon:Show()
    cost:Show()
  end
  local experienceLimit = self:GetChild("IconBtnExperienceLimit", cell)
  if isSelOwned and itemdata.ownedTime and 0 < itemdata.ownedTime - AccountManager:getSvrTime() then
    experienceLimit:Show()
  else
    experienceLimit:Hide()
  end
  local tag = self:GetChild("Tag2", cell)
  local tagBg = self:GetChild("Bg", tag)
  local tagName = self:GetChild("Name", tag)
  if itemdata.tag and itemdata.tag ~= 0 then
    tag:Show()
    tagBg:SetTexUV(GetInst("ShopConfig").define.skinTagType[itemdata.tag].pic)
    tagName:SetText(GetS(GetInst("ShopConfig").define.skinTagType[itemdata.tag].nameId))
  else
    tag:Hide()
  end
end

function ShopSprayPaintView:ShowPartSortTypePanel(part)
  if part:IsShown() then
    part:Hide()
  else
    part:Show()
  end
end

function ShopSprayPaintView:UpdatePartSortType(curPartSortType)
  for i = 1, 4 do
    local partBtnBkg = getglobal("ShopSprayPaintPage1SortSelectPanelBtn" .. i .. "Bkg")
    if i == curPartSortType then
      partBtnBkg:Show()
    else
      partBtnBkg:Hide()
    end
  end
end

function ShopSprayPaintView:InitPartSel(head, part, cur, data)
  for i = 1, #data do
    local partBtnBkg = self:GetChild("Btn" .. i .. "Bkg", part)
    local text = self:GetChild("Btn" .. i .. "Text", part)
    text:SetText(data[i].name)
    if cur == i then
      local headText = self:GetChild("Text", head)
      headText:SetText(data[i].name)
      partBtnBkg:Show()
    else
      partBtnBkg:Hide()
    end
  end
end

function ShopSprayPaintView:UpdateSelIconLayer(itemdata, isSelOwned)
  local qualityTbl = {
    "ui/mobile/texture0/bigtex/img_wall_grey.png",
    "ui/mobile/texture0/bigtex/img_wall_bule.png",
    "ui/mobile/texture0/bigtex/img_wall_Purple.png",
    "ui/mobile/texture0/bigtex/img_wall_orange.png"
  }
  local iconBkg = getglobal("ShopSprayPaintShowIconLayerSelIconBkg")
  iconBkg:SetTexture(qualityTbl[itemdata.quality])
  SetItemIcon(getglobal("ShopSprayPaintShowIconLayerSelIcon"), itemdata.item_id)
  local name = getglobal("ShopSprayPaintShowIconLayerName")
  name:SetText(ItemDefCsv:get(itemdata.item_id).Name)
  local desc = getglobal("ShopSprayPaintShowIconLayerDesc")
  desc:SetText(GetS(30616, itemdata.size_length, itemdata.size_width))
  local limitTimeFrame = getglobal("ShopSprayPaintShowIconLayerLimitTime")
  if isSelOwned and itemdata.ownedTime and itemdata.ownedTime - AccountManager:getSvrTime() > 0 then
    limitTimeFrame:Show()
    local time = itemdata.ownedTime - AccountManager:getSvrTime()
    local day, hour, min = GetDayTime(time)
    local limitTimeText = getglobal("ShopSprayPaintShowIconLayerLimitTimeTime")
    limitTimeText:SetText(GetS(624, day, hour, min))
  elseif not isSelOwned and itemdata.tag == 1 and 0 < itemdata.sell_endTime - AccountManager:getSvrTime() then
    limitTimeFrame:Show()
    local time = itemdata.sell_endTime - AccountManager:getSvrTime()
    local day, hour, min = GetDayTime(time)
    local limitTimeText = getglobal("ShopSprayPaintShowIconLayerLimitTimeTime")
    limitTimeText:SetText(GetS(612, day, hour, min))
  else
    limitTimeFrame:Hide()
  end
end

function ShopSprayPaintView:UpdateBuyBtn(itemdata, isSelOwned)
  local buybtn = getglobal("ShopSprayPaintShowIconLayerBuyBtn")
  local costIcon = getglobal("ShopSprayPaintShowIconLayerBuyBtnIcon")
  local cost = getglobal("ShopSprayPaintShowIconLayerBuyBtnCost")
  local condition1 = itemdata.ownedTime and itemdata.ownedTime == -1
  local condition2 = itemdata.tag == 1 and itemdata.sell_endTime - AccountManager:getSvrTime() < 0
  if condition1 or condition2 then
    buybtn:Hide()
    return
  else
    buybtn:Show()
    if isSelOwned then
      standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "GotBuy", "view")
    else
      standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "Buybutton", "view")
    end
  end
  local hasNum = 0
  costIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
  if itemdata.cost_type == 0 then
    costIcon:SetTexUV("icon_bean")
    hasNum = AccountManager:getAccountData():getMiniBean()
  elseif itemdata.cost_type == 2 then
    costIcon:SetTexUV("icon_coin")
    hasNum = AccountManager:getAccountData():getMiniCoin()
  end
  cost:SetText(string.format("%d/%d", math.min(hasNum, itemdata.cost_num), itemdata.cost_num), 55, 54, 49)
end

function ShopSprayPaintView:UpdateSelCheck(data, index)
  for i = 1, #data do
    local check = getglobal("ShopSprayPaintListViewItem" .. i .. "IconBtnCheck")
    if check then
      check:Hide()
    end
  end
  local cell = self.listView:cellAtIndex(index - 1)
  local check = self:GetChild("IconBtnCheck", cell)
  if check then
    check:Show()
  end
end

return ShopSprayPaintView

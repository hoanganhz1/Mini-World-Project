local ShopLotteryGiftView = Class("ShopLotteryGiftView", ClassList.UIBaseView)

function ShopLotteryGiftView:Create(param)
  return ClassList.ShopLotteryGiftView.new(param)
end

function ShopLotteryGiftView:Init()
  self.lotteryGiftAwardFrame = getglobal("ShopLotteryGift")
  self.lotteryGiftListView = getglobal("ShopLotteryGiftList")
  self.lotteryGiftPlane = getglobal("ShopLotteryGiftListPlane")
  self.leftArrow = getglobal("ShopLotteryGiftLeftArrow")
  self.righttArrow = getglobal("ShopLotteryGiftRightArrow")
  self.titleEffect = getglobal("ShopLotteryGiftEffect")
  local path = "particles/item_ui_get.ent"
  if gFunc_isFileExist(path) then
    self.titleEffect:addBackgroundEffect(path, 0, 100, -400)
  end
end

function ShopLotteryGiftView:ShowShopLotteryGiftAwardView(isShow)
  if isShow then
    self.lotteryGiftAwardFrame:Show()
  else
    self.lotteryGiftAwardFrame:Hide()
  end
end

function ShopLotteryGiftView:RefreshList(count)
  local width = 0
  if 6 <= count then
    width = 840
  else
    width = 105 * count + 42 * (count - 1)
  end
  self.lotteryGiftListView:SetWidth(width)
  local listWidth = self.lotteryGiftListView:GetRealWidth2()
  local listHeight = self.lotteryGiftListView:GetRealHeight2()
  self.lotteryGiftListView:initData(listWidth, listHeight, 1, count, false)
  local planewidth = 105 * count + 42 * (count - 1)
  self.lotteryGiftPlane:SetWidth(planewidth)
  self.lotteryGiftPlane:SetPoint("topleft", "ShopLotteryGiftList", "topleft", 0, 0)
  if 6 < count then
    self.leftArrow:Show()
    self.righttArrow:Show()
  else
    self.leftArrow:Hide()
    self.righttArrow:Hide()
  end
end

function ShopLotteryGiftView:UpdateLotteryGiftAwardCell(data, idx)
  local templateName = "ShopLotteryAwardItemTemplate"
  local tableViewName = "ShopLotteryGiftList"
  local typeName = "Button"
  local cell, uiidx = self.lotteryGiftListView:dequeueCell(0)
  if not cell then
    local itemName = table.concat({
      tableViewName,
      "Item",
      uiidx
    })
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  local t_index = idx + 1
  self:ResetCellData(cell, data[t_index])
  return cell
end

function ShopLotteryGiftView:ResetCellData(cell, data)
  local cellicon = self:GetChild("Icon", cell)
  local cellname = self:GetChild("Name", cell)
  local cellnum = self:GetChild("Num", cell)
  local cellFlagBkg = self:GetChild("FlagBkg", cell)
  local cellFlagText = self:GetChild("FlagText", cell)
  local showText = table.concat({
    "x",
    data.num
  })
  local celleffect = self:GetChild("Effect", cell)
  local path = "particles/item_ui_get1.ent"
  if gFunc_isFileExist(path) then
    celleffect:deleteBackgroundEffect(path)
    celleffect:addBackgroundEffect(path, 0, 100, -450)
  end
  cellnum:SetText(showText)
  cell:SetClientUserData(0, data.id)
  SetItemIcon(cellicon, data.id)
  local itemdef = ItemDefCsv:get(data.id)
  if itemdef then
    cellname:SetText(itemdef.Name)
  end
  cellFlagBkg:Hide()
  cellFlagText:Hide()
  local quality = itemdef.ShowQuality + 1
  if 0 < quality and quality < 5 then
    cellFlagBkg:Show()
    cellFlagText:Show()
    cellFlagBkg:SetTexUV(self.define.tagCfg[quality].back or "")
    cellFlagText:SetText(self.define.tagCfg[quality].text or "")
  end
end

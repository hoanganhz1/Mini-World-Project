local PetAwardView = Class("PetAwardView", ClassList.UIBaseView)
local mnw = _G.mnw_my_global

function PetAwardView:Create(param)
  return ClassList.PetAwardView.new(param)
end

function PetAwardView:Init()
  self.awardlistview = getglobal("PetAwardAwardListView")
  self.awardlistWidth = self.awardlistview:GetRealWidth2()
  self.awardlistHeight = self.awardlistview:GetRealHeight2()
  self.awardReviewlistview = getglobal("PetAwardReviewListView")
  self.awardReviewlistWidth = self.awardReviewlistview:GetRealWidth2()
  self.awardReviewlistHeight = self.awardReviewlistview:GetRealHeight2()
  self.exploreDistance = getglobal("PetAwardDistance")
  self.exploreTime = getglobal("PetAwardTime")
  local templateName = "PetAwardReviewItemTemplate"
  local tableViewName = "UIClient"
  local itemName = "UIClientMyTestTestItem"
  self.testReviewCell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, tableViewName)
end

function PetAwardView:ResetAwardCellData(cell, data, index)
  local itemBg = self:GetChild("Bkg", cell)
  local itemIcon = self:GetChild("Icon", cell)
  local itemName = self:GetChild("Name", cell)
  local itemCount = self:GetChild("Count", cell)
  if index % 2 == 0 then
    itemBg:Show()
  else
    itemBg:Hide()
  end
  if data.id == 10002 or data.id == 10013 or data.id == 10000 or data.id == 10009 then
    if data.id == 10002 then
      itemName:SetText(GetS(74))
    elseif data.id == 10013 then
      itemName:SetText(GetS(41016))
    elseif data.id == 10000 then
      itemName:SetText(GetS(372))
    elseif data.id == 10009 then
      itemName:SetText(GetS(23042))
    end
    homelandFrameCostIconDeal(itemIcon, nil, nil, data.id)
  else
    SetItemIcon(itemIcon, data.id)
  end
  itemCount:SetText(string.format("x%d", data.num))
  local itemDef = ItemDefCsv:get(data.id)
  if itemDef then
    local str = itemDef.Name
    local functionIdCfgEnum = GetInst("HomeLandConfig").define.functionIdCfg
    local findGetPetFood = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(itemDef.ID, functionIdCfgEnum.PetFood)
    if findGetPetFood then
      str = str .. GetS(41621)
    end
    itemName:SetText(str)
  end
end

function PetAwardView:AwardTableCellAtIndex(data, index)
  local templateName = "PetAwardItemTemplate"
  local tableViewName = "PetAwardAwardListView"
  local typeName = "Frame"
  local cell, uiidx = self.awardlistview:dequeueCell(0, templateName)
  if not cell then
    local itemName = table.concat({
      tableViewName,
      "Item",
      uiidx
    })
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  local t_index = index + 1
  self:ResetAwardCellData(cell, data[t_index], t_index)
  return cell
end

function PetAwardView:AwardNumberOfCellsInTableView(count)
  return count
end

function PetAwardView:AwardTableCellSizeForIndex(index)
  return 0, 0, 462, 40
end

function PetAwardView:RefreshAwardList()
  self.awardlistview:initData(self.awardlistWidth, self.awardlistHeight, 1, 1)
  self.awardReviewlistview:initData(self.awardReviewlistWidth, self.awardReviewlistHeight, 1, 1)
end

function PetAwardView:scrollToBottom()
  self.awardlistview:scrollToBottom()
  self.awardReviewlistview:scrollToBottom()
end

function PetAwardView:ShowExploreInfo(distance, time)
  local distanceText = GetS(41296) .. ": " .. distance
  self.exploreDistance:SetText(distanceText)
  local hour = math.floor(time / 3600)
  local remain = time - hour * 3600
  local minute = math.ceil(remain / 60)
  self.exploreTime:SetText(GetS(41291, hour, minute))
end

function PetAwardView:RefreshReviewCellData(cell, data)
  data = data or {}
  local richText = self:GetChild("Text", cell)
  local timeText = self:GetChild("Time", cell)
  local timeStr = ""
  local time = data.time
  if time then
    timeStr = os.date("%Y/%m/%d-%H:%M", time)
  end
  timeText:SetText(timeStr)
  local str = data.str or ""
  local color = "657476"
  str = "#c" .. color .. str .. "#n"
  richText:SetText(str)
  local textHeight = 0
  local screenScale = UIFrameMgr:GetScreenScale()
  local screenScaleX = UIFrameMgr:GetScreenScaleX()
  local screenScaleY = UIFrameMgr:GetScreenScaleY()
  textHeight = richText:GetTotalHeight()
  if textHeight == 0 then
    textHeight = 20
  end
  if 0 < screenScaleY then
    textHeight = textHeight / screenScaleY
  end
  local textW = 418
  richText:SetSize(418, textHeight)
  local ItemWidth = 464
  local startY = 21
  local adjustH = 8
  local x = 0
  local y = timeText:GetRealHeight() + adjustH
  richText:SetPoint("topleft", timeText:GetName(), "topleft", x, y)
  if 0 < screenScaleY then
    startY = startY / screenScaleY
  end
  local h = startY + timeText:GetRealHeight() + adjustH + textHeight
  cell:SetSize(ItemWidth, h)
  return ItemWidth, h
end

function PetAwardView:AwardReviewTableCellAtIndex(data)
  local templateName = "PetAwardReviewItemTemplate"
  local tableViewName = "PetAwardReviewListView"
  local typeName = "Frame"
  local cell, uiidx = self.awardReviewlistview:dequeueCell(0, templateName)
  if not cell then
    local itemName = table.concat({
      tableViewName,
      "Item",
      uiidx
    })
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  self:RefreshReviewCellData(cell, data)
  return cell
end

function PetAwardView:AwardReviewTableCellSizeForIndex(data)
  local w, h = self:RefreshReviewCellData(self.testReviewCell, data)
  return 0, 0, w, h
end

local UnlockCraftItemView = Class("UnlockCraftItemView", ClassList.UIBaseView)

function UnlockCraftItemView:Create(param)
  return ClassList.UnlockCraftItemView.new(param)
end

function UnlockCraftItemView:Init()
  self.listview = getglobal("UnlockCraftItemNormalProductBox")
  getglobal("UnlockCraftItemTitleName"):SetText(GetS(2120))
end

function UnlockCraftItemView:UpdateListview(listNum)
  local listWidth = self.listview:GetRealWidth2()
  local listHeight = self.listview:GetRealHeight2()
  self.craftGrids = {}
  self.listview:initData(listWidth, listHeight, listNum / 7, 7, false)
end

function UnlockCraftItemView:UpdateListview_UI(index, baseIndex, selectID)
  local index = index
  local templateName = "UnlockCraftItemGridTemplate"
  local cell, uiIndex = self.listview:dequeueCell(0)
  if cell == nil then
    local tableViewName = self.listview:GetName()
    local itemName = tableViewName .. "Btn" .. uiIndex
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, tableViewName)
  end
  cell:Show()
  self:UpdateListviewPartCellInfo(index + baseIndex, data, itemIdx, cell)
  table.insert(self.craftGrids, cell)
  local boxTex = getglobal(cell:GetName() .. "BoxTexture")
  if selectID == index then
    boxTex:Show()
  else
    boxTex:Hide()
  end
  return cell
end

function UnlockCraftItemView:UpdateListviewPartCellInfo(index, data, itemIdx, cell)
  local icon = self:GetChild("Icon", cell)
  local num = self:GetChild("Count", cell)
  local durbar = self:GetChild("Duration", cell)
  local lack = self:GetChild("Lack", cell)
  local unlock = self:GetChild("Unlock", cell)
  local name = self:GetChild("Name", cell)
  local gridIndex = index
  local itemid = ClientBackpack:getGridItem(gridIndex)
  SetItemIcon(icon, itemid)
  local itemDef = ItemDefCsv:get(itemid)
  if itemid == 0 or itemDef == nil then
    name:SetText("")
    return
  end
  name:SetText(itemDef.Name)
  name:Show()
end

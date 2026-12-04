local CraftView = Class("CraftView", ClassList.UIBaseView)
NORMAL_PRODUCT_GRID_MAX = 100

function CraftView:Create(param)
  return ClassList.CraftView.new(param)
end

function CraftView:Init()
  print("CraftView:Init")
  self.craftGrids = {}
  self.listview = getglobal("CraftNormalProductBox")
  self.materialGrids = {}
  namePrefix = "CraftStuffGrid"
  for i = 1, 6 do
    local grid = {}
    grid.btn = getglobal(namePrefix .. i)
    grid.icon = getglobal(namePrefix .. i .. "Icon")
    grid.num = getglobal(namePrefix .. i .. "Count1")
    grid.durbar = getglobal(namePrefix .. i .. "Duration")
    grid.lack = getglobal(namePrefix .. i .. "Lack")
    grid.name = getglobal(namePrefix .. i .. "Name")
    grid.desc = getglobal(namePrefix .. i .. "Desc")
    grid.craftDesc = getglobal(namePrefix .. i .. "CraftDesc")
    table.insert(self.materialGrids, grid)
  end
  namePrefix = "CraftMakeResult"
  self.makeResultGrid = {}
  self.makeResultGrid.btn = getglobal(namePrefix)
  self.makeResultGrid.icon = getglobal(namePrefix .. "Icon")
  self.makeResultGrid.num = getglobal(namePrefix .. "Count")
  self.makeResultGrid.durbar = getglobal(namePrefix .. "Duration")
  self.makeResultGrid.lack = getglobal(namePrefix .. "Lack")
  self.makeResultGrid.name = getglobal(namePrefix .. "Name")
  self.makeResultGrid.desc = getglobal(namePrefix .. "Desc")
  self.makeResultNum = getglobal("CraftEdit")
end

function CraftView:UpdateEditNum(num)
  self.makeResultNum:SetText(num)
end

function CraftView:GetEditNum()
  local curValue = tonumber(self.makeResultNum:GetText())
  curValue = curValue or 1
  if curValue < 1 then
    curValue = 1
  end
  return curValue
end

function CraftView:UpdateListview_UI(index, baseIndex, selectID)
  local index = index
  local templateName = "CraftStuffGridTemplate"
  local cell, uiIndex = self.listview:dequeueCell(0)
  if cell == nil then
    local tableViewName = self.listview:GetName()
    local itemName = tableViewName .. "Btn" .. uiIndex
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, tableViewName)
  end
  cell:Show()
  self:UpdateListviewPartCellInfo(index + baseIndex, cell)
  table.insert(self.craftGrids, cell)
  return cell
end

function CraftView:UpdateListviewPartCellInfo(index, cell)
  local icon = self:GetChild("Icon", cell)
  local num = self:GetChild("Count", cell)
  local durbar = self:GetChild("Duration", cell)
  local lack = self:GetChild("Lack", cell)
  local unlock = self:GetChild("Unlock", cell)
  local gridIndex = index
  if not t_UnlockCraftItemVersionTag then
    t_UnlockCraftItemVersionTag = getkv("craft_new_item") or {}
  end
  local itemid = ClientBackpack:getGridItem(gridIndex)
  local sortID = ClientBackpack:getGridSortId(gridIndex)
  local craftDef = DefMgr:getCraftingDef(sortID, false, false)
  if not t_UnlockCraftItemVersionTag[itemid] and itemid ~= 0 and craftDef.CraftingItemID ~= 11000 then
    self:GetChild("RedTag", cell):Show()
  else
    self:GetChild("RedTag", cell):Hide()
  end
  UpdateCratingItemIconCountWithHomelandUnlock(icon, num, durbar, gridIndex, lack, _, _, _, unlock)
  local boxTex = getglobal(cell:GetName() .. "BoxTexture")
  if sortID == normalProductSortId then
    boxTex:Show()
  else
    boxTex:Hide()
  end
end

function CraftView:UpdateListview(listNum)
  local listWidth = self.listview:GetRealWidth2()
  local listHeight = self.listview:GetRealHeight2()
  self.craftGrids = {}
  self.listview:initData(listWidth, listHeight, listNum / 4, 4, false)
end

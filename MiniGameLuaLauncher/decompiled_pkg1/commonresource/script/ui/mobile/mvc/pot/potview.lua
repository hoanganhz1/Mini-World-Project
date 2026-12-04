local PotView = Class("PotView", ClassList.UIBaseView)
local NORMAL_PRODUCT_GRID_MAX = 100

function PotView:Create(param)
  return ClassList.PotView.new(param)
end

function PotView:Init()
  print("PotView:Init")
  local namePrefix = "PotProductBoxItem"
  self.PotGrids = {}
  for i = 1, NORMAL_PRODUCT_GRID_MAX do
    local grid = {}
    grid.btn = getglobal(namePrefix .. i)
    grid.icon = getglobal(namePrefix .. i .. "Icon")
    grid.num = getglobal(namePrefix .. i .. "Count")
    grid.durbar = getglobal(namePrefix .. i .. "Duration")
    grid.lack = getglobal(namePrefix .. i .. "Lack")
    grid.unlock = getglobal(namePrefix .. i .. "Unlock")
    grid.boxTex = getglobal(namePrefix .. i .. "BoxTexture")
    local gridIndex = grid.btn:GetClientID() - 1
    UpdateCratingItemIconCount(grid.icon, grid.num, grid.durbar, gridIndex, grid.lack)
    table.insert(self.PotGrids, grid)
  end
  LayoutManagerFactory:newGridLayoutManager():setRelativeTo("PotProductBoxPlane"):setBoxItemNamePrefix(namePrefix):setBoxItemWidth(78):setBoxItemHeight(78):setMarginX(5):setMarginY(5):setOffsetX(12):setMaxColumn(4):layoutAll(102):resetPlaneWithMinimalSize(351, 443):recycle()
  self.materialGrids = {}
  namePrefix = "PotStuffGrid"
  for i = 1, 5 do
    local grid = {}
    grid.btn = getglobal(namePrefix .. i)
    grid.icon = getglobal(namePrefix .. i .. "Icon")
    grid.num = getglobal(namePrefix .. i .. "Count1")
    grid.durbar = getglobal(namePrefix .. i .. "Duration")
    grid.lack = getglobal(namePrefix .. i .. "Lack")
    grid.name = getglobal(namePrefix .. i .. "Name")
    grid.desc = getglobal(namePrefix .. i .. "Desc")
    table.insert(self.materialGrids, grid)
  end
  namePrefix = "PotMakeResult"
  self.makeResultGrid = {}
  self.makeResultGrid.btn = getglobal(namePrefix)
  self.makeResultGrid.icon = getglobal(namePrefix .. "Icon")
  self.makeResultGrid.num = getglobal(namePrefix .. "Count")
  self.makeResultGrid.durbar = getglobal(namePrefix .. "Duration")
  self.makeResultGrid.lack = getglobal(namePrefix .. "Lack")
  self.makeResultGrid.name = getglobal(namePrefix .. "Name")
  self.makeResultGrid.desc = getglobal(namePrefix .. "Desc")
  self.makeResultGrid.durBkg = getglobal(namePrefix .. "DurBkg")
  self.fireIcons = {}
  for i = 1, 3 do
    table.insert(self.fireIcons, getglobal("PotIconFire" .. i))
  end
  self.makeBtn = getglobal("PotMakeBtn")
  self.cancelMakeBtn = getglobal("PotCancelMakeBtn")
  self.makeResultNum = getglobal("PotEdit")
  self.resultMakeNum = getglobal("PotMakeResultNum")
end

function PotView:Refresh()
  self:UpdateEditNum(1)
  self:SetMakeNumText(0)
end

function PotView:UpdateEditNum(num)
  self.makeResultNum:SetText(num)
end

function PotView:SetMakeNumText(num)
  self.resultMakeNum:SetText(GetS(41056) .. num)
end

function PotView:GetEditNum()
  local curValue = tonumber(self.makeResultNum:GetText())
  curValue = curValue or 1
  if curValue < 1 then
    curValue = 1
  end
  return curValue
end

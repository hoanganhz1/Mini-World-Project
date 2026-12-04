local MergeView = Class("MergeView", ClassList.UIBaseView)

function MergeView:Create(param)
  return ClassList.MergeView.new(param)
end

function MergeView:Init()
  local namePrefix = "MergeListInfoBoxItem"
  self.runeGrids = {}
  for i = 1, 32 do
    local grid = {}
    grid.btn = getglobal(namePrefix .. i)
    grid.icon = getglobal(namePrefix .. i .. "Icon")
    grid.num = getglobal(namePrefix .. i .. "Count")
    grid.durbar = getglobal(namePrefix .. i .. "Duration")
    grid.lack = getglobal(namePrefix .. i .. "Lack")
    grid.unlock = getglobal(namePrefix .. i .. "Unlock")
    grid.boxTex = getglobal(namePrefix .. i .. "BoxTexture")
    table.insert(self.runeGrids, grid)
  end
  LayoutManagerFactory:newGridLayoutManager():setRelativeTo("MergeListInfoBoxPlane"):setBoxItemNamePrefix(namePrefix):setBoxItemWidth(78):setBoxItemHeight(78):setMarginX(5):setMarginY(5):setOffsetX(12):setMaxColumn(4):layoutAll(32):resetPlaneWithMinimalSize(351, 443):recycle()
  self.materialGrids = {}
  namePrefix = "MergeStuffGrid"
  for i = 1, 3 do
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
  self.listview = getglobal("MergeDescCreateBox")
  self.makeBtn = getglobal("MergeMakeBtn")
  getglobal("MergeTitleName"):SetText(GetS(2092))
end

function MergeView:Refresh()
  self:ShowListview(false)
end

function MergeView:ShowListview(b)
  if b then
    self.listview:Show()
  else
    self.listview:Hide()
  end
end

function MergeView:GetListRealSize()
  return self.listview:GetRealWidth2(), self.listview:GetRealHeight2()
end

function MergeView:GetList()
  return self.listview
end

function MergeView:GetListView()
  return self.listview
end

function MergeView:GetModelView()
  return self.modelview
end

function MergeView:UpdateRuneInfo(data)
  for index, grid in ipairs(self.runeGrids) do
    local gridIndex = grid.btn:GetClientID() - 1
    if 0 <= gridIndex then
      grid.icon:SetGray(true)
    end
    if 0 < #data then
      for _, v in pairs(data) do
        if v.grid_index == gridIndex then
          grid.icon:SetGray(false)
          break
        end
      end
    end
  end
end

function MergeView:UpdateTableCell(cell, idx, runeDescNum)
  local title = getglobal(cell:GetName() .. "Title")
  local des = RuneSubSystem:getCurRuneDescByIndex(idx)
  if des then
    title:SetText(des or "")
  end
end

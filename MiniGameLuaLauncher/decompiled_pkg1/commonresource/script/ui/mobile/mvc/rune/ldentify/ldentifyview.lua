local LdentifyView = Class("LdentifyView", ClassList.UIBaseView)

function LdentifyView:Create(param)
  return ClassList.LdentifyView.new(param)
end

function LdentifyView:Init()
  local namePrefix = "LdentifyListInfoBoxItem"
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
  LayoutManagerFactory:newGridLayoutManager():setRelativeTo("LdentifyListInfoBoxPlane"):setBoxItemNamePrefix(namePrefix):setBoxItemWidth(78):setBoxItemHeight(78):setMarginX(5):setMarginY(5):setOffsetX(12):setMaxColumn(4):layoutAll(32):resetPlaneWithMinimalSize(351, 443):recycle()
  self.materialGrids = {}
  namePrefix = "LdentifyStuffGrid"
  for i = 1, 1 do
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
  self.listview = getglobal("LdentifyDescCreateBox")
  self.makeBtn = getglobal("LdentifyMakeBtn")
  getglobal("LdentifyTitleName"):SetText(GetS(2115))
end

function LdentifyView:Refresh()
  self:ShowListview(false)
  self:UpdateNum(1)
end

function LdentifyView:ShowListview(b)
  if b then
    self.listview:Show()
  else
    self.listview:Hide()
  end
end

function LdentifyView:GetListRealSize()
  return self.listview:GetRealWidth2(), self.listview:GetRealHeight2()
end

function LdentifyView:GetList()
  return self.listview
end

function LdentifyView:GetListView()
  return self.listview
end

function LdentifyView:GetModelView()
  return self.modelview
end

function LdentifyView:UpdateNum(num)
  getglobal("LdentifyMaterialNum"):SetText(GetS(2118) .. ":" .. num)
end

function LdentifyView:UpdateRuneInfo(data)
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

function LdentifyView:UpdateTableCell(cell, idx, runeDescNum)
  local title = getglobal(cell:GetName() .. "Title")
  local des = RuneSubSystem:getCurRuneDescByIndex(idx)
  if des then
    title:SetText(des or "")
  end
end

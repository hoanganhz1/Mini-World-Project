local MapEditBlockLibView = Class("MapEditBlockLibView", ClassList.UIBaseView)

function MapEditBlockLibView:Create(param)
  return ClassList.MapEditBlockLibView.new(param)
end

function MapEditBlockLibView:Init()
  print("MapEditBlockLibView:Init:")
  self.curLibrary = nil
  self.curLibraryType = 0
  self.curClassIndex = 1
  self.curCellIndex = -1
  self.cellList = {}
  self.leftTab = {}
  self.maxTabNum = 5
  for i = 1, 15 do
    local tabUI = "MapEditBlockLib" .. "Tabs" .. i
    if HasUIFrame(tabUI) then
      local tabBtn = getglobal(tabUI)
      tabBtn:SetPoint("top", "MapEditBlockLibTabsPlane", "top", 0, 20 + (i - 1) * 71)
      table.insert(self.leftTab, tabBtn)
    else
      break
    end
  end
  self.TickBtn = getglobal("MapEditBlockLibTickBtn")
  self.Tick = getglobal("MapEditBlockLibTickBtnTick")
  self.TickName = getglobal("MapEditBlockLibTickBtnName")
  self.OkBtn = getglobal("MapEditBlockLibOkBtn")
  self.blockListView = getglobal("MapEditBlockLibList")
end

function MapEditBlockLibView:Reset()
  print("MapEditBlockLibView:Reset:")
  for i = 1, 500 do
    if HasUIFrame(self.blockListView:GetName() .. "Item" .. i) then
      local node = getglobal(self.blockListView:GetName() .. "Item" .. i)
      if node then
        node:Hide()
      end
    end
  end
end

function MapEditBlockLibView:UpdateTabBtnState(curSelect)
  print("MapEditBlockLibView:UpdateTabBtnState: curSelect = ", curSelect)
  if self.curLibrary then
    self.curClassIndex = curSelect
    local y = 20
    for i = 1, #self.leftTab do
      local node = self.leftTab[i]
      if node then
        local checked = self:GetChild("Checked", node)
        local btnName = self:GetChild("Name", node)
        if self.curLibrary.Class and i <= #self.curLibrary.Class then
          node:Show()
          y = y + 71
          local TabBtnStrID = self.curLibrary.Class[i].TabBtnStrID
          if TabBtnStrID and 0 < TabBtnStrID then
            btnName:SetText(GetS(TabBtnStrID))
          end
          if i == curSelect then
            checked:Show()
            btnName:SetTextColor(76, 76, 76)
          else
            checked:Hide()
            btnName:SetTextColor(55, 54, 48)
          end
        else
          node:Hide()
        end
      end
    end
    y = 385 < y and y or 385
    self:GetChild("TabsPlane"):SetHeight(y)
    self.curCellIndex = -1
    self.cellList = self.curLibrary.Class[curSelect].defList
  end
end

function MapEditBlockLibView:UpdateListState(curSelect)
  print("MapEditBlockLibView:UpdateListState:curSelect = ", curSelect)
  local def = self.curLibrary.Class[self.curClassIndex].defList[curSelect]
  if def then
    local itemDef = ItemDefCsv:get(def.ID)
    if itemDef and itemDef.UnlockFlag > 0 then
      local unlock, hasUnlockInfo = isItemUnlockByItemId(itemDef.ID)
      if not unlock then
        ShowItemUnLockTips(hasUnlockInfo)
        return false
      end
    end
  end
  local cellItem = self.blockListView:cellAtIndex(self.curCellIndex - 1)
  if cellItem ~= nil then
    local checked = self:GetChild("Checked", cellItem)
    checked:Hide()
  end
  if 0 < curSelect then
    local node = self.blockListView:cellAtIndex(curSelect - 1)
    if node then
      local checked = self:GetChild("Checked", node)
      checked:Show()
      UpdateTipsFrame(def.Name, 0)
    end
  end
  self.curCellIndex = curSelect
  return true
end

function MapEditBlockLibView:UpdateSelectListState(index)
  print("MapEditBlockLibView:UpdateSelectListState: curSelect = ", self.selectList .. "Item" .. index .. "Checked")
  local checked = getglobal(self.selectList .. "Item" .. index .. "Checked")
  if not checked:IsShown() then
    checked:Show()
    return true
  else
    checked:Hide()
    return false
  end
end

function MapEditBlockLibView:UpdateTitle(titleName)
  print("MapEditBlockLibView:UpdateTitle: titleName = ", titleName)
  local title = self:GetChild("TitleFrameName")
  if title then
    title:SetText(titleName)
  end
end

function MapEditBlockLibView:UpdateView(isReplaceBlock)
  if isReplaceBlock == nil then
    isReplaceBlock = false
  end
  self.row = 9
  if isReplaceBlock then
    self.row = 6
  end
  if isReplaceBlock then
    getglobal("MapEditBlockLibSubTitle"):Show()
    getglobal("MapEditBlockLibBkgReplace"):Show()
    getglobal("MapEditBlockLibBlueLine"):Show()
    getglobal("MapEditBlockLibBkgBody"):SetWidth(534)
    getglobal("MapEditBlockLibList"):SetWidth(534)
    getglobal("MapEditBlockLibListPlane"):SetWidth(534)
    getglobal("MapEditBlockLibSelectList"):Show()
  else
    getglobal("MapEditBlockLibSubTitle"):Hide()
    getglobal("MapEditBlockLibBkgReplace"):Hide()
    getglobal("MapEditBlockLibBlueLine"):Hide()
    getglobal("MapEditBlockLibBkgBody"):SetWidth(772)
    getglobal("MapEditBlockLibList"):SetWidth(752)
    getglobal("MapEditBlockLibListPlane"):SetWidth(752)
    getglobal("MapEditBlockLibSelectList"):Hide()
  end
  self.selectList = "MapEditBlockLibSelectList"
  local selectListplane = self.selectList .. "Plane"
  local selectTemplate = "MapEditBlockLib_SelectTemplate"
  local typename = "Button"
  for i = 1, 60 do
    local name = self.selectList .. "Item" .. i
    if not HasUIFrame(name) then
      local item = UIFrameMgr:CreateFrameByTemplate(typename, name, selectTemplate, self.selectList)
      if item then
        x = (i - 1) % 2 * 84
        y = math.floor((i - 1) / 2) * 84
        item:SetPoint("topleft", selectListplane, "topleft", x, y)
        item:SetClientID(i)
        item:Hide()
      end
    else
      getglobal(name):Hide()
    end
  end
end

function MapEditBlockLibView:UpdateLibraryData(Library, LibraryType)
  print("MapEditBlockLibView:UpdateLibraryData:")
  print(Library)
  self.curLibrary = {}
  self.curLibrary = Library
  self.curLibraryType = LibraryType
  self.curClassIndex = 1
  self.curCellIndex = -1
end

function MapEditBlockLibView:UpdateReplaceBlock()
  local num = MapEditManager:GetCurAreaBlockNum()
  if 60 < num then
    num = 60
  end
  for i = 1, num do
    local itemName = self.selectList .. "Item" .. i
    local item = getglobal(itemName)
    item:Show()
    local iconName = itemName .. "Icon"
    local bockId = MapEditManager:GetCurAreaBlockIdByIndex(i - 1)
    local icon = getglobal(iconName)
    SetItemIcon(icon, bockId)
    icon:Show()
    local checked = getglobal(itemName .. "Checked")
    checked:Hide()
    if i == 1 then
      local checked = getglobal(self.selectList .. "Item" .. i .. "Checked")
      checked:Show()
    end
  end
  y = math.ceil(num / 2) * 84
  y = y > 332 and y or 332
  getglobal(self.selectList .. "Plane"):SetHeight(y)
end

function MapEditBlockLibView:ShowTickView(isShow)
  if isShow then
    self.TickBtn:Show()
  else
    self.TickBtn:Hide()
  end
end

function MapEditBlockLibView:UpdateTickView(tickShow, tickName)
  if tickShow then
    self.Tick:Show()
  else
    self.Tick:Hide()
  end
  if tickName then
    self.TickName:SetText(tickName)
  end
end

function MapEditBlockLibView:SetOkBtnStat(isEnable)
  if isEnable then
    self.OkBtn:Enable()
  else
    self.OkBtn:Disable()
  end
end

function MapEditBlockLibView:UpdateBlockCell(tabIndex, blockIndex)
  local blockIndex = blockIndex + 1
  local cell, uiIndex = self.blockListView:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local itemName = self.blockListView:GetName() .. "Item" .. uiIndex
    local templateName = "MapEditBlockLib_CellTemplate"
    local tableViewName = self.blockListView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  local blockDef = self.curLibrary.Class[tabIndex].defList[blockIndex]
  self:UpdateBlockCellUI(blockIndex, blockDef, cell)
  return cell
end

function MapEditBlockLibView:UpdateBlockCellUI(blockIndex, blockDef, cell)
  local icon = self:GetChild("Icon", cell)
  if icon and blockDef and blockDef.SetIconFunc then
    blockDef:SetIconFunc(icon)
  end
  local itemDef = ItemDefCsv:get(blockDef.ID)
  local checked = self:GetChild("Checked", cell)
  if itemDef.UnlockFlag > 0 and not isItemUnlockByItemId(itemDef.ID) then
    icon:SetGray(true)
    if checked ~= nil then
      checked:Hide()
    end
  else
    icon:SetGray(false)
    if checked ~= nil then
      if self.curCellIndex == blockIndex then
        checked:Show()
      else
        checked:Hide()
      end
    end
  end
end

function MapEditBlockLibView:UpdatePartListView()
  local listViewDef = {}
  if self.row == 6 then
    listViewDef.width = 534
    listViewDef.height = self.blockListView:GetRealHeight2()
  else
    listViewDef.width = 752
    listViewDef.height = self.blockListView:GetRealHeight2()
  end
  self.blockListView:initData(listViewDef.width, listViewDef.height, 0, self.row)
end

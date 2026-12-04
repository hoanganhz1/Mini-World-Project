local DeveloperParticleLibView = Class("DeveloperParticleLibView", ClassList.UIBaseView)

function DeveloperParticleLibView:Create(param)
  return ClassList.DeveloperParticleLibView.new(param)
end

function DeveloperParticleLibView:Init()
  print("DeveloperParticleLibView:Init:")
  self.curLibrary = nil
  self.curClassIndex = 1
  self.curItemIndex = 0
  getglobal("DeveloperParticleLibTitleFrameName"):SetText(GetS(15386))
  self.tableView = getglobal("DeveloperParticleLibList")
  self.leftTab = {}
  self.maxTabNum = 5
  for i = 1, 15 do
    local tabUI = "DeveloperParticleLib" .. "Tabs" .. i
    if HasUIFrame(tabUI) then
      local tabBtn = getglobal(tabUI)
      tabBtn:SetPoint("top", "DeveloperParticleLibTabsPlane", "top", 0, 20 + (i - 1) * 71)
      table.insert(self.leftTab, tabBtn)
    else
      break
    end
  end
  self.showbkg = getglobal("DeveloperParticleLibStageShowBkg")
  self.bkgEffect = getglobal("DeveloperParticleLibStageBkgEffect")
  self.LoopIcon = getglobal("DeveloperParticleLibStageLoopIcon")
  self.LoopTxt = getglobal("DeveloperParticleLibStageLoopTxt")
end

function DeveloperParticleLibView:UpdateView(LibraryType)
  print("DeveloperParticleLibView:UpdateView(", LibraryType)
  if LibraryType == 13 then
    getglobal("DeveloperParticleLibTitleFrameName"):SetText(GetS(101000))
  else
    getglobal("DeveloperParticleLibTitleFrameName"):SetText(GetS(15386))
  end
end

function DeveloperParticleLibView:Reset()
  print("DeveloperParticleLibView:Reset:")
  self:ReloadTableView(0)
  self:PlayEffect(0)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self.bkgEffect:detachActorBody()
  else
  end
end

function DeveloperParticleLibView:UpdateTabBtnState(curSelect)
  print("DeveloperParticleLibView:UpdateTabBtnState: curSelect = ", curSelect)
  if self.curLibrary then
    self:PlayEffect(0)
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
          else
            checked:Hide()
          end
        else
          node:Hide()
        end
      end
    end
    y = 385 < y and y or 385
    self:GetChild("TabsPlane"):SetHeight(y)
    self:ReloadTableView(curSelect)
  end
end

function DeveloperParticleLibView:UpdateListState(curSelect)
  print("DeveloperParticleLibView:UpdateListState:curSelect = ", curSelect)
  local cellItem = self.tableView:cellAtIndex(self.curItemIndex - 1)
  if cellItem ~= nil then
    local checked = self:GetChild("Checked", cellItem)
    checked:Hide()
  end
  if 0 < curSelect then
    local node = self.tableView:cellAtIndex(curSelect - 1)
    if node then
      local checked = self:GetChild("Checked", node)
      checked:Show()
      local def = self.curLibrary.Class[self.curClassIndex].defList[curSelect]
      UpdateTipsFrame(def.Name, 0)
      if def.isUIlibrary == true then
        self.showbkg:SetTexture(def.iconPath, true)
        self:ShowOrHideLoopIcon(-1)
        self.showbkg:Show()
      else
        self.showbkg:Hide()
        self:PlayEffect(curSelect)
        self:ShowOrHideLoopIcon(def.PlayMode)
      end
    end
  end
  self.curItemIndex = curSelect
end

function DeveloperParticleLibView:PlayEffect(curSelect)
  print("DeveloperParticleLibView:PlayEffect: curSelect = ", curSelect)
  local curItemIndex = self.curItemIndex
  local EffectName = self:getEffectNameByIndex(curItemIndex)
  if EffectName then
    print("111:EffectName = ", EffectName)
    local fullPath = GetValidEffectPath(EffectName)
    if gFunc_isFileExist(fullPath) then
      self.bkgEffect:deleteBackgroundEffect(fullPath)
    end
  end
  if 0 < curSelect then
    EffectName = self:getEffectNameByIndex(curSelect)
    if EffectName then
      print("222:EffectName = ", EffectName)
      local fullPath = GetValidEffectPath(EffectName)
      if gFunc_isFileExist(fullPath) then
        self.bkgEffect:addBackgroundEffect(fullPath, 0, 20, 50)
      else
        ShowGameTips(GetS(15387), 3)
      end
    end
  end
end

function DeveloperParticleLibView:ShowOrHideLoopIcon(PlayMode)
  print("ShowOrHideLoopIcon, PlayMode = ", PlayMode)
  self.LoopIcon:Hide()
  self.LoopTxt:Hide()
  if PlayMode and 0 < PlayMode then
    if PlayMode == 1 then
      self.LoopIcon:Show()
      self.LoopTxt:Show()
    elseif PlayMode == 2 then
    elseif PlayMode == 3 then
    end
  end
end

function DeveloperParticleLibView:getEffectNameByIndex(nIndex)
  local curClassIndex = self.curClassIndex
  print("getEffectNameByIndex: nIndex = ", nIndex)
  print("curClassIndex = ", curClassIndex)
  if nIndex and 0 < nIndex and self.curLibrary and self.curLibrary.Class[curClassIndex] and self.curLibrary.Class[curClassIndex].defList[nIndex] then
    local defStruct = self.curLibrary.Class[curClassIndex].defList[nIndex]
    if defStruct then
      print("defStruct.EffectName = ", defStruct.EffectName)
      local path = defStruct.EffectName
      return path
    end
  end
  return nil
end

function DeveloperParticleLibView:UpdateLibraryData(Library)
  print("DeveloperParticleLibView:UpdateLibraryData:")
  print(Library)
  self.curLibrary = {}
  self.curLibrary = Library
  self.curClassIndex = 1
  self.curItemIndex = 0
end

local table_data = {}
local last_index = -1
local view_name = "DeveloperParticleLibList"
local cell_tmpl = "DeveloperParticleLib_CellTemplate"
local cell_rows, cell_cols = 4, 5
local cell_width, cell_height = 84, 84

function DeveloperParticleLibView:ReloadTableView(selIndex)
  local tableview = getglobal(view_name)
  last_index = -1
  local classdata = self.curLibrary.Class[selIndex]
  table_data = classdata == nil and {} or classdata.defList
  local controller = GetInst("UIManager"):GetCtrl("DeveloperParticleLib")
  if controller ~= nil then
    controller.model:SetCurSelectID(0)
  end
  tableview:initData(350, 374, cell_cols, cell_rows)
  tableview:setCurOffsetY(0)
end

local function ResetCellItemData(cellItem, index)
  local cellname = cellItem:GetName()
  local datainfo = table_data[index + 1]
  local itemIcon = getglobal(cellname .. "Icon")
  if datainfo.SetIconFunc then
    datainfo:SetIconFunc(itemIcon)
  end
  getglobal(cellname .. "Index"):SetText(index + 1)
  local itemCheck = getglobal(cellname .. "Checked")
  if itemCheck ~= nil then
    if index == last_index then
      itemCheck:Show()
    else
      itemCheck:Hide()
    end
  end
end

function DeveloperParticleLibList_tableCellAtIndex(tableview, idx)
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    local cell_name = view_name .. "Item" .. uiidx
    cell = UIFrameMgr:CreateFrameByTemplate("Button", cell_name, cell_tmpl, view_name)
  else
    cell:Show()
  end
  ResetCellItemData(cell, idx)
  return cell
end

function DeveloperParticleLibList_numberOfCellsInTableView(tableview)
  return #table_data
end

function DeveloperParticleLibList_tableCellSizeForIndex(tableview, idx)
  local colidx = math.mod(idx, cell_rows)
  return 1 + colidx * cell_width, 2, cell_width, cell_height
end

function DeveloperParticleLibList_tableCellWillRecycle(tableview, cell)
  if cell then
    cell:Hide()
  end
end

local ResourceCenterPluginPkgImportSelectView = Class("ResourceCenterPluginPkgImportSelectView", ClassList.UIBaseView)

function ResourceCenterPluginPkgImportSelectView:Create(param)
  return ClassList.ResourceCenterPluginPkgImportSelectView.new(param)
end

function ResourceCenterPluginPkgImportSelectView:GetSearchInputText()
  local input = getglobal("ResourceCenterPluginPkgImportSelectContentBottomSearchEdit"):GetText()
  return input
end

function ResourceCenterPluginPkgImportSelectView:UpdateSearchInput(roleMaxCount, mapMaxCount)
  local input = getglobal("ResourceCenterPluginPkgImportSelectContentBottomSearchEdit"):GetText()
  if input == nil or input == "" then
    ShowGameTips(GetS(21739), 3)
    return
  end
  input = LuaReomve(input, " ")
  input = LuaReomve(input, "\r")
  input = LuaReomve(input, "\n")
  if CheckFilterString(input) and not getglobal("ResourceCenterPluginPkgImportSelectContentBottomSearchBtn"):IsShown() then
    return
  end
  if not CanUseNet() then
    return
  end
end

function ResourceCenterPluginPkgImportSelectView:GetSearchInputText()
  local input = getglobal("ResourceCenterPluginPkgImportSelectContentBottomSearchEdit"):GetText()
  return input
end

function ResourceCenterPluginPkgImportSelectView:SetDelBtnState(state)
  local delBtn = self:GetChild("ContentBottomSearchDelBtn")
  if state then
    delBtn:Show()
  else
    getglobal("ResourceCenterPluginPkgImportSelectContentBottomSearchEdit"):Clear()
    delBtn:Hide()
  end
end

function ResourceCenterPluginPkgImportSelectView:SelectEnter(id)
  if id == nil then
    return
  end
  local ui = getglobal("ResourceCenterPluginPkgImportSelectContentBottomSelectContentItem" .. id)
  if ui then
    local enter = getglobal("ResourceCenterPluginPkgImportSelectContentBottomSelectContentItem" .. id .. "EnterBg")
    if enter ~= nil then
      enter:Show()
    end
    local txt = getglobal("ResourceCenterPluginPkgImportSelectContentBottomSelectContentItem" .. id .. "Text")
    if txt ~= nil then
      txt:SetTextColor(255, 255, 255)
    end
  end
end

function ResourceCenterPluginPkgImportSelectView:SelectLeave(id)
  if id == nil then
    return
  end
  local ui = getglobal("ResourceCenterPluginPkgImportSelectContentBottomSelectContentItem" .. id)
  if ui then
    local enter = getglobal("ResourceCenterPluginPkgImportSelectContentBottomSelectContentItem" .. id .. "EnterBg")
    if enter ~= nil then
      enter:Hide()
    end
    local txt = getglobal("ResourceCenterPluginPkgImportSelectContentBottomSelectContentItem" .. id .. "Text")
    if txt ~= nil then
      txt:SetTextColor(185, 185, 185)
    end
  end
end

function ResourceCenterPluginPkgImportSelectView:UpdateSelectContent(CurType, hide)
  if getglobal("ResourceCenterPluginPkgImportSelectContentBottomSelectContent"):IsShown() or hide == true then
    getglobal("ResourceCenterPluginPkgImportSelectContentBottomSelectContent"):Hide()
    getglobal("ResourceCenterPluginPkgImportSelectContentBottomSelectTopIconUp"):Hide()
    getglobal("ResourceCenterPluginPkgImportSelectContentBottomSelectTopIconDown"):Show()
    getglobal("ResourceCenterPluginPkgImportSelectContentBottomSelect"):SetHeight(46)
  else
    getglobal("ResourceCenterPluginPkgImportSelectContentBottomSelectContent"):Show()
    getglobal("ResourceCenterPluginPkgImportSelectContentBottomSelectTopIconDown"):Hide()
    getglobal("ResourceCenterPluginPkgImportSelectContentBottomSelectTopIconUp"):Show()
    getglobal("ResourceCenterPluginPkgImportSelectContentBottomSelect"):SetHeight(self.selectHeight)
    for index = 1, self.define.SelectNum do
      local ui = getglobal("ResourceCenterPluginPkgImportSelectContentBottomSelectContentItem" .. index)
      if ui ~= nil and ui:IsShown() then
        if index == CurType then
          self:SelectEnter(index)
        else
          self:SelectLeave(index)
        end
      end
    end
  end
end

function ResourceCenterPluginPkgImportSelectView:InitSelectContent()
  local has = 0
  for index = 1, self.define.SelectNum do
    local ui = getglobal("ResourceCenterPluginPkgImportSelectContentBottomSelectContentItem" .. index)
    if ui ~= nil then
      ui:Show()
      local txt = getglobal("ResourceCenterPluginPkgImportSelectContentBottomSelectContentItem" .. index .. "Text")
      if txt ~= nil and self.define.SelectTypeName[index] ~= nil then
        txt:SetText(self.define.SelectTypeName[index])
        has = has + 1
      else
        ui:Hide()
      end
    end
  end
  self.selectHeight = has * 50 + 46
end

function ResourceCenterPluginPkgImportSelectView:ResetCellItemData(cellItem, index)
  local cellname = cellItem:GetName()
  self.listData = self.listData or {}
  if index > self.listItemNum or self.listData[(index - 1) * 3 + 1] == nil then
    cellItem:Hide()
    return
  end
  cellItem:Show()
  for i = 1, 3 do
    local gridIndex = (index - 1) * 3 + i
    local girdItemName = cellname .. "Grid" .. i
    local grid = getglobal(girdItemName)
    local data = self.listData[gridIndex]
    if data == nil then
      grid:Hide()
    else
      grid:Show()
      grid:SetClientString(data.worldid)
      self:InitListItem(data, girdItemName, gridIndex == self.selectId)
    end
  end
end

function ResourceCenterPluginPkgImportSelectView:InitListItem(data, cellname, IsSelect)
  local image = getglobal(cellname .. "Image")
  local name = getglobal(cellname .. "MessageName")
  local tipText = getglobal(cellname .. "TipText")
  local selectd = getglobal(cellname .. "Selected")
  local huires = Snapshot:getSnapshotTexture(data.worldid)
  image:SetTextureHuires(huires)
  name:SetText(data.worldname)
  tipText:SetText(self.define.MapTypeName[data.worldtype + 1] or "\230\156\170\231\159\165")
  if IsSelect then
    selectd:Show()
  else
    selectd:Hide()
  end
end

function ResourceCenterPluginPkgImportSelectView:UpdatePartCell(tableView, idx)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    local cell_name = "ResourceCenterPluginPkgImportSelectContentBottomListViewItem" .. idx
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", cell_name, "PluginPkgGridTem", tableView:GetName())
  else
    cell:Show()
  end
  self:ResetCellItemData(cell, idx)
  return cell
end

function ResourceCenterPluginPkgImportSelectView:GetPartCellCount()
  return self.listItemNum or 0
end

function ResourceCenterPluginPkgImportSelectView:GetPartCellSize(index)
  return 0, 0, 800, 165
end

function ResourceCenterPluginPkgImportSelectView:RefreshList(datas)
  self.selectId = -1
  self.listData = datas
  local num = #datas / 3 + 1
  local tableview = getglobal("ResourceCenterPluginPkgImportSelectContentBottomListView")
  local page = tableview:GetCurPageIndex() - 1
  page = page < 0 and 0 or page
  if num >= self.listItemNum then
    self.listItemNum = num
  end
  if page <= 0 then
    for uindex = 0, 4 do
      tableview:updateCellAtIndex(uindex)
    end
  end
  self.listItemNum = num
  tableview:scrollTo(-1)
end

function ResourceCenterPluginPkgImportSelectView:RefreshSelect(id, gridId)
  self.selectId = id * 3 + gridId
  for uindex = id - 3, id + 4 do
    if 0 <= uindex and uindex <= self.listItemNum then
      getglobal("ResourceCenterPluginPkgImportSelectContentBottomListView"):updateCellAtIndex(uindex)
    end
  end
end

function ResourceCenterPluginPkgImportSelectView:UpdateSelectTop(id)
  if id == nil then
    return
  end
  local txt = self.define.SelectTypeName[id]
  if txt ~= nil then
    getglobal("ResourceCenterPluginPkgImportSelectContentBottomSelectTopText"):SetText(txt)
    return true
  end
  return false
end

function ResourceCenterPluginPkgImportSelectView:InitList(datas)
  if datas == nil then
    return
  end
  self.listData = datas
  self.listItemNum = #datas / 3 + 1
  self.selectId = -1
  local line = math.ceil(self.listItemNum / 3) + 1
  getglobal("ResourceCenterPluginPkgImportSelectContentBottomListView"):initData(888, 400, 3, 1, true)
  getglobal("ResourceCenterPluginPkgImportSelectContentBottomListView"):scrollTo(-1)
end

function ResourceCenterPluginPkgImportSelectView:Init()
  self.selectId = -1
  self:InitSelectContent()
end

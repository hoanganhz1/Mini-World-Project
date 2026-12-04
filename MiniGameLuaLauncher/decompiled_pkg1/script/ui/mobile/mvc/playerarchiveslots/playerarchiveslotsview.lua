local PlayerArchiveSlotsView = Class("PlayerArchiveSlotsView", ClassList.UIBaseView)

function PlayerArchiveSlotsView:Create(param)
  return ClassList.PlayerArchiveSlotsView.new(param)
end

function PlayerArchiveSlotsView:TransTime(time)
  local time = os.date("%Y/%m/%d    %H:%M:%S", time)
  return time or ""
end

function PlayerArchiveSlotsView:GetHour(num)
  if num == nil then
    return
  end
  num = num / 3600
  local ret = tonumber(string.format("%0.2f", num))
  if ret <= 0 then
    return 0.1
  end
  return ret
end

function PlayerArchiveSlotsView:InitListItemData(data, index, cellname)
  if data == nil then
    return
  end
  local cell = getglobal(cellname)
  if cell == nil then
    return
  end
  local leftImage = getglobal(cellname .. "LeftImg")
  local leftTime = getglobal(cellname .. "LeftTime")
  local centerName = getglobal(cellname .. "CenterName")
  local centerPlayerTime = getglobal(cellname .. "CenterPlayTime")
  if data.author == AccountManager:getUin() and Snapshot:isSnapshotTextureExist(data.owid) then
    local huires = Snapshot:getSnapshotTexture(data.owid)
    leftImage:SetTextureHuires(huires)
  else
    local owid = data.owid
    local fileName = GetArchivePngName(owid)
    leftImage:ReleaseTexture(fileName)
    if gFunc_isStdioFileExist(fileName) then
      leftImage:SetTexture(fileName)
    else
      local function callBack()
        local curCell = getglobal(cellname)
        
        if curCell then
          local curCellImage = getglobal(cellname .. "LeftImg")
          curCellImage:ReleaseTexture(fileName)
          if gFunc_isStdioFileExist(fileName) then
            local curOwid = curCell:GetClientString()
            if tostring(owid) == curOwid then
              curCellImage:SetTexture(fileName)
            end
          end
        end
      end
      
      ArchiveDownloadPng(data.owid, callBack)
      leftImage:SetTexture("ui/snap_empty.png")
    end
  end
  leftTime:SetText(self:TransTime(data.lastTime))
  centerName:SetText(data.name or "unknown")
  centerPlayerTime:SetText(GetS(34640, self:GetHour(data.playTime) or "unknown"))
  if self.IsManage == true then
    self:ShowCheckMask(cellname, self.checkData[tostring(data.owid) or ""])
    self:ItemRightBtsShow(cellname, false)
    local label = getglobal(cellname .. "Label")
    if data.uploadFlag == true then
      label:Show()
    else
      label:Hide()
    end
  else
    self:HideCheckMask(cellname)
    self:ItemRightBtsShow(cellname, true)
    if data.uploadFlag == true then
      self:ItemCancelBtShow(cellname)
    else
      self:ItemUploadBtShow(cellname)
    end
  end
end

function PlayerArchiveSlotsView:ItemRightBtsShow(cellname, flag)
  local trashBt = getglobal(cellname .. "RightTrash")
  local cancelBt = getglobal(cellname .. "RightCancel")
  local uploadBt = getglobal(cellname .. "RightUpload")
  if flag then
    trashBt:Show()
    cancelBt:Show()
    uploadBt:Show()
  else
    trashBt:Hide()
    uploadBt:Hide()
    cancelBt:Hide()
  end
end

function PlayerArchiveSlotsView:ItemCancelBtShow(cellname)
  local cancelBt = getglobal(cellname .. "RightCancel")
  local uploadBt = getglobal(cellname .. "RightUpload")
  local label = getglobal(cellname .. "Label")
  cancelBt:Show()
  uploadBt:Hide()
  label:Show()
end

function PlayerArchiveSlotsView:ItemUploadBtShow(cellname)
  local cancelBt = getglobal(cellname .. "RightCancel")
  local uploadBt = getglobal(cellname .. "RightUpload")
  local label = getglobal(cellname .. "Label")
  cancelBt:Hide()
  uploadBt:Show()
  label:Hide()
end

function PlayerArchiveSlotsView:ItemBtShow(name, upload)
  local cell = self.nameToCell[name]
  if cell == nil then
    return
  end
  local cellname = cell:GetName()
  if upload == true then
    self:ItemUploadBtShow(cellname)
  else
    self:ItemCancelBtShow(cellname)
  end
end

function PlayerArchiveSlotsView:SelectAll()
  for index = 1, self.MaxListItemNum do
    self:ItemCheckByIndex(index)
  end
end

function PlayerArchiveSlotsView:ShowCheckMaskByIndex(index, check, index2)
  local ui = getglobal("PlayerArchiveSlotsContentMiddleListViewItem" .. index .. "Grid" .. index2 .. "CheckMask")
  if ui then
    ui:Show()
    if check == true then
      self:ItemCheckByIndex(index, index2)
    else
      self:ItemUnCheckByIndex(index, index2)
    end
  end
end

function PlayerArchiveSlotsView:ShowCheckMask(cellname, check)
  local ui = getglobal(cellname .. "CheckMask")
  if ui then
    ui:Show()
    if check == true then
      self:ItemCheck(cellname)
    else
      self:ItemUnCheck(cellname)
    end
  end
end

function PlayerArchiveSlotsView:HideCheckMask(cellname)
  local ui = getglobal(cellname .. "CheckMask")
  if ui then
    ui:Hide()
  end
end

function PlayerArchiveSlotsView:HideCheckMaskByIndex(index, index2)
  local ui = getglobal("PlayerArchiveSlotsContentMiddleListViewItem" .. index .. "Grid" .. index2 .. "CheckMask")
  if ui then
    ui:Hide()
  end
end

function PlayerArchiveSlotsView:ItemUnCheck(cellname)
  local unCheck = getglobal(cellname .. "CheckMaskUnCheckBt")
  local check = getglobal(cellname .. "CheckMaskCheckBt")
  if unCheck then
    unCheck:Show()
  end
  if check then
    check:Hide()
  end
end

function PlayerArchiveSlotsView:ItemCheck(cellname)
  local unCheck = getglobal(cellname .. "CheckMaskUnCheckBt")
  local check = getglobal(cellname .. "CheckMaskCheckBt")
  if unCheck then
    unCheck:Hide()
  end
  if check then
    check:Show()
  end
end

function PlayerArchiveSlotsView:ItemCheckByName(name)
  local cell = self.nameToCell[name]
  if cell == nil or cell:IsShown() == false then
    return
  end
  local cellname = cell:GetName()
  self:ItemCheck(cellname)
end

function PlayerArchiveSlotsView:ItemUnCheckByIndex(index, index2)
  local unCheck = getglobal("PlayerArchiveSlotsContentMiddleListViewItem" .. index .. "Grid" .. index2 .. "CheckMaskUnCheckBt")
  local check = getglobal("PlayerArchiveSlotsContentMiddleListViewItem" .. index .. "Grid" .. index2 .. "CheckMaskCheckBt")
  if unCheck then
    unCheck:Show()
  end
  if check then
    check:Hide()
  end
end

function PlayerArchiveSlotsView:ItemCheckByIndex(index, index2)
  local unCheck = getglobal("PlayerArchiveSlotsContentMiddleListViewItem" .. index .. "Grid" .. index2 .. "CheckMaskUnCheckBt")
  local check = getglobal("PlayerArchiveSlotsContentMiddleListViewItem" .. index .. "Grid" .. index2 .. "CheckMaskCheckBt")
  if unCheck then
    unCheck:Hide()
  end
  if check then
    check:Show()
  end
end

function PlayerArchiveSlotsView:ResetListData(datas)
  self.datas = datas
  local num = #self.datas
  self.ListItemNum = num
  if self.ListItemNum > self.MaxListItemNum then
    self.MaxListItemNum = self.ListItemNum
  end
end

function PlayerArchiveSlotsView:InitList(datas, IsManage, CheckData)
  self:ResetListData(datas)
  self.IsManage = IsManage
  self.checkData = CheckData
  local num = #self.datas
  local line = math.ceil(num / 2) + 1
  getglobal("PlayerArchiveSlotsContentMiddleListView"):initData(1080, 450, 4, 1, true)
  getglobal("PlayerArchiveSlotsContentMiddleListView"):scrollTo(-1)
end

function PlayerArchiveSlotsView:ResetCellItemData(cellItem, index)
  cellItem:Show()
  local cellname = cellItem:GetName()
  self.datas = self.datas or {}
  local data = self.datas[index * 2 + 1]
  local conItem1 = getglobal(cellname .. "Grid1")
  if data == nil then
    conItem1:Hide()
  else
    conItem1:Show()
    self:InitListItemData(data, index * 2 + 1, cellname .. "Grid1")
    conItem1:SetClientString(data.owid or "")
    self.nameToCell["" .. data.owid] = conItem1
  end
  local conItem2 = getglobal(cellname .. "Grid2")
  data = self.datas[index * 2 + 2]
  if data == nil then
    conItem2:Hide()
  else
    conItem2:Show()
    self:InitListItemData(data, index * 2 + 2, cellname .. "Grid2")
    conItem2:SetClientString(data.owid or "")
    self.nameToCell["" .. data.owid] = conItem2
  end
end

function PlayerArchiveSlotsView:UpdatePartCell(tableView, idx)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    local cell_name = "PlayerArchiveSlotsContentMiddleListViewItem" .. idx
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", cell_name, "ArchiveTemContainer", tableView:GetName())
    table.insert(self.cells, cell)
  else
    cell:Show()
  end
  self:ResetCellItemData(cell, idx - 1)
  return cell
end

function PlayerArchiveSlotsView:GetPartCellCount()
  local num = self.ListItemNum or 0
  if num <= 0 then
    return 0
  end
  if num <= 2 then
    return 1
  else
    return num / 2 + 1
  end
end

function PlayerArchiveSlotsView:GetPartCellSize(index)
  return 5, 0, 1072, 140
end

function PlayerArchiveSlotsView:RemoveCell(datas, index)
  self.datas = datas
  local num = #self.datas
  if num > self.ListItemNum then
    self.ListItemNum = num
  end
  self:refreshItem(index)
  self.ListItemNum = num
end

function PlayerArchiveSlotsView:refreshItem(begin)
  local tableview = getglobal("PlayerArchiveSlotsContentMiddleListView")
  tableview:initData(1080, 450, 4, 1, true)
end

function PlayerArchiveSlotsView:ShowManage()
  getglobal("PlayerArchiveSlotsContentBottomNotManage"):Hide()
  getglobal("PlayerArchiveSlotsContentBottomManage"):Show()
end

function PlayerArchiveSlotsView:HideManage()
  getglobal("PlayerArchiveSlotsContentBottomNotManage"):Show()
  getglobal("PlayerArchiveSlotsContentBottomManage"):Hide()
end

function PlayerArchiveSlotsView:CheckMaskShow(checkData)
  self.IsManage = true
  self.checkData = checkData
  self:refreshItem()
end

function PlayerArchiveSlotsView:CheckMaskHide()
  self.IsManage = false
  self:refreshItem()
end

function PlayerArchiveSlotsView:UpdateSelectTop(id, txt, name)
  if id == nil then
    return
  end
  if txt ~= nil then
    local ui = getglobal("PlayerArchiveSlotsContentTop" .. name .. "TopText")
    if ui then
      ui:SetText(txt)
      return true
    end
  end
  return false
end

function PlayerArchiveSlotsView:UpdateSelectContent(CurType, hide, name, num)
  if getglobal("PlayerArchiveSlotsContentTop" .. name .. "Content"):IsShown() or hide == true then
    getglobal("PlayerArchiveSlotsContentTop" .. name .. "Content"):Hide()
    getglobal("PlayerArchiveSlotsContentTop" .. name .. "TopIconUp"):Hide()
    getglobal("PlayerArchiveSlotsContentTop" .. name .. "TopIconDown"):Show()
    getglobal("PlayerArchiveSlotsContentTop" .. name):SetHeight(46)
  else
    getglobal("PlayerArchiveSlotsContentTop" .. name .. "Content"):Show()
    getglobal("PlayerArchiveSlotsContentTop" .. name .. "TopIconDown"):Hide()
    getglobal("PlayerArchiveSlotsContentTop" .. name .. "TopIconUp"):Show()
    getglobal("PlayerArchiveSlotsContentTop" .. name):SetHeight(self.selectHeight[name])
    for index = 1, num do
      local ui = getglobal("PlayerArchiveSlotsContentTop" .. name .. "ContentItem" .. index)
      if ui ~= nil and ui:IsShown() then
        if index == CurType then
          self:SelectEnter(index, name)
        else
          self:SelectLeave(index, name)
        end
      end
    end
  end
end

function PlayerArchiveSlotsView:SelectEnter(id, name)
  if id == nil then
    return
  end
  local ui = getglobal("PlayerArchiveSlotsContentTop" .. name .. "ContentItem" .. id)
  if ui then
    local enter = getglobal("PlayerArchiveSlotsContentTop" .. name .. "ContentItem" .. id .. "EnterBg")
    if enter ~= nil then
      enter:Show()
    end
    local txt = getglobal("PlayerArchiveSlotsContentTop" .. name .. "ContentItem" .. id .. "Text")
    if txt ~= nil then
      txt:SetTextColor(255, 255, 255)
    end
  end
end

function PlayerArchiveSlotsView:SelectLeave(id, name)
  if id == nil then
    return
  end
  local ui = getglobal("PlayerArchiveSlotsContentTop" .. name .. "ContentItem" .. id)
  if ui then
    local enter = getglobal("PlayerArchiveSlotsContentTop" .. name .. "ContentItem" .. id .. "EnterBg")
    if enter ~= nil then
      enter:Hide()
    end
    local txt = getglobal("PlayerArchiveSlotsContentTop" .. name .. "ContentItem" .. id .. "Text")
    if txt ~= nil then
      txt:SetTextColor(185, 185, 185)
    end
  end
end

function PlayerArchiveSlotsView:AddValue(upload, max)
  if not PlayerArchiveSlotsHaveSetArchiveInfo() then
    getglobal("PlayerArchiveSlotsContentBottomNotManageNum"):SetText("--/--")
    return
  end
  getglobal("PlayerArchiveSlotsContentBottomNotManageNum"):SetText("" .. upload .. "/" .. max)
end

function PlayerArchiveSlotsView:UpdateView()
  if self.ListItemNum == nil or self.ListItemNum <= 0 then
    getglobal("PlayerArchiveSlotsContentMiddleEmpty"):Show()
  else
    getglobal("PlayerArchiveSlotsContentMiddleEmpty"):Hide()
  end
end

function PlayerArchiveSlotsView:RefreshContent(show)
  if show then
    getglobal("PlayerArchiveSlotsContentTopSelect"):Show()
    getglobal("PlayerArchiveSlotsContentTopSortSelect"):Show()
    getglobal("PlayerArchiveSlotsContentBottomNotManageManageBt"):Show()
  else
    getglobal("PlayerArchiveSlotsContentTopSelect"):Hide()
    getglobal("PlayerArchiveSlotsContentTopSortSelect"):Hide()
    getglobal("PlayerArchiveSlotsContentBottomNotManageManageBt"):Hide()
  end
end

function PlayerArchiveSlotsView:InitSelectContent()
  function InitSelect(uiName, select, num, types)
    local has = 0
    
    for index = 1, num do
      local ui = getglobal(uiName .. index)
      if ui ~= nil then
        ui:Show()
        local txt = getglobal(uiName .. index .. "Text")
        if txt ~= nil and types[index] ~= nil then
          txt:SetText(types[index])
          has = has + 1
        else
          ui:Hide()
        end
      end
    end
    self.selectHeight[select] = has * 40 + 46
  end
  
  InitSelect("PlayerArchiveSlotsContentTopSelectContentItem", "Select", self.define.SelectNum, self.define.SelectTypeName)
  InitSelect("PlayerArchiveSlotsContentTopSortSelectContentItem", "SortSelect", self.define.SortSelectNum, self.define.SortSelectTypeName)
  getglobal("PlayerArchiveSlotsContentTopSortSelectTopText"):SetText(GetS(524))
end

function PlayerArchiveSlotsView:InitContent()
  getglobal("PlayerArchiveSlotsContentBg"):SetPoint("center", "PlayerArchiveSlotsContent", "center", -1, 0)
end

function PlayerArchiveSlotsView:Init()
  self.selectHeight = {}
  self.cells = {}
  self.nameToCell = {}
  self.MaxListItemNum = 0
  self:InitSelectContent()
  self:InitContent()
end

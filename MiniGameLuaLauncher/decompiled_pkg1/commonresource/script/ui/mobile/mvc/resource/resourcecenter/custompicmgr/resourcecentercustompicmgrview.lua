local ResourceCenterCustomPicMgrView = Class("ResourceCenterCustomPicMgrView", ClassList.UIBaseView)

function ResourceCenterCustomPicMgrView:Create(param)
  return ClassList.ResourceCenterCustomPicMgrView.new(param)
end

function ResourceCenterCustomPicMgrView:Init(param)
  self.DetailFrame = self:GetChild("DetailFrame", self.root)
  self.TextureBg = self:GetChild("TextureBg", self.DetailFrame)
  self.TextureView = self:GetChild("TextureView", self.DetailFrame)
  self.DetailFrameTitle = self:GetChild("Title", self.DetailFrame)
  self.DetailFrameLine = self:GetChild("Line", self.DetailFrame)
  self.DetailFrameEmptyIcon = self:GetChild("EmptyIcon", self.DetailFrame)
  self.DetailFrameEmptyTips = self:GetChild("EmptyTips", self.DetailFrame)
  self.DetailFrameDesc = self:GetChild("Desc", self.DetailFrame)
  self.DescName = self:GetChild("Name", self.DetailFrameDesc)
  self.DescType = self:GetChild("Type", self.DetailFrameDesc)
  self.DescAuthor = self:GetChild("Author", self.DetailFrameDesc)
  self.DescStatus = self:GetChild("Status", self.DetailFrameDesc)
  self.PicList = self:GetChild("PicList", self.root)
  self.PicListBox = self:GetChild("Box", self.PicList)
  self.UploadBtn = self:GetChild("UploadBtn", self.PicList)
  self.FolderTitle = self:GetChild("FolderTitle", self.PicList)
  self.FolderName = self:GetChild("Name", self.FolderTitle)
  self.FolderModifyBtn = self:GetChild("ModifyBtn", self.FolderTitle)
  self.FolderDelBtn = self:GetChild("DelBtn", self.FolderTitle)
  self.CreateBoardBtn = self:GetChild("CreateBoardBtn", self.FolderTitle)
  self.ImportModelBtn = self:GetChild("ImportModelBtn", self.FolderTitle)
  self.ManageFrame = self:GetChild("ManageFrame", self.PicList)
  self.ManageBtn = self:GetChild("ManageBtn", self.ManageFrame)
  self.AllBtn = self:GetChild("AllBtn", self.ManageFrame)
  self.CancelBtn = self:GetChild("CancelBtn", self.ManageFrame)
  self.OperateFrame = self:GetChild("OperateFrame", self.root)
  self.OperateTips = self:GetChild("Tips", self.OperateFrame)
  self.MoveBtn = self:GetChild("MoveBtn", self.OperateFrame)
  self.DelBtn = self:GetChild("DelBtn", self.OperateFrame)
  self.textureViewSize = {
    width = self.TextureView:GetWidth(),
    height = self.TextureView:GetHeight()
  }
end

function ResourceCenterCustomPicMgrView:RefreshUI(list, data)
  local bEmpty = 0 == #list
  self:RefreshDetailUI(bEmpty, data)
  self:RefreshPicList(bEmpty, list)
end

function ResourceCenterCustomPicMgrView:RefreshDetailUI(bEmpty, data)
  if bEmpty then
    self.DetailFrameEmptyIcon:Show()
    self.DetailFrameEmptyTips:Show()
    self.UploadBtn:Show()
    self.TextureBg:Hide()
    self.DetailFrameTitle:Hide()
    self.DetailFrameLine:Hide()
    self.DetailFrameDesc:Hide()
    self.TextureView:Hide()
  else
    self.DetailFrameEmptyIcon:Hide()
    self.DetailFrameEmptyTips:Hide()
    self.UploadBtn:Hide()
    self.TextureBg:Show()
    self.DetailFrameTitle:Show()
    self.DetailFrameLine:Show()
    self.DetailFrameDesc:Show()
    self.TextureView:Show()
  end
  self:ShowhDetail(data)
end

function ResourceCenterCustomPicMgrView:ShowhDetail(data)
  if data then
    self.DescName:Show()
    self.DescType:Show()
    self.DescAuthor:Show()
    self.DescStatus:Show()
    self.DescName:SetText(data.name)
    self.DescType:SetText(GetS(111800))
    local uin = AccountManager:getUin()
    self.DescAuthor:SetText(uin)
    self.DescStatus:SetText(self:GetExamineStr(data.open_svr, data.open_svr_msg))
    GetInst("ResourceDataManager"):SetIconCustomPic(self.TextureView, data.id, true, self.textureViewSize, false, false)
  else
    self.DescName:Hide()
    self.DescType:Hide()
    self.DescAuthor:Hide()
    self.DescStatus:Hide()
  end
end

function ResourceCenterCustomPicMgrView:GetExamineStr(open_svr, open_svr_msg)
  local str = ""
  if "number" ~= type(open_svr) then
    open_svr = tonumber(open_svr)
  end
  if open_svr then
    if 0 == open_svr then
      str = GetS(20552)
    elseif 10 == open_svr or 91 == open_svr then
      str = GetS(20553)
    elseif 92 <= open_svr then
      str = open_svr_msg or GetS(32041)
    else
      str = open_svr_msg or GetS(20554)
    end
  end
  return str
end

function ResourceCenterCustomPicMgrView:RefreshFolderTitle(foldersTable, current_folder)
  local data = foldersTable[current_folder]
  if not data then
    return
  end
  local filteredClassName = DefMgr:filterString(data.name, false)
  self.FolderName:SetText(filteredClassName)
  if 1 == current_folder then
    self.FolderName:SetText(GetS(3462))
  end
  if current_folder == 1 then
    self:GetChild("Normal", self.FolderModifyBtn):SetGray(true)
    self:GetChild("Normal", self.FolderDelBtn):SetGray(true)
    self:GetChild("Icon", self.FolderModifyBtn):SetGray(true)
    self:GetChild("Icon", self.FolderDelBtn):SetGray(true)
    self.FolderModifyBtn:Disable(true)
    self.FolderDelBtn:Disable(true)
  else
    self:GetChild("Icon", self.FolderModifyBtn):SetGray(false)
    self:GetChild("Icon", self.FolderDelBtn):SetGray(false)
    self.FolderModifyBtn:Enable(true)
    self.FolderDelBtn:Enable(true)
  end
  self.CreateBoardBtn:Hide()
  self.ImportModelBtn:Hide()
end

function ResourceCenterCustomPicMgrView:RefreshManageState(mode, list)
  local bEmpty = false
  if list then
    bEmpty = 0 == #list
  end
  if bEmpty then
    self.ManageBtn:Disable(true)
    self.AllBtn:Hide()
    self.CancelBtn:Hide()
    self.ManageBtn:Hide()
  elseif mode == 1 then
    self.ManageBtn:Show()
    self.ManageBtn:Enable(true)
    self.AllBtn:Hide()
    self.CancelBtn:Hide()
  else
    self.ManageBtn:Hide()
    self.ManageBtn:Disable(true)
    self.AllBtn:Show()
    self.CancelBtn:Show()
  end
end

function ResourceCenterCustomPicMgrView:RefreshPicList(bEmpty, list)
  local lw, lh = self.PicListBox:GetWidth(), self.PicListBox:GetHeight()
  local nrow, ncolumn = math.ceil(lh / 90), 8
  self.PicListBox:initData(lw, lh, nrow, ncolumn, true)
end

function ResourceCenterCustomPicMgrView:UpdateCellInfo(tableView, index, info)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    local itemName = self.PicListBox:GetName() .. "Item" .. uiidx
    local templateName = "ResourceCenterCustomPicMgrTemplate"
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, self.PicListBox:GetName())
    cell:Show()
  else
    cell:Show()
  end
  local data
  if info.mode == 1 then
  else
    index = index + 1
  end
  if 0 < index and info.list[index] then
    data = info.list[index]
  end
  self:UpdatePicListGrid(cell, index, data, info)
  return cell
end

function ResourceCenterCustomPicMgrView:UpdatePicListGrid(cell, index, data, info)
  local ui_icon = self:GetChild("Icon", cell)
  local ui_check = self:GetChild("Check", cell)
  local ui_add = self:GetChild("Add", cell)
  local ui_select = self:GetChild("Select", cell)
  local ui_mask = self:GetChild("Mask", cell)
  local ui_maskText = self:GetChild("MaskText", cell)
  local ui_breakBkg = self:GetChild("BreakBkg", cell)
  local ui_breakLawIcon = self:GetChild("BreakLawIcon", cell)
  if not self.iconSize then
    self.iconSize = {
      width = ui_icon:GetWidth(),
      height = ui_icon:GetHeight()
    }
  end
  if data then
    ui_add:Hide()
    ui_icon:Show()
    GetInst("ResourceDataManager"):SetIconCustomPic(ui_icon, data.id, true, self.iconSize, true, true)
    if info.mode == 1 then
      ui_select:Hide()
      if info.select and info.select.id == data.id then
        ui_check:Show()
      else
        ui_check:Hide()
      end
    else
      ui_select:Show()
      ui_check:Hide()
      local select_checked = self:GetChild("Checked", ui_select)
      local select_tick = self:GetChild("Tick", ui_select)
      if select_checked and select_tick then
        if info.mulSelect and info.mulSelect[data.id] then
          select_checked:Show()
          select_tick:Show()
        else
          select_checked:Hide()
          select_tick:Hide()
        end
      end
    end
    if "number" ~= type(data.open_svr) then
      data.open_svr = tonumber(data.open_svr)
    end
    local tx = self:GetExamineStr(data.open_svr)
    if data.open_svr then
      if 0 == data.open_svr then
        ui_mask:Show()
        ui_maskText:Show()
        ui_maskText:SetText(tx)
        ui_breakBkg:Hide()
        ui_breakLawIcon:Hide()
      elseif 10 == data.open_svr or 91 == data.open_svr then
        ui_mask:Hide()
        ui_maskText:Hide()
        ui_breakBkg:Hide()
        ui_breakLawIcon:Hide()
      elseif data.open_svr >= 92 then
        ui_mask:Hide()
        ui_maskText:Hide()
        ui_breakBkg:Show()
        ui_breakLawIcon:Show()
      else
        ui_mask:Show()
        ui_maskText:Show()
        ui_maskText:SetText(tx)
        ui_breakBkg:Hide()
        ui_breakLawIcon:Hide()
      end
    else
      ui_mask:Hide()
      ui_maskText:Hide()
      ui_breakBkg:Hide()
      ui_breakLawIcon:Hide()
    end
  elseif 0 == index then
    ui_add:Show()
    ui_icon:Hide()
    ui_check:Hide()
    ui_select:Hide()
    ui_mask:Hide()
    ui_maskText:Hide()
    ui_breakBkg:Hide()
    ui_breakLawIcon:Hide()
  end
end

function ResourceCenterCustomPicMgrView:RefreshOperateFrame(mode, mulSelect)
  if mode == 1 then
    self.OperateFrame:Hide()
  else
    self.OperateFrame:Show()
    if mulSelect and next(mulSelect) then
      self.OperateTips:Hide()
      self.MoveBtn:Show()
      self.DelBtn:Show()
    else
      self.OperateTips:Show()
      self.MoveBtn:Hide()
      self.DelBtn:Hide()
    end
  end
end

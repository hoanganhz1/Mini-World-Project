local ResourceCenterView = Class("ResourceCenterView", ClassList.UIBaseView)

function ResourceCenterView:Create(param)
  return ClassList.ResourceCenterView.new(param)
end

function ResourceCenterView:Init()
  self.HeadTip = self:GetChild("HeadTip", self.root)
  self.Lab = self:GetChild("Lab", self.root)
  self.ResourceShop = self:GetChild("ResourceShop", self.Lab)
  self.MenuList = self:GetChild("MenuList", self.Lab)
  self.MenuListPlane = self:GetChild("Plane", self.MenuList)
  self.MenuLabTable = {
    self:GetChild("Label1", self.MenuList),
    self:GetChild("Label2", self.MenuList)
  }
  self.MenuListLabelsFrame = self:GetChild("LabelsFrame", self.MenuList)
  self:InitMenuLabLabelsTable()
  self.foldLabels = false
  self.MenuListFoldersTable = {}
  self.MenuListFoldersFrame = self:GetChild("FoldersFrame", self.MenuList)
  self.maxFolder = 50
  for i = 1, self.maxFolder do
    self.MenuListFoldersTable[i] = self:GetChild("Folder" .. i, self.MenuListFoldersFrame)
  end
  self.foldFolders = false
  self.DetailFrame = self:GetChild("DetailFrame", self.root)
  self.DetailFrameModelBg = self:GetChild("ModelBg", self.DetailFrame)
  self.DetailFrameTitle = self:GetChild("Title", self.DetailFrame)
  self.DetailFrameLine = self:GetChild("Line", self.DetailFrame)
  self.DetailFrameEmptyIcon = self:GetChild("EmptyIcon", self.DetailFrame)
  self.DetailFrameEmptyTips = self:GetChild("EmptyTips", self.DetailFrame)
  self.ModelView = self:GetChild("ModelView", self.DetailFrame)
  self.DetailFrameSubIndex = self:GetChild("SubIndex", self.DetailFrame)
  self.DetailFrameSubIndexTitle = self:GetChild("Title", self.DetailFrameSubIndex)
  self.DetailFrameSubIndexFold = self:GetChild("Fold", self.DetailFrameSubIndex)
  self.DetailFrameSubIndexFoldIcon = self:GetChild("Icon", self.DetailFrameSubIndexFold)
  self.DetailFrameSubIndexList = self:GetChild("IndexList", self.DetailFrameSubIndex)
  self.DetailFrameSubIndexListPlane = self:GetChild("Plane", self.DetailFrameSubIndexList)
  self.DetailFrameSubIndexListTab = {}
  self.maxSubIndexTab = 20
  for i = 1, self.maxSubIndexTab do
    self.DetailFrameSubIndexListTab[i] = self:GetChild("Tab" .. i, self.DetailFrameSubIndexList)
    local offsetX, offsetY = 15 + (i - 1) % 5 * 60, math.floor((i - 1) / 5) * 60
    self.DetailFrameSubIndexListTab[i]:SetPoint("topleft", self.DetailFrameSubIndexListPlane:GetName(), "topleft", offsetX, offsetY)
  end
  self.DetailFrameDescList = self:GetChild("DescList", self.DetailFrame)
  self.DetailFrameDescListPlane = self:GetChild("Plane", self.DetailFrameDescList)
  self.DetailFrameDescListContent = {}
  self.maxDescContent = 10
  for i = 1, self.maxDescContent do
    self.DetailFrameDescListContent[i] = self:GetChild("Content" .. i, self.DetailFrameDescList)
    self.DetailFrameDescListContent[i]:SetPoint("top", self.DetailFrameDescListPlane:GetName(), "top", 0, (i - 1) * 40)
  end
  self.ResourceList = self:GetChild("ResourceList", self.root)
  self.FolderTitle = self:GetChild("FolderTitle", self.ResourceList)
  self.FolderName = self:GetChild("Name", self.FolderTitle)
  self.FolderModifyBtn = self:GetChild("ModifyBtn", self.FolderTitle)
  self.FolderDelBtn = self:GetChild("DelBtn", self.FolderTitle)
  self.CreateBoardBtn = self:GetChild("CreateBoardBtn", self.FolderTitle)
  self.ImportModelBtn = self:GetChild("ImportModelBtn", self.FolderTitle)
  self.ClassifyTabFrame = self:GetChild("ClassifyTabFrame", self.ResourceList)
  self.ClassifyTab = {}
  self.maxClassifyTab = 10
  for i = 1, self.maxClassifyTab do
    self.ClassifyTab[i] = self:GetChild("Tab" .. i, self.ClassifyTabFrame)
    local offsetX, offsetY = (i - 1) * 136, 13
    if 5 < i then
      offsetX, offsetY = (i % 5 - 1) * 136, 61
    end
    self.ClassifyTab[i]:SetPoint("topleft", self.ClassifyTabFrame:GetName(), "topleft", offsetX, offsetY)
  end
  self.ResourceListBox = self:GetChild("Box", self.ResourceList)
  self.ResourceListEmptyIcon = self:GetChild("EmptyIcon", self.ResourceList)
  self.ResourceListEmptyTips = self:GetChild("EmptyTips", self.ResourceList)
  self.ManageFrame = self:GetChild("ManageFrame", self.ResourceList)
  self.ManageBtn = self:GetChild("ManageBtn", self.ManageFrame)
  getglobal(self.ManageBtn:GetName() .. "Name"):SetFontType("BlackFont20")
  self.AllBtn = self:GetChild("AllBtn", self.ManageFrame)
  self.CancelBtn = self:GetChild("CancelBtn", self.ManageFrame)
  getglobal(self.AllBtn:GetName() .. "Name"):SetFontType("BlackFont20")
  getglobal(self.CancelBtn:GetName() .. "Name"):SetFontType("BlackFont20")
  self.Shortcut = self:GetChild("Shortcut", self.root)
  self.ShortcutGrids = {}
  for i = 1, 8 do
    self.ShortcutGrids[i] = self:GetChild("Grid" .. i, self.Shortcut)
  end
  self.OperateFrame = self:GetChild("OperateFrame", self.root)
  self.OperateTips = self:GetChild("Tips", self.OperateFrame)
  self.MoveBtn = self:GetChild("MoveBtn", self.OperateFrame)
  self.DelBtn = self:GetChild("DelBtn", self.OperateFrame)
  self.UploadBtn = self:GetChild("UploadBtn", self.OperateFrame)
  self.CancelUploadBtn = self:GetChild("CancelUploadBtn", self.OperateFrame)
  self.DownloadBtn = self:GetChild("DownloadBtn", self.OperateFrame)
  self.UploadTestBtn = self:GetChild("UploadTestBtn", self.OperateFrame)
end

function ResourceCenterView:InitMenuLabLabelsTable()
  self.MenuLabLabelsTable = {}
  for i, idx in ipairs(self.define.showLabelIndexs) do
    self.MenuLabLabelsTable[i] = self:GetChild("Tab" .. i, self.MenuListLabelsFrame)
    if self.MenuLabLabelsTable[i] then
      self.MenuLabLabelsTable[i]:Show()
    end
  end
  for i = #self.define.showLabelIndexs + 1, self.define.totalLabelsNum do
    local pluginTab = self:GetChild("Tab" .. i, self.MenuListLabelsFrame)
    if pluginTab then
      pluginTab:Hide()
    end
  end
end

function ResourceCenterView:InitMenuListLabelsLayout()
  for i, v in ipairs(self.MenuLabLabelsTable) do
    v:SetPoint("top", self.MenuListLabelsFrame:GetName(), "top", 0, (i - 1) * 60)
    local str = self.define.tabStrIds[self.define.showLabelIndexs[i]]
    v:SetText(GetS(str))
  end
end

function ResourceCenterView:ResetSearchEdit()
end

function ResourceCenterView:ShowSearchResult()
end

function ResourceCenterView:GetSearchEditString()
end

function ResourceCenterView:ReloadFolderList(resetPos)
  self.foldLabels = false
  self.foldFolders = false
  self:UpdateMenuListLayout()
end

function ResourceCenterView:UpdateFolderBtn(cell, index)
  local ui_name = self:GetChild("Title", cell)
  local ui_filesTip = self:GetChild("ResourceNum", cell)
  local ui_iconfolder = self:GetChild("FolderIcon", cell)
  local ui_iconadd = self:GetChild("AddIcon", cell)
  local ui_iconbkg = self:GetChild("BkgIcon", cell)
  local ui_checked = self:GetChild("Checked", cell)
  local menuType = self.define.menuTypes[self.define.current_menu]
  ui_iconfolder:SetBlendAlpha(0.5)
  ui_iconadd:SetBlendAlpha(0.5)
  ui_checked:Hide()
  for i = 1, 9 do
    self:GetChild("Resource" .. i, cell):Hide()
  end
  if index > #self.define.foldersTable then
    ui_name:SetPoint("left", ui_iconbkg:GetName(), "right", 10, 0)
    ui_name:SetText(GetS(3739))
    ui_filesTip:Hide()
    ui_iconfolder:Hide()
    ui_iconadd:Show()
    return
  end
  local data = self.define.foldersTable[index]
  if not data then
    return
  end
  if index == self.define.current_folder then
    ui_checked:Show()
  end
  for i = 1, 9 do
    if i <= data:getModelNum() then
      self:GetChild("Resource" .. i, cell):Show()
      ResourceCenterSetResIcon(menuType, self:GetChild("Resource" .. i .. "Icon", cell), data:getModelName(i - 1))
    else
      break
    end
  end
  ui_name:SetPoint("left", ui_iconbkg:GetName(), "right", 10, -18)
  local filteredClassName = DefMgr:filterString(data.classname)
  ui_name:SetText(filteredClassName)
  if 1 == index then
    ui_name:SetText(GetS(3462))
  end
  local str = GetS(16131, data:getModelNum())
  ui_filesTip:Show()
  ui_filesTip:SetText(str)
  if 0 < data:getModelNum() then
    ui_iconfolder:Hide()
  else
    ui_iconfolder:Show()
  end
  ui_iconadd:Hide()
end

function ResourceCenterView:UpdateSmallFolderBtn(cell, index)
  local ui_name = self:GetChild("Title", cell)
  local ui_filesTip = self:GetChild("ResourceNum", cell)
  local ui_iconbkg = self:GetChild("BkgIcon", cell)
  local ui_checked = self:GetChild("Checked", cell)
  local menuType = self.define.menuTypes[self.define.current_menu]
  local resType = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  local ui_icon = self:GetChild("Icon", cell)
  ui_icon:SetBlendAlpha(0.5)
  ui_checked:Hide()
  if index > #self.define.foldersTable then
    ui_name:SetPoint("left", ui_iconbkg:GetName(), "right", 10, 0)
    ui_name:SetText(GetS(3739))
    ui_filesTip:Hide()
    ui_icon:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
    ui_icon:SetTexUV("icon_add_green")
    return
  end
  local data = self.define.foldersTable[index]
  if not data then
    return
  end
  if index == self.define.current_folder then
    ui_checked:Show()
  end
  ui_name:SetPoint("left", ui_iconbkg:GetName(), "right", 4, -10)
  local filteredClassName = DefMgr:filterString(data.classname, false)
  ui_name:SetText(filteredClassName)
  if 1 == index then
    ui_name:SetText(GetS(3462))
  end
  local str = GetS(16131, data:getModelNum())
  ui_filesTip:Show()
  ui_filesTip:SetText(str)
  if 0 < data:getModelNum() then
    ui_icon:SetBlendAlpha(1)
    local filename = data:getModelName(0)
    ResourceCenterSetResIcon(menuType, ui_icon, filename, resType)
  else
    ui_icon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
    ui_icon:SetTexUV("icon_folder")
  end
  if CUSTOM_PIC_TYPE == resType then
    local num = GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr"):PublicGetFileNumByFolderIndex(index)
    local str = GetS(16131, num)
    ui_filesTip:Show()
    ui_filesTip:SetText(str)
  end
end

function ResourceCenterView:UpdateFolderBtnChecked()
  self:UpdateMenuListSelect()
end

function ResourceCenterView:ReloadResourceList(resetPos)
  local lw, lh = self.ResourceListBox:GetWidth(), self.ResourceListBox:GetHeight()
  local nrow, ncolumn = math.ceil(lh / 90), 8
  if resetPos then
    self.ResourceListBox:initData(lw, lh, nrow, ncolumn, false)
  else
    self.ResourceListBox:initData(lw, lh, nrow, ncolumn, true)
  end
  if self.define.current_show_resources and next(self.define.current_show_resources) then
    self.ResourceListEmptyIcon:Hide()
    self.ResourceListEmptyTips:Hide()
    self:HideResourceListBoxItemTexture()
  else
    self.ResourceListEmptyIcon:Show()
    self.ResourceListEmptyTips:Show()
  end
end

function ResourceCenterView:InitShortcutLayout()
  for i, v in ipairs(self.ShortcutGrids) do
    v:SetPoint("topleft", self.Shortcut:GetName(), "topleft", 12 + (i - 1) * 88, 11)
    self:GetChild("Num", v):SetText(tostring(i))
  end
end

function ResourceCenterView:UpdateManageState()
  self:UpdateManageFrameManageState()
  self:UpdateShortcutFrameManageState()
  self:UpdateOperateFrameManageState()
  self:UpdateResourceListManageState()
end

function ResourceCenterView:UpdateManageFrameManageState()
  if self.define.manageState == 1 then
    self.ManageBtn:Hide()
    self.AllBtn:Show()
    self.CancelBtn:Show()
  else
    self.ManageBtn:Show()
    if self.define.current_show_resources and next(self.define.current_show_resources) then
      self.ManageBtn:Enable(true)
    else
      self.ManageBtn:Disable(true)
    end
    self.AllBtn:Hide()
    self.CancelBtn:Hide()
  end
end

function ResourceCenterView:UpdateShortcutFrameManageState()
  if self.define.manageState == 1 then
    self.Shortcut:Hide()
  else
    local data = self.define.foldersTable[self.define.current_folder]
    if data and data:getModelNum() > 0 then
      self.Shortcut:Show()
    else
      self.Shortcut:Hide()
    end
  end
end

function ResourceCenterView:UpdateOperateFrameManageState()
  if self.define.manageState == 1 then
    self.OperateFrame:Show()
    if self.define.current_show_resources and next(self.define.current_show_resources) then
      if self:HasSelectedResource() then
        self.OperateTips:Hide()
        self:ShowOperateBtns(true)
      else
        self.OperateTips:Show()
        self:ShowOperateBtns(false)
      end
    else
      self.OperateTips:Show()
    end
  else
    self.OperateFrame:Hide()
  end
end

function ResourceCenterView:ShowOperateBtns(bShow)
  local menuType = self.define.menuTypes[self.define.current_menu]
  local folderData = self.define.foldersTable[self.define.current_folder]
  local resType = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  local showBtns = {}
  self.MoveBtn:Hide()
  self.DelBtn:Hide()
  self.UploadBtn:Hide()
  self.DownloadBtn:Hide()
  self.CancelUploadBtn:Hide()
  self.UploadTestBtn:Hide()
  if bShow then
    if menuType == MAP_MODEL_CLASS then
      table.insert(showBtns, self.MoveBtn)
      table.insert(showBtns, self.DelBtn)
    elseif menuType == RES_MODEL_CLASS then
      for k, v in pairs(self.define.can_move_resources) do
        if v then
          table.insert(showBtns, self.MoveBtn)
          break
        end
      end
      for k, v in pairs(self.define.can_upload_resources) do
        if v then
          table.insert(showBtns, self.UploadBtn)
          break
        end
      end
      for k, v in pairs(self.define.can_cancel_upload_resources) do
        if v then
          table.insert(showBtns, self.CancelUploadBtn)
          break
        end
      end
      for k, v in pairs(self.define.can_download_resources) do
        if v then
          table.insert(showBtns, self.DownloadBtn)
          break
        end
      end
      for k, v in pairs(self.define.can_delete_resources) do
        if v then
          table.insert(showBtns, self.DelBtn)
          break
        end
      end
      if ResourceCenterUploadTestSwitch then
        table.insert(showBtns, self.UploadTestBtn)
      end
    end
  end
  local x, y = 40, 14
  for i, v in ipairs(showBtns) do
    v:SetPoint("topleft", self.OperateFrame:GetName(), "topleft", x + (i - 1) * 118, 14)
    v:Show()
  end
end

function ResourceCenterView:UpdateResourceListManageState()
  for i, v in ipairs(self.define.current_show_resources) do
    local cell = self.ResourceListBox:cellAtIndex(i - 1)
    self:UpdateResourceListGridManageState(cell, i)
  end
end

function ResourceCenterView:UpdateResourceListGridManageState(cell, index)
  if not cell then
    return
  end
  local btnSelect = self:GetChild("Select", cell)
  if self.define.manageState == 1 then
    btnSelect:Show()
    local Checked = self:GetChild("Checked", btnSelect)
    local Tick = self:GetChild("Tick", btnSelect)
    if self.define.selected_resources[index] then
      Checked:Show()
      Tick:Show()
    else
      Checked:Hide()
      Tick:Hide()
    end
  else
    btnSelect:Hide()
  end
end

function ResourceCenterView:HasSelectedResource()
  for k, v in pairs(self.define.selected_resources) do
    if v then
      return true
    end
  end
  return false
end

function ResourceCenterView:UpdateResourceGrid(cell, index)
  local ui_icon = self:GetChild("Icon", cell)
  local ui_check = self:GetChild("Check", cell)
  local data = self.define.foldersTable[self.define.current_folder]
  local fileIndex = self.define.current_show_resources[index]
  local filename = data:getModelName(fileIndex)
  local resType = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  ResourceCenterSetResIcon(self.define.menuTypes[self.define.current_menu], ui_icon, filename, resType)
  ui_check:Hide()
  self:UpdateGridResState(cell, index)
  self:UpdateResourceListGridManageState(cell, index)
  self:UpdateResourceListGridSelect(cell, index)
end

function ResourceCenterView:UpdateFolderTitle()
  local data = self.define.foldersTable[self.define.current_folder]
  if not data then
    return
  end
  local filteredClassName = DefMgr:filterString(data.classname, false)
  self.FolderName:SetText(filteredClassName)
  if 1 == self.define.current_folder then
    self.FolderName:SetText(GetS(3462))
  end
  if self.define.current_folder == 1 then
    self:GetChild("Normal", self.FolderModifyBtn):SetGray(true)
    self:GetChild("Normal", self.FolderDelBtn):SetGray(true)
    self:GetChild("Icon", self.FolderModifyBtn):SetGray(true)
    self:GetChild("Icon", self.FolderDelBtn):SetGray(true)
  else
    self:GetChild("Icon", self.FolderModifyBtn):SetGray(false)
    self:GetChild("Icon", self.FolderDelBtn):SetGray(false)
    self.FolderModifyBtn:Enable(true)
    self.FolderDelBtn:Enable(true)
  end
  local menuType = self.define.menuTypes[self.define.current_menu]
  local resType = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  local realUnit = 0
  local wdesc = AccountManager:getCurWorldDesc()
  if wdesc then
    realUnit = wdesc.realowneruin
  end
  local playerUint = AccountManager:getUin()
  if check_apiid_ver_conditions(ns_version.resource_createboard_switch, false) and menuType == RES_MODEL_CLASS and resType == CUSTOM_MODEL_TYPE then
    self.CreateBoardBtn:Show()
  else
    self.CreateBoardBtn:Hide()
  end
  if playerUint == realUnit and GetClientInfo():isPC() and check_apiid_ver_conditions(ns_version.resource_import_model, false) and menuType == RES_MODEL_CLASS and resType == CUSTOM_MODEL_TYPE then
    self.ImportModelBtn:Show()
  else
    self.ImportModelBtn:Hide()
  end
  if CUSTOM_PIC_TYPE == resType then
    GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr"):ReloadReourcesTable()
  end
end

function ResourceCenterView:UpdateShortCutGrid(grid_index)
  local n = grid_index + 1
  if grid_index >= ClientBackpack:getShortcutStartIndex() then
    n = n - ClientBackpack:getShortcutStartIndex()
  end
  local cell = self.ShortcutGrids[n]
  local ShortcutIcon = self:GetChild("Icon", cell)
  local ShortcutNum = self:GetChild("Count", cell)
  local ShortDurBkg = self:GetChild("DurBkg", cell)
  local ShortDur = self:GetChild("Duration", cell)
  local ban = self:GetChild("Ban", cell)
  if ClientCurGame:isInGame() then
    ShortcutIcon:Show()
    UpdateGridContent(ShortcutIcon, ShortcutNum, ShortDurBkg, ShortDur, grid_index)
    CheckItemIsBan(grid_index, ban, ShortcutIcon)
  else
    ShortcutIcon:Hide()
    ban:Show()
  end
end

function ResourceCenterView:UpdateShortCut()
  if ClientCurGame:isInGame() then
    for i, v in ipairs(self.ShortcutGrids) do
      local index = ClientBackpack:getShortcutStartIndex() + i - 1
      self:UpdateShortCutGrid(index)
    end
  end
end

function ResourceCenterView:UpdateGridResState(cell, index)
  if not cell then
    return
  end
  local menuType = self.define.menuTypes[self.define.current_menu]
  local resType = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  local folderData = self.define.foldersTable[self.define.current_folder]
  local fileIndex = self.define.current_show_resources[index]
  local status = folderData:getResourceLocalStatus(fileIndex)
  local filename = folderData:getModelName(fileIndex)
  local resId = folderData:getNetIdentifier(fileIndex)
  local downuin = folderData:getDownloadUin(fileIndex)
  if self.define.isInModelMap == true and IsResourceInOriginal(menuType, resType, filename, downuin) then
    status = MAPORIGINAL_STATUS
  end
  UpdateResourceGridStatus(cell, menuType, resType, status, resId, filename)
end

function ResourceCenterView:bytesToSpace(bitSize)
  local k_n = bitSize / 1024
  local m_n = k_n / 1024
  local g_n = m_n / 1024
  if 1 <= g_n then
    return string.format("%dGB", math.ceil(g_n))
  elseif 1 <= m_n then
    return string.format("%dMB", math.ceil(m_n))
  else
    return string.format("%dKB", math.ceil(k_n))
  end
end

function ResourceCenterView:UpdateUploadTips(curUseSpace, totalSpace, curResources, totalResources, curSlot, totalSlot)
  local str_color1 = "#c01C210"
  if totalSpace <= curUseSpace and GetInst("ResourceDataManager"):EnableUploadMaxLimit() then
    str_color1 = "#cff0000"
  end
  local str_color2 = "#c01C210"
  if totalResources <= curResources and GetInst("ResourceDataManager"):EnableUploadMaxLimit() then
    str_color2 = "#cff0000"
  end
  local str_color = "#cC8BFAA"
  local str1 = string.format("%s%s%s", str_color1, self:bytesToSpace(curUseSpace), str_color)
  local str3 = string.format("%s", self:bytesToSpace(totalSpace))
  local str2 = string.format("%s%d%s", str_color2, curResources, str_color)
  local str4 = string.format("%d", totalResources)
  local str_color3 = "#c01C210"
  if totalSlot <= curSlot and GetInst("ResourceDataManager"):EnableUploadMaxLimit() then
    str_color3 = "#cff0000"
  end
  local str5 = string.format("%s%d%s", str_color3, curSlot, str_color)
  local str6 = string.format("%d", totalSlot)
  self.HeadTip:SetText(str_color .. GetS(16152, str5, str6) .. GetS(16146, str1, str2, str3, str4))
end

function ResourceCenterView:IsShown(...)
  return self.root:IsShown()
end

function ResourceCenterView:HideResourceListBoxItemTexture(btnName)
  local gridNum = #self.define.current_show_resources
  for i = 1, gridNum do
    local cell = self.ResourceListBox:cellAtIndex(i - 1)
    if cell then
      local tex = self:GetChild("Check", cell)
      if tex then
        tex:Hide()
        if btnName and cell:GetName() == btnName then
          tex:Show()
        end
      end
    end
  end
end

function ResourceCenterView:UpdateResourceShopBtn()
  self.ResourceShop = self.ResourceShop or self:GetChild("ResourceShop", self.Lab)
  if check_apiid_ver_conditions(ns_version.resource_shop_switch, false) then
    self.ResourceShop:Show()
  else
    self.ResourceShop:Hide()
  end
  if ClientCurGame and ClientCurGame:isInGame() and AccountManager and AccountManager:getMultiPlayer() ~= 0 then
    self.ResourceShop:Hide()
  end
  if MiniBaseManager:isMiniBaseGame() then
    self.ResourceShop:Hide()
  end
end

function ResourceCenterView:UpdateUI_WaterMark_UI()
  local time = AccountManager:getSvrTime()
  local timeText = "N/A"
  if 0 < time then
    timeText = "[" .. os.date("%m", time) .. "/" .. os.date("%d", time) .. "]" .. os.date("%H", time) .. ":" .. os.date("%M", time) .. "#n"
  end
  local text = GetMyUin() .. "    " .. timeText .. " " .. get_game_env() .. "   [" .. GetClientInfo():GetAppId() .. "]" .. GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) .. getPatchVerStr() .. "#n"
  getglobal("ResourceCenterWaterMarkFrameFont"):SetText(text)
end

function ResourceCenterView:UpdateMenuListLayout()
  local menuIndex = self.define.current_menu
  local menuType = self.define.menuTypes[menuIndex]
  local labelIndex = self.define.current_labels[menuIndex]
  local labelsNum = #self.MenuLabLabelsTable
  local labelFrameHeight = 60 * labelsNum
  local foldersNum = #self.define.foldersTable
  foldersNum = math.min(ResourceCenterMaxFolderLimit, foldersNum + 1)
  local folderFrameHeight = 60 * foldersNum
  if self.define.menuTypes[menuIndex] == RES_MODEL_CLASS then
    local resType = self.define.ResourceTypes[self.define.current_labels[menuIndex]]
    if resType == CUSTOM_SOUND_TYPE then
      self.foldFolders = true
    end
  end
  if self.foldLabels then
    labelFrameHeight = 0
    self.MenuListLabelsFrame:Hide()
  else
    self.MenuListLabelsFrame:Show()
  end
  if self.foldLabels or self.foldFolders then
    folderFrameHeight = 0
    self.MenuListFoldersFrame:Hide()
  else
    self.MenuListFoldersFrame:Show()
  end
  for i, v in ipairs(self.MenuLabTable) do
    if i <= menuIndex then
      v:SetPoint("top", self.MenuListPlane:GetName(), "top", 0, 15 + (i - 1) * 65)
    else
      v:SetPoint("top", self.MenuListPlane:GetName(), "top", 0, 15 + (i - 1) * 65 + labelFrameHeight + folderFrameHeight + 5)
    end
  end
  self.MenuListLabelsFrame:SetPoint("top", self.MenuListPlane:GetName(), "top", 0, 15 + menuIndex * 65)
  for i, v in ipairs(self.MenuLabLabelsTable) do
    if labelIndex >= i then
      v:SetPoint("top", self.MenuListLabelsFrame:GetName(), "top", 0, (i - 1) * 60)
    else
      v:SetPoint("top", self.MenuListLabelsFrame:GetName(), "top", 0, (i - 1) * 60 + folderFrameHeight)
    end
  end
  local index = labelIndex
  for idx, value in pairs(self.define.showLabelIndexs) do
    if value == labelIndex then
      index = idx
    end
  end
  self.MenuListFoldersFrame:SetPoint("top", self.MenuListPlane:GetName(), "top", 0, 15 + menuIndex * 65 + index * 60)
  for i, v in ipairs(self.MenuListFoldersTable) do
    v:SetPoint("top", self.MenuListFoldersFrame:GetName(), "top", 0, (i - 1) * 60)
    if foldersNum >= i then
      v:Show()
      self:UpdateSmallFolderBtn(v, i)
    else
      v:Hide()
    end
  end
  local scrollHeight = 15 + 65 * #self.MenuLabTable + labelFrameHeight + folderFrameHeight
  scrollHeight = math.max(scrollHeight, self.MenuList:GetHeight())
  self.MenuListPlane:SetHeight(scrollHeight)
  if self.define.menuTypes[menuIndex] == RES_MODEL_CLASS then
    local resType = self.define.ResourceTypes[self.define.current_labels[menuIndex]]
    if resType == CUSTOM_UI_TYPE or resType == CUSTOM_SOUND_TYPE then
      self.HeadTip:Hide()
    else
      self.HeadTip:Show()
    end
  else
    self.HeadTip:Hide()
  end
  self:UpdateMenuListSelect()
end

function ResourceCenterView:UpdateMenuListSelect()
  local menuIndex = self.define.current_menu
  local menuType = self.define.menuTypes[menuIndex]
  local labelIndex = self.define.current_labels[menuIndex]
  local folderIndex = self.define.current_folder
  for i, v in ipairs(self.MenuLabTable) do
    local ui_checked = self:GetChild("Checked", v)
    local ui_fold = self:GetChild("Fold", v)
    local ui_name = self:GetChild("Name", v)
    if i == menuIndex then
      ui_fold:SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
      ui_fold:SetTexUV("icon_dropdown_orange.png")
      ui_fold:SetSize(20, 20)
      if self.foldLabels then
        ui_fold:SetAngle(-90)
      else
        ui_fold:SetAngle(0)
      end
      ui_checked:Show()
      ui_checked:SetTexRelUV(0.9, 0.9)
      ui_name:SetTextColor(255, 153, 63)
    else
      ui_fold:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
      ui_fold:SetTexUV("icon_dropdown_blue.png")
      ui_fold:SetSize(20, 20)
      ui_fold:SetAngle(0)
      ui_checked:Hide()
      ui_name:SetTextColor(158, 225, 231)
    end
  end
  for i, v in ipairs(self.MenuLabLabelsTable) do
    local index = self.define.showLabelIndexs[i]
    local resType = self.define.ResourceTypes[index]
    local ui_checked = self:GetChild("Checked", v)
    ui_checked:Hide()
    local ui_fold = self:GetChild("Fold", v)
    if resType == PLUGIN_PACKAGE_TYPE or resType == CUSTOM_UI_TYPE or resType == CUSTOM_SOUND_TYPE then
      ui_fold:Hide()
    else
      ui_fold:Show()
    end
    ui_fold:SetTextureHuiresXml("ui/mobile/texture0/common_icon")
    ui_fold:SetTexUV("icon_dropdown_blue.png")
    ui_fold:SetSize(20, 20)
    if index == labelIndex then
      if self.foldFolders then
        ui_fold:SetAngle(0)
      else
        ui_fold:SetAngle(90)
      end
      if resType == PLUGIN_PACKAGE_TYPE or resType == CUSTOM_UI_TYPE or resType == CUSTOM_SOUND_TYPE then
        ui_checked:Show()
      end
    else
      ui_fold:SetAngle(0)
    end
  end
  for i, v in ipairs(self.MenuListFoldersTable) do
    local ui_checked = self:GetChild("Checked", v)
    if i == folderIndex then
      ui_checked:Show()
      ui_checked:SetTexRelUV(0.9, 0.9)
    else
      ui_checked:Hide()
    end
  end
  self:RefreshLock(self.define.unlockids)
end

function ResourceCenterView:UpdateClassifyTabTitle(titles)
  local t_num = #titles
  for i = 1, self.maxClassifyTab do
    if i <= t_num then
      if type(titles[i]) == "number" then
        self.ClassifyTab[i]:SetText(GetS(titles[i]))
      else
        self.ClassifyTab[i]:SetText(tostring(titles[i]))
      end
    end
  end
  self:UpdateClassifyTabLayout(t_num)
end

function ResourceCenterView:UpdateClassifyTabLayout(tabNum)
  if tabNum and 1 < tabNum then
    self.ClassifyTabFrame:Show()
    if 5 < tabNum then
      self.ClassifyTabFrame:SetHeight(109)
      self.ResourceListBox:SetHeight(297)
    else
      self.ClassifyTabFrame:SetHeight(61)
      self.ResourceListBox:SetHeight(345)
    end
    for i = 1, self.maxClassifyTab do
      if i <= tabNum then
        self.ClassifyTab[i]:Show()
      else
        self.ClassifyTab[i]:Hide()
      end
    end
  else
    self.ClassifyTabFrame:Hide()
    self.ResourceListBox:SetHeight(406)
  end
end

function ResourceCenterView:UpdateClassifyTabSelect()
  for i = 1, self.maxClassifyTab do
    local ui_checked = self:GetChild("Checked", self.ClassifyTab[i])
    if i == self.define.current_tab then
      ui_checked:Show()
    else
      ui_checked:Hide()
    end
  end
end

function ResourceCenterView:UpdateResourceDetailShow()
  self:UpdateDetailEmptyTip()
  self:UpdateResourceDetailSelect()
  self:UpdateModelView()
  self:UpdateAnimationIndex()
  self:UpdateDetailDesc()
end

function ResourceCenterView:UpdateDetailEmptyTip()
  self.DetailFrameModelBg:Hide()
  self.DetailFrameTitle:Hide()
  self.DetailFrameLine:Hide()
  self.DetailFrameEmptyIcon:Show()
  self.DetailFrameEmptyTips:Hide()
  self.DetailFrameSubIndex:Hide()
  self.DetailFrameDescList:Hide()
  if self.define.show_detail_resource_index > #self.define.current_show_resources then
    return
  end
  local menuIndex = self.define.current_menu
  local menuType = self.define.menuTypes[self.define.current_menu]
  local labelIndex = self.define.current_labels[menuIndex]
  local resType = self.define.ResourceTypes[labelIndex]
  local folderData = self.define.foldersTable[self.define.current_folder]
  local fileIndex = self.define.current_show_resources[self.define.show_detail_resource_index]
  local filename = folderData:getModelName(fileIndex)
  if resType == ANIMATION_TYPE then
    local motionData = ARMotionCapture:GetSingleMotionData(filename)
    if motionData then
      self.DetailFrameModelBg:Show()
      self.DetailFrameTitle:Show()
      self.DetailFrameLine:Show()
      self.DetailFrameEmptyIcon:Hide()
      self.DetailFrameSubIndex:Show()
      self.DetailFrameDescList:Show()
    else
      self.DetailFrameEmptyTips:Show()
    end
  elseif resType == CUSTOM_MODEL_TYPE then
    local ftype = ResourceCenterGetModelType(menuType, filename)
    if ftype == -1 then
      self.DetailFrameEmptyTips:Show()
    else
      self.DetailFrameModelBg:Show()
      self.DetailFrameTitle:Show()
      self.DetailFrameLine:Show()
      self.DetailFrameEmptyIcon:Hide()
      self.DetailFrameSubIndex:Show()
      self.DetailFrameDescList:Show()
    end
  end
end

function ResourceCenterView:UpdateResourceDetailSelect()
  for i, v in ipairs(self.define.current_show_resources) do
    local cell = self.ResourceListBox:cellAtIndex(i - 1)
    self:UpdateResourceListGridSelect(cell, i)
  end
end

function ResourceCenterView:UpdateResourceListGridSelect(cell, index)
  if not cell then
    return
  end
  local ui_select = self:GetChild("Check", cell)
  if self.define.show_detail_resource_index == index then
    ui_select:Show()
  else
    ui_select:Hide()
  end
end

function ResourceCenterView:UpdateModelView()
  self:DetachModelActor()
  local menuIndex = self.define.current_menu
  local menuType = self.define.menuTypes[self.define.current_menu]
  local labelIndex = self.define.current_labels[menuIndex]
  local resType = self.define.ResourceTypes[labelIndex]
  self.ModelView:setActorPosition(0, 0, 0)
  local yaw, pitch = 0, 0
  self.ModelView:setCameraAngle(yaw, pitch, 0)
  local r = self.define.VIEW_RADIUS
  local y = math.sin(math.rad(pitch)) * r
  local tmpR = math.cos(math.rad(pitch)) * r
  local z = math.cos(math.rad(yaw)) * tmpR
  local x = math.sin(math.rad(yaw)) * tmpR
  self.ModelView:setCameraPosition(-x, y + 1000, -z)
  if self.define.show_detail_resource_index > #self.define.current_show_resources then
    return
  end
  local folderData = self.define.foldersTable[self.define.current_folder]
  local index = self.define.current_show_resources[self.define.show_detail_resource_index]
  local filename = folderData:getModelName(index)
  if resType == ANIMATION_TYPE then
    local motionData = ARMotionCapture:GetSingleMotionData(filename)
    if not motionData then
      return
    end
    local modelActorBody = UIActorBodyManager:getAvatarBody(97, false)
    if modelActorBody then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        self.ModelView:attachActorBody(modelActorBody, 0, false)
      else
        modelActorBody:attachUIModelView(self.ModelView, 0, false)
      end
    end
  elseif resType == CUSTOM_MODEL_TYPE and filename and filename ~= "" then
    local ftype = ResourceCenterGetModelType(menuType, filename)
    if ftype == -1 then
      return
    end
    local customModel = CustomModelMgr:getCustomModel(menuType, filename)
    if customModel then
      self.ModelView:setActorPosition(0, 50, 0)
    end
    local modelActorBody = UIActorBodyManager:getCustomModelBody(filename)
    if modelActorBody then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        self.ModelView:attachActorBody(modelActorBody, 0, false)
      else
        modelActorBody:attachUIModelView(self.ModelView, 0, false)
      end
    end
    self.rememberModelBodyKey = filename
  end
end

function ResourceCenterView:DetachModelActor()
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self.ModelView:detachActorBody()
  else
  end
  if self.rememberModelBodyKey then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.ModelView:detachActorBody()
    else
    end
    self.rememberModelBodyKey = nil
  end
  if self.rememberModelActionId then
    self.rememberModelActionId = nil
  end
end

function ResourceCenterView:UpdateAnimationIndex()
  self.DetailFrameSubIndex:Hide()
  if self.define.show_detail_resource_index > #self.define.current_show_resources then
    return
  end
  local menuIndex = self.define.current_menu
  local menuType = self.define.menuTypes[self.define.current_menu]
  local labelIndex = self.define.current_labels[menuIndex]
  local resType = self.define.ResourceTypes[labelIndex]
  local folderData = self.define.foldersTable[self.define.current_folder]
  local fileIndex = self.define.current_show_resources[self.define.show_detail_resource_index]
  local filename = folderData:getModelName(fileIndex)
  self.define.group_animation_child_type = {
    g_enum_comm.MotionType.STAND,
    g_enum_comm.MotionType.RUN,
    g_enum_comm.MotionType.LIE_DOWN,
    g_enum_comm.MotionType.SIT_DOWN,
    g_enum_comm.MotionType.SWIMMING,
    g_enum_comm.MotionType.ATTACK,
    g_enum_comm.MotionType.DIE,
    g_enum_comm.MotionType.BEAR_ATTACK,
    g_enum_comm.MotionType.SAY_HELLO,
    g_enum_comm.MotionType.THINK_DOWN,
    g_enum_comm.MotionType.WEEP,
    g_enum_comm.MotionType.GET_ANGRY,
    g_enum_comm.MotionType.STRETCH_ONESELF,
    g_enum_comm.MotionType.VICTORY,
    g_enum_comm.MotionType.THANKS,
    g_enum_comm.MotionType.LEISURE_ACTION,
    g_enum_comm.MotionType.FALL_GROUND,
    g_enum_comm.MotionType.POSE
  }
  if resType == ANIMATION_TYPE then
    local motionData = ARMotionCapture:GetSingleMotionData(filename)
    if motionData and motionData.DataType == MotionDataType.GROUP then
      self.DetailFrameSubIndex:Show()
      self:UpdateAnimationIndexIcon()
      for index, value in ipairs(self.define.group_animation_child_type) do
        if motionData.Motion[value] then
          self:GetChild("Icon", self.DetailFrameSubIndexListTab[index]):SetBlendAlpha(1)
        else
          self:GetChild("Icon", self.DetailFrameSubIndexListTab[index]):SetBlendAlpha(0.5)
        end
      end
    end
  elseif resType == CUSTOM_MODEL_TYPE then
    local ftype = ResourceCenterGetModelType(menuType, filename)
    if ftype == ACTOR_MODEL then
      self.DetailFrameSubIndex:Show()
      self:UpdateAnimationIndexIcon()
      for index, value in ipairs(self.define.group_animation_child_type) do
        self:GetChild("Icon", self.DetailFrameSubIndexListTab[index]):SetBlendAlpha(1)
      end
    elseif ftype >= FULLY_BLOCK_MODEL and ftype <= FULLY_ACTOR_MODEL or ftype >= IMPORT_BLOCK_MODEL and ftype <= IMPORT_MODEL_MAX then
      self.DetailFrameSubIndex:Show()
      self.define.group_animation_child_type = {
        g_enum_comm.MotionType.CUSTOM,
        g_enum_comm.MotionType.STAND,
        g_enum_comm.MotionType.RUN,
        g_enum_comm.MotionType.LIE_DOWN,
        g_enum_comm.MotionType.SIT_DOWN,
        g_enum_comm.MotionType.SWIMMING,
        g_enum_comm.MotionType.ATTACK,
        g_enum_comm.MotionType.DIE,
        g_enum_comm.MotionType.BEAR_ATTACK
      }
      self:UpdateAnimationIndexIcon()
      for index, value in ipairs(self.define.group_animation_child_type) do
        self:GetChild("Icon", self.DetailFrameSubIndexListTab[index]):SetBlendAlpha(1)
      end
    end
  end
end

function ResourceCenterView:UpdateAnimationIndexIcon()
  for i = 1, self.maxSubIndexTab do
    if i <= #self.define.group_animation_child_type then
      self.DetailFrameSubIndexListTab[i]:Show()
      local motionConfig = self.define.single_animation_cfg[self.define.group_animation_child_type[i]]
      if motionConfig.icon then
        self:GetChild("Icon", self.DetailFrameSubIndexListTab[i]):SetTexUV(motionConfig.icon)
      elseif motionConfig.iconPath then
        self:GetChild("Icon", self.DetailFrameSubIndexListTab[i]):SetTexture(motionConfig.iconPath, true)
      end
    else
      self.DetailFrameSubIndexListTab[i]:Hide()
    end
  end
end

function ResourceCenterView:FoldAnimationIndex()
  self.DetailFrameSubIndexFold = true
  self.DetailFrameSubIndex:SetHeight(50)
  self.DetailFrameSubIndexFoldIcon:SetAngle(180)
  self.DetailFrameSubIndexList:Hide()
end

function ResourceCenterView:UnfoldAnimationIndex()
  self.DetailFrameSubIndexFold = false
  self.DetailFrameSubIndexFoldIcon:SetAngle(0)
  local offsetY = 60 * math.ceil(#self.define.group_animation_child_type / 5)
  self.DetailFrameSubIndex:SetHeight(50 + math.min(offsetY, 113))
  self.DetailFrameSubIndexList:Show()
  self.DetailFrameSubIndexList:SetHeight(math.min(offsetY, 113))
  self.DetailFrameSubIndexListPlane:SetHeight(offsetY)
end

function ResourceCenterView:UpdateAnimationIndexSelect()
  if self.define.show_detail_resource_index > #self.define.current_show_resources then
    return
  end
  local menuIndex = self.define.current_menu
  local menuType = self.define.menuTypes[self.define.current_menu]
  local labelIndex = self.define.current_labels[menuIndex]
  local resType = self.define.ResourceTypes[labelIndex]
  local folderData = self.define.foldersTable[self.define.current_folder]
  local fileIndex = self.define.current_show_resources[self.define.show_detail_resource_index]
  local filename = folderData:getModelName(fileIndex)
  local needRefresh = false
  if resType == ANIMATION_TYPE then
    local motionData = ARMotionCapture:GetSingleMotionData(filename)
    if motionData and motionData.DataType == MotionDataType.GROUP then
      needRefresh = true
    end
  elseif resType == CUSTOM_MODEL_TYPE then
    local ftype = ResourceCenterGetModelType(menuType, filename)
    if ftype == ACTOR_MODEL or ftype >= FULLY_BLOCK_MODEL and ftype <= FULLY_ACTOR_MODEL or ftype >= IMPORT_BLOCK_MODEL and ftype <= IMPORT_MODEL_MAX then
      needRefresh = true
    end
  end
  if needRefresh then
    self.DetailFrameSubIndexTitle:SetText("")
    for index, value in ipairs(self.DetailFrameSubIndexListTab) do
      if index == self.define.detail_child_index then
        self:GetChild("Check", value):Show()
        if index <= #self.define.group_animation_child_type then
          local motionConfig = self.define.single_animation_cfg[self.define.group_animation_child_type[index]]
          self.DetailFrameSubIndexTitle:SetText(GetS(motionConfig.nameID))
        else
          self.DetailFrameSubIndexTitle:SetText("" .. index)
        end
      else
        self:GetChild("Check", value):Hide()
      end
    end
  end
end

function ResourceCenterView:PlayAnimation()
  if self.define.show_detail_resource_index > #self.define.current_show_resources then
    return
  end
  local menuIndex = self.define.current_menu
  local menuType = self.define.menuTypes[self.define.current_menu]
  local labelIndex = self.define.current_labels[menuIndex]
  local resType = self.define.ResourceTypes[labelIndex]
  local folderData = self.define.foldersTable[self.define.current_folder]
  local fileIndex = self.define.current_show_resources[self.define.show_detail_resource_index]
  local filename = folderData:getModelName(fileIndex)
  if resType == ANIMATION_TYPE then
    local motionData = ARMotionCapture:GetSingleMotionData(filename)
    local actorBody = self.ModelView:getActorBody(0)
    actorBody = tolua.cast(actorBody, "ActorBody")
    local motionType = self.define.group_animation_child_type[self.define.detail_child_index]
    if motionData and actorBody then
      if motionData.DataType == MotionDataType.GROUP then
        if motionData.Motion and motionData.Motion[motionType] then
          ARMotionCapture:PlayCustomAnim(actorBody, motionData.Motion[motionType].MotionID, true, motionData.Motion[motionType].From)
        end
      else
        for _, motion in pairs(motionData.Motion) do
          ARMotionCapture:PlayCustomAnim(actorBody, motion.MotionID, true, motion.From)
          break
        end
      end
    end
  elseif resType == CUSTOM_MODEL_TYPE then
    if self.rememberModelActionId then
      self.ModelView:stopActorAnim(self.rememberModelActionId, 0)
      self.rememberModelActionId = nil
    end
    local ftype = ResourceCenterGetModelType(menuType, filename)
    if ftype == ACTOR_MODEL then
      local animId = 100100 + self.define.detail_child_index - 1
      self.ModelView:playActorAnim(animId, 0)
      self.rememberModelActionId = animId
    elseif ftype >= FULLY_BLOCK_MODEL and ftype <= FULLY_ACTOR_MODEL or ftype >= IMPORT_BLOCK_MODEL and ftype <= IMPORT_MODEL_MAX then
      local animId = 100100 + self.define.detail_child_index - 2
      if self.define.detail_child_index == 1 then
        animId = 0
      end
      self.ModelView:playActorAnim(animId, 0)
      self.rememberModelActionId = animId
    end
  end
end

function ResourceCenterView:UpdateDetailDesc()
  if self.define.show_detail_resource_index > #self.define.current_show_resources then
    return
  end
  local menuIndex = self.define.current_menu
  local menuType = self.define.menuTypes[self.define.current_menu]
  local labelIndex = self.define.current_labels[menuIndex]
  local str = self.define.tabStrIds[self.define.showLabelIndexs[labelIndex]]
  local resType = self.define.ResourceTypes[labelIndex]
  local folderData = self.define.foldersTable[self.define.current_folder]
  local fileIndex = self.define.current_show_resources[self.define.show_detail_resource_index]
  local filename = folderData:getModelName(fileIndex)
  local descContents = {}
  if resType == ANIMATION_TYPE then
    local motionData = ARMotionCapture:GetSingleMotionData(filename)
    if motionData then
      table.insert(descContents, {
        GetS(20405),
        GetS(str)
      })
      table.insert(descContents, {
        GetS(20407),
        tostring(motionData.AuthUin)
      })
      local fileSize = 0
      if motionData.DataType == MotionDataType.SINGLE then
        for _, value in pairs(motionData.Motion) do
          local motionConfig = self.define.single_animation_cfg[value.MotionType]
          if motionConfig then
            table.insert(descContents, {
              GetS(20404),
              DefMgr:filterString(value.Name)
            })
            table.insert(descContents, {
              GetS(20406),
              GetS(motionConfig.nameID)
            })
            fileSize = value.FileSize or 0
            break
          end
        end
      elseif motionData.DataType == MotionDataType.GROUP then
        for _, value in pairs(motionData.Motion) do
          local motionConfig = self.define.single_animation_cfg[value.MotionType]
          if motionConfig then
            fileSize = (value.FileSize or 0) + fileSize
          end
        end
      end
      table.insert(descContents, {
        GetS(20408),
        self:bytesToSpace(fileSize)
      })
    end
  elseif resType == CUSTOM_MODEL_TYPE then
    local modelName = GetInst("ResourceDataManager"):GetResNameAndDescByFilename(menuType, filename)
    local authUin = ResourceCenterGetModelAuthUin(menuType, filename)
    table.insert(descContents, {
      GetS(20404),
      modelName or ""
    })
    table.insert(descContents, {
      GetS(20405),
      GetS(str)
    })
    table.insert(descContents, {
      GetS(20407),
      tostring(authUin)
    })
    local ftype = ResourceCenterGetModelType(menuType, filename)
    if ftype == BLOCK_MODEL then
      table.insert(descContents, {
        GetS(20409),
        GetS(20413)
      })
    elseif ftype > BLOCK_MODEL and ftype < ACTOR_MODEL then
      table.insert(descContents, {
        GetS(20409),
        GetS(20415)
      })
    elseif ftype == ACTOR_MODEL then
      table.insert(descContents, {
        GetS(20409),
        GetS(20416)
      })
    elseif ftype >= FULLY_BLOCK_MODEL and ftype < FULLY_PACKING_CUSTOM_MODEL or ftype >= IMPORT_BLOCK_MODEL and ftype <= IMPORT_MODEL_MAX then
      table.insert(descContents, {
        GetS(20409),
        GetS(20417)
      })
    elseif ftype == FULLY_PACKING_CUSTOM_MODEL then
      table.insert(descContents, {
        GetS(20409),
        GetS(20414)
      })
    end
  end
  self:UpdateDetailDescList(descContents)
end

function ResourceCenterView:UpdateDetailDescList(contents)
  local ncount = #contents
  for i = 1, self.maxDescContent do
    if i <= ncount then
      self.DetailFrameDescListContent[i]:Show()
      local content = contents[i]
      self:GetChild("Title", self.DetailFrameDescListContent[i]):SetText(content[1])
      self:GetChild("Content", self.DetailFrameDescListContent[i]):SetText(content[2])
    else
      self.DetailFrameDescListContent[i]:Hide()
    end
  end
  local height = math.max(250, ncount * 40)
  self.DetailFrameDescListPlane:SetHeight(height)
end

function ResourceCenterView:ShowPlugin(menuType)
  local openType = GetInst("ResourceDataManager"):GetIsFromLobby()
  if openType == ResourceCenterOpenFrom.FromLobby then
    menuType = 2
  end
  local param = {
    IsTotal = menuType == 2
  }
  if IsUIFrameShown("ResourceCenterPluginPkgMgr") then
    GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgMgr"):Refresh(param)
    return
  end
  GetInst("UIManager"):Open("ResourceCenterPluginPkgMgr", param)
end

function ResourceCenterView:HidePlugin()
  GetInst("UIManager"):Close("ResourceCenterPluginPkgMgr")
end

function ResourceCenterView:ShowModelPage()
  self.DetailFrame:Show()
  self.ResourceList:Show()
  self.OperateFrame:Show()
  self.Shortcut:Show()
end

function ResourceCenterView:HideModelPage()
  self.DetailFrame:Hide()
  self.ResourceList:Hide()
  self.OperateFrame:Hide()
  self.Shortcut:Hide()
end

function ResourceCenterView:ShowUIPackage(menuType)
  local openType = GetInst("ResourceDataManager"):GetIsFromLobby()
  if openType == ResourceCenterOpenFrom.FromLobby then
    menuType = 2
  end
  local param = {
    IsTotal = menuType == 2
  }
  if IsUIFrameShown("ResourceCenterUIPkgMgr") then
    GetInst("UIManager"):GetCtrl("ResourceCenterUIPkgMgr"):Refresh(param)
    return
  end
  GetInst("UIManager"):Open("ResourceCenterUIPkgMgr", param)
end

function ResourceCenterView:HideUIPackage()
  GetInst("UIManager"):Close("ResourceCenterUIPkgMgr")
end

function ResourceCenterView:RefershMenuList(openType)
  if openType == ResourceCenterOpenFrom.FromLobby then
    self:GetChild("Label1", self.MenuList):Hide()
    self:GetChild("Label2", self.MenuList):Show()
    self.MenuLabTable = {
      self:GetChild("Label2", self.MenuList)
    }
  else
    self:GetChild("Label1", self.MenuList):Show()
    self:GetChild("Label2", self.MenuList):Show()
    self.MenuLabTable = {
      self:GetChild("Label1", self.MenuList),
      self:GetChild("Label2", self.MenuList)
    }
  end
end

function ResourceCenterView:RefreshShortCutMask(show)
  local frame = self:GetChild("Mask", self.Shortcut)
  if show then
    frame:Show()
  else
    frame:Hide()
  end
end

function ResourceCenterView:HideCustomAudioPage()
  GetInst("UIManager"):Close("ResourceCenterSoundLib")
end

function ResourceCenterView:ShowCustomAudioPage()
  GetInst("UIManager"):Open("ResourceCenterSoundLib", {
    isLockMidi = self.define.isLockMidiPage
  })
end

function ResourceCenterView:HideCustomPicPage()
  GetInst("UIManager"):Close("ResourceCenterCustomPicMgr")
end

function ResourceCenterView:ShowCustomPicPage(b_Report)
  if b_Report then
    GetInst("ResourceCenterCustomPicMgrInterface"):StandReportEventWithParam("-", "view")
  end
  GetInst("UIManager"):Open("ResourceCenterCustomPicMgr", {
    define = self.define,
    isLockUpPic = self.define.isLockUpPicPage
  })
end

function ResourceCenterView:MenuListScrollToBottom()
  local posY = 0
  if self.MenuListPlane:GetHeight() > self.MenuList:GetHeight() then
    posY = self.MenuListPlane:GetHeight() - self.MenuList:GetHeight()
  end
  self.MenuList:setCurOffsetY(-posY)
end

function ResourceCenterView:RefreshLock(unlockids)
  local label1 = self:GetChild("Label1", self.MenuList)
  local isLock = false
  if unlockids and 0 < #unlockids then
    isLock = true
  end
  if label1:IsShown() then
    if isLock then
      self:GetChild("Checked", label1):SetGray(true)
      self:GetChild("Name", label1):SetTextColor(220, 220, 220)
      label1:Disable()
    else
      self:GetChild("Checked", label1):SetGray(false)
      label1:Enable()
      self:GetChild("Name", label1):SetTextColor(158, 225, 231)
    end
  end
  for i, v in ipairs(self.MenuLabLabelsTable) do
    local index = self.define.showLabelIndexs[i]
    local resType = self.define.ResourceTypes[index]
    if v:IsShown() then
      local isExist = false
      for _, ulid in ipairs(unlockids) do
        if resType == ulid then
          isExist = true
        end
      end
      if isLock and not isExist then
        self:GetChild("Normal", v):SetGray(true)
        self:GetChild("Name", v):SetTextColor(220, 220, 220)
        v:Disable()
      else
        self:GetChild("Normal", v):SetGray(false)
        self:GetChild("Name", v):SetTextColor(77, 112, 117)
        v:Enable()
      end
    end
  end
  if isLock then
    self.ResourceShop:Disable()
  else
    self.ResourceShop:Enable()
  end
end

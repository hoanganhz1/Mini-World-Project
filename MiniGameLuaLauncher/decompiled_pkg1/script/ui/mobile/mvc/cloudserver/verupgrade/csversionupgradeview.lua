local CSVersionUpgradeView = Class("CSVersionUpgradeView", ClassList.UIBaseView)

function CSVersionUpgradeView:Create(param)
  return ClassList.CSVersionUpgradeView.new(param)
end

function CSVersionUpgradeView:Init()
  getglobal("CSVersionUpgradeTitleFrameName"):SetText(GetS(9729))
  self.versiontext = getglobal("CSVersionUpgradeVersionText")
  self.empty = getglobal("CSVersionUpgradeEmpty")
  self.emptytip = getglobal("CSVersionUpgradeEmptyEmptyTips")
  self.box = getglobal("CSVersionUpgradeBox")
  self.boxBkg = getglobal("CSVersionUpgradeInfoBoxBkg")
  self.emptytip:SetText(GetS(9736))
  self.surebtn = getglobal("CSVersionUpgradeSureBtn")
  self.allbtn = getglobal("CSVersionUpgradeAllBtn")
end

function CSVersionUpgradeView:UpdateVersionText(latest_ver)
  local current_ver = GetClientInfo():GetClientVersionStr()
  local color = "#c30C22C"
  if CompareRoomVersion(current_ver, latest_ver, 2) == -1 then
    color = "#cff0000"
  end
  self.versiontext:SetText(GetS(9731, latest_ver, color, current_ver), 61, 69, 70)
end

function CSVersionUpgradeView:UpdatePartCellInfo(index, room, ticked, btn)
  if not room then
    return
  end
  local pic = self:GetChild("Pic", btn)
  local version = self:GetChild("Version", btn)
  local roomName = self:GetChild("RoomName", btn)
  local uin = self:GetChild("Uin", btn)
  local netIcon = self:GetChild("NetIcon", btn)
  local maintenanceIcon = self:GetChild("MaintenanceIcon", btn)
  local num = self:GetChild("Num", btn)
  local selecttick = self:GetChild("SelectTick", btn)
  local selectbkg = self:GetChild("SelectBkgChecked", btn)
  if ticked then
    selecttick:Show()
    selectbkg:Show()
  else
    selecttick:Hide()
    selectbkg:Hide()
  end
  pic:SetTexture(mapservice.thumbnailDefaultTexture, true)
  if room.thumbnail then
    local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(room.thumbnail)
    if getFileExt(thumbnail_) == "png" then
      thumbnail_ = thumbnail_ .. "_"
    end
    ns_http.func.downloadPng(room.thumbnail, thumbnail_, nil, pic:GetName(), function(name)
      getglobal(name):SetTexture(thumbnail_)
    end)
  end
  roomName:SetText(room.roomname)
  version:SetText(room.version)
  uin:SetText(room.key)
  if room.maintain == 1 then
    maintenanceIcon:Show()
  else
    maintenanceIcon:Hide()
  end
  local stat = room.state + 1
  if room.op_stat ~= 0 then
    stat = 3
  end
  local iconTextures = {
    "icon_server_red_",
    "icon_wifi_green",
    "icon_server_yellow"
  }
  netIcon:Show()
  netIcon:SetTexUV(iconTextures[stat])
  num:SetText(room.player_count .. "/" .. room.player_max)
  btn:Show()
  local _, roomid = getRoomUinAndRoomID(room.key)
  btn:SetClientID(index)
  btn:SetClientUserData(0, room.state)
  btn:SetClientUserData(1, room.op_stat)
  btn:SetClientUserData(2, roomid)
  self.box:setDealMsg(true)
end

function CSVersionUpgradeView:UpdatePartCell_UI(index, data, ticked)
  local index = index + 1
  local templateName = "CloudServerVersionTemplate"
  local cell, uiIndex = self.box:dequeueCell(0)
  if cell == nil then
    local itemName = self.box:GetName() .. "Btn" .. uiIndex
    local tableViewName = self.box:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate("Button", itemName, templateName, tableViewName)
  end
  cell:Show()
  self:UpdatePartCellInfo(index, data, ticked, cell)
  return cell
end

function CSVersionUpgradeView:UpdateRoomSelectTick_UI(ticked, roombtn)
  print("UpdateRoomSelectTick_UI", ticked, roombtn)
  local btn = getglobal(roombtn)
  if not btn then
    return
  end
  local selecttick = self:GetChild("SelectTick", btn)
  local selectbkg = self:GetChild("SelectBkgChecked", btn)
  if ticked then
    selecttick:Show()
    selectbkg:Show()
  else
    selecttick:Hide()
    selectbkg:Hide()
  end
end

function CSVersionUpgradeView:InitListViewFrame(rooms)
  if not rooms or not next(rooms) then
    self.box:Hide()
    self.boxBkg:Hide()
    self.empty:Show()
    self.surebtn:Disable()
    self.allbtn:Disable()
  else
    self.box:Show()
    self.boxBkg:Show()
    self.empty:Hide()
    self.surebtn:Enable()
    self.allbtn:Enable()
  end
  local row = math.ceil(#(rooms or {}) / 2)
  local listWidth = self.box:GetRealWidth2()
  local listHeight = self.box:GetRealHeight2()
  self.box:initData(listWidth, listHeight, row, 2, false)
end

function CSVersionUpgradeView:GetPartCellAtIndex(cellIndex)
  if cellIndex < 0 then
    return
  end
  return self.box:cellAtIndex(cellIndex)
end

function CSVersionUpgradeBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("CSVersionUpgrade"):CSVersionUpgradeBox_tableCellAtIndex(tableView, index)
end

function CSVersionUpgradeBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("CSVersionUpgrade"):CSVersionUpgradeBox_numberOfCellsInTableView(tableView)
end

function CSVersionUpgradeBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("CSVersionUpgrade"):CSVersionUpgradeBox_tableCellSizeForIndex(tableView, index)
end

function CSVersionUpgradeBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("CSVersionUpgrade"):CSVersionUpgradeBox_tableCellWillRecycle(tableView, cell)
end

local CSBatProcessView = Class("CSBatProcessView", ClassList.UIBaseView)

function CSBatProcessView:Create(param)
  return ClassList.CSBatProcessView.new(param)
end

function CSBatProcessView:Init()
  getglobal("CSBatProcessTitleFrameName"):SetText(GetS(9835))
  self.leftText = getglobal("CSBatProcessInfoLeftText")
  self.rightText = getglobal("CSBatProcessInfoRightText")
  self.empty = getglobal("CSBatProcessEmpty")
  self.emptytip = getglobal("CSBatProcessEmptyEmptyTips")
  self.box = getglobal("CSBatProcessBox")
  self.boxBkg = getglobal("CSBatProcessInfoBoxBkg")
  self.emptytip:Hide()
  self.surebtn = getglobal("CSBatProcessSureBtn")
  self.allbtn = getglobal("CSBatProcessAllBtn")
  self.allbtnText = getglobal("CSBatProcessAllBtnText")
  self.chose = 0
end

function CSBatProcessView:UpdateLeftText(total, open, close, expire)
  local str = GetS(9836, total, open, close, expire)
  self.leftText:SetText(str)
end

function CSBatProcessView:UpdateRightText(chose)
  self.chose = chose
  local str = GetS(9837, chose)
  self.rightText:SetText(str)
end

function CSBatProcessView:AddRightText(addnum)
  local num = self.chose + addnum
  self:UpdateRightText(num)
  return num
end

function CSBatProcessView:SetAllPickStr(str)
  self.allbtnText:SetText(str)
end

function CSBatProcessView:UpdatePartCellInfo(index, room, ticked, btn)
  if not room then
    cell:Hide()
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
  local tag = self:GetChild("Tag", btn)
  local tagIcon = self:GetChild("TagIcon", btn)
  local pcHint = self:GetChild("PCHint", btn)
  local platformIcon = self:GetChild("PlatformIcon", btn)
  local mapViolationBtn = self:GetChild("MapViolationBtn", btn)
  local addicon = self:GetChild("AddIcon", btn)
  if ticked then
    selecttick:Show()
    selectbkg:Show()
  else
    selecttick:Hide()
    selectbkg:Hide()
  end
  if room.widblocked == true then
    pic:SetTexture("ui/snap_close.png")
    pic:SetDrawType(0)
    mapViolationBtn:Show()
  elseif room.thumbnail then
    mapViolationBtn:Hide()
    pic:SetTexture(mapservice.thumbnailDefaultTexture, true)
    local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(room.thumbnail)
    if getFileExt(thumbnail_) == "png" then
      thumbnail_ = thumbnail_ .. "_"
    end
    ns_http.func.downloadPng(room.thumbnail, thumbnail_, nil, pic:GetName())
  else
    mapViolationBtn:Hide()
    pic:SetTexture(mapservice.thumbnailDefaultTexture, true)
  end
  roomName:SetText(room.roomname)
  version:SetText(room.ver)
  if 0 > CompareRoomVersion(room.ver, room.curmax_version, 2) then
    version:SetTextColor(238, 80, 18)
  else
    version:SetTextColor(255, 255, 255)
  end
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
  if room.wid == nil or room.wid == 0 then
    num:SetTextColor(101, 116, 168)
    tagIcon:Hide()
    tag:SetText("")
    platformIcon:Hide()
    pcHint:Hide()
    pic:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
    pic:SetTexUV("img_icon_lignt.png")
    pic:SetDrawType(0)
    addicon:Show()
  else
    num:SetTextColor(1, 194, 16)
    if room.label then
      Update_RoomTagInfo(room.label, room.worldtype, tagIcon, tag)
    else
      tagIcon:Hide()
      tag:SetText("")
    end
    platformIcon:SetTexUV("icon_cloud")
    platformIcon:SetSize(22, 16)
    platformIcon:Show()
    pcHint:Show()
    pcHint:SetText(GetS(9502))
    addicon:Hide()
  end
  num:SetText(room.player_count .. "/" .. room.player_max)
  btn:Show()
  local _, roomid = getRoomUinAndRoomID(room.key)
  btn:SetClientID(index)
  btn:SetClientUserData(0, room.state)
  btn:SetClientUserData(1, room.op_stat)
  btn:SetClientUserData(2, roomid)
  self.box:setDealMsg(true)
end

function CSBatProcessView:UpdatePartCell_UI(index, data, ticked)
  local index = index + 1
  local templateName = "CloudServerBatProcessTemplate"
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

function CSBatProcessView:UpdateRoomSelectTick_UI(ticked, roombtn)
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

function CSBatProcessView:InitListViewFrame(rooms)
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

function CSBatProcessView:GetPartCellAtIndex(cellIndex)
  if cellIndex < 0 then
    return
  end
  return self.box:cellAtIndex(cellIndex)
end

function CSBatProcessBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("CSBatProcess"):CSBatProcessBox_tableCellAtIndex(tableView, index)
end

function CSBatProcessBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("CSBatProcess"):CSBatProcessBox_numberOfCellsInTableView(tableView)
end

function CSBatProcessBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("CSBatProcess"):CSBatProcessBox_tableCellSizeForIndex(tableView, index)
end

function CSBatProcessBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("CSBatProcess"):CSBatProcessBox_tableCellWillRecycle(tableView, cell)
end

function CSBatProcessView:InitCloudServerFilter(currFilterIndex)
  if not self.FilterBtn0 then
    local btnName = "CSBatProcessFilter"
    local btn = getglobal(btnName)
    self.FilterBtn0 = btn
  end
  self.FilterBtn0:SetClientUserData(0, 0)
  local font = self:GetChild("Font", self.FilterBtn0)
  if 0 < currFilterIndex then
    font:SetText(self.define.FilterBtns[2][currFilterIndex])
  else
    font:SetText(GetS(9816))
  end
  if not self.FilterBtns then
    self.FilterBtns = {}
  end
  if not self.FilterCloseBtn then
    self.FilterCloseBtn = getglobal("CSBatProcessCloseFrameBtn")
  end
  for i = 1, self.define.FilterBtnsCount do
    if not self.FilterBtns[i] then
      local btnName = "CSBatProcessFilter" .. i
      self.FilterBtns[i] = getglobal(btnName)
    end
    self.FilterBtns[i]:Hide()
  end
  for i, value in ipairs(self.define.FilterBtns[2]) do
    local btn = self.FilterBtns[i]
    local font = self:GetChild("Font", btn)
    font:SetText(value)
    local checked = self:GetChild("Checked", btn)
    if currFilterIndex == i then
      checked:Show()
    else
      checked:Hide()
    end
  end
end

function CSBatProcessView:ShowFilterBtns(show)
  if show then
    for i, value in ipairs(self.define.FilterBtns[1]) do
      local btn = self.FilterBtns[i]
      btn:Show()
    end
    self.FilterCloseBtn:Show()
  else
    for i, value in ipairs(self.define.FilterBtns[1]) do
      local btn = self.FilterBtns[i]
      btn:Hide()
    end
    self.FilterCloseBtn:Hide()
  end
end

function CSBatProcessView:OnClickFilter(currFilterIndex)
  local font = self:GetChild("Font", self.FilterBtn0)
  font:SetText(self.define.FilterBtns[2][currFilterIndex])
  for i, value in ipairs(self.define.FilterBtns[1]) do
    local btn = self.FilterBtns[i]
    local checked = self:GetChild("Checked", btn)
    if currFilterIndex == i then
      checked:Show()
      self.FilterBtn0:SetClientUserData(0, currFilterIndex)
    else
      checked:Hide()
    end
  end
end

function CSBatProcessView:GetCSBatOp(currFilterIndex)
  local index = self.FilterBtn0:GetClientUserData(0) or 0
  if index == 0 then
    return ""
  end
  return self.define.FilterBtns[3][currFilterIndex]
end

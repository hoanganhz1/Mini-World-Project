local WorkSpaceDetailView = Class("WorkSpaceDetailView", ClassList.UIBaseView)

function WorkSpaceDetailView:Create(param)
  return ClassList.WorkSpaceDetailView.new(param)
end

function WorkSpaceDetailView:Init()
  self.bkg = self:GetChild("Bkg", self.root)
  self.bkg2 = self:GetChild("Bkg2", self.root)
  self.bkg3 = self:GetChild("Bkg3", self.root)
  self.Mask = self:GetChild("Mask", self.root)
  self.title = self:GetChild("Title", self.root)
  self.leftCon = self:GetChild("LeftCon", self.root)
  local workInfo = self:GetChild("LeftConWorkInfo", self.root)
  self.workUin = self:GetChild("Uin", workInfo)
  self.chiefName = self:GetChild("Chief", workInfo)
  self.authentication = self:GetChild("Authentication", workInfo)
  self.dayIcon = self:GetChild("Day", workInfo)
  self.day = self:GetChild("DayTxt", workInfo)
  self.member = self:GetChild("MemTxt", workInfo)
  self.productionNum = self:GetChild("ProductionNum", workInfo)
  self.workName = self:GetChild("Name", workInfo)
  self.workIcon = self:GetChild("HeadIcon", workInfo)
  local leftConSlider = self:GetChild("LeftConSlider", self.root)
  self.leftSliderPlane = self:GetChild("Plane", leftConSlider)
  self.introFrame = self:GetChild("Intro", leftConSlider)
  self.introTxt = self:GetChild("Txt", self.introFrame)
  self.introOpenBtn = self:GetChild("OpenBtn", self.introFrame)
  self.introCloseBtn = self:GetChild("CloseBtn", self.introFrame)
  self.boardFrame = self:GetChild("Board", leftConSlider)
  self.boardTxt = self:GetChild("Txt", self.boardFrame)
  self.boardOpenBtn = self:GetChild("OpenBtn", self.boardFrame)
  self.boardCloseBtn = self:GetChild("CloseBtn", self.boardFrame)
  self.tabs = self:GetChild("Tabs", self.root)
  self.line1 = self:GetChild("Line1", self.root)
  self.line2 = self:GetChild("Line2", self.root)
  self.mapList = self:GetChild("ProductionsMapList")
  self.mapListPlane = self:GetChild("ProductionsMapListPlane")
  self.memberList = self:GetChild("MemberList")
  self.ApplyJoinBtn = self:GetChild("ApplyJoinBtn", self.root)
  self.managerFrame = self:GetChild("Manager", self.root)
  self.memberManager = self:GetChild("ManagerMemberBtn", self.root)
  self.setWorkSpace = self:GetChild("ManagerSetBtn", self.root)
  self.leaveFrame = self:GetChild("Leave", self.root)
  self.leaveBtn = self:GetChild("LeaveLeaveBtn", self.root)
  self.cancelLeave = self:GetChild("LeaveCancel", self.root)
  self.cancelLeaveTime = self:GetChild("LeaveTime", self.root)
  self.interface = GetInst("WorkSpaceInterface")
end

function WorkSpaceDetailView:ResetBtn(entryType)
  self.managerFrame:Hide()
  self.leaveFrame:Hide()
  self.ApplyJoinBtn:Hide()
end

function WorkSpaceDetailView:AdjustView(viewType)
  if viewType == 1 then
    self.title:Show()
    self.bkg:Show()
    self.bkg2:Show()
    self.bkg3:Hide()
    self.line1:Show()
    self.line2:Hide()
    self.bkg:SetSize(1160, 689)
    self.Mask:Show()
    self.root:SetPoint("topleft", "", "topleft", 0, 0, 0)
    self.root:SetPoint("bottomright", "", "bottomright", 0, 0, 1)
    self.leftCon:SetPoint("topleft", "WorkSpaceDetailBkg", "topleft", 38, 90, 0)
  elseif viewType == 2 then
    self.title:Hide()
    self.bkg:Hide()
    self.bkg2:Hide()
    self.bkg3:Show()
    self.line1:Hide()
    self.line2:Show()
    self.bkg:SetSize(1100, 660)
    self.Mask:Hide()
    self.root:SetPoint("topleft", "", "topleft", 175, 60, 0)
    self.root:SetPoint("bottomright", "", "bottomright", 0, 0, 1)
    self.leftCon:SetPoint("topleft", "WorkSpaceDetailBkg3", "topleft", 0, 5, 0)
  end
  self:AdjustTabs(viewType)
end

function WorkSpaceDetailView:AdjustTabs(viewType)
  local tabName = "WorkSpaceDetailTabsTab"
  for i = 1, self.define.tabsNum do
    local ui_selected = getglobal(tabName .. i)
    local ui_Name = getglobal(tabName .. i .. "Name")
    if viewType == 1 then
      ui_selected:SetSize(178, 46)
    elseif viewType == 2 then
      ui_selected:SetSize(160, 46)
    end
    ui_Name:SetText(self.define.tabsCfg[i])
    ui_Name:SetPoint("center", tabName .. i, "center", 0, 2, 0)
  end
  if viewType == 1 then
    self.tabs:SetPoint("bottomleft", "WorkSpaceDetailBkg", "top", -50, 134, 0)
  elseif viewType == 2 then
    self.tabs:SetPoint("bottomleft", "WorkSpaceDetailBkg", "top", -45, 55, 0)
  end
end

function WorkSpaceDetailView:ChangeTabsStatus(index)
  index = index or 1
  local tabName = "WorkSpaceDetailTabsTab"
  for i = 1, self.define.tabsNum do
    local ui_selected = getglobal(tabName .. i .. "Checked")
    local ui_text = getglobal(tabName .. i .. "Name")
    if i == index then
      ui_selected:Show()
      ui_text:SetTextColor(76, 76, 76)
    else
      ui_selected:Hide()
      ui_text:SetTextColor(191, 228, 227)
    end
  end
  self.interface:ShowHide(self.mapList, 1 == index)
  self.interface:ShowHide(self.memberList, 2 == index)
end

function WorkSpaceDetailView:ChangeProductionStatus(index)
  index = index or 1
  local tabName = "WorkSpaceDetailProductionsTab"
  for i = 1, self.define.tabsNum do
    local ui_selected = getglobal(tabName .. i .. "Icon")
    local ui_text = getglobal(tabName .. i .. "Name")
    if i == index then
      ui_selected:Show()
      ui_text:SetBlendAlpha(1)
    else
      ui_selected:Hide()
      ui_text:SetBlendAlpha(0.7)
    end
  end
end

function WorkSpaceDetailView:UpdateHeadInfo(data)
  data = data or {}
  self.workUin:SetText("id: " .. (data.uin or "") .. "")
  self.interface:ShowHide(self.authentication, data.authentication)
  self.day:SetText(data.day or "")
  self.member:SetText((data.memberCount or 0) .. "")
  self.productionNum:SetText((data.mapCount or 0) .. "")
  self.workName:SetText(data.workName or "", 61, 69, 70)
  self.chiefName:SetText(GetS(60001) .. ":" .. (data.chiefName or ""))
  if data.workIcon and data.cachePath then
    DownloadThumbnail({
      data.workIcon
    }, data.cachePath, self.workIcon:GetName(), nil)
  else
    self.workIcon:SetTexture("ui/roleicons/1.png")
  end
end

function WorkSpaceDetailView:UpdateIntroBorad(introCon, boradCon, isOpenIntroCon, isOpenBoradCon)
  if introCon then
    self.introTxt:SetText(introCon, 101, 116, 118)
  end
  if boradCon then
    self.boardTxt:SetText(boradCon, 101, 116, 118)
  end
  local introTextLine = self.introTxt:GetTextLines()
  local introNeedHeight = self.introTxt:GetTotalHeight()
  local setIntroHeight = 0
  if 3 < introTextLine and isOpenIntroCon then
    setIntroHeight = introNeedHeight
  elseif 0 < introTextLine then
    setIntroHeight = introNeedHeight / introTextLine * 3
  else
    setIntroHeight = 0
  end
  if 0 < setIntroHeight then
    self.introTxt:SetHeight(setIntroHeight)
  end
  self.interface:ShowHide(self.introOpenBtn, 3 < introTextLine and not isOpenIntroCon)
  self.interface:ShowHide(self.introCloseBtn, 3 < introTextLine and isOpenIntroCon)
  local boardTextLine = self.boardTxt:GetTextLines()
  local boardNeedHeight = self.boardTxt:GetTotalHeight()
  local setBoardHeight = 0
  if 3 < boardTextLine and isOpenBoradCon then
    setBoardHeight = boardNeedHeight
  elseif 0 < boardTextLine then
    setBoardHeight = boardNeedHeight / boardTextLine * 3
  else
    setBoardHeight = 0
  end
  if 0 < setBoardHeight then
    self.boardTxt:SetHeight(setBoardHeight)
  end
  self.interface:ShowHide(self.boardOpenBtn, 3 < boardTextLine and not isOpenBoradCon)
  self.interface:ShowHide(self.boardCloseBtn, 3 < boardTextLine and isOpenBoradCon)
  local height = 150
  height = height + setIntroHeight
  height = height + 24
  height = height + setBoardHeight
  height = height + (3 < boardTextLine and 24 or 0)
  height = 345 < height and height or 345
  self.leftSliderPlane:SetSize(440, height)
end

function WorkSpaceDetailView:UpdateBtnStatus(entryType, operations, workData)
  print("UpdateBtnStatus", entryType, operations, table.num_pairs(operations))
  if entryType == WORKSPACE_ENTRY_TYPE.DETAIL_WANT_JOIN then
    self.ApplyJoinBtn:Show()
  elseif entryType == WORKSPACE_ENTRY_TYPE.DETAIL_SELF then
    if table.num_pairs(operations) > 0 then
      self.managerFrame:Show()
    else
      self.leaveFrame:Show()
      self.interface:ShowHide(self.leaveBtn, 0 >= workData.requestQuitTime)
      self.interface:ShowHide(self.cancelLeave, 0 < workData.requestQuitTime)
      self.interface:ShowHide(self.cancelLeaveTime, 0 < workData.requestQuitTime)
      if 0 < workData.requestQuitTime then
        local day, hour = 0, 0
        local leftTime = workData.requestQuitTime + 604800 - getServerNow()
        if 0 < leftTime then
          day = math.floor(leftTime / 86400)
          hour = math.ceil(leftTime % 86400 / 3600)
        end
        self.cancelLeaveTime:SetText(GetS(60024, day .. "", hour .. ""))
      end
    end
  end
end

function WorkSpaceDetailView:UpdateMapList(viewType, num, oldNum)
  local oldOffsetY = 1
  if oldNum ~= 0 then
    oldOffsetY = self.mapList:getCurOffsetY()
  end
  local num = num or 0
  local sizeTmp = self.define.mapListSize[viewType]
  self.mapList:SetSize(sizeTmp[1], sizeTmp[2])
  self.mapList:initData(sizeTmp[1], sizeTmp[2], num, 1, false)
  self.mapList:setCurOffsetY(oldOffsetY)
end

function WorkSpaceDetailView:UpdateMapListCell(tableview, data, index, viewType)
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    local parentName = tableview:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate("Button", parentName .. "Child" .. uiidx, "WorkSpaceDetailMapTemplete", parentName)
  end
  cell:Show()
  local tmpSize = self.define.mapCellSize[viewType]
  cell:SetSize(tmpSize[1], tmpSize[2])
  data = data or {}
  local pic = self:GetChild("Pic", cell)
  local typeBg = self:GetChild("TypeBg", cell)
  local typeTxt = self:GetChild("TypeTxt", cell)
  local name = self:GetChild("Name", cell)
  local author = self:GetChild("AuthorName", cell)
  local downNum = self:GetChild("DownNum", cell)
  local sendNum = self:GetChild("SendNum", cell)
  local btn = self:GetChild("Btn", cell)
  typeTxt:SetText(data.typeTxt or "")
  self.interface:ShowHide(typeBg, data.typeTxt ~= nil)
  name:SetText(data.name or "")
  author:SetText(data.authorName or "")
  downNum:SetText(data.downNum or "")
  sendNum:SetText(data.sendNum or "")
  btn:SetClientID(index)
  pic:SetTexture("ui/login_bg.png")
  GetMapThumbnail(data.oldMapData, pic:GetName())
  if data.gameLabel then
    SetRoomTag(nil, typeTxt, data.gameLabel, nil)
  end
  self.interface:ShowHide(typeBg, data.gameLabel ~= nil)
  self.interface:ShowHide(typeTxt, data.gameLabel ~= nil)
  return cell
end

function WorkSpaceDetailView:UpdateMemberList(viewType, num, oldNum, paramOffSet)
  local num = num or 0
  local oldOffsetY = paramOffSet or 0
  if not paramOffSet and oldNum ~= num and num ~= 0 then
    oldOffsetY = self.memberList:getCurOffsetY()
  end
  local sizeTmp = self.define.memberListSize[viewType]
  self.memberList:SetSize(sizeTmp[1], sizeTmp[2])
  self.memberList:initData(sizeTmp[1], sizeTmp[2], num, 1, false)
  self.memberList:setCurOffsetY(oldOffsetY)
end

function WorkSpaceDetailView:UpdateMemberListCell(tableview, data, index, viewType)
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    local parentName = tableview:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate("Button", parentName .. "Child" .. uiidx, "WorkSpaceDetailMemTemplete", parentName)
  end
  cell:Show()
  local tmpSize = self.define.memberCellSize[viewType]
  cell:SetSize(tmpSize[1], tmpSize[2])
  self.interface:RefreshMemberCell({
    cell = cell,
    cellIdx = uiidx,
    cellFrom = "WorkSpaceDetailView",
    memberData = data,
    index = index
  })
  return cell
end

function WorkSpaceDetailView:GetMemberListCurOffset()
  return self.memberList:getCurOffsetY()
end

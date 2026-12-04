local MiniWorksFrameSearchView = Class("MiniWorksFrameSearchView", ClassList.UIBaseView)

function MiniWorksFrameSearchView:Create(param)
  return ClassList.MiniWorksFrameSearchView.new(param)
end

function MiniWorksFrameSearchView:Init()
  self.listview = getglobal("MiniWorksFrameSearchList")
  self.listRoomBoxView = getglobal("MiniWorksFrameSearchRoomList")
  self.newSwitchSearchBtn = getglobal("MiniWorksFrameSearchNewSwitchBtn")
  self.newSwitchSearchBtnType = getglobal("MiniWorksFrameSearchNewSwitchBtnType")
  self.newSwitchSearchFilterBtn1 = getglobal("MiniWorksFrameSearchNewSwitchBtnFilter1")
  self.newSwitchSearchFilterBtn1Type = getglobal("MiniWorksFrameSearchNewSwitchBtnFilter1Type")
  self.newSwitchSearchFilterBtn2 = getglobal("MiniWorksFrameSearchNewSwitchBtnFilter2")
  self.newSwitchSearchFilterBtn2Type = getglobal("MiniWorksFrameSearchNewSwitchBtnFilter2Type")
  self.newSwitchSearchBtnCloseBtn = getglobal("MiniWorksFrameSearchNewSwitchBtnCloseBtn")
end

function MiniWorksFrameSearchView:ShowNoResultFrame(isNoRoom)
  if isNoRoom then
    getglobal("MiniWorksFrameSearchArchiveBoxNull"):Show()
    getglobal("MiniWorksFrameSearchArchiveBoxNullTitle"):Show()
    getglobal("MiniWorksFrameSearchArchiveBoxNullTitleS"):Show()
  else
    getglobal("MiniWorksFrameSearchArchiveBoxNull"):Hide()
    getglobal("MiniWorksFrameSearchArchiveBoxNullTitle"):Hide()
    getglobal("MiniWorksFrameSearchArchiveBoxNullTitleS"):Hide()
  end
end

function MiniWorksFrameSearchView:UpdateRecordView()
  local num = #mapservice.searchRecordMap
  local isDownSpace = false
  if getglobal("MiniWorksFrameSearchArchiveBoxHotRecommend"):IsShown() then
    getglobal("MiniWorksFrameSearchArchiveBoxHistoryRecord"):SetPoint("topleft", "MiniWorksFrameSearchArchiveBox", "topleft", 19, 180)
    isDownSpace = true
  else
    getglobal("MiniWorksFrameSearchArchiveBoxHistoryRecord"):SetPoint("topleft", "MiniWorksFrameSearchArchiveBox", "topleft", 19, 20)
  end
  if num == 0 then
    getglobal("MiniWorksFrameSearchArchiveBoxDelBtn"):Hide()
    return
  else
    self:StandReport(self.define.ReportMain, "SEARCH_HISTORY", "HistoryWordCard", "view")
    self:StandReport(self.define.ReportMain, "SEARCH_HISTORY", "Clear", "view")
    getglobal("MiniWorksFrameSearchArchiveBoxDelBtn"):Show()
  end
  local sum1 = 0
  local heigh1 = 0
  local firstX = 32
  local seqX = 15
  for i = 1, num do
    local recordBtn = getglobal("MiniWorksFrameSearchArchiveBoxRecord" .. i)
    local recordName = getglobal("MiniWorksFrameSearchArchiveBoxRecord" .. i .. "Name")
    recordName:SetText(mapservice.searchRecordMap[i][1])
    local len = getStringCharCount(recordName:GetText())
    recordBtn:SetSize(len * 22 + 26, 50)
    recordName:SetSize(len * 25, 25)
    recordBtn:SetSize(recordName:GetTextExtentWidth(mapservice.searchRecordMap[i][1]) + 26, 50)
    recordName:SetSize(recordName:GetTextExtentWidth(mapservice.searchRecordMap[i][1]), 25)
    local width = recordBtn:GetWidth()
    if 1000 < sum1 + width + firstX then
      sum1 = 0
      heigh1 = heigh1 + 1
    end
    if sum1 == 0 then
      recordBtn:SetPoint("topleft", "MiniWorksFrameSearchArchiveBoxLine", "topleft", firstX, heigh1 * 65 + 18)
    elseif 1 < i then
      recordBtn:SetPoint("left", "MiniWorksFrameSearchArchiveBoxRecord" .. i - 1, "right", seqX, 0)
    end
    sum1 = sum1 + width + seqX
    if heigh1 < 5 or not isDownSpace then
      recordBtn:Show()
    end
  end
end

function MiniWorksFrameSearchView:UpdateHotWordView()
  local switchHotWordBtn = getglobal("MiniWorksFrameSearchArchiveBoxHotWordSwitchBtn")
  local hotwordLine = getglobal("MiniWorksFrameSearchArchiveBoxLine1")
  local hotwordTitle = getglobal("MiniWorksFrameSearchArchiveBoxHotRecommend")
  local hotwordlist = GetInst("NSearchPlatformService"):GetHotWordList()
  local num = #hotwordlist
  num = num > self.define.HotWordMaxLimit and self.define.HotWordMaxLimit or num
  if num == 0 then
    switchHotWordBtn:Hide()
    hotwordLine:Hide()
    hotwordTitle:Hide()
    return
  else
    switchHotWordBtn:Show()
    hotwordLine:Show()
    hotwordTitle:Show()
    self:StandReport(self.define.ReportMain, "SEARCH_HOT_WORDS", "HotWordsCard", "view")
    self:StandReport(self.define.ReportMain, "SEARCH_HOT_WORDS", "ChangeOneBatch", "view")
  end
  local sum1 = 0
  local heigh1 = 0
  local showCount = 0
  local firstX = 32
  local seqX = 15
  for i = 1, self.define.HotWordMaxLimit do
    local hotwordBtn = getglobal("MiniWorksFrameSearchArchiveBoxHotWord" .. i)
    hotwordBtn:Hide()
    if i <= num and heigh1 < self.define.HotWordLineLimit then
      local hotwordName = getglobal("MiniWorksFrameSearchArchiveBoxHotWord" .. i .. "Name")
      local fireMark = getglobal("MiniWorksFrameSearchArchiveBoxHotWord" .. i .. "FireMark")
      hotwordName:SetText(hotwordlist[i].word or "")
      fireMark:Hide()
      if hotwordlist[i].fire then
        fireMark:Show()
      end
      local len = getStringCharCount(hotwordName:GetText())
      hotwordBtn:SetSize(len * 22 + 26, 50)
      hotwordName:SetSize(len * 25, 25)
      local width = hotwordBtn:GetWidth()
      if 1000 < sum1 + width + firstX then
        sum1 = 0
        heigh1 = heigh1 + 1
      end
      if heigh1 < self.define.HotWordLineLimit then
        showCount = showCount + 1
        if sum1 == 0 then
          hotwordBtn:SetPoint("topleft", "MiniWorksFrameSearchArchiveBoxLine1", "topleft", firstX, heigh1 * 65 + 18)
        else
          hotwordBtn:SetPoint("left", "MiniWorksFrameSearchArchiveBoxHotWord" .. i - 1, "right", seqX, 0)
        end
        sum1 = sum1 + width + seqX
        hotwordBtn:Show()
      end
    end
  end
  hotwordTitle:SetPoint("topleft", "MiniWorksFrameSearchArchiveBox", "topleft", 19, 20)
  return showCount
end

function MiniWorksFrameSearchView:ClearAllWorkSearchUI(roleMaxCount, mapMaxCount)
  for i = 1, 10 do
    getglobal("MiniWorksFrameSearchArchiveBoxRecord" .. i):Hide()
  end
  for i = 1, self.define.HotWordMaxLimit do
    getglobal("MiniWorksFrameSearchArchiveBoxHotWord" .. i):Hide()
  end
  getglobal("MiniWorksFrameSearchArchiveBoxHotRecommend"):Hide()
  getglobal("MiniWorksFrameSearchArchiveBoxHistoryRecord"):Hide()
  getglobal("MiniWorksFrameSearchArchiveBoxDelBtn"):Hide()
  getglobal("MiniWorksFrameSearchArchiveBoxLine"):Hide()
  getglobal("MiniWorksFrameSearchArchiveBoxLine1"):Hide()
  getglobal("MiniWorksFrameSearchArchiveBoxHotWordSwitchBtn"):Hide()
  getglobal("MiniWorksFrameSearchArchiveBoxNull"):Hide()
  getglobal("MiniWorksFrameSearchArchiveBoxNullTitle"):Hide()
  getglobal("MiniWorksFrameSearchArchiveBoxNullTitleS"):Hide()
  MiniworksSelfCenterShowBackBtn(true)
  RoomFrameShowBackBtn(true)
end

function MiniWorksFrameSearchView:UpdateFilter(isSearchMapType)
  local typeName = getglobal("MiniWorksFrameSearchSwitchBtnType")
  local switchBtn = getglobal("MiniWorksFrameSearchFilter")
  local tickBtn = getglobal("MiniWorksFrameSearchTickBtn")
  local filter = getglobal("ArchiveFilterFrame")
  local default = getglobal("MiniWorksFrameSearchInputEdit")
  self.newSwitchSearchBtnCloseBtn:Hide()
  self.newSwitchSearchFilterBtn1:Hide()
  self.newSwitchSearchFilterBtn2:Hide()
  if isSearchMapType then
    if mapservice.searchType == 1 then
      typeName:SetText(GetS(21818))
      self.newSwitchSearchBtnType:SetText(GetS(21818))
      switchBtn:Show()
      tickBtn:Hide()
      default:SetDefaultText(GetS(21820))
    elseif mapservice.searchType == 2 then
      typeName:SetText(GetS(21817))
      self.newSwitchSearchBtnType:SetText(GetS(21817))
      switchBtn:Hide()
      tickBtn:Hide()
      filter:Hide()
      default:SetDefaultText(GetS(21819))
    end
  else
    typeName:SetText(GetS(290))
    self.newSwitchSearchBtnType:SetText(GetS(290))
    switchBtn:Hide()
    tickBtn:Hide()
    filter:Hide()
    default:SetDefaultText(GetS(574))
  end
end

function MiniWorksFrameSearchView:HideAll(roleMaxCount, mapMaxCount)
  for i = 1, 10 do
    getglobal("MiniWorksFrameSearchArchiveBoxRecord" .. i):Hide()
  end
  for i = 1, 25 do
    getglobal("MiniWorksFrameSearchArchiveBoxHotWord" .. i):Hide()
  end
  getglobal("MiniWorksFrameSearchArchiveBoxRoleInfo"):Hide()
  getglobal("MiniWorksFrameSearchList"):SetFrameLevel(-1)
  getglobal("MiniWorksFrameSearchList"):SetPoint("topleft", "MiniWorksFrameSearch", "topleft", 0, 0)
  getglobal("MiniWorksFrameSearchArchiveBox"):setSlidingY(true)
  getglobal("MiniWorksFrameSearchList"):Hide()
  print("HideAll", roleMaxCount, mapMaxCount)
  for i = 1, roleMaxCount do
    local authorCell = getglobal("MiniWorksFrameSearchArchiveBoxAuthor" .. i)
    if authorCell then
      authorCell:Hide()
    end
  end
  for i = 1, mapMaxCount do
    local archui = getglobal("MiniWorksFrameSearchListArchive" .. i)
    if archui then
      archui:Hide()
    end
  end
  getglobal("MiniWorksFrameSearchArchiveBoxNull"):Hide()
  getglobal("MiniWorksFrameSearchArchiveBoxNullTitle"):Hide()
  getglobal("MiniWorksFrameSearchInputEdit"):SetText("")
  getglobal("MiniWorksFrameSearchArchiveBoxHistoryRecord"):Show()
  getglobal("MiniWorksFrameSearchArchiveBoxDelBtn"):Show()
  getglobal("MiniWorksFrameSearchArchiveBoxLine"):Show()
  if self.listRoomBoxView:IsShown() then
    self.listRoomBoxView:Hide()
    getglobal("MiniWorksFrameSearchArchiveBox"):Show()
  end
end

function MiniWorksFrameSearchView:UpdateRoleFocus(uin, bShow)
  getglobal("MiniWorksFrameSearchArchiveBoxRoleInfo"):Show()
  self.listview:Show()
  self.listview:SetPoint("topleft", "MiniWorksFrameSearch", "topleft", 0, 130)
  getglobal("MiniWorksFrameSearchArchiveBox"):setSlidingY(false)
  getglobal("MiniWorksFrameSearchArchiveBox"):setCurOffsetY(0)
  local isAttention = CanFollowPlayer(uin)
  if not bShow then
    isAttention = not isAttention
  end
  if isAttention then
    getglobal("MiniWorksFrameSearchArchiveBoxRoleInfoFocus"):Disable()
    getglobal("MiniWorksFrameSearchArchiveBoxRoleInfoFocusIcon"):SetTexUV("icon_like_h.png")
  else
    getglobal("MiniWorksFrameSearchArchiveBoxRoleInfoFocus"):Enable()
    getglobal("MiniWorksFrameSearchArchiveBoxRoleInfoFocusIcon"):SetTexUV("icon_like_n.png")
  end
end

function MiniWorksFrameSearchView:UpdateRoleInfo(ret, roleMaxCount, mapMaxCount)
  if not getglobal("MiniWorksFrameBackBtn"):IsShown() and getglobal("MiniWorksFrame"):IsShown() then
    return
  end
  getglobal("MiniWorksFrameSearchArchiveBox"):Show()
  getglobal("MiniWorksFrameSearchArchiveBoxRoleInfo"):Hide()
  getglobal("MiniWorksFrameSearchList"):SetFrameLevel(-1)
  getglobal("MiniWorksFrameSearchList"):Hide()
  getglobal("MiniWorksFrameSearchList"):SetPoint("topleft", "MiniWorksFrameSearch", "topleft", 0, 0)
  getglobal("MiniWorksFrameSearchArchiveBox"):setSlidingY(true)
  local input = getglobal("MiniWorksFrameSearchInputEdit"):GetText()
  for i = 1, mapMaxCount do
    local uinFram = getglobal("MiniWorksFrameSearchListArchive" .. i)
    if uinFram then
      uinFram:Hide()
    end
  end
  local query_workspace_info = {}
  for i = 1, roleMaxCount do
    local role = UIFrameMgr:CreateFrameByTemplate("Button", "MiniWorksFrameSearchArchiveBoxAuthor" .. i, "WorksSelectAuthorTemplate", "MiniWorksFrameSearchArchiveBox")
    role:SetClientID(i)
    if i <= #mapservice.searchLastList then
      local icon = getglobal("MiniWorksFrameSearchArchiveBoxAuthor" .. i .. "PicIcon")
      local iconBox = getglobal("MiniWorksFrameSearchArchiveBoxAuthor" .. i .. "PicIconBox")
      local workFram = getglobal("MiniWorksFrameSearchArchiveBoxAuthor" .. i)
      local iconBtn = getglobal("MiniWorksFrameSearchArchiveBoxAuthor" .. i .. "Pic")
      local name = getglobal("MiniWorksFrameSearchArchiveBoxAuthor" .. i .. "Name")
      local uin = getglobal("MiniWorksFrameSearchArchiveBoxAuthor" .. i .. "AuthorName")
      local btn = getglobal("MiniWorksFrameSearchArchiveBoxAuthor" .. i .. "FuncBtn")
      local funCount = getglobal("MiniWorksFrameSearchArchiveBoxAuthor" .. i .. "Down")
      local mapCount = getglobal("MiniWorksFrameSearchArchiveBoxAuthor" .. i .. "NowPlayer")
      local WorkSpaceBtn = getglobal("MiniWorksFrameSearchArchiveBoxAuthor" .. i .. "WorkSpace")
      WorkSpaceBtn:Hide()
      local WorkSpaceBtnBg = getglobal("MiniWorksFrameSearchArchiveBoxAuthor" .. i .. "WorkSpaceBg")
      local WorkSpaceBtnName = getglobal("MiniWorksFrameSearchArchiveBoxAuthor" .. i .. "WorkSpaceName")
      role:Show()
      local num = #ret
      if i <= num then
        workFram:Show()
        if ret[i].profile.RoleInfo and ret[i].profile.RoleInfo.NickName then
          local text = JoinHighlightString(ret[i].profile.RoleInfo.NickName, input)
          name:SetText(ReplaceFilterString(text))
          HeadCtrl:SetPlayerHeadByUin(icon:GetName(), ret[i].uin, ret[i].profile.RoleInfo.head_id, ret[i].profile.RoleInfo.SkinID, ret[i].profile.RoleInfo.HasAvatar)
          iconBox:SetTexture(HeadFrameCtrl:getTexPath(ret[i].profile.head_frame_id or 1))
        end
        uin:SetText("(" .. getShortUin(ret[i].uin) .. ")")
        btn:SetClientUserData(0, ret[i].uin)
        iconBtn:SetClientUserData(0, ret[i].uin)
        funCount:SetText(ret[i].profile.fun_count)
        mapCount:SetText(ret[i].profile.map_count)
        local auth_uin = ret[i].uin
        WorkSpaceBtn:SetClientUserData(0, auth_uin)
        local item = {
          role = role,
          WorkSpaceBtn = WorkSpaceBtn,
          WorkSpaceBtnBg = WorkSpaceBtnBg,
          WorkSpaceBtnName = WorkSpaceBtnName
        }
        query_workspace_info[auth_uin] = item
      else
        workFram:Hide()
      end
    else
      role:Hide()
    end
    local height = math.modf((i - 1) / 2) * self.define.ArchieveHeight
    if i % 2 == 1 then
      role:SetPoint("topright", "MiniWorksFrameSearchArchiveBoxPlane", "top", -3, height)
    else
      role:SetPoint("topleft", "MiniWorksFrameSearchArchiveBoxPlane", "top", 3, height)
    end
    local listWidth = self.listview:GetRealWidth2()
    local listHeight = self.listview:GetRealHeight2()
    getglobal("MiniWorksFrameSearchArchiveBoxPlane"):SetWidth(listWidth)
    if height <= listHeight then
      height = listHeight
      getglobal("MiniWorksFrameSearchArchiveBoxPlane"):SetHeight(height)
    else
      getglobal("MiniWorksFrameSearchArchiveBoxPlane"):SetHeight(height + self.define.ArchieveHeight + 50)
    end
  end
  GetInst("UIManager"):GetCtrl("MiniWorksFrameSearch").model:SetWorkSpaceInfos(nil)
  self:QueryPlayersWorkSpaceInfo(query_workspace_info)
end

function MiniWorksFrameSearchView:QueryPlayersWorkSpaceInfo(infos)
  local uins = {}
  for k, _ in pairs(infos) do
    table.insert(uins, k)
  end
  if 0 < #uins then
    GetInst("WorkSpaceDataManager"):ReqWorkSpacesInfoByUins(uins, function(ret, workSpaceInfoByUins, userData)
      if workSpaceInfoByUins then
        GetInst("UIManager"):GetCtrl("MiniWorksFrameSearch").model:SetWorkSpaceInfos(workSpaceInfoByUins)
        for k, v in pairs(workSpaceInfoByUins) do
          if userData[k] then
            local workName = v.workName
            local item = userData[k]
            local WorkSpaceBtn = item.WorkSpaceBtn
            local WorkSpaceBtnBg = item.WorkSpaceBtnBg
            local WorkSpaceBtnName = item.WorkSpaceBtnName
            WorkSpaceBtn:Show()
            WorkSpaceBtnName:SetText(string.format("%s", workName))
            local namewidth = WorkSpaceBtnName:GetTextExtentWidth(string.format("%s", workName)) or 100
            WorkSpaceBtnBg:SetSize(namewidth + 35, 24)
            WorkSpaceBtn:SetSize(namewidth + 35 + 15, 40)
            local parentName = WorkSpaceBtn:GetParent()
            local nameNode = getglobal(parentName .. "Name")
            if nameNode then
              local nameText = nameNode:GetText()
              local namewidth = nameNode:GetTextExtentWidth(nameText)
              WorkSpaceBtn:SetPoint("left", parentName .. "Name", "left", namewidth + 30, 0)
              if 200 < namewidth then
                WorkSpaceBtnName:Hide()
                WorkSpaceBtnBg:Hide()
              end
            end
          end
        end
      end
    end, infos)
  end
end

function MiniWorksFrameSearchView:UpdateSearchMaps(mapMaxCount)
  if not getglobal("MiniWorksFrameBackBtn"):IsShown() and getglobal("MiniWorksFrame"):IsShown() then
    return
  end
  if not getglobal("MiniWorksFrameSearchArchiveBoxRoleInfo"):IsShown() then
    self.listview:Show()
    self.listview:SetPoint("topleft", "MiniWorksFrameSearch", "topleft", 0, 0)
    getglobal("MiniWorksFrameSearchArchiveBox"):setSlidingY(false)
  end
  self.listview:Show()
  local listWidth = self.listview:GetRealWidth2()
  local listHeight = self.listview:GetRealHeight2()
  self.listview:initData(listWidth, listHeight, 5, 2, true)
  self.listview:setCurOffsetY(0)
  local plane = getglobal("MiniWorksFrameSearchListPlane")
  local totalHeight = (math.ceil(#mapservice.searchedMaps / 2) + 1) * self.define.ArchieveHeight
  if totalHeight < self.listview:GetRealHeight() then
    totalHeight = self.listview:GetRealHeight()
  end
  plane:SetHeight(totalHeight)
end

function MiniWorksFrameSearchView:UpdateSearchRooms(isNoRoom)
  self:ClearAllWorkSearchUI()
  if isNoRoom then
    getglobal("MiniWorksFrameSearchArchiveBoxNullTitle"):SetText(GetS(21824))
    getglobal("MiniWorksFrameSearchArchiveBoxNullTitleS"):SetText(GetS(21856))
  else
    self.listRoomBoxView:Show()
  end
  self:ShowNoResultFrame(isNoRoom)
end

function MiniWorksFrameSearchView:UpdateSearchMapsByUinInfo(ret)
  HeadCtrl:SetPlayerHeadByUin("MiniWorksFrameSearchArchiveBoxRoleInfoHeadIcon", ret[1].uin, ret[1].profile.RoleInfo.head_id, nil, ret[1].profile.RoleInfo.HasAvatar)
  HeadFrameCtrl:SetPlayerheadFrameName("MiniWorksFrameSearchArchiveBoxRoleInfoHeadIconBox", ret[1].profile.head_frame_id)
  getglobal("MiniWorksFrameSearchArchiveBoxRoleInfoUin"):SetText(getShortUin(ret[1].uin))
  getglobal("MiniWorksFrameSearchArchiveBoxRoleInfoName"):SetText(ReplaceFilterString(ret[1].profile.RoleInfo.NickName))
end

function MiniWorksFrameSearchView:GetListRealSize()
  return self.listview:GetRealWidth2(), self.listview:GetRealHeight2()
end

function MiniWorksFrameSearchView:StandReport(sID, cID, oID, event, eventTb)
  eventTb = eventTb or {}
  eventTb.trace_id = self.define.ReportAppendTraceid
  standReportEvent(sID, cID, oID, event, eventTb)
end

function MiniWorksFrameSearchView:UpdateFrame(param)
  if param and param.islobby then
    getglobal("MiniWorksFrameSearch"):SetPoint("center", "$parent", "center", 0, 60)
    self:GetChild("ChenDi"):Show()
    getglobal("MiniWorksFrameSearch"):SetWidthEx(1)
    getglobal("MiniWorksFrameSearch"):SetHeightEx(1)
    self:GetChild("Bkg"):SetWidthEx(1)
    self:GetChild("Bkg"):SetHeightEx(0.916)
    self:GetChild("List"):SetWidthEx(1)
    self:GetChild("List"):SetHeightEx(0.916)
    self:GetChild("ArchiveBox"):SetWidthEx(1)
    self:GetChild("ArchiveBox"):SetHeightEx(0.916)
    self:GetChild("CloseBtn"):Show()
  else
    getglobal("MiniWorksFrameSearch"):SetPoint("topleft", "$parent", "topleft", 192, 116)
    getglobal("MiniWorksFrameSearch"):SetWidthEx(0.8375)
    getglobal("MiniWorksFrameSearch"):SetHeightEx(0.825)
    self:GetChild("ChenDi"):Hide()
    self:GetChild("Bkg"):SetWidthEx(1)
    self:GetChild("Bkg"):SetHeightEx(1)
    self:GetChild("List"):SetWidthEx(1)
    self:GetChild("List"):SetHeightEx(1)
    self:GetChild("ArchiveBox"):SetWidthEx(1)
    self:GetChild("ArchiveBox"):SetHeightEx(1)
    self:GetChild("CloseBtn"):Hide()
  end
end

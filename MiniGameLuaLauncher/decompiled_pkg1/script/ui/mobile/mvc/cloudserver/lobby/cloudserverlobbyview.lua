local CloudServerLobbyView = Class("CloudServerLobbyView", ClassList.UIBaseView)

function CloudServerLobbyView:Create(param)
  local obj = ClassList.CloudServerLobbyView.new(param)
  obj:AfterInit()
  return obj
end

function CloudServerLobbyView:Init()
end

function CloudServerLobbyView:AfterInit()
  self.m_curShowRecentlyCacheData = {}
  self:InitLeftBtn(#self.define.TabBtns)
  TemplateTabBtn_Init("CloudServerLobbyLeftFrameBoxBtn", self.define.TabBtns, "CloudServerLobbyLeftFrameBoxPlane", "topleft", 0)
  for i = 1, self.define.MaxRoomBtnNum do
    local btn = getglobal("CloudServerLobbyServerListBtn" .. i)
    local y = (math.ceil(i / 2) - 1) * 140
    if i % 2 == 1 then
      btn:SetPoint("topright", "CloudServerLobbyServerListPlane", "top", -5, y)
    else
      btn:SetPoint("topleft", "CloudServerLobbyServerListPlane", "top", 5, y)
    end
  end
  self.listframe = getglobal("CloudServerLobbyServerList")
  self.listplane = getglobal("CloudServerLobbyServerListPlane")
  self.recentlyplane = getglobal("CloudServerLobbyServerRecent")
  self.recentlylist = getglobal("CloudServerLobbyServerRecentList")
  self.collectMapList = getglobal("MultiplayerMapCollectList")
  self.recentlyNil = getglobal("CloudServerLobbyServerRecentNoRoom")
  self.CONST_RecentlyItemTemplate = "CloudServerLobbyTeamplate_Recently"
  self.recentlyNil:Hide()
  self.search = getglobal("CloudServerLobbySearch")
  getglobal("CloudServerLobbyTitleBkgHelp"):Hide()
  getglobal("CloudServerLobbyTitleName"):SetText(GetS(3443))
  getglobal("CloudServerLobbyTitleName"):SetAnchorOffset(30, 0)
  self.mylistframe = getglobal("CloudServerLobbyMyServerList")
  self.mylistempty = getglobal("CloudServerLobbyMyServerListEmptyFrame")
  self.SubTab2 = getglobal("CloudServerLobbySubTab2")
  self.SubTab3 = getglobal("CloudServerLobbySubTab3")
  self.SubTab1 = getglobal("CloudServerLobbySubTab1")
  self.VersionUpgradeBtn = getglobal("CloudServerLobbyVersionUpgradeBtn")
  self.BatProBtn = getglobal("CloudServerLobbyBatProBtn")
  _G[self.recentlylist:GetName() .. "_tableCellAtIndex"] = self:FuncHandler(self, self.RecentlyListUpdateCellInfo)
  _G[self.recentlylist:GetName() .. "_numberOfCellsInTableView"] = self:FuncHandler(self, self.RecentlyListGetCellCount)
  _G[self.recentlylist:GetName() .. "_tableCellSizeForIndex"] = self:FuncHandler(self, self.RecentlyListGetCellSize)
  _G[self.recentlylist:GetName() .. "_tableCellWillRecycle"] = self:FuncHandler(self, self.RecentlyListRecycleCell)
  _G[self.collectMapList:GetName() .. "_tableCellAtIndex"] = self:FuncHandler(self, self.ColllectMap_Cell)
  _G[self.collectMapList:GetName() .. "_numberOfCellsInTableView"] = self:FuncHandler(self, self.CollectMap_Number)
  _G[self.collectMapList:GetName() .. "_tableCellSizeForIndex"] = self:FuncHandler(self, self.CollectMap_Size)
  _G[self.collectMapList:GetName() .. "_tableCellWillRecycle"] = self:FuncHandler(self, self.CollectMap_OnRecycle)
  self:InitRecentReportMgr()
end

function CloudServerLobbyView:InitRecentReportMgr()
  self.RecentReportMgr = {
    locked = false,
    dirty = false,
    reportInfos = {},
    gamelabel = 0,
    tick = 0,
    SetReportInfos = function(self, infos, gamelabel, requestid)
      self.reportInfos = infos or {}
      self.gamelabel = gamelabel or 1
      self.requestid = requestid
    end,
    Mark = function(self, index, shown)
      shown = shown or false
      if index and self.reportInfos[index] then
        local tmp = self.reportInfos[index]
        tmp._shown_ = tmp._shown_ or false
        if tmp._shown_ ~= shown then
          tmp._shown_ = shown
          if not self.locked and shown then
            self.dirty = true
          end
        end
      end
    end,
    Reset = function(self)
      self.reportInfos = {}
      self.gamelabel = 0
      self.locked = false
      self.dirty = false
    end,
    ResetTick = function(self)
      self.tick = 0
    end,
    Update = function(self)
      if self.dirty then
        self.tick = self.tick + 1
        if self.tick >= 1 then
          self:ResetTick()
          self:Report()
        end
      end
    end,
    Report = function(self, force)
      if force or not self.locked and self.dirty then
        local isOk = false
        local rp = {
          cid = {},
          slot = {},
          standby3 = {}
        }
        for index, value in ipairs(self.reportInfos) do
          if value._shown_ then
            isOk = true
            table.insert(rp.cid, value.cid)
            table.insert(rp.slot, value.slot)
            table.insert(rp.standby3, value.standby3)
          end
        end
        if isOk then
          if self.requestid and ReportMgr and ReportMgr.setExpInfo then
            ReportMgr:setExpInfo(nil, nil, self.requestid)
          end
          rp.cid = table.concat(rp.cid, ",")
          rp.slot = table.concat(rp.slot, ",")
          rp.standby3 = table.concat(rp.standby3, ",")
          standReportEvent("10", "MINI_MUTIPLAYERLOBBY_MYREC_1", "SmallMapCard", "view", rp)
          self.dirty = false
        end
      end
    end,
    ReportOne = function(self, index, oID, event)
      if index and self.reportInfos[index] then
        local rp = {
          cid = self.reportInfos[index].cid,
          slot = self.reportInfos[index].slot,
          standby3 = self.reportInfos[index].standby3
        }
        if self.requestid and ReportMgr and ReportMgr.setExpInfo then
          ReportMgr:setExpInfo(nil, nil, self.requestid)
        end
        standReportEvent("10", ReportGetFilterMutCID(self.gamelabel), oID or "-", event or "-", rp)
      end
    end
  }
end

function CloudServerLobbyView:FuncHandler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function CloudServerLobbyView:InitLeftBtn(id)
  for i = 1, #self.define.TabBtns do
    local btnName = i < #self.define.TabBtns and "CloudServerLobbyLeftFrameBoxBtn" .. i or "CloudServerLobbyLeftFrameMyServer"
    if not HasUIFrame(btnName) then
      print("not have btn name", btnName)
      break
    end
    getglobal(btnName):Show()
    local name = getglobal(btnName .. "Name")
    local normal = getglobal(btnName .. "Normal")
    local checked = getglobal(btnName .. "Checked")
    local icon = getglobal(btnName .. "Icon")
    if id == i then
      normal:Hide()
      checked:Show()
      if i ~= #self.define.TabBtns then
        name:SetTextColor(255, 135, 63)
        icon:SetTexUV(self.define.TabBtns[i].checkIcon)
      end
    else
      normal:Show()
      checked:Hide()
      if i ~= #self.define.TabBtns then
        name:SetTextColor(158, 225, 231)
        icon:SetTexUV(self.define.TabBtns[i].normalIcon)
      end
    end
  end
  local showid = 2
  for key, v in ipairs(self.define.SubBtns) do
    for _, val in ipairs(v) do
      local btn = getglobal("CloudServerLobby" .. val)
      if key == showid then
        btn:Show()
      else
        btn:Hide()
      end
    end
  end
end

function CloudServerLobbyView:ShowCloudServerRoomUI(subTabType)
  self.listframe:Hide()
  self.recentlyplane:Hide()
  getglobal("CloudServerLobbyServerBkg"):Show()
  getglobal("CloudServerLobbyBuyBtn"):Hide()
  if subTabType == 1 then
    self.listframe:Show()
    self.mylistempty:Hide()
  elseif subTabType == 2 then
    self.mylistempty:Hide()
    if if_can_buy_rent_server() then
      getglobal("CloudServerLobbyBuyBtn"):Show()
    end
  elseif subTabType == 3 then
    self.mylistempty:Hide()
  end
end

function CloudServerLobbyView:HideCloudServerUI()
  self.listframe:Hide()
  getglobal("CloudServerLobbyServerBkg"):Hide()
  self.recentlyplane:Show()
end

function CloudServerLobbyView:RecentlyListUpdateCellInfo(tableView, index)
  local i = index + 1
  local templateName = self.CONST_RecentlyItemTemplate
  local uiFrame = self.recentlylist
  local cell, uiIndex = uiFrame:dequeueCell(0)
  if not cell then
    local itemName = uiFrame:GetName() .. "Btn" .. uiIndex
    local tableViewName = uiFrame:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, tableViewName)
  end
  cell:Show()
  if not cell then
    return
  end
  local buttonname = cell:GetName()
  local recentlyDesc = self.m_curShowRecentlyCacheData[i]
  if recentlyDesc == nil then
    cell:Hide()
    cell:SetClientUserData(0, 0)
  else
    cell:SetClientString(tostring(recentlyDesc.map_type))
    cell:SetClientUserData(0, i)
    self.RecentReportMgr:ResetTick()
    self.RecentReportMgr:Mark(i, true)
    local pic = getglobal(buttonname .. "Pic")
    local roomName = getglobal(buttonname .. "RoomName")
    local tag = getglobal(buttonname .. "Tag")
    local tagIcon = getglobal(buttonname .. "TagIcon")
    local count = getglobal(buttonname .. "Count")
    roomName:SetText(DefMgr:filterString(recentlyDesc.map_name))
    pic:SetTexture(mapservice.thumbnailDefaultTexture, true)
    if recentlyDesc.map_info then
      GetMapThumbnail(recentlyDesc.map_info, pic:GetName())
      Update_RoomTagInfo(recentlyDesc.map_info.label, recentlyDesc.map_info.worldtype, tagIcon, tag)
    else
      if recentlyDesc.thumbnail_url and recentlyDesc.thumbnail_md5 and recentlyDesc.thumbnail_url ~= "" and recentlyDesc.thumbnail_md5 ~= "" then
        local url_list = {
          recentlyDesc.thumbnail_url
        }
        local RoomThumbnailDir = "data/http/thumbs/"
        local cache_file_path = RoomThumbnailDir .. recentlyDesc.thumbnail_md5 .. ".png_"
        DownloadThumbnail(url_list, cache_file_path, pic:GetName(), recentlyDesc.thumbnail_md5, 0.3)
      elseif recentlyDesc.thumbnail_url and recentlyDesc.thumbnail_url ~= "" then
        local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(recentlyDesc.thumbnail_url)
        if getFileExt(thumbnail_) == "png" then
          thumbnail_ = thumbnail_ .. "_"
        end
        ns_http.func.downloadPng(recentlyDesc.thumbnail_url, thumbnail_, nil, pic:GetName())
      end
      if recentlyDesc.label then
        Update_RoomTagInfo(recentlyDesc.label, recentlyDesc.worldtype, tagIcon, tag)
      end
    end
    if recentlyDesc.room_count and tonumber(recentlyDesc.room_count) and 1 < tonumber(recentlyDesc.room_count) and GetS(50627) then
      count:SetText(GetS(50627, recentlyDesc.room_count))
    else
      count:SetText(GetS(1000183, recentlyDesc.room_count))
    end
  end
  return cell
end

function CloudServerLobbyView:RecentlyListGetCellCount(tableView)
  return #self.m_curShowRecentlyCacheData
end

function CloudServerLobbyView:RecentlyListGetCellSize(tableView, index)
  local colidx = math.mod(index, 2)
  return 10 + colidx * 533, 10, 523, 125
end

function CloudServerLobbyView:RecentlyListRecycleCell(tableView, cell)
  if cell then
    cell:Hide()
    local cidx = cell:GetClientUserData(0)
    if 0 < cidx then
      self.RecentReportMgr:Mark(cidx, false)
    end
  end
end

function CloudServerLobbyView:RefreshRecentlyMapUI(list)
  self.m_curShowRecentlyCacheData = list or self.m_curShowRecentlyCacheData
  local listWidth = self.recentlylist:GetRealWidth2()
  local listHeight = self.recentlylist:GetRealHeight2()
  local reportInfos = {}
  for i, value in ipairs(self.m_curShowRecentlyCacheData) do
    local reportInfo = {
      cid = value.map_type or "",
      slot = i,
      standby3 = value.room_count or 0
    }
    table.insert(reportInfos, reportInfo)
  end
  self.RecentReportMgr:Report()
  self.RecentReportMgr:Reset()
  self.RecentReportMgr:SetReportInfos(reportInfos)
  self.RecentReportMgr.locked = true
  self.recentlylist:initData(listWidth, listHeight, math.ceil(#self.m_curShowRecentlyCacheData / 2), 2, false)
  self:ShowNoRecently(#self.m_curShowRecentlyCacheData == 0)
  self.RecentReportMgr:Report(true)
  self.RecentReportMgr.locked = false
end

function CloudServerLobbyView:ShowNoRecently(value)
  if value then
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_MYREC_1", "NoResult", "view")
    self.recentlyNil:Show()
  else
    self.recentlyNil:Hide()
  end
end

function CloudServerLobbyView:HideCloudServerRoomUI()
  for i = 1, self.define.MaxRoomBtnNum do
    local btnname = "CloudServerLobbyServerListBtn" .. i
    if not HasUIFrame(btnname) then
      break
    end
    local room = getglobal(btnname)
    room:Hide()
    room:SetClientString("")
  end
end

function CloudServerLobbyView:ShowRoomByRoomDesc(uiname, roomDesc, reqtype, roomBtnIndex, roomtype, subtab)
  print("ShowRoomByRoomDesc", roomDesc)
  local serverid = roomDesc._k_
  local roomUin, roomid = getRoomUinAndRoomID(serverid)
  local roomUI = uiname .. roomid
  if reqtype == 2 then
    roomUI = uiname .. roomBtnIndex
  end
  local room = getglobal(roomUI)
  room:Show()
  room:SetClientString(serverid)
  room:SetClientUserData(0, roomid)
  room:SetClientUserData(1, roomtype)
  room:SetClientUserData(3, roomid)
  if reqtype == 2 then
    room:SetClientUserData(3, roomBtnIndex)
  end
  local roomName = getglobal(roomUI .. "RoomName")
  local uin = getglobal(roomUI .. "Uin")
  local enterBtn = getglobal(roomUI .. "EnterBtn")
  local enterBtnNormal = getglobal(roomUI .. "EnterBtnNormal")
  local enterPushedBG = getglobal(roomUI .. "EnterBtnPushedBG")
  local enterIcon = getglobal(roomUI .. "EnterBtnNumIcon")
  local playerNum = getglobal(roomUI .. "Num")
  local tag = getglobal(roomUI .. "Tag")
  local tagIcon = getglobal(roomUI .. "TagIcon")
  local version = getglobal(roomUI .. "Version")
  local versionbkg = getglobal(roomUI .. "VersionBkg")
  local collocBtn = getglobal(roomUI .. "Collect")
  local collectIcon = getglobal(roomUI .. "CollectIcon")
  local pic = getglobal(roomUI .. "Pic")
  local platformIcon = getglobal(roomUI .. "PlatformIcon")
  local timebtn = getglobal(roomUI .. "TimeBtn")
  local timeFont = getglobal(roomUI .. "TimeBtnTime")
  local pcHint = getglobal(roomUI .. "PCHint")
  local empty = getglobal(roomUI .. "Empty")
  local addicon = getglobal(roomUI .. "AddIcon")
  local setBtn = getglobal(roomUI .. "SetBtn")
  local neticon = getglobal(roomUI .. "NetIcon")
  local maintenanceicon = getglobal(roomUI .. "MaintenanceIcon")
  local progressbkg = getglobal(roomUI .. "UploadProgressBkg")
  local progressbar = getglobal(roomUI .. "UploadProgressBar")
  local violationBtn = getglobal(roomUI .. "ViolationBtn")
  local violationBtnTxt = getglobal(roomUI .. "ViolationBtnTxt")
  local mapViolationBtn = getglobal(roomUI .. "MapViolationBtn")
  if HasUIFrame(roomUI .. "GameStage") then
    local gamestage = getglobal(roomUI .. "GameStage")
    gamestage:SetText("")
  end
  if HasUIFrame(roomUI .. "GameStageBkg") then
    local gamestagebkg = getglobal(roomUI .. "GameStageBkg")
    gamestagebkg:Hide()
  end
  if HasUIFrame(roomUI .. "NearByBkg") then
    local nearbyBkg = getglobal(roomUI .. "NearByBkg")
    nearbyBkg:Hide()
  end
  if HasUIFrame(roomUI .. "NearBy") then
    local nearby = getglobal(roomUI .. "NearBy")
    nearby:SetText("")
  end
  if roomDesc.wid and 0 < roomDesc.wid then
    local tmpRoomName = GetCSRoomNameShow(roomDesc)
    local filteredName = DefMgr:filterString(tmpRoomName)
    roomName:SetText(filteredName)
    local ruin, rid = getRoomUinAndRoomID(roomDesc._k_)
    if ruin then
      uin:SetText(ruin .. "-" .. rid)
    else
      uin:SetText("")
    end
    platformIcon:SetTexUV("icon_cloud")
    platformIcon:SetSize(22, 16)
    platformIcon:Show()
    pcHint:Show()
    pcHint:SetText(GetS(9502))
    if CSCollectRoom:IsCollectRoom(serverid) then
      collectIcon:SetGray(false)
      collocBtn:Show()
    else
      collectIcon:SetGray(true)
      collocBtn:Hide()
    end
    version:SetText(roomDesc.ver)
    local curVersion = GetClientInfo():GetClientVersion()
    local myVer = math.floor(curVersion / 256)
    local roomVer = math.floor(GetClientInfo():clientVersionFromStr(roomDesc.ver) / 256)
    if myVer ~= roomVer then
      version:SetTextColor(238, 80, 18)
    else
      version:SetTextColor(219, 219, 219)
    end
    versionbkg:Show()
    local playercount = roomDesc.player_count or 0
    playerNum:SetText(playercount .. "/" .. roomDesc.player_max)
    playerNum:SetTextColor(1, 194, 16)
    if roomDesc.widblocked == true then
      pic:SetTexture("ui/snap_close.png")
      pic:SetDrawType(0)
    else
      pic:SetTexture(mapservice.thumbnailDefaultTexture, true)
      pic:SetDrawType(0)
      if roomDesc.thumbnail then
        local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(roomDesc.thumbnail)
        if getFileExt(thumbnail_) == "png" then
          thumbnail_ = thumbnail_ .. "_"
        end
        ns_http.func.downloadPng(roomDesc.thumbnail, thumbnail_, nil, roomUI .. "Pic")
      end
    end
    addicon:Hide()
    empty:SetText("")
    local lefttime = roomDesc.expire_time - getServerTime()
    timeFont:SetText(ConvertTimeToUnitFormat(lefttime, 5, 2))
    if lefttime <= 0 then
      timeFont:SetTextColor(255, 114, 58)
    else
      timeFont:SetTextColor(219, 219, 219)
    end
    timebtn:Show()
    if roomDesc.label then
      Update_RoomTagInfo(roomDesc.label, roomDesc.worldtype, tagIcon, tag)
    else
      tagIcon:Hide()
      tag:SetText("")
    end
    enterBtn:Show()
    local stat = roomDesc.stat + 1
    if roomDesc.op_stat then
      stat = 3
    end
    if roomDesc.stat and roomDesc.stat == 0 or lefttime <= 0 then
      stat = 1
      maintenanceicon:Hide()
      enterBtn:Enable()
      enterBtnNormal:SetGray(true)
      enterPushedBG:SetGray(true)
      enterIcon:SetGray(true)
    elseif roomDesc.maintain and roomDesc.maintain == 1 then
      maintenanceicon:Show()
      enterBtn:Enable()
      if ruin == AccountManager:getUin() then
        enterBtnNormal:SetGray(false)
        enterPushedBG:SetGray(false)
        enterIcon:SetGray(false)
      else
        enterBtnNormal:SetGray(true)
        enterPushedBG:SetGray(true)
        enterIcon:SetGray(true)
      end
    elseif roomDesc.stat and roomDesc.stat == 1 then
      maintenanceicon:Hide()
      enterBtn:Enable()
      enterBtnNormal:SetGray(false)
      enterPushedBG:SetGray(false)
      enterIcon:SetGray(false)
    end
    local iconTextures = {
      "icon_server_red_",
      "icon_wifi_green",
      "icon_server_yellow"
    }
    neticon:Show()
    neticon:SetTexUV(iconTextures[stat])
    enterBtn:SetClientString(roomDesc.room_name)
    progressbkg:Hide()
    progressbar:Hide()
    if violationBtn then
      if IsCSRoomViolation(roomDesc.open_svr) then
        violationBtn:Show()
        if roomUin == AccountManager:getUin() then
          if roomDesc.appeal then
            violationBtnTxt:SetText(GetS(9779))
          elseif getkv("cshaveChecked_" .. serverid) then
            violationBtnTxt:SetText(GetS(9778))
          else
            violationBtnTxt:SetText(GetS(3635))
          end
        else
          violationBtnTxt:SetText(GetS(3635))
        end
      else
        violationBtn:Hide()
        if roomUin == AccountManager:getUin() then
          setkv("cshaveChecked_" .. serverid, false)
        end
      end
    end
    if mapViolationBtn then
      if roomDesc.widblocked == true then
        mapViolationBtn:Show()
      else
        mapViolationBtn:Hide()
      end
    end
  elseif reqtype == 1 then
    roomName:SetText("")
    uin:SetText("")
    platformIcon:Hide()
    pcHint:SetText("")
    collocBtn:Hide()
    version:SetText("")
    versionbkg:Hide()
    local playercount = roomDesc.player_count or 0
    playerNum:SetText(playercount .. "/" .. roomDesc.player_max)
    playerNum:SetTextColor(101, 116, 168)
    tagIcon:Hide()
    tag:SetText("")
    local lefttime = roomDesc.expire_time - getServerTime()
    timeFont:SetText(ConvertTimeToUnitFormat(lefttime, 5, 2))
    if lefttime <= 0 then
      timeFont:SetTextColor(255, 114, 58)
    else
      timeFont:SetTextColor(219, 219, 219)
    end
    timebtn:Show()
    enterBtn:Hide()
    empty:SetText(GetS(9504))
    pic:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
    pic:SetTexUV("img_icon_lignt.png")
    pic:SetDrawType(0)
    addicon:Show()
    neticon:Hide()
    maintenanceicon:Hide()
    progressbkg:Hide()
    progressbar:Hide()
  elseif reqtype == 2 then
    room:Hide()
    room:SetClientString("")
  end
  if roomUin == AccountManager:getUin() then
    setBtn:Show()
  else
    setBtn:Hide()
  end
  if subtab == 1 then
    setBtn:Hide()
    timebtn:Hide()
  end
  if violationBtn then
    if setBtn:IsShown() then
      violationBtn:SetPoint("topright", roomUI .. "SetBtn", "topleft", 0, 0)
    else
      violationBtn:SetPoint("topright", roomUI, "topright", 0, 0)
    end
  end
end

function CloudServerLobbyView:ShowMyCloudServerRoom(roomlist, subtab)
  print("ShowMyCloudServerRoom")
  if #roomlist == 0 and subtab == 2 then
    self.mylistempty:Show()
    self:GetChild("Tip", self.mylistempty):SetText(GetS(9698))
  else
    self.mylistempty:Hide()
  end
  if subtab == 2 and if_can_buy_rent_server() then
    getglobal("CloudServerLobbyBuyBtn"):Show()
    getglobal("CloudServerLobbyBuyBtnCount"):SetText(#roomlist .. "/" .. self.define.ListViwMaxNumber)
  else
    getglobal("CloudServerLobbyBuyBtn"):Hide()
  end
end

function CloudServerLobbyView:UpdateRoomPlane(btn_number)
  local roomNumber = btn_number ~= nil and btn_number or 0
  print("btn_number", btn_number)
  for i = 1, self.define.MaxRoomBtnNum do
    if btn_number then
      break
    end
    if HasUIFrame("CloudServerLobbyServerListBtn" .. i) then
      local room = getglobal("CloudServerLobbyServerListBtn" .. i)
      if room:IsShown() then
        getglobal("CloudServerLobbyServerListEmptyFrame"):Hide()
        roomNumber = roomNumber + 1
      end
    end
  end
  local planeWidth = self.listplane:GetWidth()
  local boxHeight = self.listframe:GetRealHeight()
  local scaleY = UIFrameMgr:GetScreenScaleY()
  boxHeight = boxHeight / scaleY
  local plan_y = math.ceil(roomNumber / 2) * 140
  if boxHeight > plan_y then
    plan_y = boxHeight
  end
  self.listplane:SetSize(planeWidth, plan_y)
end

function CloudServerLobbyView:UpdateCollectNormalRoom()
  local normlCollectRooms = CSCollectRoom:GetNormalRoomList()
  local num = #normlCollectRooms
  local noFar = true
  for i = 1, self.define.MaxRoomBtnNum do
    local roomUI = "CloudServerLobbyServerListBtn" .. i
    local room = getglobal(roomUI)
    if i > num then
      room:Hide()
    else
      local roomDesc = normlCollectRooms[i]
      if roomDesc then
        room:Show()
        room:SetClientString("CollectNormalRoom")
        room:SetClientUserData(0, i)
        room:SetClientUserData(3, i)
        self:UpdateNormalRoom(roomUI, roomDesc)
        if i < 9 then
          local tb = {
            slot = tostring(i),
            cid = tostring(roomDesc.mapType)
          }
          self:parseRoomInfoForStandBy(roomDesc, tb)
          standReportEvent("10", "MINI_MUTIPLAYERLOBBY_MYFAR_1", "SmallMapCard", "view", tb)
        end
        noFar = false
      end
    end
  end
  if noFar then
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_MYFAR_1", "NoResult", "view")
  end
end

function CloudServerLobbyView:FindRecentlyOpenedNormalRoomByOwnerUin()
  local uin = 0
  local recentlyOpenedWorldList = AccountManager:getMyRecentlyOpenedWorldList()
  if recentlyOpenedWorldList then
    local ret = recentlyOpenedWorldList:loadLastJoinRoomInfo()
    if ret then
      local rvalue = recentlyOpenedWorldList:GetCacheHostUinRecently()
      if rvalue then
        uin = rvalue.m_roomOwnerUin
      end
    end
  end
  print("==========uin=======", uin)
  if uin ~= 0 then
    return AccountManager:findRoom(uin)
  end
end

function CloudServerLobbyView:FindRecentlyOpenedNormalRoomByOwnerUinAndMapType()
  local maptype = ""
  local uin = 0
  local recentlyOpenedWorldList = AccountManager:getMyRecentlyOpenedWorldList()
  if recentlyOpenedWorldList then
    local ret = recentlyOpenedWorldList:loadLastJoinRoomInfo()
    if ret then
      local rvalue = recentlyOpenedWorldList:GetCacheHostUinRecently()
      if rvalue then
        uin = rvalue.m_roomOwnerUin
        maptype = rvalue.m_mapType
      end
    end
  end
  if uin ~= 0 and maptype ~= "" then
    return AccountManager:findRecentlyOpendOwnerRoom(uin, maptype)
  end
end

function CloudServerLobbyView:UpdateNormalRoom(roomUI, roomDesc, index, from)
  local roomName = getglobal(roomUI .. "RoomName")
  local uin = getglobal(roomUI .. "Uin")
  local enterBtnNormal = getglobal(roomUI .. "EnterBtnNormal")
  local enterBtn = getglobal(roomUI .. "EnterBtn")
  local playerNum = getglobal(roomUI .. "Num")
  local tag = getglobal(roomUI .. "Tag")
  local tagIcon = getglobal(roomUI .. "TagIcon")
  local version = getglobal(roomUI .. "Version")
  local versionbkg = getglobal(roomUI .. "VersionBkg")
  local collocBtn = getglobal(roomUI .. "Collect")
  local collectIcon = getglobal(roomUI .. "CollectIcon")
  local pic = getglobal(roomUI .. "Pic")
  local platformIcon = getglobal(roomUI .. "PlatformIcon")
  local timebtn = getglobal(roomUI .. "TimeBtn")
  local timeFont = getglobal(roomUI .. "TimeBtnTime")
  local pcHint = getglobal(roomUI .. "PCHint")
  local empty = getglobal(roomUI .. "Empty")
  local addicon = getglobal(roomUI .. "AddIcon")
  local neticon = getglobal(roomUI .. "NetIcon")
  local maintenanceicon = getglobal(roomUI .. "MaintenanceIcon")
  local progressbkg = getglobal(roomUI .. "UploadProgressBkg")
  local progressbar = getglobal(roomUI .. "UploadProgressBar")
  local setBtn = getglobal(roomUI .. "SetBtn")
  local violationBtn = getglobal(roomUI .. "ViolationBtn")
  local mapViolationBtn = getglobal(roomUI .. "MapViolationBtn")
  if violationBtn then
    violationBtn:Hide()
  end
  setBtn:Hide()
  maintenanceicon:Hide()
  progressbkg:Hide()
  progressbar:Hide()
  if from and from == "recently" then
    local gamestage = getglobal(roomUI .. "GameStage")
    local gamestagebkg = getglobal(roomUI .. "GameStageBkg")
    if roomDesc.game_stage and roomDesc.game_stage == 1 then
      gamestage:Show()
      gamestagebkg:Show()
      gamestage:SetText(GetS(1343))
    else
      gamestage:Hide()
      gamestagebkg:Hide()
    end
    getglobal(roomUI .. "NearByBkg"):Hide()
    getglobal(roomUI .. "NearBy"):Hide()
  end
  neticon:Show()
  local filteredName = DefMgr:filterString(roomDesc.roomname or "")
  roomName:SetText(filteredName)
  uin:SetText(getShortUin(roomDesc.owneruin))
  local t_extra = JSON:decode(roomDesc.extraData)
  if t_extra then
    version:SetText(t_extra.version)
    local curVersion = GetClientInfo():GetClientVersion()
    local myVer = math.floor(curVersion / 256)
    local roomVer = math.floor(GetClientInfo():clientVersionFromStr(t_extra.version) / 256)
    if myVer ~= roomVer then
      version:SetTextColor(238, 80, 18)
    else
      version:SetTextColor(255, 255, 255)
    end
    if t_extra.platform == 1 then
      platformIcon:SetTexUV("icon_pc")
      platformIcon:SetSize(21, 19)
    else
      platformIcon:SetTexUV("icon_moble")
      platformIcon:SetSize(14, 21)
    end
    platformIcon:Show()
  else
    platformIcon:Hide()
    version:SetText("")
  end
  if roomDesc.maxplayers > 6 then
    pcHint:Show()
  else
    pcHint:Hide()
  end
  if roomDesc.isServer == true then
    platformIcon:SetTexUV("icon_cloud")
    platformIcon:SetSize(22, 16)
    pcHint:SetText(GetS(6338))
  else
    pcHint:SetText(GetS(6090))
  end
  local AccountData = AccountManager:getAccountData()
  if AccountData ~= nil then
    if AccountData:isCollectUin(roomDesc.owneruin) then
      collectIcon:SetGray(false)
      collocBtn:Show()
    else
      collectIcon:SetGray(true)
      collocBtn:Hide()
    end
  end
  playerNum:SetText(roomDesc.nplayers .. "/" .. roomDesc.maxplayers)
  enterBtn:Show()
  enterBtn:SetClientString(roomDesc.roomname)
  if roomDesc.widblocked == true then
    pic:SetTexture("ui/snap_close.png")
    pic:SetDrawType(0)
  else
    pic:SetTexture(mapservice.thumbnailDefaultTexture, true)
    local RoomThumbnailDir = "data/http/thumbs/"
    if roomDesc.thumbnail_url ~= "" and roomDesc.thumbnail_md5 ~= "" then
      local url_list = {
        roomDesc.thumbnail_url
      }
      local cache_file_path = RoomThumbnailDir .. roomDesc.thumbnail_md5 .. roomDesc.thumbnail_ext
      DownloadThumbnail(url_list, cache_file_path, pic:GetName(), roomDesc.thumbnail_md5, 0.3)
    elseif roomDesc.thumbnail_ext == "rent_room" and roomDesc.thumbnail_url then
      local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(roomDesc.thumbnail_url)
      if getFileExt(thumbnail_) == "png" then
        thumbnail_ = thumbnail_ .. "_"
      end
      ns_http.func.downloadPng(roomDesc.thumbnail_url, thumbnail_, nil, pic:GetName())
    end
  end
  if addicon then
    addicon:Hide()
  end
  if empty then
    empty:SetText("")
  end
  if timebtn then
    timebtn:Hide()
    timeFont:SetText("")
  end
  Update_RoomTagInfo(roomDesc.gamelabel, roomDesc.gametype, tagIcon, tag)
  if mapViolationBtn then
    if roomDesc.widblocked == true then
      mapViolationBtn:Show()
    else
      mapViolationBtn:Hide()
    end
  end
end

function CloudServerLobbyView:UpdateCollectCSRoom()
  print("CloudServerLobbyView:UpdateCollectCSRoom()")
  local roomIndex = 1
  local i = 1
  while i <= self.define.MaxRoomBtnNum do
    local roomUI = "CloudServerLobbyServerListBtn" .. i
    local room = getglobal(roomUI)
    if not room:IsShown() and CSCollectRoom.RoomInfoList[roomIndex] ~= nil then
      if CSCollectRoom.RoomInfoList[roomIndex].wid and CSCollectRoom.RoomInfoList[roomIndex].wid > 0 then
        self:ShowRoomByRoomDesc("CloudServerLobbyServerListBtn", CSCollectRoom.RoomInfoList[roomIndex], 2, i, self.define.CSRoomType.CollectCSRoom, 1)
        room:Show()
        room:SetClientID(roomIndex)
        if i < 9 then
          local roomDesc = CSCollectRoom.RoomInfoList[roomIndex]
          local tb = {
            slot = tostring(i),
            cid = tostring(roomDesc.wid)
          }
          self:parseRoomInfoForStandBy(roomDesc, tb)
          standReportEvent("10", "MINI_MUTIPLAYERLOBBY_MYFAR_1", "SmallMapCard", "view", tb)
        end
      else
        i = i - 1
      end
      roomIndex = roomIndex + 1
    end
    i = i + 1
  end
end

function CloudServerLobbyView:UpdataCloudUI(subtab)
  for i = 1, 3 do
    local btnName = "CloudServerLobbySubTab" .. i
    if not HasUIFrame(btnName) then
      break
    end
    local font = getglobal(btnName .. "Font")
    local normal = getglobal(btnName .. "Normal")
    local checked = getglobal(btnName .. "CheckedBG")
    if subtab == i then
      normal:Hide()
      checked:Show()
      font:SetFontSize(24)
      font:SetTextColor(76, 76, 76)
    else
      normal:Show()
      checked:Hide()
      font:SetFontSize(24)
      font:SetTextColor(191, 228, 227)
    end
    if i == 1 then
      font:SetText(GetS(897))
    elseif i == 2 then
      getglobal("CloudServerLobbyServerListEmptyFrame"):Hide()
      font:SetText(GetS(9502))
    elseif i == 3 then
      font:SetText(GetS(33011))
    end
  end
  self.search:Hide()
end

function CloudServerLobbyView:InitCloudServerManagerIn()
  for i = 1, 6 do
    local btnName = "CloudServerManagerInOperateBtn" .. i
    if not HasUIFrame(btnName) then
      break
    end
    local font = getglobal(btnName .. "Font")
    font:SetText(GetS(self.define.t_CloudServerSetText[i]))
  end
end

function CloudServerLobbyView:UpdateManagerInOperate(wid)
  print("UpdateManagerInOperate", wid)
  for i = 1, 5 do
    local btnName = "CloudServerManagerInOperateBtn" .. i
    if not HasUIFrame(btnName) then
      break
    end
    local btn = getglobal(btnName)
    local bg = getglobal(btnName .. "Bg")
    local font = getglobal(btnName .. "Font")
    if wid and 0 < wid then
      btn:Enable()
      font:SetTextColor(254, 254, 254)
      if i == 5 then
        bg:Show()
      end
    else
      btn:Disable()
      font:SetTextColor(122, 122, 122)
      bg:Hide()
    end
  end
  local btn = getglobal("CloudServerManagerInOperateBtn6")
  local font = getglobal("CloudServerManagerInOperateBtn6Font")
  if if_can_buy_rent_server() then
    btn:Enable()
    font:SetTextColor(254, 254, 254)
  else
    btn:Disable()
    font:SetTextColor(122, 122, 122)
  end
end

function CloudServerLobbyView:LoopFrameShowFunc()
  ShowLoadLoopFrame(true, "file:CloudServerLobbyView -- func:LoopFrameShowFunc")
end

function CloudServerLobbyView:LoopFrameHideFunc()
  ShowLoadLoopFrame(false)
end

function CloudServerLobbyView:CloudServerLobbyMyRoom_UI(subtype)
  if if_open_rent_server() then
    self.SubTab2:Show()
    if 2 == subtype then
      self.BatProBtn:Show()
    else
      self.BatProBtn:Hide()
    end
  else
    self.BatProBtn:Hide()
    self.SubTab2:Hide()
  end
  if GetRoomFrameUseRecently() then
    self.SubTab3:Hide()
    self.SubTab1:SetAnchorOffset(-160, 0)
  end
  if subtype == 2 then
    self.mylistframe:Show()
    self.listframe:Hide()
  elseif subtype == 1 then
    self.mylistframe:Hide()
    self.listframe:Show()
  else
    self.mylistframe:Hide()
    self.listframe:Hide()
  end
end

function CloudServerLobbyView:UpdateUI_WaterMark()
  local time = AccountManager:getSvrTime()
  local timeText = "N/A"
  if 0 < time then
    timeText = "[" .. os.date("%m", time) .. "/" .. os.date("%d", time) .. "]" .. os.date("%H", time) .. ":" .. os.date("%M", time) .. "#n"
  end
  local text = GetMyUin() .. "    " .. timeText .. " " .. get_game_env() .. "   [" .. GetClientInfo():getApiId() .. "]" .. GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) .. getPatchVerStr() .. "#n"
  local isOversea = get_game_env() >= 10
  if isOversea then
    text = GetMyUin() .. "    " .. timeText .. " " .. get_game_env() .. "  [" .. "Global" .. "]" .. "[" .. GetClientInfo():getApiId() .. "]" .. GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) .. "#n"
  end
  getglobal("CloudServerLobbyWaterMarkFrameFont"):SetText(text)
end

function CloudServerLobbyView:OnUpdate()
  if self.RecentReportMgr then
    self.RecentReportMgr:Update()
  end
end

function CloudServerLobbyView:ShowOneRoom(btnindex, roomDesc)
  local roomUI = "CloudServerLobbyServerListBtn" .. btnindex
  if HasUIFrame(roomUI) then
    local roomName = getglobal(roomUI .. "RoomName")
    local uin = getglobal(roomUI .. "Uin")
    local enterBtn = getglobal(roomUI .. "EnterBtn")
    local playerNum = getglobal(roomUI .. "Num")
    local tag = getglobal(roomUI .. "Tag")
    local tagIcon = getglobal(roomUI .. "TagIcon")
    local version = getglobal(roomUI .. "Version")
    local versionbkg = getglobal(roomUI .. "VersionBkg")
    local collocBtn = getglobal(roomUI .. "Collect")
    local collectIcon = getglobal(roomUI .. "CollectIcon")
    local pic = getglobal(roomUI .. "Pic")
    local platformIcon = getglobal(roomUI .. "PlatformIcon")
    local timebtn = getglobal(roomUI .. "TimeBtn")
    local timeFont = getglobal(roomUI .. "TimeBtnTime")
    local pcHint = getglobal(roomUI .. "PCHint")
    local empty = getglobal(roomUI .. "Empty")
    local addicon = getglobal(roomUI .. "AddIcon")
    local setBtn = getglobal(roomUI .. "SetBtn")
  end
end

function CloudServerLobbyView:UpdateUploadProgressBar(cellindex, progress)
  local cell = self.mylistframe:cellAtIndex(cellindex)
  if cell then
    local btnname = cell:GetName()
    local neticon = getglobal(btnname .. "NetIcon")
    local maintenanceicon = getglobal(btnname .. "MaintenanceIcon")
    local progressbkg = getglobal(btnname .. "UploadProgressBkg")
    local progressbar = getglobal(btnname .. "UploadProgressBar")
    if progress == 200 then
      neticon:Show()
      progressbkg:Hide()
      progressbar:Hide()
    else
      progressbkg:Show()
      progressbar:Show()
      local width = progress / 100 * 90
      progressbar:SetSize(width, 8)
    end
    maintenanceicon:Hide()
  end
end

function CloudServerLobbyView:InitListViewFrame(area_refresh)
  if area_refresh == nil then
    area_refresh = false
  end
  local listWidth = self.mylistframe:GetRealWidth2()
  local listHeight = self.mylistframe:GetRealHeight2()
  local numbers = (self.define.ListViwMaxNumber + 1) / 2
  self.mylistframe:initData(listWidth, listHeight, numbers, 2, area_refresh)
end

function CloudServerLobbyView:UpdatePartCell_UI(index, data, subtype)
  if subtype == 2 then
    local index = index + 1
    local templateName = "CloudServerServerTemplate"
    local cell, uiIndex = self.mylistframe:dequeueCell(0)
    if cell == nil then
      local itemName = self.mylistframe:GetName() .. "Btn" .. uiIndex
      local tableViewName = self.mylistframe:GetName()
      cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, tableViewName)
    end
    cell:Show()
    print("CloudServerLobbyView:UpdatePartCell_UI", index, cell:GetName())
    self:UpdatePartCellInfo(index, data, cell)
    return cell
  end
end

function CloudServerLobbyView:RefreshMyViolationBtnRef(index, roomDesc)
  if index < 0 then
    return
  end
  local cell = self.mylistframe:cellAtIndex(index)
  if not cell then
    return
  end
  if not roomDesc then
    return
  end
  local uiFrame = cell
  local serverid = roomDesc._k_
  local roomUin, roomid = getRoomUinAndRoomID(serverid)
  local violationBtn = self:GetChild("ViolationBtn", uiFrame)
  local violationBtnTxt = self:GetChild("Txt", violationBtn)
  local mapViolationBtn = self:GetChild("MapViolationBtn", uiFrame)
  local pic = self:GetChild("Pic", uiFrame)
  if not violationBtn then
    return
  end
  if roomDesc.wid and 0 < roomDesc.wid then
    if IsCSRoomViolation(roomDesc.open_svr) then
      if roomUin == AccountManager:getUin() then
        if roomDesc.appeal then
          violationBtnTxt:SetText(GetS(9779))
        elseif getkv("cshaveChecked_" .. serverid) then
          violationBtnTxt:SetText(GetS(9778))
        else
          violationBtnTxt:SetText(GetS(3635))
        end
      else
        violationBtnTxt:SetText(GetS(3635))
      end
      violationBtn:Show()
    else
      violationBtn:Hide()
      if roomUin == AccountManager:getUin() then
        setkv("cshaveChecked_" .. serverid, false)
      end
    end
    if mapViolationBtn then
      if roomDesc.widblocked == true then
        mapViolationBtn:Show()
        pic:SetTexture("ui/snap_close.png")
      else
        mapViolationBtn:Hide()
      end
    end
  else
    violationBtn:Hide()
    mapViolationBtn:Hide()
  end
end

function CloudServerLobbyView:RefreshViolationBtnRef(index, roomDesc)
  if not roomDesc then
    return
  end
  local roomUI = "CloudServerLobbyServerListBtn" .. index
  local room = getglobal(roomUI)
  if not room then
    return
  end
  local serverid = roomDesc._k_
  local roomUin, roomid = getRoomUinAndRoomID(serverid)
  local violationBtn = getglobal(roomUI .. "ViolationBtn")
  local violationBtnTxt = getglobal(roomUI .. "ViolationBtnTxt")
  local mapViolationBtn = getglobal(roomUI .. "MapViolationBtn")
  local pic = getglobal(roomUI .. "Pic")
  if not violationBtn then
    return
  end
  if roomDesc.wid and roomDesc.wid > 0 then
    if IsCSRoomViolation(roomDesc.open_svr) then
      violationBtn:Show()
      if roomUin == AccountManager:getUin() then
        if roomDesc.appeal then
          violationBtnTxt:SetText(GetS(9779))
        elseif getkv("cshaveChecked_" .. serverid) then
          violationBtnTxt:SetText(GetS(9778))
        else
          violationBtnTxt:SetText(GetS(3635))
        end
      else
        violationBtnTxt:SetText(GetS(3635))
      end
    else
      violationBtn:Hide()
      if roomUin == AccountManager:getUin() then
        setkv("cshaveChecked_" .. serverid, false)
      end
    end
    if mapViolationBtn then
      if roomDesc.widblocked == true then
        mapViolationBtn:Show()
        pic:SetTexture("ui/snap_close.png")
      else
        mapViolationBtn:Hide()
      end
    end
  end
end

function CloudServerLobbyView:RefreshMyPartCellName(index, roomDesc)
  if index < 0 then
    return
  end
  local cell = self.mylistframe:cellAtIndex(index)
  if not cell then
    return
  end
  if not roomDesc then
    return
  end
  local uiFrame = cell
  local roomName = self:GetChild("RoomName", uiFrame)
  if roomDesc.wid and 0 < roomDesc.wid then
    local tmpRoomName = GetCSRoomNameShow(roomDesc)
    local filteredName = DefMgr:filterString(tmpRoomName)
    roomName:SetText(filteredName)
  end
end

function CloudServerLobbyView:ShowMyCSRoomByRoomDesc(roomBtnIndex, uiFrame1, roomDesc, isupload)
  local uiFrame = uiFrame1
  if isupload then
    uiFrame = self.mylistframe:cellAtIndex(roomBtnIndex)
  end
  if uiFrame == nil then
    return
  end
  if roomDesc == nil then
    return
  end
  local serverid = roomDesc._k_
  local roomUin, roomid = getRoomUinAndRoomID(serverid)
  uiFrame:Show()
  uiFrame:SetClientString(serverid)
  uiFrame:SetClientUserData(0, roomid)
  uiFrame:SetClientUserData(1, self.define.CSRoomType.MyCSRoom)
  uiFrame:SetClientUserData(3, roomBtnIndex)
  local roomName = self:GetChild("RoomName", uiFrame)
  local uin = self:GetChild("Uin", uiFrame)
  local enterBtn = self:GetChild("EnterBtn", uiFrame)
  local enterBtnNormal = self:GetChild("EnterBtnNormal", uiFrame)
  local enterPushedBG = self:GetChild("EnterBtnPushedBG", uiFrame)
  local enterIcon = self:GetChild("EnterBtnNumIcon", uiFrame)
  local playerNum = self:GetChild("Num", uiFrame)
  local tag = self:GetChild("Tag", uiFrame)
  local tagIcon = self:GetChild("TagIcon", uiFrame)
  local version = self:GetChild("Version", uiFrame)
  local versionbkg = self:GetChild("VersionBkg", uiFrame)
  local collocBtn = self:GetChild("Collect", uiFrame)
  local collectIcon = self:GetChild("CollectIcon", uiFrame)
  local pic = self:GetChild("Pic", uiFrame)
  local platformIcon = self:GetChild("PlatformIcon", uiFrame)
  local timebtn = self:GetChild("TimeBtn", uiFrame)
  local timeFont = self:GetChild("TimeBtnTime", uiFrame)
  local pcHint = self:GetChild("PCHint", uiFrame)
  local empty = self:GetChild("Empty", uiFrame)
  local addicon = self:GetChild("AddIcon", uiFrame)
  local setBtn = self:GetChild("SetBtn", uiFrame)
  local neticon = self:GetChild("NetIcon", uiFrame)
  local maintenanceicon = self:GetChild("MaintenanceIcon", uiFrame)
  local progressbkg = self:GetChild("UploadProgressBkg", uiFrame)
  local progressbar = self:GetChild("UploadProgressBar", uiFrame)
  local violationBtn = self:GetChild("ViolationBtn", uiFrame)
  local violationBtnTxt = self:GetChild("Txt", violationBtn)
  local mapViolationBtn = self:GetChild("MapViolationBtn", uiFrame)
  if roomDesc.wid and 0 < roomDesc.wid then
    local tmpRoomName = GetCSRoomNameShow(roomDesc)
    local filteredName = DefMgr:filterString(tmpRoomName)
    roomName:SetText(filteredName)
    if roomUin then
      uin:SetText(roomUin .. "-" .. roomid)
    else
      uin:SetText("")
    end
    platformIcon:SetTexUV("icon_cloud")
    platformIcon:SetSize(22, 16)
    platformIcon:Show()
    pcHint:Show()
    pcHint:SetText(GetS(9502))
    if CSCollectRoom:IsCollectRoom(serverid) then
      collectIcon:SetGray(false)
      collocBtn:Show()
    else
      collectIcon:SetGray(true)
      collocBtn:Hide()
    end
    version:SetText(roomDesc.ver)
    local curVersion = GetClientInfo():GetClientVersion()
    local myVer = math.floor(curVersion / 256)
    local roomVer = math.floor(GetClientInfo():clientVersionFromStr(roomDesc.ver) / 256)
    if myVer ~= roomVer then
      version:SetTextColor(238, 80, 18)
    else
      version:SetTextColor(219, 219, 219)
    end
    versionbkg:Show()
    local playercount = roomDesc.player_count or 0
    playerNum:SetText(playercount .. "/" .. roomDesc.player_max)
    playerNum:SetTextColor(1, 194, 16)
    if roomDesc.widblocked == true then
      pic:SetTexture("ui/snap_close.png")
      pic:SetDrawType(0)
    else
      pic:SetTexture(mapservice.thumbnailDefaultTexture, true)
      pic:SetDrawType(0)
      if roomDesc.thumbnail then
        local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(roomDesc.thumbnail)
        if getFileExt(thumbnail_) == "png" then
          thumbnail_ = thumbnail_ .. "_"
        end
        ns_http.func.downloadPng(roomDesc.thumbnail, thumbnail_, nil, pic:GetName())
      end
    end
    addicon:Hide()
    empty:SetText("")
    local lefttime = roomDesc.expire_time - getServerTime()
    timeFont:SetText(ConvertTimeToUnitFormat(lefttime, 5, 2))
    if lefttime <= 0 then
      timeFont:SetTextColor(255, 114, 58)
    else
      timeFont:SetTextColor(219, 219, 219)
    end
    timebtn:Show()
    if roomDesc.label then
      Update_RoomTagInfo(roomDesc.label, roomDesc.worldtype, tagIcon, tag)
    else
      tagIcon:Hide()
      tag:SetText("")
    end
    enterBtn:Show()
    local stat = roomDesc.stat + 1
    if roomDesc.op_stat then
      stat = 3
    end
    if roomDesc.stat and roomDesc.stat == 0 or lefttime <= 0 then
      stat = 1
      maintenanceicon:Hide()
      enterBtn:Enable()
      enterBtnNormal:SetGray(true)
      enterPushedBG:SetGray(true)
      enterIcon:SetGray(true)
    elseif roomDesc.maintain and roomDesc.maintain == 1 then
      maintenanceicon:Show()
      enterBtn:Enable()
      if roomUin == AccountManager:getUin() then
        enterBtnNormal:SetGray(false)
        enterPushedBG:SetGray(false)
        enterIcon:SetGray(false)
      else
        enterBtnNormal:SetGray(true)
        enterPushedBG:SetGray(true)
        enterIcon:SetGray(true)
      end
    elseif roomDesc.stat and roomDesc.stat == 1 then
      maintenanceicon:Hide()
      enterBtn:Enable()
      enterBtnNormal:SetGray(false)
      enterPushedBG:SetGray(false)
      enterIcon:SetGray(false)
    end
    local iconTextures = {
      "icon_server_red_",
      "icon_wifi_green",
      "icon_server_yellow"
    }
    if isupload then
      neticon:Hide()
    else
      neticon:Show()
      neticon:SetTexUV(iconTextures[stat])
    end
    enterBtn:SetClientString(roomDesc.room_name)
    progressbkg:Hide()
    progressbar:Hide()
    if violationBtn then
      if IsCSRoomViolation(roomDesc.open_svr) then
        if roomUin == AccountManager:getUin() then
          if roomDesc.appeal then
            violationBtnTxt:SetText(GetS(9779))
          elseif getkv("cshaveChecked_" .. serverid) then
            violationBtnTxt:SetText(GetS(9778))
          else
            violationBtnTxt:SetText(GetS(3635))
          end
        else
          violationBtnTxt:SetText(GetS(3635))
        end
        violationBtn:Show()
      else
        violationBtn:Hide()
        if roomUin == AccountManager:getUin() then
          setkv("cshaveChecked_" .. serverid, false)
        end
      end
    end
    if mapViolationBtn then
      if roomDesc.widblocked == true then
        mapViolationBtn:Show()
      else
        mapViolationBtn:Hide()
      end
    end
  else
    roomName:SetText("")
    uin:SetText("")
    platformIcon:Hide()
    pcHint:SetText("")
    collocBtn:Hide()
    version:SetText("")
    versionbkg:Hide()
    local playercount = roomDesc.player_count or 0
    playerNum:SetText(playercount .. "/" .. roomDesc.player_max)
    playerNum:SetTextColor(101, 116, 168)
    tagIcon:Hide()
    tag:SetText("")
    local lefttime = roomDesc.expire_time - getServerTime()
    timeFont:SetText(ConvertTimeToUnitFormat(lefttime, 5, 2))
    if lefttime <= 0 then
      timeFont:SetTextColor(255, 114, 58)
    else
      timeFont:SetTextColor(219, 219, 219)
    end
    timebtn:Show()
    enterBtn:Hide()
    empty:SetText(GetS(9504))
    pic:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
    pic:SetTexUV("img_icon_lignt.png")
    pic:SetDrawType(0)
    addicon:Show()
    neticon:Hide()
    maintenanceicon:Hide()
    progressbkg:Hide()
    progressbar:Hide()
    violationBtn:Hide()
    mapViolationBtn:Hide()
  end
  if roomUin == AccountManager:getUin() then
    setBtn:Show()
  else
    setBtn:Hide()
    violationBtn:SetPoint("", "", "")
  end
  if violationBtn then
    local roomUI = uiFrame:GetName()
    if setBtn:IsShown() then
      violationBtn:SetPoint("topright", roomUI .. "SetBtn", "topleft", 0, 0)
    else
      violationBtn:SetPoint("topright", roomUI, "topright", 0, 0)
    end
  end
end

function CloudServerLobbyView:UpdatePartCellInfo(index, rowsdata, rowframe)
  local roomDesc = rowsdata[index]
  self:ShowMyCSRoomByRoomDesc(index, rowframe, roomDesc, false)
end

function CloudServerLobbyView:GetMyPartCellAtIndex(cellindex)
  if cellindex < 0 then
    return
  end
  return self.mylistframe:cellAtIndex(cellindex)
end

function CloudServerLobbyView:InitCloudServerFilter(currFilterIndex)
  if not self.FilterBtn0 then
    local btnName = "CloudServerLobbyServerFilter"
    local btn = getglobal(btnName)
    self.FilterBtn0 = btn
  end
  self.FilterBtn0:Hide()
  local font = self:GetChild("Font", self.FilterBtn0)
  font:SetText(self.define.FilterBtns[2][currFilterIndex])
  if not self.FilterBtns then
    self.FilterBtns = {}
  end
  if not self.FilterCloseBtn then
    self.FilterCloseBtn = getglobal("CloudServerLobbyCloseFrameBtn")
  end
  for i, value in ipairs(self.define.FilterBtns[1]) do
    if not self.FilterBtns[i] then
      local btnName = "CloudServerLobbyServer" .. value
      self.FilterBtns[i] = getglobal(btnName)
    end
    local btn = self.FilterBtns[i]
    btn:Hide()
    local font = self:GetChild("Font", btn)
    font:SetText(self.define.FilterBtns[2][i])
    local checked = self:GetChild("Checked", btn)
    if currFilterIndex == i then
      checked:Show()
    else
      checked:Hide()
    end
  end
end

function CloudServerLobbyView:ShowFilterView(show)
  if show then
    self.FilterBtn0:Show()
  else
    self.FilterBtn0:Hide()
  end
end

function CloudServerLobbyView:ShowFilterBtns(show)
  if show then
    for index, btn in ipairs(self.FilterBtns) do
      btn:Show()
    end
    self.FilterCloseBtn:Show()
  else
    for index, btn in ipairs(self.FilterBtns) do
      btn:Hide()
    end
    self.FilterCloseBtn:Hide()
  end
end

function CloudServerLobbyView:OnClickFilter(currFilterIndex)
  local font = self:GetChild("Font", self.FilterBtn0)
  font:SetText(self.define.FilterBtns[2][currFilterIndex])
  for i, value in ipairs(self.define.FilterBtns[1]) do
    local btn = self.FilterBtns[i]
    local checked = self:GetChild("Checked", btn)
    if currFilterIndex == i then
      checked:Show()
    else
      checked:Hide()
    end
  end
end

function CloudServerLobbyView:parseRoomInfoForStandBy(roomDesc, srcParsTable)
  srcParsTable = srcParsTable or {}
  if roomDesc then
    local roomMode = "1"
    if roomDesc.connect_mode then
      roomMode = roomDesc.connect_mode + 1
    end
    local roomType = "1"
    local uniqueCode
    if roomDesc.isServer then
      roomType = "1"
    elseif roomDesc.maxplayers and roomDesc.maxplayers > 6 then
      roomType = "4"
    elseif roomDesc.extraData then
      local t_extra = JSON:decode(roomDesc.extraData)
      if t_extra then
        uniqueCode = t_extra.uniqueCode
        if t_extra.platform then
          if t_extra.platform == 1 then
            roomType = "3"
          else
            roomType = "2"
          end
        end
      end
    end
    local roomName = ""
    if roomDesc.owneruin then
      roomName = uniqueCode or getShortUin(roomDesc.owneruin)
    elseif roomDesc._k_ then
      roomName = roomDesc._k_
    end
    srcParsTable.standby1 = roomMode .. roomType
    srcParsTable.standby2 = roomName
  end
end

function CloudServerLobbyView:CollectMap_RefreshList(listNum)
  local uiFrame = self.collectMapList
  local listWidth = uiFrame:GetRealWidth2()
  local listHeight = uiFrame:GetRealHeight2()
  uiFrame:initData(listWidth, listHeight, math.ceil(listNum / 2), 2, false)
end

function CloudServerLobbyView:CollectMap_Number(tableView)
  if self.define.CollectMapData then
    return #self.define.CollectMapData
  end
  return 0
end

function CloudServerLobbyView:CollectMap_Size(tableview, index)
  local colidx = math.mod(index, 2)
  return 10 + colidx * 533, 10, 523, 125
end

function CloudServerLobbyView:CollectMap_OnRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function CloudServerLobbyView:OnMoveFinish()
end

function CloudServerLobbyView:CollectMap_MouseScroller()
end

function CloudServerLobbyView:ColllectMap_Cell(tableView, index)
  local i = index + 1
  local templateName = "MapTypeRoomTemplate"
  local uiFrame = self.collectMapList
  local cell, uiIndex = uiFrame:dequeueCell(0)
  if not cell then
    local itemName = uiFrame:GetName() .. "Btn" .. uiIndex
    local tableViewName = uiFrame:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, tableViewName)
  end
  cell:Show()
  if not cell then
    return
  end
  local buttonname = cell:GetName()
  local roomDesc = self.define.CollectMapData[i]
  if roomDesc == nil then
    cell:Hide()
    cell:SetClientUserData(0, 0)
  else
    GetMapTypeRoomsReport():ResetTick()
    GetMapTypeRoomsReport():Mark(i, true)
    cell:SetClientString(tostring(roomDesc.map_info.owid))
    cell:SetClientUserData(0, i)
    if not GetMapShieldConfig() then
      local shieldBtn = getglobal(buttonname .. "MapShieldBtn")
      shieldBtn:Hide()
    else
      local res, reason = IsInShieldList(roomDesc.map_type)
      if res then
        ShowShieldCover(i, reason, buttonname)
      else
        HideShieldCover(i, buttonname)
      end
    end
    local recommend = getglobal(buttonname .. "Recommend")
    if recommend then
      recommend:Hide()
    end
    local recommendName = getglobal(buttonname .. "RecommendName")
    if recommendName then
      recommendName:Hide()
    end
    local pic = getglobal(buttonname .. "Pic")
    local roomName = getglobal(buttonname .. "RoomName")
    local tag = getglobal(buttonname .. "Tag")
    local tagIcon = getglobal(buttonname .. "TagIcon")
    local count = getglobal(buttonname .. "Count")
    local filteredRoomName = DefMgr:filterString(roomDesc.map_name)
    roomName:SetText(filteredRoomName)
    pic:SetTexture(mapservice.thumbnailDefaultTexture, true)
    GetMapThumbnail(roomDesc.map_info, pic:GetName())
    getglobal(buttonname .. "MapShieldBtn"):Hide()
    if roomDesc.room_count and tonumber(roomDesc.room_count) and 1 < tonumber(roomDesc.room_count) and GetS(50627) then
      count:SetText(GetS(50627, roomDesc.room_count))
    else
      count:SetText(GetS(1000183, roomDesc.room_count))
    end
    if roomDesc.gamelabel then
      Update_RoomTagInfo(roomDesc.gamelabel, roomDesc.gametype, tagIcon, tag)
    elseif roomDesc.label then
      Update_RoomTagInfo(roomDesc.label, roomDesc.worldtype, tagIcon, tag)
    end
    local CellDisplayType = GetRoomFrameSubUIDisplayType("map_card")
    UpdateCellDisplayType(cell, CellDisplayType, {
      totalPlayer = roomDesc.player_count,
      totalRoom = roomDesc.room_count
    })
  end
  return cell
end

local MapRoomView = Class("MapRoomView", ClassList.UIBaseView)

function MapRoomView:Create(param)
  return ClassList.MapRoomView.new(param)
end

function MapRoomView:Init()
  self.widget = {}
  self.widget.leftFrame = self:GetChild("BodyLeft")
  self.widget.rightFrame = self:GetChild("BodyRight")
  self.widget.tagBkg = self:GetDeepChild(self.root, "Bkg", "TagBkg")
  self.widget.tagName = self:GetDeepChild(self.root, "Bkg", "TagName")
  self.roomItemTemplateName = "MapRoomItemTemplate"
  self:InitLeftFrame()
  self:InitRightFrame()
  self.fbdReport = false
  self.cacheUinInfoList = {}
end

function MapRoomView:GetDeepChild(parent, ...)
  if not parent then
    return nil
  end
  local arg = {
    ...
  }
  arg = table.concat(arg)
  return self:GetChild(arg, parent)
end

function MapRoomView:InitLeftFrame()
  self.widget.leftMapPanel = self:GetDeepChild(self.widget.leftFrame, "Map")
  self.widget.mapName = self:GetDeepChild(self.widget.leftMapPanel, "Name")
  self.widget.mapType = self:GetDeepChild(self.widget.leftMapPanel, "Thumbnail", "Type")
  self.widget.mapPic = self:GetDeepChild(self.widget.leftMapPanel, "Thumbnail", "Pic")
  self.widget.mapPicExplain = self:GetDeepChild(self.widget.leftMapPanel, "Thumbnail", "PicExplain")
  self.widget.authorIcon = self:GetDeepChild(self.widget.leftMapPanel, "AuthorHead", "Icon")
  self.widget.authorIconFrame = self:GetDeepChild(self.widget.leftMapPanel, "AuthorHead", "IconFrame")
  self.widget.authorName = self:GetDeepChild(self.widget.leftMapPanel, "AuthorName", "Txt")
  self.widget.gradeWidgets = self:ParseGradeWidgets(self:GetDeepChild(self.widget.leftMapPanel, "Grade"), 5)
  self.widget.mapDownCount = self:GetDeepChild(self.widget.leftMapPanel, "Down", "Msg")
  self.widget.mapPlayCount = self:GetDeepChild(self.widget.leftMapPanel, "Count", "Msg")
  self.widget.mapContentWidgets = self:ParseMapContentWidgets(self:GetDeepChild(self.widget.leftMapPanel, "Content"))
  self.widget.mapDetailBtn = self:GetDeepChild(self.widget.leftMapPanel, "MapDetailBtn")
  self.widget.countryFlag = self:GetDeepChild(self.widget.leftMapPanel, "Country", "Flag")
end

function MapRoomView:InitRightFrame()
  self.widget.roomListview = self:GetDeepChild(self.widget.rightFrame, "RoomBox", "List")
  self.widget.noRoom = self:GetDeepChild(self.widget.rightFrame, "NoRoom")
  self.widget.refreshBtn = self:GetDeepChild(self.widget.rightFrame, "RefreshBtn")
  self.widget.quickJoin = self:GetDeepChild(self.widget.rightFrame, "QuickJoin")
  self.widget.createRoomBtn = self:GetDeepChild(self.widget.rightFrame, "CreateRoomBtn")
  self.widget.createRoomBtnText = self:GetDeepChild(self.widget.rightFrame, "CreateRoomBtnTxt")
  self.widget.downloadBtn = self:GetDeepChild(self.widget.rightFrame, "DownloadBtn")
  self.widget.personalCloudBtn = self:GetDeepChild(self.widget.rightFrame, "PersonalCloudBtn")
  self.widget.downloadBtnText = self:GetDeepChild(self.widget.rightFrame, "DownloadBtnName2")
  self.widget.roomListview:setDealMsg(true)
end

function MapRoomView:ParseGradeWidgets(gradeBase, count)
  local widgets = {}
  widgets.base = gradeBase
  for index = 1, count do
    table.insert(widgets, self:GetDeepChild(widgets.base, "Star" .. index))
    widgets[index]:Hide()
  end
  widgets.score = self:GetDeepChild(widgets.base, "Score")
  return widgets
end

function MapRoomView:ParseMapContentWidgets(ContentBase)
  local widgets = {}
  widgets.base = ContentBase
  widgets.noDetails = self:GetDeepChild(widgets.base, "NoDetails")
  widgets.isDetails = self:GetDeepChild(widgets.base, "IsDetails")
  widgets.info = self:GetDeepChild(widgets.base, "IsDetails", "Info")
  widgets.plane = self:GetDeepChild(widgets.base, "Plane")
  return widgets
end

function MapRoomView:UpdateDisplayTag(tagType)
  repeat
    tagType = tagType or 0
    if tagType ~= 0 then
    end
    self.widget.tagBkg:Hide()
    self.widget.tagName:Hide()
    do break end -- pseudo-goto
    if tagType == 1 then
      self.widget.tagBkg:Show()
      self.widget.tagBkg:SetTextureHuiresXml("ui/mobile/texture2/miniwork.xml")
      self.widget.tagBkg:SetTexUV("label_map_hot")
      self.widget.tagName:Show()
      self.widget.tagName:SetText(GetS(3842))
    elseif tagType == 2 then
      self.widget.tagBkg:Show()
      self.widget.tagBkg:SetTextureHuiresXml("ui/mobile/texture2/miniwork.xml")
      self.widget.tagBkg:SetTexUV("label_map_selection")
      self.widget.tagName:Show()
      self.widget.tagName:SetText(GetS(3843))
    elseif tagType == 3 then
      self.widget.tagBkg:Show()
      self.widget.tagBkg:SetTextureHuiresXml("ui/mobile/texture2/miniwork.xml")
      self.widget.tagBkg:SetTexUV("label_map_hot")
      self.widget.tagName:Show()
      self.widget.tagName:SetText(GetS(191))
    end
  until true
end

function MapRoomView:UpdateMapName(MapName)
  MapName = MapName or ""
  self.widget.mapName:SetText(ReplaceFilterString(MapName))
end

function MapRoomView:UpdateMapTagType(gameLabel, worldtype, temptype)
  GetInst("MapKindMgr"):ShowKind(gameLabel, 1, 1, worldtype, self.widget.mapType, nil, nil)
end

function MapRoomView:UpdateMapPic(mapInfo)
  GetMapThumbnail(mapInfo, self.widget.mapPic:GetName())
end

function MapRoomView:UpdateAuthorInfo(mapInfo)
  G_VipNamePreFixEntrency(self.widget.authorName, mapInfo.author_uin, ReplaceFilterString(mapInfo.author_name), {
    r = 61,
    g = 69,
    b = 70
  })
  self:UpdateHead(mapInfo.author_icon, mapInfo.author_frame_id, mapInfo.author_uin, self.widget.authorIcon, self.widget.authorIconFrame, mapInfo.author_avt)
end

function MapRoomView:UpdateHead(rolemodel, frameId, uin, iconNode, frameNode, avt)
  if rolemodel < 0 then
    rolemodel = rolemodel + 256
  end
  if t_exhibition:CheckOtherProfileBlackStat(uin) then
    iconNode:SetTextureCentrally("ui/snap_jubao.png")
  elseif AccountManager:getUin() == uin then
    HeadCtrl:CurrentHeadIcon(iconNode:GetName())
    HeadFrameCtrl:CurrentHeadFrame(frameNode:GetName())
  else
    if avt ~= nil and avt ~= "" then
      pcall(function()
        local avt = JSON:decode(avt)
        HeadCtrl:SetPlayerHead(iconNode:GetName(), 3, avt)
      end)
    else
      HeadCtrl:SetPlayerHead(iconNode:GetName(), 2, rolemodel)
    end
    HeadFrameCtrl:SetPlayerheadFrameName(frameNode:GetName(), frameId)
  end
end

function MapRoomView:UpdateMapDownloadCounts(download_count, owid)
  local download_num = download_count or 0
  if lang_show_as_K() and 1000 < download_num then
    self.widget.mapDownCount:SetText(string.format("%0.1f", download_num / 1000) .. "K")
  elseif 10000 < download_num then
    self.widget.mapDownCount:SetText(string.format("%0.1f", download_num / 10000) .. GetS(3841))
  else
    self.widget.mapDownCount:SetText(tostring(download_num))
  end
  if multiGameFeatureMgr:CheckMapNotShowDownLoadInfo(owid) then
    getglobal("MapRoomBodyLeftMapDown"):Hide()
  else
    getglobal("MapRoomBodyLeftMapDown"):Show()
  end
end

function MapRoomView:UpdateMapCurPlayerCounts(play_cc)
  self.widget.mapPlayCount:SetText(play_cc or 0)
end

function MapRoomView:UpdateMapGrade(score)
  SetArchiveGradeUI(self.widget.gradeWidgets.score, score or 3)
  for k, v in ipairs(self.widget.gradeWidgets) do
    if k <= math.floor(score) then
      v:Show()
    elseif k > math.ceil(score) then
      v:Hide()
    end
  end
end

function MapRoomView:UpdateDetailsMapDes(memo)
  memo = memo or ""
  local defaultHeight = self.widget.mapContentWidgets.base:GetHeight()
  if 0 < #memo then
    self.widget.mapContentWidgets.noDetails:Hide()
    self.widget.mapContentWidgets.isDetails:Show()
    local tt = ReplaceFilterString(memo)
    self.widget.mapContentWidgets.info:SetText(ReplaceFilterString(memo), 61, 69, 70)
    local totalHeight = self.widget.mapContentWidgets.info:GetTotalHeight()
    local heightEx = defaultHeight < totalHeight and totalHeight / defaultHeight + 0.1 or 1
    self.widget.mapContentWidgets.plane:SetHeightEx(heightEx)
    self.widget.mapContentWidgets.isDetails:SetHeightEx(heightEx)
  else
    self.widget.mapContentWidgets.noDetails:Hide()
    self.widget.mapContentWidgets.isDetails:Hide()
    self.widget.mapContentWidgets.isDetails:SetHeightEx(1)
  end
  self.widget.mapContentWidgets.base:resetOffsetPos()
end

function MapRoomView:UpdateMapDownState(mapInfo, isFirst, isReOpen)
  local showType = UpdateFuncBtnDownloadState(self.widget.downloadBtn, mapInfo, "MapRoom")
  if showType == DOWNBTN_DOWNLOAD then
    if isFirst then
      self.widget.createRoomBtn:Show()
      self.widget.downloadBtn:Hide()
    else
      self.widget.createRoomBtn:Hide()
      self.widget.downloadBtn:Show()
    end
  elseif showType == DOWNBTN_CONTINUE_DOWNLOAD then
    self.widget.createRoomBtn:Hide()
    self.widget.downloadBtn:Show()
  elseif showType == DOWNBTN_PAUSE_DOWNLOAD then
    self.widget.createRoomBtn:Hide()
    self.widget.downloadBtn:Show()
  elseif showType == DOWNBTN_ENTERWORLD then
    self.widget.createRoomBtn:Show()
    self.widget.downloadBtn:Hide()
  end
  if not isReOpen and isFirst and self.widget.downloadBtn:IsShown() then
    standReportEvent(self.define.ReportMain, "ROOM_LIST_CONTAINER", "DownLoadButton", "view")
  end
  return showType
end

function MapRoomView:UpdateMapInfo(mapInfo, isFirst, isReOpen)
  mapInfo = mapInfo or {}
  self:UpdateDisplayTag(mapInfo.display_rank)
  if multiGameFeatureMgr:CheckMapUseCurrent(mapInfo.owid) then
    local currentFeatureRoomInfo = multiGameFeatureMgr.currentOpenRoomInfo
    self:UpdateMapName(currentFeatureRoomInfo.name)
    multiGameFeatureMgr:SetFeatureCustomOldImg(self.widget.mapPic:GetName(), currentFeatureRoomInfo)
  else
    if multiGameManager:GetCurrentMapName(mapInfo.owid) then
      self:UpdateMapName(multiGameManager:GetCurrentMapName(mapInfo.owid))
    else
      self:UpdateMapName(mapInfo.name)
    end
    if multiGameManager:GetCurrentMapUrl(mapInfo.owid) then
      multiGameManager:SetCustomOldImg(self.widget.mapPic:GetName(), multiGameManager:GetCurrentMapUrl(mapInfo.owid))
    else
      self:UpdateMapPic(mapInfo)
    end
  end
  self:UpdateMapTagType(mapInfo.label, mapInfo.worldtype, mapInfo.temptype)
  self:UpdateAuthorInfo(mapInfo)
  self:UpdateMapGrade(mapInfo.star or 3)
  self:UpdateMapDownloadCounts(mapInfo.download_count, mapInfo.owid)
  self:UpdateMapCurPlayerCounts(mapInfo.play_count)
  self:UpdateDetailsMapDes(mapInfo.memo)
  self:UpdateMapDownState(mapInfo, isFirst, isReOpen)
  self:UpdateCountryInfo(mapInfo)
  self:UpdateRightCreateRoomBtn(mapInfo)
end

function MapRoomView:SetNoRoom(value)
  if value then
    self.widget.noRoom:Show()
  else
    self.widget.noRoom:Hide()
  end
end

function MapRoomView:UpdateRooms(roomCaches, fbdReport)
  local listWidth = self.widget.roomListview:GetRealWidth2()
  local listHeight = self.widget.roomListview:GetRealHeight2()
  self.fbdReport = fbdReport
  local roomCount = #roomCaches
  roomCount = 0
  for i, v in ipairs(roomCaches) do
    if v.roomDesc.hideCell and v.roomDesc.hideCell == 1 then
    else
      roomCount = roomCount + 1
    end
  end
  local lineCount = 3
  debugRoomLog("\229\161\171\229\133\133[UpdateRooms],roomCount=", roomCount, ",roomCaches=", roomCaches, gDebugTraceback())
  self.widget.roomListview:initData(listWidth, listHeight, math.ceil(roomCount / lineCount), lineCount, false)
  self:SetNoRoom(roomCount == 0)
end

function MapRoomView:SwitchMoreFrameShownByMoreBtn(value, moreBtn)
  if moreBtn then
    local moreFrame = self:GetDeepChild(moreBtn:GetParentFrame(), "MoreFrame")
    self:SwitchMoreFrameShownBySelf(value, moreFrame)
    if moreFrame then
      local reportstr = moreFrame:GetClientString()
      if reportstr then
        local ok, reportv = pcall(loadstring, "return " .. reportstr)
        if ok and type(reportv) == "function" then
          standReportEvent(self.define.ReportMain, "ROOM_LIST", "More", "click", reportv())
        end
      end
    end
  end
end

function MapRoomView:SwitchMoreFrameShownBySelf(value, moreFrame)
  if moreFrame then
    if value then
      moreFrame:Show()
    else
      moreFrame:Hide()
    end
  end
end

function MapRoomView:RefreshRoomCollectState(isCollect, mtag, btag, name)
  if isCollect then
    mtag:Show()
    mtag:SetGray(false)
    btag:SetGray(false)
    name:SetText(GetS("25230"))
  else
    mtag:Hide()
    mtag:SetGray(true)
    btag:SetGray(true)
    name:SetText(GetS("25228"))
  end
end

function MapRoomView:SwitchRoomCollectState(collectBtn, cacheInfo)
  local MoreFrame = collectBtn:GetParentFrame()
  local CollectBtn = self:GetDeepChild(MoreFrame, "CollectBtn")
  local CollectBtnTag = self:GetDeepChild(CollectBtn, "Icon")
  local CollectBtnName = self:GetDeepChild(CollectBtn, "Name")
  local CollectTag = self:GetDeepChild(MoreFrame:GetParentFrame(), "CollectTag")
  if cacheInfo.type == AllRoomManager.RoomType.Normal then
    local status = false
    local AccountData = AccountManager:getAccountData()
    if AccountData then
      if AccountData:isCollectUin(cacheInfo.owneruin) then
        AccountData:delCollectUin(cacheInfo.owneruin)
        ShowGameTips(GetS(498), 3)
      else
        AccountData:addCollectUin(cacheInfo.owneruin)
        ShowGameTips(GetS(499), 3)
      end
      status = AccountData:isCollectUin(cacheInfo.owneruin)
    end
    self:RefreshRoomCollectState(status, CollectTag, CollectBtnTag, CollectBtnName)
  elseif cacheInfo.type == AllRoomManager.RoomType.CloudServer then
    local serverid = cacheInfo._k_
    if serverid then
      local status = CSCollectRoom:IsCollectRoom(serverid)
      
      local function callback(rspServerid)
        local tt = collectBtn:GetClientString()
        if collectBtn:GetClientString() == tostring(rspServerid) and rspServerid == serverid and self.root:IsShown() then
          self:RefreshRoomCollectState(CSCollectRoom:IsCollectRoom(serverid), CollectTag, CollectBtnTag, CollectBtnName)
        end
      end
      
      if status then
        CSCollectRoom:RequestDelCollecRoom(serverid, callback)
      else
        CSCollectRoom:RequestAddCollecRoom(serverid, callback)
      end
    end
  end
end

function MapRoomView:UpdateRoomCellInfo(index, cacheInfo, cell, mapInfo)
  debugRoomLog("\230\155\180\230\150\176\229\141\149\228\184\170cell[UpdateRoomCellInfo]index=", index, ",cacheInfo=", cacheInfo, ",cell=", cell, ",mapInfo=", mapInfo, gDebugTraceback())
  if cacheInfo == nil or cacheInfo.roomDesc.hideCell and cacheInfo.roomDesc.hideCell == 1 then
    debugRoomLog("\233\154\144\232\151\143\229\189\147\229\137\141cell")
    cell:Hide()
    return
  end
  cell:SetClientUserData(0, index)
  local curVersion = math.floor(GetClientInfo():GetClientVersion() / 256)
  local roomVersion = math.floor(GetClientInfo():clientVersionFromStr(cacheInfo.ver) / 256)
  if curVersion > roomVersion then
    cell:Hide()
    MiniLog("Harkey UpdateRoomCellInfo 222", cacheInfo.ver, curVersion, roomVersion)
    return
  end
  local Bkg = self:GetChild("Bkg", cell)
  local GfBkg = self:GetChild("GfBkg", cell)
  local root = self:GetChild("Content", cell)
  local HostName = self:GetDeepChild(root, "HostName")
  local HostGender = self:GetDeepChild(root, "HostGender")
  local CountryFlag = self:GetDeepChild(root, "CountryFlag")
  local PassWord = self:GetDeepChild(root, "PassWord")
  local NumIcon = self:GetDeepChild(root, "NumIcon")
  local Num = self:GetDeepChild(root, "Num")
  local Platform = self:GetDeepChild(root, "Platform")
  local PlatformCloud = self:GetDeepChild(root, "Platform", "Cloud")
  local PlatformPC = self:GetDeepChild(root, "Platform", "PC")
  local PlatformMoble = self:GetDeepChild(root, "Platform", "Moble")
  local NetIcon = self:GetDeepChild(root, "NetIcon")
  local MaintenanceIcon = self:GetDeepChild(root, "MaintenanceIcon")
  local GfTagBg = self:GetDeepChild(root, "GfTagBg")
  local GfTag = self:GetDeepChild(root, "GfTag")
  local Access = self:GetDeepChild(root, "Access")
  local Version = self:GetDeepChild(root, "Version")
  local VersionNotMate = self:GetDeepChild(root, "VersionNotMate")
  local GameStage = self:GetDeepChild(root, "GameStage")
  local roomStyle = self:GetDeepChild(root, "RoomStyle")
  local roomStyleBg = self:GetDeepChild(root, "RoomStyleBg")
  local HostHead = self:GetDeepChild(root, "HostHead")
  local HostHeadIcon = self:GetDeepChild(HostHead, "Icon")
  local HostHeadIconFrame = self:GetDeepChild(HostHead, "IconFrame")
  local EnterBtn = self:GetDeepChild(root, "EnterBtn")
  local EnterBtnNormal = self:GetDeepChild(root, "EnterBtn", "Normal")
  local EnterBtnIcon = self:GetDeepChild(root, "EnterBtn", "Icon")
  local PlayedIcon = self:GetDeepChild(root, "PlayedIcon")
  local PlayedTxt = self:GetDeepChild(root, "PlayedTxt")
  local MoreBtn = self:GetDeepChild(root, "MoreBtn")
  local MoreFrame = self:GetDeepChild(root, "MoreFrame")
  local CollectBtn = self:GetDeepChild(MoreFrame, "CollectBtn")
  local CollectBtnTag = self:GetDeepChild(CollectBtn, "Icon")
  local CollectBtnName = self:GetDeepChild(CollectBtn, "Name")
  local CollectTag = self:GetDeepChild(root, "CollectTag")
  local ReportBtn = self:GetDeepChild(MoreFrame, "ReportBtn")
  local showPlayed = multiGameManager:GetRoomHasPlayed(cacheInfo.roomDesc)
  if showPlayed then
    PlayedIcon:Show()
    PlayedTxt:Show()
  else
    PlayedIcon:Hide()
    PlayedTxt:Hide()
  end
  Bkg:Show()
  GfBkg:Hide()
  Num:Show()
  GfTagBg:Hide()
  GfTag:Hide()
  CountryFlag:Hide()
  NumIcon:Hide()
  if cacheInfo.owneruin ~= 1000 then
    AreaFlagMgr:RefreshCountryFlag(cacheInfo.owneruin, CountryFlag)
    NumIcon:Show()
  end
  HostName:SetText(ReplaceFilterString(cacheInfo.ownername))
  if cacheInfo.gender == 1 then
    HostGender:SetSize(21, 21)
    HostGender:SetTexUV("icon_male.png")
  elseif cacheInfo.gender == 2 then
    HostGender:SetSize(21, 21)
    HostGender:SetTexUV("icon_female.png")
  else
    HostGender:SetSize(22, 9)
    HostGender:SetTexUV("icon_sex.png")
  end
  PassWord:Hide()
  if cacheInfo.password and 0 < #cacheInfo.password then
    PassWord:Show()
  end
  if cacheInfo.nplayers and cacheInfo.maxplayers and cacheInfo.nplayers >= cacheInfo.maxplayers then
    Num:SetTextColor(225, 10, 10)
  else
    Num:SetTextColor(1, 194, 16)
  end
  Num:SetText("" .. cacheInfo.nplayers .. "/" .. cacheInfo.maxplayers)
  PlatformCloud:Hide()
  PlatformPC:Hide()
  PlatformMoble:Hide()
  if cacheInfo.platform == 1 then
    PlatformCloud:Show()
  elseif cacheInfo.platform == 2 then
    PlatformPC:Show()
  elseif cacheInfo.platform == 3 then
    PlatformMoble:Show()
  end
  NetIcon:Show()
  EnterBtn:SetClientUserData(0, index)
  MaintenanceIcon:Hide()
  EnterBtnNormal:SetGray(true)
  EnterBtnIcon:SetGray(true)
  if cacheInfo.off then
    NetIcon:SetTexUV("icon_server_red_")
  elseif cacheInfo.maintain == 1 then
    MaintenanceIcon:Show()
  else
    EnterBtnNormal:SetGray(false)
    EnterBtnIcon:SetGray(false)
  end
  local reportPing = 0
  if cacheInfo.type == AllRoomManager.RoomType.Normal then
    if cacheInfo.lastPing >= 300 or 0 >= cacheInfo.lastPing then
      NetIcon:SetTexUV("icon_wifi_red")
    elseif cacheInfo.lastPing >= 100 then
      NetIcon:SetTexUV("icon_wifi_orange")
    else
      NetIcon:SetTexUV("icon_wifi_green")
    end
    reportPing = cacheInfo.lastPing
  end
  Access:Show()
  if cacheInfo.qxlimit == 6 then
    Access:SetText(GetS(413) .. GetS(412))
  elseif cacheInfo.qxlimit == 7 then
    Access:SetText(GetS(414) .. GetS(412))
  elseif cacheInfo.isServer or cacheInfo.type == AllRoomManager.RoomType.CloudServer or cacheInfo.type == AllRoomManager.RoomType.QuickupCloudServer then
    Access:SetText(GetS(9502))
  else
    Access:SetText(GetS(10596))
  end
  local myVer = math.floor(GetClientInfo():GetClientVersion() / 256)
  local roomVer = math.floor(GetClientInfo():clientVersionFromStr(cacheInfo.ver) / 256)
  Version:SetText(cacheInfo.ver)
  if roomVer == myVer then
    Version:Show()
  else
    Version:SetTextColor(255, 0, 0)
  end
  VersionNotMate:Hide()
  if cacheInfo.game_stage and cacheInfo.game_stage == 1 then
    GameStage:Show()
  else
    GameStage:Hide()
  end
  local hostUin = cacheInfo.owneruin
  hostUin = hostUin or getRoomUinAndRoomID(cacheInfo._k_)
  HostHead:SetClientString("")
  if hostUin then
    if cacheInfo.roomDesc and cacheInfo.roomDesc.is_cloud then
      threadpool:work(function()
        threadpool:wait(0)
        self:SetCloudRoomOwnerInfo(cacheInfo, HostHeadIcon, HostName)
      end)
    else
      HeadCtrl:SetPlayerHeadByUin(HostHeadIcon:GetName(), hostUin, cacheInfo.ownericon, nil, cacheInfo.hasAvatar)
    end
    HostHead:SetClientString("" .. hostUin)
  end
  HeadFrameCtrl:SetPlayerheadFrameName(HostHeadIconFrame:GetName(), cacheInfo.ownericonframe)
  CollectBtn:SetClientUserData(0, 0)
  CollectBtn:SetClientString("")
  MoreFrame:Hide()
  MoreBtn:Show()
  self:RefreshRoomCollectState(false, CollectTag, CollectBtnTag, CollectBtnName)
  if cacheInfo.type == AllRoomManager.RoomType.Normal then
    CollectBtn:SetClientUserData(0, index)
    local status = false
    local AccountData = AccountManager:getAccountData()
    if AccountData then
      status = AccountData:isCollectUin(cacheInfo.owneruin)
    end
    self:RefreshRoomCollectState(status, CollectTag, CollectBtnTag, CollectBtnName)
  elseif cacheInfo.type == AllRoomManager.RoomType.CloudServer then
    CollectBtn:SetClientUserData(0, index)
    local serverid = cacheInfo._k_
    CollectBtn:SetClientString(tostring(serverid))
    if serverid then
      local status = CSCollectRoom:IsCollectRoom(serverid)
      self:RefreshRoomCollectState(status, CollectTag, CollectBtnTag, CollectBtnName)
    end
  elseif cacheInfo.type == AllRoomManager.RoomType.QuickupCloudServer then
    MoreBtn:Hide()
    if cacheInfo.roomDesc == nil then
      NetIcon:Hide()
      Bkg:Hide()
      GfBkg:Show()
      Num:Hide()
      GfTagBg:Show()
      GfTag:Show()
    end
  end
  ReportBtn:SetClientUserData(0, index)
  if not self.fbdReport and cacheInfo.reportv then
    if cacheInfo.type == AllRoomManager.RoomType.QuickupCloudServer then
      if cacheInfo.reportv.oID ~= "CloudRoomCard" then
        standReportEvent(self.define.ReportMain, "ROOM_LIST", cacheInfo.reportv.oID or "-", "view", cacheInfo.reportv)
      end
    else
      standReportEvent(self.define.ReportMain, "ROOM_LIST", "RoomCard", "view", cacheInfo.reportv)
      standReportEvent(self.define.ReportMain, "ROOM_LIST", "More", "view", cacheInfo.reportv)
      standReportEvent(self.define.ReportMain, "ROOM_LIST", "JoinButton", "view", cacheInfo.reportv)
    end
  end
  local rootName = root:GetName()
  if isEnableNewCreatRoom and isEnableNewCreatRoom() then
    local styleText = self.define.styleText[cacheInfo.style]
    Access:Hide()
    if styleText then
      roomStyle:Show()
      roomStyleBg:Show()
      roomStyle:SetText(styleText)
      Platform:SetPoint("bottomleft", rootName, "bottomleft", 77, -6)
      Version:SetPoint("bottomleft", rootName, "bottomleft", 112, -9)
      VersionNotMate:SetPoint("bottomleft", rootName, "bottomleft", 112, -8)
    else
      roomStyle:Hide()
      roomStyleBg:Hide()
      Platform:SetPoint("bottomleft", rootName, "bottomleft", 8, -6)
      Version:SetPoint("bottomleft", rootName, "bottomleft", 43, -9)
      VersionNotMate:SetPoint("bottomleft", rootName, "bottomleft", 43, -8)
    end
  else
    Access:Show()
    roomStyle:Hide()
    roomStyleBg:Hide()
    Platform:SetPoint("bottomleft", rootName, "bottomleft", 8, -6)
    Access:SetPoint("bottomleft", rootName, "bottomleft", 43, -9)
    local width = 65
    if Access.GetTextExtentWidth then
      width = Access:GetTextExtentWidth(Access:GetText())
    end
    Version:SetPoint("bottomleft", rootName, "bottomleft", 43 + width + 10, -9)
    VersionNotMate:SetPoint("bottomleft", rootName, "bottomleft", 118, -8)
  end
  if GetInst("RoomService"):GetRoomType(cacheInfo) ~= AllRoomManager.RoomType.Normal then
    return
  end
  if cacheInfo.nplayers and cacheInfo.maxplayers and cacheInfo.nplayers >= cacheInfo.maxplayers then
    EnterBtn:Enable()
    EnterBtn:SetGray(true)
    EnterBtnIcon:SetGray(true)
  elseif cacheInfo.stat and cacheInfo.stat == 0 then
    stat = 1
    MaintenanceIcon:Hide()
    EnterBtn:Enable()
    EnterBtn:SetGray(true)
    EnterBtnIcon:SetGray(true)
  elseif cacheInfo.maintain and cacheInfo.maintain == 1 then
    MaintenanceIcon:Show()
    EnterBtn:Enable()
    EnterBtn:SetGray(true)
    EnterBtnIcon:SetGray(true)
  elseif cacheInfo.stat and cacheInfo.stat == 1 then
    MaintenanceIcon:Hide()
    EnterBtn:Enable()
    EnterBtn:SetGray(false)
    EnterBtnIcon:SetGray(false)
  elseif cacheInfo.roomDesc and cacheInfo.roomDesc.pause then
    debugRoomLog("cell \230\152\175\229\144\166\231\189\174\231\129\176=", cacheInfo.roomDesc.pause == 1 and "true" or "false")
    if cacheInfo.roomDesc.pause == 1 then
      MaintenanceIcon:Hide()
      EnterBtn:Enable()
      EnterBtn:SetGray(true)
      EnterBtnIcon:SetGray(true)
    else
      MaintenanceIcon:Hide()
      EnterBtn:Enable()
      EnterBtn:SetGray(false)
      EnterBtnIcon:SetGray(false)
    end
  elseif NormalRoomFilterRuleFunc(cacheInfo) == 3 then
    MaintenanceIcon:Hide()
    EnterBtn:Enable()
    EnterBtn:SetGray(true)
    EnterBtnIcon:SetGray(true)
  else
    MaintenanceIcon:Hide()
    EnterBtn:Enable()
    EnterBtn:SetGray(false)
    EnterBtnIcon:SetGray(false)
  end
end

function MapRoomView:SetCloudRoomOwnerInfo(cacheInfo, HostHeadIcon, HostName)
  local info = self.cacheUinInfoList[cacheInfo.owneruin]
  if info and os.time() - info.cacheTime < 600 then
    HostName:SetText(ReplaceFilterString(info.ownername))
    HeadCtrl:SetPlayerHeadByUin(HostHeadIcon:GetName(), cacheInfo.owneruin, info.Model, info.SkinID)
    return
  end
  
  local function callBack(ret)
    if ret and ret.ret then
      if ret.ret == 1 then
        return
      elseif ret.ret == 404 then
      end
      t_exhibition.setRetToPoolByUin(ret, cacheInfo.owneruin)
      local profile = ret.profile
      if profile then
        local playerInfo = {}
        if profile.RoleInfo then
          playerInfo.ownername = profile.RoleInfo.NickName or ""
          playerInfo.SkinID = profile.RoleInfo.SkinID or 0
          playerInfo.Model = profile.RoleInfo.Model or 0
          playerInfo.cacheTime = os.time()
          if 0 >= playerInfo.Model then
            playerInfo.Model = 2
          end
          HostName:SetText(ReplaceFilterString(playerInfo.ownername))
        end
        threadpool:work(function()
          threadpool:wait(0.5)
          HeadCtrl:SetPlayerHeadByUin(HostHeadIcon:GetName(), cacheInfo.owneruin, playerInfo.Model, playerInfo.SkinID)
          print("Harkey headInfo2 playerInfo: ", cacheInfo.owneruin, playerInfo)
        end)
        self.cacheUinInfoList[cacheInfo.owneruin] = playerInfo
      end
    end
  end
  
  t_exhibition:GetPlayerProfileByUin(cacheInfo.owneruin, callBack, nil)
end

function MapRoomView:UpdateCountryInfo(mapInfo)
  if mapInfo.author_uin then
    AreaFlagMgr:RefreshCountryFlag(mapInfo.author_uin, self.widget.countryFlag)
    AreaFlagMgr:AdapterFlagPosition(mapInfo.author_name, self.widget.authorName, self.widget.countryFlag, -2)
  end
end

function MapRoomView:UpdateRightCreateRoomBtn(mapInfo)
  if ns_data and ns_data.room_topic and ns_data.room_topic.create_room then
    local configs = ns_data.room_topic.create_room
    if configs.button_open == 1 then
      if check_apiid_ver_conditions(configs) then
        if configs.register_day then
          if EmailBindingAwardCheckCondition6(configs.register_day) then
            getglobal("MapRoomBodyRightCreateRoomBtn"):Show()
          else
            getglobal("MapRoomBodyRightCreateRoomBtn"):Hide()
          end
        else
          getglobal("MapRoomBodyRightCreateRoomBtn"):Show()
        end
      else
        getglobal("MapRoomBodyRightCreateRoomBtn"):Hide()
      end
    elseif configs.button_open == 2 then
      getglobal("MapRoomBodyRightCreateRoomBtn"):Show()
    else
      getglobal("MapRoomBodyRightCreateRoomBtn"):Hide()
    end
  end
  if multiGameFeatureMgr:CheckMapNotShowDownLoadInfo(mapInfo.owid) then
    getglobal("MapRoomBodyRightCreateRoomBtn"):Hide()
  end
end

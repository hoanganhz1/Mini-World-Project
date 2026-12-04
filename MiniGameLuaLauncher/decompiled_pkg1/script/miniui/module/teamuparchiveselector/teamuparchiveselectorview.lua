local TeamupArchiveSelectorView = Class("TeamupArchiveSelectorView", ClassList.UIBaseView)

function TeamupArchiveSelectorView:Create(param)
  return ClassList.TeamupArchiveSelectorView.new(param)
end

function TeamupArchiveSelectorView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(1505)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function TeamupArchiveSelectorView:InitView()
  self.model = GetInst("MiniUIManager"):GetCtrl("TeamupArchiveSelector").model
  self.ctrl = GetInst("MiniUIManager"):GetCtrl("TeamupArchiveSelector")
  self.m_curShowCacheData = {
    maps = {},
    archiveIDs = {},
    downloadCounts = 0,
    myArchiveCounts = 0,
    placeCnt = 0
  }
  self.m_curMode = self.define.mode.member
  self.recommend_tab_controller = self.widgets.contentFrameBtn_ArchiveTab1:getController(self.define.tab_controller)
  self.local_tab_controller = self.widgets.contentFrameBtn_ArchiveTab2:getController(self.define.tab_controller)
  self.widgets.nullResult = self.root:getChildByPath("ContentFrame.NullResult")
  self.archiveType = {download = 1, myArchive = 2}
  self.deltaHeight = 58
  self:loadGuideWidgets()
end

function TeamupArchiveSelectorView:CutString(text, maxChar)
  local strlen, bDefault = getStringLength(text, maxChar + 1)
  if bDefault then
    strlen = getStringLength(text, maxChar - 3)
    return string.sub(text, 1, strlen) .. "..."
  end
  return text
end

function TeamupArchiveSelectorView:Refresh(mode, maps)
  self.m_curShowCacheData.maps = maps
  self.m_curMode = mode
  self:SwitchShowType(self.define.listShowType.recommend)
  self:RefreshCreateNewBtnShow()
end

function TeamupArchiveSelectorView:RefreshCreateNewBtnShow()
  local myuin = AccountManager:getUin()
  local teamService = GetInst("TeamupService")
  if teamService and teamService:IsInTeam(myuin) then
    if self.m_curMode == 1 and self:CanShowCreateNewWorld() then
      self.widgets.contentFrameBtn_CreateNewBtn:setVisible(false)
    else
      self.widgets.contentFrameBtn_CreateNewBtn:setVisible(false)
    end
  end
end

function TeamupArchiveSelectorView:SetWidgetShow(widget, value)
  if widget then
    if value then
      widget:setVisible(true)
    else
      widget:setVisible(false)
    end
  end
end

function TeamupArchiveSelectorView:ReportEvent(cID, oID, event, evtTab)
  local sID = self.define.ReportMain
  standReportEvent(sID, cID, oID, event, evtTab)
end

function TeamupArchiveSelectorView:MapItemRenderer(obj, mapInfo, index, cloudMode)
  if not mapInfo then
    return
  end
  obj = tolua.cast(obj, "miniui.GComponent")
  if tolua.isnull(obj) then
    return
  end
  local mapNameObj = obj:getChild("lbl_Name")
  local picObj = obj:getChild("ld_Pic")
  local modPicObj = obj:getChild("bg_HaveModPic")
  local codePicObj = obj:getChild("bg_HaveCodePic")
  local labelTxtObj = obj:getChild("lbl_LabelName")
  local btn_op = obj:getChild("btn_op")
  local btn_Detail = obj:getChild("btn_Detail")
  local reportTab = {
    slot = index,
    cid = mapInfo and mapInfo.owid or nil
  }
  if not tolua.isnull(btn_op) then
    self.ctrl:RigisterClickEvent(btn_op, UIEventType_Click, function(obj, context)
      if self.ItemStatusBtn_OnClicked then
        self:ItemStatusBtn_OnClicked(self.define.listShowType.recommend, mapInfo, reportTab, cloudMode)
      end
    end)
  end
  if not tolua.isnull(btn_Detail) then
    self.ctrl:RigisterClickEvent(btn_Detail, UIEventType_Click, function(obj, context)
      if self.ItemDetailBtn_OnClick then
        self:ItemDetailBtn_OnClick(self.define.listShowType.recommend, mapInfo, reportTab)
      end
    end)
  end
  obj:setCustomData({
    worldid = mapInfo.owid
  })
  mapNameObj:setText(self:CutString(mapInfo.name, 30))
  local tool = GetInst("GameHallToolInterface")
  local thumbType, thumbPath = GetMapThumbnailPath(mapInfo)
  if thumbType == 0 then
    picObj:setURL(thumbPath or "ui/snap_empty.png")
  elseif thumbPath then
    picObj:setURL("ui/snap_empty.png")
    if thumbPath then
      tool:DownloadPng(picObj, thumbPath)
    end
  end
  GetInst("MapKindMgr"):ShowKind(mapInfo.label, 1, 1, mapInfo.worldtype, labelTxtObj, nil, nil)
  self:SetWidgetShow(codePicObj, mapInfo.open_code == 1)
  self:SetWidgetShow(modPicObj, mapInfo.have_mod == 1 and mapInfo.open_code ~= 1)
  self:ReportEvent("RECOMMENDATION_LIST", "MapCard", "view", reportTab)
  self:RefreshMapDownloadStataus(obj, mapInfo, reportTab, cloudMode)
end

function TeamupArchiveSelectorView:PreRefreshMapDownloadStataus_ENTERWORLD(mapInfo, opStateCfg, reportTab, cloudMode)
  if not mapInfo or not opStateCfg then
    return
  end
  if self.m_curMode ~= self.define.mode.member then
    self:ReportEvent("RECOMMENDATION_LIST", "SelectMap", "view", reportTab)
  end
  opStateCfg.btnType = "ShowComplete"
  opStateCfg.progress = 100
  if mapInfo.owid == GetInst("TeamupService"):GetTeamMapInfo().fromowid and cloudMode == GetInst("TeamupService"):GetTeamMapInfo().IsCloudServer then
    opStateCfg.btnType = "ShowSelected"
  end
end

function TeamupArchiveSelectorView:RefreshMapDownloadStataus(widget, mapInfo, reportTab, cloudMode)
  if widget and mapInfo then
    local opStateCfg = {
      size = mapInfo.size or 0,
      btnType = "",
      progress = 0
    }
    if cloudMode then
      self:PreRefreshMapDownloadStataus_ENTERWORLD(mapInfo, opStateCfg, reportTab, cloudMode)
      self:UpdateOpBtnDownloadState(widget, opStateCfg)
    else
      local state = GetMapDownloadBtnState(mapInfo)
      if state then
        if state.isWaiting then
          opStateCfg.btnType = "ShowWait"
          opStateCfg.progress = 0
        elseif state.buttontype == DOWNBTN_DOWNLOAD then
          opStateCfg.btnType = "ShowDownload"
          opStateCfg.progress = 0
          self:ReportEvent("RECOMMENDATION_LIST", "MapDownload", "view", reportTab)
        elseif state.buttontype == DOWNBTN_CONTINUE_DOWNLOAD then
          opStateCfg.btnType = "ShowContinue"
          opStateCfg.progress = state.progress
        elseif state.buttontype == DOWNBTN_PAUSE_DOWNLOAD then
          opStateCfg.btnType = "ShowPause"
          opStateCfg.progress = state.progress
        elseif state.buttontype == DOWNBTN_ENTERWORLD then
          self:PreRefreshMapDownloadStataus_ENTERWORLD(mapInfo, opStateCfg, reportTab, cloudMode)
        end
        self:UpdateOpBtnDownloadState(widget, opStateCfg)
      end
    end
  end
end

function TeamupArchiveSelectorView:IsDownLoadMapArchive(worldInfo)
  if worldInfo and worldInfo.realowneruin ~= 0 and worldInfo.realowneruin ~= 1 and worldInfo.owneruin ~= worldInfo.realowneruin then
    return true
  end
  return false
end

function TeamupArchiveSelectorView:CanShowArchiveMap()
  local teamService = GetInst("TeamupService")
  return not teamService:getIsPublicTeam()
end

function TeamupArchiveSelectorView:CanShowCreateNewWorld()
  local teamService = GetInst("TeamupService")
  return not teamService:getIsPublicTeam()
end

function TeamupArchiveSelectorView:CheckArchiveBreakLaw(worldDesc)
  local env_ = get_game_env()
  local checkwid = worldDesc.fromowid
  if checkwid == 0 then
    checkwid = worldDesc.worldid
  end
  local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(checkwid)
  local mapAppealStatus = MapAppealStatus(checkwid)
  if worldDesc.open ~= 0 then
    if mapIsBreakLaw == 1 or mapAppealStatus == 0 then
      return false, GetS(16266)
    elseif mapIsBreakLaw == 2 or mapAppealStatus == 2 or worldDesc.OpenSvr == 4 or worldDesc.OpenSvr == 14 then
      return true, GetS(16266)
    elseif env_ < 10 and worldDesc.open == 1 and not IsDownloadMap(worldDesc) then
      if worldDesc.OpenSvr == 0 or worldDesc.OpenSvr == 9 then
        return false, GetS(16266)
      elseif worldDesc.OpenSvr == 2 then
        return true, GetS(25811)
      end
    end
  end
  return false, ""
end

function TeamupArchiveSelectorView:GetLocalsArchiveIDs()
  local archivesWorldIds = {}
  local tempTabDownload = {}
  local tempTabMine = {}
  local num = AccountManager:getMyWorldList():getNumWorld()
  for i = 0, num do
    local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
    if worldInfo then
      local condition = false
      if IsArchiveMapCollaborationMode(worldInfo.worldid) then
        condition = not self:CheckArchiveBreakLaw(worldInfo) and self:CanShowArchiveMap()
      else
        condition = CheckMapOpenOnline(worldInfo.worldid, worldInfo.open, IsDownloadMap(worldInfo), worldInfo.worldid, true)
      end
      if condition and worldInfo._specialType ~= 1 and not IsNewbieWorld(worldInfo.worldid) and worldInfo.worldtype ~= 2 and worldInfo.worldtype ~= 9 then
        if self:IsDownLoadMapArchive(worldInfo) then
          local downtime = GetInst("lobbyDataManager"):GetDownloadTime(worldInfo.fromowid)
          table.insert(tempTabDownload, {
            id = worldInfo.worldid,
            time = downtime
          })
        else
          table.insert(tempTabMine, {
            id = worldInfo.worldid,
            time = worldInfo.createtime
          })
        end
      end
    end
  end
  table.sort(tempTabDownload, function(a, b)
    return a.time > b.time
  end)
  table.sort(tempTabMine, function(a, b)
    return a.time > b.time
  end)
  for _, value in ipairs(tempTabDownload) do
    table.insert(archivesWorldIds, value.id)
  end
  for _, value in ipairs(tempTabMine) do
    table.insert(archivesWorldIds, value.id)
  end
  return archivesWorldIds, #tempTabDownload
end

function TeamupArchiveSelectorView:ShowLocalArchives()
  self:SetWidgetShow(self.widgets.nullResult, false)
  local archiveIDs, downloadCounts = self:GetLocalsArchiveIDs()
  self.m_curShowCacheData.archiveIDs = archiveIDs
  self.m_curShowCacheData.downloadCounts = 0
  self.m_curShowCacheData.myArchiveCounts = 0
  self.m_curShowCacheData.placeCnt = 0
  if 0 < downloadCounts then
    self.m_curShowCacheData.downloadCounts = downloadCounts
  end
  if 0 < #archiveIDs and #archiveIDs ~= downloadCounts then
    self.m_curShowCacheData.myArchiveCounts = #archiveIDs - downloadCounts
  end
  local listCol = math.max(1, self.widgets.contentFrameList_Archive:getColumnCount())
  self.m_curShowCacheData.placeCnt = (listCol - self.m_curShowCacheData.downloadCounts % listCol) % listCol
  local listCnt = self.m_curShowCacheData.placeCnt + self.m_curShowCacheData.downloadCounts + self.m_curShowCacheData.myArchiveCounts
  self.widgets.contentFrameList_Archive:setNumItems(listCnt)
  self:SetWidgetShow(self.widgets.nullResult, #archiveIDs == 0)
  self:ReportEvent("MY_MAP_ARCHIVE_LIST", "-", "view")
  return self.m_curShowCacheData.myArchiveCounts + self.m_curShowCacheData.downloadCounts
end

function TeamupArchiveSelectorView:ContentFrameList_ArchiveItemRenderer(comp, idx, obj)
  local listCol = math.max(1, self.widgets.contentFrameList_Archive:getColumnCount())
  local luaIdx = idx + 1
  if luaIdx <= self.m_curShowCacheData.downloadCounts then
    local archiveID = self.m_curShowCacheData.archiveIDs[luaIdx]
    if listCol >= luaIdx then
      self:Archive_List_ItemRenderer(idx, obj, archiveID, luaIdx == 1 and GetS(4039) or "")
    else
      self:Archive_List_ItemRenderer(idx, obj, archiveID)
    end
  elseif luaIdx - self.m_curShowCacheData.downloadCounts <= self.m_curShowCacheData.placeCnt then
    self:Archive_List_ItemRenderer(idx, obj, nil, listCol >= luaIdx)
  else
    local archiveID = self.m_curShowCacheData.archiveIDs[luaIdx - self.m_curShowCacheData.placeCnt]
    local tempDataIdx = luaIdx - self.m_curShowCacheData.placeCnt - self.m_curShowCacheData.downloadCounts
    if listCol >= tempDataIdx then
      self:Archive_List_ItemRenderer(idx, obj, archiveID, tempDataIdx == 1 and GetS(6025) or "")
    else
      self:Archive_List_ItemRenderer(idx, obj, archiveID)
    end
  end
end

function TeamupArchiveSelectorView:Archive_List_ItemRenderer(idx, obj, archiveID, title)
  obj = tolua.cast(obj, "miniui.GComponent")
  if tolua.isnull(obj) then
    return
  end
  local title_controller = obj:getController("c_title")
  local index = idx + 1
  title_controller:setSelectedIndex(0)
  obj:setVisible(false)
  obj:setCustomData({})
  if not archiveID then
    if title then
      title_controller:setSelectedIndex(1)
    end
    return
  end
  local worldDesc = AccountManager:findWorldDesc(archiveID)
  if not worldDesc then
    return
  end
  obj:setVisible(true)
  local mapNameObj = obj:getChild("lbl_Name")
  local picObj = obj:getChild("ld_Pic")
  local modPicObj = obj:getChild("bg_HaveModPic")
  local codePicObj = obj:getChild("bg_HaveCodePic")
  local labelTxtObj = obj:getChild("lbl_LabelName")
  local btn_op = obj:getChild("btn_op")
  local btn_Detail = obj:getChild("btn_Detail")
  local lbl_title = obj:getChild("lbl_title")
  local worldid = worldDesc.worldid
  local worldtype = worldDesc.worldtype
  local worldname = worldDesc.worldname
  local fromowid = worldDesc.fromowid
  local gameLabel = worldDesc.gameLabel
  local mapowneruin = worldDesc.owneruin
  local maprealowneruin = worldDesc.realowneruin
  local reportTab = {
    slot = index,
    cid = archiveID or nil
  }
  if "string" == type(title) then
    title_controller:setSelectedIndex("" == title and 1 or 2)
    lbl_title:setText(title)
  end
  obj:setCustomData({worldid = archiveID})
  if not tolua.isnull(btn_op) then
    self.ctrl:RigisterClickEvent(btn_op, UIEventType_Click, function(obj, context)
      if self.ItemStatusBtn_OnClicked then
        self:ItemStatusBtn_OnClicked(self.define.listShowType.locals, worldDesc, reportTab, false)
      end
    end)
  end
  if not tolua.isnull(btn_Detail) then
    self.ctrl:RigisterClickEvent(btn_Detail, UIEventType_Click, function(obj, context)
      if self.ItemDetailBtn_OnClick then
        self:ItemDetailBtn_OnClick(self.define.listShowType.locals, nil, reportTab)
      end
    end)
  end
  mapNameObj:setText(self:CutString(worldname, 30))
  if 0 <= worldDesc.openpushtype and 2 >= worldDesc.openpushtype then
    local huires = Snapshot:getSnapshotTexture(worldid)
    picObj:setTexture(huires)
  else
    local showDefault = true
    local tool = GetInst("GameHallToolInterface")
    if fromowid and mapservice.mapInfoCache and next(mapservice.mapInfoCache) then
      local mapInfo = mapservice.mapInfoCache[fromowid]
      if mapInfo then
        local thumbType, thumbPath = GetMapThumbnailPath(mapInfo)
        if thumbType == 0 then
          picObj:setURL(thumbPath or "ui/snap_empty.png")
          showDefault = false
        elseif thumbPath then
          picObj:setURL("ui/snap_empty.png")
          tool:DownloadPng(picObj, thumbPath)
          showDefault = false
        end
      end
    end
    if showDefault then
      picObj:setURL("ui/snap_empty.png")
    end
  end
  GetInst("MapKindMgr"):ShowKind(gameLabel, 1, 1, worldtype, labelTxtObj, nil, nil)
  if mapowneruin == maprealowneruin then
    if worldtype == 4 then
      labelTxtObj:setText(GetS(3807))
    elseif worldtype == 5 then
      labelTxtObj:setText(GetS(3806))
    end
  end
  self:SetWidgetShow(codePicObj, false)
  self:SetWidgetShow(modPicObj, ModMgr:isExistMod(worldid, true))
  self:ReportEvent("MY_MAP_ARCHIVE_LIST", "MapCard", "view", reportTab)
  self:RefreshArchiveStatus(obj, archiveID, true, reportTab)
end

function TeamupArchiveSelectorView:RefreshArchiveDownloadStatus_ENTERWORLD(widget, worldInfo, noRefreshPic, opStateCfg, reportTab)
  if self.m_curMode ~= self.define.mode.member and reportTab then
    self:ReportEvent("MY_MAP_ARCHIVE_LIST", "SelectMap", "view", reportTab)
  end
  opStateCfg.btnType = "ShowComplete"
  opStateCfg.progress = 100
  if worldInfo.worldid == GetInst("TeamupService"):GetTeamMapInfo().worldid or worldInfo.worldid == GetInst("TeamupService"):GetTeamMapInfo().fromowid then
    opStateCfg.btnType = "ShowSelected"
  end
  self:UpdateOpBtnDownloadState(widget, opStateCfg)
end

function TeamupArchiveSelectorView:RefreshArchiveStatus(widget, owid, noRefreshPic, reportTab)
  local worldInfo = AccountManager:findWorldDesc(owid)
  if worldInfo then
    owid = worldInfo.worldid
    if widget then
      local opStateCfg = {
        size = worldInfo.fileSize or 0,
        iswaiting = worldInfo.openpushtype == 5,
        btnType = "",
        progress = 0
      }
      if CheckSupportAllCloud_IsSupport(owid) then
        self:RefreshArchiveDownloadStatus_ENTERWORLD(widget, worldInfo, noRefreshPic, opStateCfg, reportTab)
      else
        if worldInfo.openpushtype < 3 then
          opStateCfg.size = CalcWorldSizeWithCache(worldInfo)
        end
        if not opStateCfg.size then
          opStateCfg.size = -1
        end
        if worldInfo.openpushtype == 5 then
          opStateCfg.btnType = "ShowWait"
          opStateCfg.progress = 0
          self.model:SetWorldid(owid)
        elseif worldInfo.openpushtype == 3 then
          opStateCfg.btnType = "ShowDownloadArchive"
          opStateCfg.progress = 0
        elseif worldInfo.openpushtype == 6 then
          opStateCfg.btnType = "ShowContinue"
          opStateCfg.progress = AccountManager:checkLoadWorld(owid)
        elseif worldInfo.openpushtype == 4 then
          opStateCfg.btnType = "ShowPause"
          opStateCfg.progress = AccountManager:checkLoadWorld(owid)
          self.model:SetWorldid(owid)
        elseif 0 <= worldInfo.openpushtype and worldInfo.openpushtype <= 2 then
          self:RefreshArchiveDownloadStatus_ENTERWORLD(widget, worldInfo, noRefreshPic, opStateCfg, reportTab)
        end
      end
      self:UpdateOpBtnDownloadState(widget, opStateCfg)
    end
  end
end

function TeamupArchiveSelectorView:UpdateOpBtnDownloadState(widget, opStateCfg)
  if not widget or not opStateCfg then
    return
  end
  local opBtn = widget:getChild("btn_op")
  local opBtn_controller = opBtn:getController(self.define.btn_op_controller)
  if not tolua.isnull(opBtn) then
    local status_uv_name = {
      ShowDownload = {selectIndex = 1, strid = 3123},
      ShowDownloadArchive = {selectIndex = 1, strid = 888},
      ShowContinue = {selectIndex = 2, strid = 3840},
      ShowPause = {selectIndex = 3, strid = 25202},
      ShowComplete = {selectIndex = 4, strid = 26020},
      ShowWait = {selectIndex = 0, strid = 25203},
      ShowSelected = {selectIndex = 5, strid = 3921}
    }
    local progressbar = opBtn:getChild("bg_ProgressBar")
    local sizeTxt = opBtn:getChild("lbl_Size")
    local lab = opBtn:getChild("lbl_text")
    if not tolua.isnull(progressbar) and not tolua.isnull(sizeTxt) and not tolua.isnull(lab) and status_uv_name[opStateCfg.btnType] then
      opBtn:setTouchable(true)
      opBtn:setGrayed(false)
      progressbar:setWidth(0)
      local statuscf = status_uv_name[opStateCfg.btnType]
      opBtn_controller:setSelectedIndex(statuscf.selectIndex)
      if opStateCfg.btnType == "ShowWait" then
        lab:setText(GetS(statuscf.strid))
        lab:setColor({
          r = 55,
          g = 54,
          b = 51
        })
      elseif opStateCfg.btnType == "ShowDownload" or opStateCfg.btnType == "ShowDownloadArchive" then
        local size = opStateCfg.size or 0
        if 0 < size then
          sizeTxt:setText(string.format("%0.2f", size / 1048576) .. "M")
        end
      elseif opStateCfg.btnType == "ShowContinue" then
        lab:setText(GetS(statuscf.strid) .. " " .. opStateCfg.progress .. "%")
        lab:setColor({
          r = 55,
          g = 51,
          b = 51
        })
      elseif opStateCfg.btnType == "ShowPause" then
        progressbar:setWidth(260 * (opStateCfg.progress / 100))
        lab:setText(GetS(statuscf.strid) .. " " .. opStateCfg.progress .. "%")
        lab:setColor({
          r = 54,
          g = 53,
          b = 53
        })
      elseif opStateCfg.btnType == "ShowComplete" then
        if self.m_curMode == self.define.mode.leader then
          lab:setText(GetS(statuscf.strid))
        else
          lab:setText(GetS(32028))
          opBtn:setTouchable(false)
          opBtn:setGrayed(true)
        end
        lab:setColor({
          r = 51,
          g = 55,
          b = 55
        })
      elseif opStateCfg.btnType == "ShowSelected" then
        lab:setText(GetS(statuscf.strid))
        lab:setColor({
          r = 51,
          g = 55,
          b = 55
        })
        opBtn:setTouchable(false)
        opBtn:setGrayed(true)
      end
    end
  end
end

function TeamupArchiveSelectorView:ShowRecommendMaps()
  self:SetWidgetShow(self.widgets.nullResult, false)
  self.widgets.contentFrameList_Map:setVirtual()
  local num = #self.m_curShowCacheData.maps or 0
  self.widgets.contentFrameList_Map:setNumItems(num)
  self:ReportEvent("RECOMMENDATION_LIST", "-", "view")
  return num
end

function TeamupArchiveSelectorView:SwitchShowType(showType)
  if showType == self.define.listShowType.recommend then
    self.recommend_tab_controller:setSelectedIndex(1)
    self.local_tab_controller:setSelectedIndex(0)
    self:SetWidgetShow(self.widgets.contentFrameList_Archive, false)
    self:SetWidgetShow(self.widgets.contentFrameList_Map, true)
    local num = self:ShowRecommendMaps()
    self:TryGuide(num)
  elseif showType == self.define.listShowType.locals then
    self.recommend_tab_controller:setSelectedIndex(0)
    self.local_tab_controller:setSelectedIndex(1)
    self:SetWidgetShow(self.widgets.contentFrameList_Archive, true)
    self:SetWidgetShow(self.widgets.contentFrameList_Map, false)
    local num = self:ShowLocalArchives()
    self:TryGuide(num)
  end
end

function TeamupArchiveSelectorView:RefreshLocalArchives()
  if self.m_curShowType == self.define.listShowType.locals then
    self:ShowLocalArchives()
  end
end

function TeamupArchiveSelectorView:ItemDetailBtn_OnClick(tabType, mapInfo, reportTab)
  if GetInst("TeamupGuideService"):IsTeamupGuiding() then
    return
  end
  if tabType == self.define.listShowType.recommend then
    if mapInfo then
      self:ReportEvent("RECOMMENDATION_LIST", "MapCard", "click", reportTab)
      ShowMiniWorksMapDetail(mapInfo, nil, nil, nil)
    end
  elseif tabType == self.define.listShowType.locals then
    self:ReportEvent("MY_MAP_ARCHIVE_LIST", "MapCard", "click", reportTab)
  end
end

function TeamupArchiveSelectorView:DoItemStatusBtnClick_ENTERWORLD(mapInfo, cloudMode, reportTab)
  if not mapInfo then
    return
  end
  self:ReportEvent("RECOMMENDATION_LIST", "SelectMap", "click", reportTab)
  if self.model:CurMode() == self.define.mode.leader then
    if cloudMode then
      self:SetSelectOwid(mapInfo.owid, mapInfo, cloudMode)
    else
      local worldInfo = AccountManager:findWorldDesc(mapInfo.owid)
      if not worldInfo then
        return
      end
      local isDown = IsDownloadMap(worldInfo)
      if not CheckMapOpenOnline(worldInfo.worldid, worldInfo.open, isDown, worldInfo.worldid) then
        return
      end
      self:SetSelectWorldid(worldInfo.worldid)
    end
    self.model:SetOwid(mapInfo.owid, true)
  else
    ShowMiniWorksMapDetail(mapInfo, nil, nil, self.define.ReportAppendTraceid)
  end
end

function TeamupArchiveSelectorView:ItemStatusBtn_OnClicked(tabType, mapInfo, reportTab, cloudMode)
  if tabType == self.define.listShowType.recommend then
    if mapInfo then
      if cloudMode then
        self:DoItemStatusBtnClick_ENTERWORLD(mapInfo, cloudMode, reportTab)
      else
        local state = GetMapDownloadBtnState(mapInfo)
        if state.buttontype == DOWNBTN_DOWNLOAD or state.buttontype == DOWNBTN_CONTINUE_DOWNLOAD then
          self:ReportEvent("RECOMMENDATION_LIST", "MapDownload", "click", reportTab)
          self:ReportEvent("RECOMMENDATION_LIST", "MapDownload", "map_download", reportTab)
          DownloadMap(mapInfo, {})
        elseif state.buttontype == DOWNBTN_PAUSE_DOWNLOAD then
          StopDownloadMap(mapInfo)
        elseif state.buttontype == DOWNBTN_ENTERWORLD then
          self:DoItemStatusBtnClick_ENTERWORLD(mapInfo, cloudMode, reportTab)
        end
        self.model:SetOwid(mapInfo.owid)
      end
    end
  elseif tabType == self.define.listShowType.locals and mapInfo then
    if cloudMode then
      self:ReportEvent("MY_MAP_ARCHIVE_LIST", "SelectMap", "click")
      local info = {}
      info.name = mapInfo.worldname
      info.label = mapInfo.gameLabel
      info.worldtype = mapInfo.worldtype
      info.author_uin = mapInfo.realowneruin
      self:SetSelectOwid(mapInfo.worldid, info, cloudMode)
    else
      if mapInfo.openpushtype == 5 then
        AccountManager:pauseDownloadWorld(mapInfo.worldid)
      elseif mapInfo.openpushtype == 3 then
        DownLoadWorld(mapInfo, -1)
      elseif mapInfo.openpushtype == 6 then
        DownLoadWorld(mapInfo, -1)
      elseif mapInfo.openpushtype == 4 then
        AccountManager:pauseDownloadWorld(mapInfo.worldid)
      elseif mapInfo.openpushtype >= 0 and mapInfo.openpushtype <= 2 then
        local checkwid = mapInfo.fromowid
        if checkwid == 0 then
          checkwid = mapInfo.worldid
        end
        if not IsArchiveMapCollaborationMode(mapInfo.worldid) and not CheckMapOpenOnline(mapInfo.worldid, mapInfo.open, IsDownloadMap(mapInfo), mapInfo.worldid) then
          return
        end
        self:ReportEvent("MY_MAP_ARCHIVE_LIST", "SelectMap", "click", reportTab)
        self:SetSelectWorldid(mapInfo.worldid)
        self.model:SetWorldid(mapInfo.worldid, true)
      end
      self.model:SetWorldid(mapInfo.worldid)
    end
  end
end

function TeamupArchiveSelectorView:SetSelectWorldid(worldid)
  threadpool:work(function()
    if GetInst("TeamupService"):SetSelectArchive(worldid) then
      GetInst("MiniUIManager"):CloseUI("TeamupArchiveSelectorAutoGen")
    end
    GetInst("TeamupGuideService"):TryCompleteStep(GetInst("TeamupGuideService").def_Step.Step_ArchiveSelect, self.widgets.guideStep4)
  end)
end

function TeamupArchiveSelectorView:SetSelectOwid(owid, mapInfo, cloudMode)
  threadpool:work(function()
    if not cloudMode then
      return
    end
    if GetInst("TeamupService"):SetSelectArchiveForCloudServer(owid, nil, mapInfo) then
      GetInst("MiniUIManager"):CloseUI("TeamupArchiveSelectorAutoGen")
    end
    GetInst("TeamupGuideService"):TryCompleteStep(GetInst("TeamupGuideService").def_Step.Step_ArchiveSelect, self.widgets.guideStep4)
  end)
end

function TeamupArchiveSelectorView:RefreshRecommendMapDownloadStataus(owid)
  if owid == nil then
    return
  end
  local num = self.widgets.contentFrameList_Map:numChildren() or 0
  for i = 1, num do
    local item = self.widgets.contentFrameList_Map:getChildAt(i - 1)
    if not tolua.isnull(item) then
      local keydata = item:getCustomData()
      local worldid = keydata.worldid or nil
      if owid == worldid then
        local mapInfo = mapservice.mapInfoCache[owid]
        if mapInfo then
          self:RefreshMapDownloadStataus(item, mapInfo)
        end
        break
      end
    end
  end
end

function TeamupArchiveSelectorView:RefreshArchiveMapDownloadStataus(owid, mapInfo)
  if owid == nil then
    return
  end
  local items = self.widgets.contentFrameList_Archive:getChildren()
  for i, item in ipairs(items or {}) do
    local keydata = item:getCustomData()
    if "table" == type(keydata) then
      local worldid = keydata.worldid or nil
      local reportTab = keydata.reportTab or nil
      if owid == worldid then
        self:RefreshArchiveStatus(item, worldid)
        break
      end
    end
  end
end

function TeamupArchiveSelectorView:loadGuideWidgets()
  local guideservice = GetInst("TeamupGuideService")
  if guideservice then
    local guideObjs = {}
    guideObjs[guideservice.def_Step.Step_ArchiveSelect] = self.widgets.guideStep4
    guideservice:RegGuideObjs(guideObjs)
  end
end

function TeamupArchiveSelectorView:TryGuide(num)
  local GuideService = GetInst("TeamupGuideService")
  if GuideService and GuideService:TryGuide(GuideService.def_Step.Step_ArchiveSelect) then
    if num and 0 < num then
      self.widgets.guideStep4:setVisible(true)
    else
      self.widgets.guideStep4:setVisible(false)
    end
  end
end

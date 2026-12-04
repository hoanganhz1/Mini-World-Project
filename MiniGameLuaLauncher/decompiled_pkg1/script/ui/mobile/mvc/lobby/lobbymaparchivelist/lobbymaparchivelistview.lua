local lobbyMapArchiveListView = Class("lobbyMapArchiveListView", ClassList.UIBaseView)

function lobbyMapArchiveListView:Create(param)
  return ClassList.lobbyMapArchiveListView.new(param)
end

function lobbyMapArchiveListView:Init(param)
  self.root = param.root or getglobal(param.define.uiName)
  self.define = param.define
  self.uiType = param.uiType or UIType.OgreUI
  self.roleView = self:GetChild("RoleView")
  self.ArchiveFrame = self:GetChild("ArchiveFrame")
  self.myMapArchiveList = self:GetChild("MyMapList", self.ArchiveFrame)
  self.myArchiveBox = self:GetChild("ArchiveBox", self.ArchiveFrame)
  self.ArchiveBoxEmptyBkg = self:GetChild("ArchiveChenDi", self.ArchiveFrame)
  self.myDownLoadMapArchiveList = self:GetChild("MyDownLoadMapList", self.ArchiveFrame)
  self.myHistoryMapArchiveList = self:GetChild("MyHistoryMapList", self.ArchiveFrame)
  self.myFavoritesMapArchiveList = self:GetChild("MyFavoritesMapList", self.ArchiveFrame)
  self.tapAllBtn = self:GetChild("TapAll", self.ArchiveFrame)
  self.tapPopularBtn = self:GetChild("TapPopular", self.ArchiveFrame)
  self.tapNotUploadBtn = self:GetChild("TapNotUpload", self.ArchiveFrame)
  self.tapUploadedBtn = self:GetChild("TapUploaded", self.ArchiveFrame)
  self.tapHistoryBtn = self:GetChild("TapHistory", self.ArchiveFrame)
  self.tapAbnormalBtn = self:GetChild("TapAbnormal", self.ArchiveFrame)
  self.newPlayerTutorialContent = self:GetChild("Tiro", self.ArchiveFrame)
  self.newPlayerTutorialToMoreMaps = self:GetChild("NewPlayerTutorial", self.newPlayerTutorialContent)
  self.EmptyArchiveListLogo = self:GetChild("EmptyArchiveList", self.ArchiveFrame)
  self.newPlayerTutorialToMoreMaps:Rotate270()
  self.clearAllBtn = self:GetChild("ClearAllBtn", self.ArchiveFrame)
  self.CleanBtn = self:GetChild("CleanBtn", self.ArchiveFrame)
  self.expansionBtn = self:GetChild("ExpansionBtn", self.ArchiveFrame)
  self.updateBtn = self:GetChild("UpdateBtn", self.ArchiveFrame)
  self.moreChoiceBtn = self:GetChild("MoreChoiceBtn", self.ArchiveFrame)
  self.Guide = {}
  self.Guide.root = self:GetChild("Guide")
  self.Guide.Mask = self:GetChild("Mask", self.Guide.root)
  self.Guide.Content = self:GetChild("Content", self.Guide.root)
  self.Guide.Text = self:GetChild("Text", self.Guide.Content)
  self.Guide.Square = self:GetChild("Square", self.Guide.Content)
  self.Guide.LineH = self:GetChild("LineH", self.Guide.Content)
  self.Guide.Line = self:GetChild("Line", self.Guide.Content)
  self.Guide.Finger = self:GetChild("FingerFinger", self.Guide.root)
  self.Guide.ContinueIcon = self:GetChild("ContinueIcon", self.Guide.Content)
  self.Guide.ContinueText = self:GetChild("ContinueText", self.Guide.Content)
  self.Guide.Decorate = self:GetChild("Decorate", self.Guide.Content)
  self.Guide.root:Hide()
  self.Guide.Content:Hide()
  self.Guide.Finger:Hide()
  self.bPopularBtnCanShow = false
  self.bPopularTapFirstShow = true
  self.bPopularRefreshFirstShow = true
  self.Popular = {}
end

function lobbyMapArchiveListView:Start()
  self:InitRoleView()
end

function lobbyMapArchiveListView:Refresh()
  self.isNeedArea = false
end

function lobbyMapArchiveListView:refreshNewPlayerTutorialPanel()
  self.myArchiveBox:Hide()
  self.EmptyArchiveListLogo:Hide()
  self.ArchiveBoxEmptyBkg:Show()
  self.newPlayerTutorialContent:Show()
end

function lobbyMapArchiveListView:TitleFrameSelectBtnDisplayState(classify)
  local disPlayFuncTable = {
    [self.define.TOP_SELECTED_CLASSIFY.MY_ALL] = self.refreshTopSelectMyAll,
    [self.define.TOP_SELECTED_CLASSIFY.MY_DOWNLOAD] = self.refreshTopSelectMyDownLoad,
    [self.define.TOP_SELECTED_CLASSIFY.MY_HISTORY] = self.refreshTopSelectMyHistory,
    [self.define.TOP_SELECTED_CLASSIFY.MY_FAVORITES] = self.refreshTopSelectMyFavorites
  }
  classify = classify or self.define.TOP_SELECTED_CLASSIFY.MY_ALL
  disPlayFuncTable[classify](self)
  self.expansionBtn:Show()
  self:RefreshBuyArchiveData(classify)
end

function lobbyMapArchiveListView:SubTapSelectedState(subtab)
  subtab = subtab or self.define.SUB_TAB_CLASSIFY.ALL
  if subtab == self.define.SUB_TAB_CLASSIFY.ALL then
    self.tapAllBtn:Show()
    self.tapNotUploadBtn:Show()
    self.tapUploadedBtn:Show()
    self.tapAbnormalBtn:Show()
    self:GetChild("Checked", self.tapAllBtn):Show()
    self:GetChild("Title", self.tapAllBtn):SetText(GetS(3820))
    self:GetChild("Title", self.tapAllBtn):SetTextColor(255, 135, 27)
    self:GetChild("Checked", self.tapNotUploadBtn):Hide()
    self:GetChild("Title", self.tapNotUploadBtn):SetTextColor(142, 135, 121)
    self:GetChild("Checked", self.tapUploadedBtn):Hide()
    self:GetChild("Title", self.tapUploadedBtn):SetTextColor(142, 135, 121)
    self:GetChild("Checked", self.tapAbnormalBtn):Hide()
    self:GetChild("Title", self.tapAbnormalBtn):SetTextColor(142, 135, 121)
    self.tapHistoryBtn:Hide()
    self.tapPopularBtn:Hide()
    standReportEvent("4", "MINI_ARCHIVEMAP_MYMAP_1", "-", "view")
    standReportEvent("4", "MINI_ARCHIVEMAP_MYMAP_1", "AddCapacity", "view")
  elseif subtab == self.define.SUB_TAB_CLASSIFY.NOT_UPLOAD then
    self.tapAllBtn:Show()
    self.tapNotUploadBtn:Show()
    self.tapUploadedBtn:Show()
    self.tapAbnormalBtn:Show()
    self:GetChild("Checked", self.tapAllBtn):Hide()
    self:GetChild("Title", self.tapAllBtn):SetTextColor(142, 135, 121)
    self:GetChild("Checked", self.tapNotUploadBtn):Show()
    self:GetChild("Title", self.tapNotUploadBtn):SetText(GetS(32026))
    self:GetChild("Title", self.tapNotUploadBtn):SetTextColor(255, 135, 27)
    self:GetChild("Checked", self.tapUploadedBtn):Hide()
    self:GetChild("Title", self.tapUploadedBtn):SetTextColor(142, 135, 121)
    self:GetChild("Checked", self.tapAbnormalBtn):Hide()
    self:GetChild("Title", self.tapAbnormalBtn):SetTextColor(142, 135, 121)
    self.tapHistoryBtn:Hide()
    self.tapPopularBtn:Hide()
    standReportEvent("4", "MINI_ARCHIVEMAP_MYMAP_2", "-", "view")
    standReportEvent("4", "MINI_ARCHIVEMAP_MYMAP_2", "AddCapacity", "view")
  elseif subtab == self.define.SUB_TAB_CLASSIFY.UPLOADED then
    self.tapAllBtn:Show()
    self.tapNotUploadBtn:Show()
    self.tapUploadedBtn:Show()
    self.tapAbnormalBtn:Show()
    self:GetChild("Checked", self.tapAllBtn):Hide()
    self:GetChild("Title", self.tapAllBtn):SetTextColor(142, 135, 121)
    self:GetChild("Checked", self.tapNotUploadBtn):Hide()
    self:GetChild("Title", self.tapNotUploadBtn):SetTextColor(142, 135, 121)
    self:GetChild("Checked", self.tapUploadedBtn):Show()
    self:GetChild("Title", self.tapUploadedBtn):SetText(GetS(32027))
    self:GetChild("Title", self.tapUploadedBtn):SetTextColor(255, 135, 27)
    self:GetChild("Checked", self.tapAbnormalBtn):Hide()
    self:GetChild("Title", self.tapAbnormalBtn):SetTextColor(142, 135, 121)
    self.tapHistoryBtn:Hide()
    self.tapPopularBtn:Hide()
    standReportEvent("4", "MINI_ARCHIVEMAP_MYMAP_3", "-", "view")
    standReportEvent("4", "MINI_ARCHIVEMAP_MYMAP_3", "AddCapacity", "view")
  elseif subtab == self.define.SUB_TAB_CLASSIFY.ABNORMAL then
    self.tapAllBtn:Show()
    self.tapNotUploadBtn:Show()
    self.tapUploadedBtn:Show()
    self.tapAbnormalBtn:Show()
    self:GetChild("Checked", self.tapAllBtn):Hide()
    self:GetChild("Title", self.tapAllBtn):SetTextColor(142, 135, 121)
    self:GetChild("Checked", self.tapNotUploadBtn):Hide()
    self:GetChild("Title", self.tapNotUploadBtn):SetTextColor(142, 135, 121)
    self:GetChild("Checked", self.tapUploadedBtn):Hide()
    self:GetChild("Title", self.tapUploadedBtn):SetTextColor(142, 135, 121)
    self:GetChild("Checked", self.tapAbnormalBtn):Show()
    self:GetChild("Title", self.tapAbnormalBtn):SetTextColor(255, 135, 27)
    self.tapHistoryBtn:Hide()
    self.tapPopularBtn:Hide()
    standReportEvent("4", "MINI_ARCHIVEMAP_MYMAP_4", "-", "view")
    standReportEvent("4", "MINI_ARCHIVEMAP_MYMAP_4", "AddCapacity", "view")
  elseif subtab == self.define.SUB_TAB_CLASSIFY.HISTORY then
    self.tapHistoryBtn:Show()
    self:GetChild("Checked", self.tapAllBtn):Show()
    self:GetChild("Title", self.tapAllBtn):SetText(GetS(32029))
    self:GetChild("Title", self.tapHistoryBtn):SetTextColor(255, 135, 27)
    self.tapAllBtn:Hide()
    self.tapNotUploadBtn:Hide()
    self.tapUploadedBtn:Hide()
    self.tapAbnormalBtn:Hide()
    self.tapPopularBtn:Hide()
    standReportEvent("4", "MINI_ARCHIVEMAP_HISTORYMAP_1", "-", "view")
  elseif subtab == self.define.SUB_TAB_CLASSIFY.DOWNLOAD then
    self.tapAllBtn:Show()
    if self:checkCleanBtnShow() then
      self.CleanBtn:Show()
    end
    self:PopularBtnVisible()
    self:GetChild("Checked", self.tapAllBtn):Show()
    self:GetChild("Title", self.tapAllBtn):SetText(GetS(32028))
    self:GetChild("Title", self.tapAllBtn):SetTextColor(255, 135, 27)
    self:GetChild("Checked", self.tapPopularBtn):Hide()
    self:GetChild("Title", self.tapPopularBtn):SetTextColor(142, 135, 121)
    self.tapNotUploadBtn:Hide()
    self.tapUploadedBtn:Hide()
    self.tapHistoryBtn:Hide()
    self.tapAbnormalBtn:Hide()
    standReportEvent("4", "MINI_ARCHIVEMAP_DOWNLOADMAP_1", "-", "view")
    standReportEvent("4", "MINI_ARCHIVEMAP_DOWNLOADMAP_1", "AddCapacity", "view")
  elseif subtab == self.define.SUB_TAB_CLASSIFY.POPULAR then
    self.tapAllBtn:Show()
    self.tapPopularBtn:Show()
    self:GetChild("Checked", self.tapPopularBtn):Show()
    self:GetChild("Title", self.tapPopularBtn):SetTextColor(255, 135, 27)
    self:GetChild("Checked", self.tapAllBtn):Hide()
    self:GetChild("Title", self.tapAllBtn):SetTextColor(142, 135, 121)
    self.CleanBtn:Hide()
    self.tapNotUploadBtn:Hide()
    self.tapUploadedBtn:Hide()
    self.tapHistoryBtn:Hide()
    self.tapAbnormalBtn:Hide()
    standReportEvent("4", "MINI_ARCHIVEMAP_RECOMMENDATION_1", "-", "view")
  elseif subtab == self.define.SUB_TAB_CLASSIFY.FAVORITES then
    self.tapAllBtn:Show()
    self:GetChild("Checked", self.tapAllBtn):Show()
    self:GetChild("Title", self.tapAllBtn):SetText(GetS(32030))
    self:GetChild("Title", self.tapAllBtn):SetTextColor(255, 135, 27)
    self.tapNotUploadBtn:Hide()
    self.tapUploadedBtn:Hide()
    self.tapHistoryBtn:Hide()
    self.tapAbnormalBtn:Hide()
    self.tapPopularBtn:Hide()
    standReportEvent("4", "MINI_ARCHIVEMAP_COLLECTMAP_1", "-", "view")
  end
end

function lobbyMapArchiveListView:RefreshArchiveList(list, isArea)
  self.isNeedArea = isArea or false
  self.myArchiveBox:Show()
  self.ArchiveBoxEmptyBkg:Hide()
  self.EmptyArchiveListLogo:Hide()
  self.newPlayerTutorialContent:Hide()
  self.newPlayerTutorialToMoreMaps:Hide()
  local listWidth = self.myArchiveBox:GetRealWidth2()
  local listHeight = self.myArchiveBox:GetRealHeight2()
  self.define.StatusTextDic = {}
  local Cell_Column = IsShowFguiStartMain() and 1 or 2
  local Cell_row = 0
  if #list % Cell_Column == 0 then
    Cell_row = #list / Cell_Column
  else
    Cell_row = #list / Cell_Column + 1
  end
  self.myArchiveBox:initData(listWidth, listHeight, Cell_row, Cell_Column, self.isNeedArea)
  self.myArchiveBox:ReSetSliderBarSize()
end

function lobbyMapArchiveListView:RefreshNoArchiveList(filterType)
  print("====lobbyMapArchiveListView:RefreshNoArchiveList====")
  self.myArchiveBox:Hide()
  self.newPlayerTutorialContent:Hide()
  self.ArchiveBoxEmptyBkg:Show()
  self.EmptyArchiveListLogo:Show()
  self.newPlayerTutorialToMoreMaps:Show()
  local title = self:GetChild("LogoTitle", self.EmptyArchiveListLogo)
  local title2 = self:GetChild("LogoTitle2", self.EmptyArchiveListLogo)
  if title and title.SetText then
    local guide = getglobal("lobbyMapArchiveListArchiveFrameEmptyArchiveListPlayerTutorial")
    title2:Hide()
    if filterType == self.define.SUB_TAB_CLASSIFY.ALL then
      guide:Show()
      guide:SetPoint("bottomleft", "lobbyMapArchiveListArchiveFrameEmptyArchiveList", "bottomleft", 473, -15)
      title:SetText(GetS(111203))
    elseif filterType == self.define.SUB_TAB_CLASSIFY.FAVORITES then
      guide:Hide()
      title:SetText(GetS(111207))
    elseif filterType == self.define.SUB_TAB_CLASSIFY.DOWNLOAD then
      title2:Show()
      guide:Show()
      guide:SetPoint("bottomleft", "lobbyMapArchiveListArchiveFrameEmptyArchiveList", "bottomleft", 102, -15)
      title:SetText(GetS(111202))
      title2:SetText(GetS(111209))
    elseif filterType == self.define.SUB_TAB_CLASSIFY.NOT_UPLOAD then
      guide:Hide()
      title:SetText(GetS(111204))
    elseif filterType == self.define.SUB_TAB_CLASSIFY.UPLOADED then
      guide:Hide()
      title:SetText(GetS(111205))
    elseif filterType == self.define.SUB_TAB_CLASSIFY.ABNORMAL then
      guide:Hide()
      title:SetText(GetS(111205))
    else
      guide:Hide()
      title:SetText(GetS(32069))
    end
  end
end

function lobbyMapArchiveListView:UpdateArchiveCell(archiveListData, index, filterType)
  local t_index = index + 1
  local templateName = "NewArchiveTemplate"
  local typeName = "Frame"
  local cell, uiIndex = self.myArchiveBox:dequeueCell(0, templateName)
  if not cell then
    local itemName = self.myArchiveBox:GetName() .. "Item" .. uiIndex
    local tableViewName = self.myArchiveBox:GetName()
    local existCell = UIFrameMgr:FindLayoutFrame(itemName)
    if existCell then
      itemName = itemName .. 10
    end
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  if archiveListData[t_index] then
    cell:SetClientUserData(0, t_index)
    if filterType == self.define.SUB_TAB_CLASSIFY.POPULAR then
      self:UpdatePopularCellInfo(cell, archiveListData[t_index])
      if self.bPopularTapFirstShow and t_index == 1 then
        self.bPopularTapFirstShow = false
        local rect = cell:getAbsRect()
        local offset = UIFrameMgr:GetScreenEdge() or 0
        self.Popular.xTapPos = self:AjustScreenScaleX(rect.m_nLeft - cell:GetRealWidth() + offset)
        self.Popular.yTapPos = self:AjustScreenScaleY(rect.m_nTop)
        self.Popular.xRefreshPos = self.Popular.xTapPos
        self.Popular.yRefreshPos = self:AjustScreenScaleY(rect.m_nTop + cell:GetRealHeight() * 2.5)
      end
      if self:CanShowTapBubble() then
        self:ShowTapBubble()
      end
    else
      self:UpdateCellInfo(cell, archiveListData[t_index], filterType)
    end
  end
  return cell
end

function lobbyMapArchiveListView:RefreshBuyArchiveData(type)
  local listConfig = {
    {
      textid = 32016,
      num = GetCreateArchiveNum(),
      max = CreateArchiveMaxNum()
    },
    {
      textid = 32017,
      num = GetDownArchiveNum(),
      max = DownArchiveMaxNum()
    }
  }
  if type == self.define.TOP_SELECTED_CLASSIFY.MY_ALL then
    local buy_process = tostring(listConfig[1].num) .. "/" .. tostring(listConfig[1].max)
    self:GetChild("ExpansionText", self.ArchiveFrame):SetText(buy_process)
    if getglobal("lobbyMapArchiveListArchiveFrameExpansionBtnExpansionText") then
      getglobal("lobbyMapArchiveListArchiveFrameExpansionBtnExpansionText"):SetText(buy_process)
    end
  elseif type == self.define.TOP_SELECTED_CLASSIFY.MY_DOWNLOAD then
    local buy_process = tostring(listConfig[2].num) .. "/" .. tostring(listConfig[2].max)
    self:GetChild("ExpansionText", self.ArchiveFrame):SetText(buy_process)
    if getglobal("lobbyMapArchiveListArchiveFrameExpansionBtnExpansionText") then
      getglobal("lobbyMapArchiveListArchiveFrameExpansionBtnExpansionText"):SetText(buy_process)
    end
  end
  listConfig = nil
end

function lobbyMapArchiveListView:UpdateCellInfo(cell, itemData, filterType)
  local tagStatusText = ""
  self:HidePopularCell(cell)
  local itemIndex = itemData.index
  local worldDesc
  if itemData.saveMapInfo then
    worldDesc = json2table(itemData.saveMapInfo)
  elseif itemData._k_ and itemData.wid then
  else
    worldDesc = AccountManager:findWorldDesc(itemData.worldid)
  end
  print("get worldDesc is ", worldDesc)
  local serMapInfo
  if not worldDesc and itemData._k_ then
    serMapInfo = {
      owid = itemData.wid,
      name = itemData.room_name,
      size = 1,
      label = 4,
      isCloudArchive = true,
      own_uin = getRoomUinAndRoomID(itemData._k_)
    }
    itemData.worldid = itemData.wid
  end
  if not worldDesc and not serMapInfo then
    print("mapservice.mapInfoCache is ", mapservice.mapInfoCache)
    serMapInfo = mapservice.mapInfoCache[itemData.worldid]
    if not serMapInfo then
      print("map info is nil ", itemData.worldid)
      return
    end
  end
  if not worldDesc and serMapInfo then
    self:GetChild("TutorialTitle", cell):Hide()
    self:GetChild("Tag", cell):Hide()
    self:GetChild("TagName", cell):Hide()
    local huires = Snapshot:getSnapshotTexture(serMapInfo.owid)
    self:GetChild("MapThumbnail", cell):SetTextureHuires(huires)
    local nameText = serMapInfo.name
    local multilangname = serMapInfo.multilangname
    if multilangname and multilangname ~= "" then
      local lang_now = get_game_lang()
      nameText = SignManagerGetInstance():parseTextFromLanguageJson(multilangname, lang_now)
      if not nameText or not (0 < #nameText) then
        nameText = worldname
      end
    else
      self:GetChild("MapName", cell):SetText(ReplaceFilterString(nameText))
    end
    self:GetChild("MapSize", cell):Show()
    self:GetChild("MapSize", cell):SetText(string.format("%0.2f", serMapInfo.size / 1048576) .. "M")
    local mapInfo = GetInst("CloudArchiveService"):GetArchiveMapInfo(serMapInfo.owid)
    if mapInfo then
      self:GetChild("MapSize", cell):SetText(string.format("%0.2f", mapInfo.size / 1048576) .. "M")
    elseif itemData._k_ and serMapInfo.own_uin ~= AccountManager:getUin() then
      self:GetChild("MapSize", cell):Hide()
    end
    SetRoomTag(self:GetChild("MapKindIcon", cell), self:GetChild("MapKindName", cell), serMapInfo.label)
    local tagStatusEnum = MapStatusEnum.DOWNLOAD
    local hassOpenCode = false
    if serMapInfo.open_code == 1 then
      hassOpenCode = true
    else
      hassOpenCode = false
    end
    local hasMod = false
    if serMapInfo.have_mod then
      hasMod = true
    else
      hasMod = false
    end
    local TempEnum = serMapInfo.temptype
    local isVideoMode = false
    if serMapInfo.worldtype == 9 and GetRecordPkgManager():canRecordVideo() then
      isVideoMode = true
    end
    local favorite = GetInst("lobbyDataManager"):IsDownloadFavouriteArchiveMap(serMapInfo)
    if favorite then
      tagStatusEnum = MapStatusEnum.COLLECT
    end
    local hasMaterial = false
    self.define.StatusTextDic[itemData.worldid] = {
      text = "",
      enum = tagStatusEnum,
      opencode = hassOpenCode,
      mod = hasMod,
      material = hasMaterial,
      videoMode = isVideoMode,
      useTemp = TempEnum,
      download = false
    }
    if GetInst("CloudArchiveService"):CheckIsCloudArchiveEnable() then
      self:GetChild("Tag", cell):Hide()
      self:GetChild("TagName", cell):Hide()
      if serMapInfo.isCloudArchive then
        local status = 1
        local otherData
        local isBan = false
        if itemData._k_ then
          otherData = GetInst("CloudArchiveService"):GetOtherPlayerArchiveData(itemData._k_, nil, true)
          if otherData then
            status = otherData.stat
            isBan = otherData.block_start == 1
          end
        end
        if not isBan then
          status = tonumber(status)
          tagStatusText = GetS(55157)
          if otherData then
            if status == 1 then
              tagStatusText = GetS(55170)
              self:GetChild("Tag", cell):SetTexUV("label_information_actived")
            else
              self:GetChild("Tag", cell):SetTexUV("label_information_unactived")
            end
          else
            tagStatusText = GetS(20583)
            self:GetChild("Tag", cell):SetTexUV("label_information_grey")
          end
          tagStatusEnum = MapStatusEnum.UPLOADED
          standby1 = 2
        else
          tagStatusText = GetS(32042)
          self:GetChild("Tag", cell):SetTexUV("label_information_grey")
        end
        self:GetChild("TagName", cell):SetText(tagStatusText)
        self:GetChild("Tag", cell):Show()
        self:GetChild("TagName", cell):Show()
        local absWdith = self:GetChild("TagName", cell):GetTextExtentWidth(tagStatusText)
        local absHeight = self:GetChild("TagName", cell):GetTextExtentHeight(tagStatusText)
        local scale = UIFrameMgr:GetScreenScale()
        local realWidth = math.ceil(absWdith / scale)
        local realHeight = math.ceil(absHeight / scale)
        self:GetChild("TagName", cell):SetSize(realWidth, realHeight + 4)
        self:GetChild("TagName", cell):SetText(tagStatusText)
        self:GetChild("Tag", cell):SetWidth(realWidth + 12)
        if isBan then
          self:GetChild("MapThumbnail", cell):SetTexture("ui/snap_jubao.png")
        end
        if not GetInst("CloudArchiveService"):IsMyCloudArchive(itemData.worldid) then
          self:GetChild("MapSize", cell):Hide()
        end
      end
    end
  else
    local worldid = worldDesc.worldid
    local worldtype = worldDesc.worldtype
    local worldname = worldDesc.worldname
    local multilangname = worldDesc.multilangname
    local mapowneruin = worldDesc.owneruin
    local maprealowneruin = worldDesc.realowneruin
    local translate_currentlang = get_game_lang()
    local opencode = worldDesc.OpenCode
    local cloudserverid = worldDesc.cloudServerID
    local fromowid = worldDesc.fromowid
    local worldopen = worldDesc.open
    local openpushtype = worldDesc.openpushtype
    local gamelabel = worldDesc.gameLabel
    local opensvr = worldDesc.OpenSvr
    local mapFileSize = worldDesc.fileSize
    local iCloudArchive = worldDesc.iCloudArchive
    if openpushtype < 3 and not itemData.saveMapInfo then
      mapFileSize = CalcWorldSizeWithCache(worldDesc)
    end
    mapFileSize = mapFileSize or -1
    print("mapFileSize is ", mapFileSize)
    local env_ = get_game_env()
    local recently_openworldid = 0
    if AccountManager:getMyWorldList().getRecentlyOpenedWorldId then
      recently_openworldid = AccountManager:getMyWorldList():getRecentlyOpenedWorldId()
    end
    local isTutorialMap = IsNewbieWorld(worldid)
    local isDownLoadMap = maprealowneruin ~= 0 and maprealowneruin ~= 1 and mapowneruin ~= maprealowneruin
    local isRecordMap = worldtype == 9
    if gamelabel == 0 or worldtype == 9 then
      gamelabel = GetLabel2Owtype(worldtype)
    end
    print("get gamelabel")
    if worldopen ~= 3 and not itemData.saveMapInfo then
      local huires = Snapshot:getSnapshotTexture(worldDesc.worldid)
      self:GetChild("MapThumbnail", cell):SetTextureHuires(huires)
    end
    print("set nameText")
    local nameText = worldname
    if mapowneruin ~= maprealowneruin and not isEducationalVersion and multilangname and multilangname ~= "" then
      local lang_now = translate_currentlang
      nameText = SignManagerGetInstance():parseTextFromLanguageJson(multilangname, lang_now)
      if not nameText or not (0 < #nameText) then
        nameText = worldname
      end
    end
    if GetInst("CloudArchiveService"):CheckIsCloudArchiveEnable() then
      local wname = GetInst("CloudArchiveService"):GetMyArchiveRoomName(worldDesc.worldid)
      if wname then
        nameText = wname
      end
    end
    self:GetChild("MapName", cell):SetText(ReplaceFilterString(nameText))
    self:GetChild("MapKindIcon", cell):Show()
    self:GetChild("MapKindName", cell):Show()
    self:GetChild("TutorialTitle", cell):Hide()
    self:GetChild("MapSize", cell):Hide()
    if mapFileSize == 0 then
      self:GetChild("MapSize", cell):Hide()
    elseif 0 < mapFileSize then
      self:GetChild("MapSize", cell):Show()
      self:GetChild("MapSize", cell):SetText(string.format("%0.2f", mapFileSize / 1048576) .. "M")
      if iCloudArchive == 1 then
        local mapInfo = GetInst("CloudArchiveService"):GetArchiveMapInfo(worldid)
        if mapInfo then
          mapFileSize = mapInfo.size or mapFileSize
          self:GetChild("MapSize", cell):SetText(string.format("%0.2f", mapFileSize / 1048576) .. "M")
        end
      end
    end
    print("\230\152\190\231\164\186\229\156\176\229\155\190\230\150\135\228\187\182Size\229\164\167\229\176\143")
    SetRoomTag(self:GetChild("MapKindIcon", cell), self:GetChild("MapKindName", cell), gamelabel)
    if mapowneruin == maprealowneruin then
      local MapKindNameStr = ""
      if worldtype == 4 then
        MapKindNameStr = GetS(3807)
      elseif worldtype == 5 then
        MapKindNameStr = GetS(3806)
      end
      if worldDesc.editorSceneSwitch and worldDesc.editorSceneSwitch == 1 then
        MapKindNameStr = MapKindNameStr .. GetS(300360)
      end
      if isTutorialMap then
        self:GetChild("MapKindName", cell):SetText(GetS(4702))
      elseif MapKindNameStr ~= "" then
        self:GetChild("MapKindName", cell):SetText(MapKindNameStr)
      end
    end
    print("\229\156\176\229\155\190\230\168\161\229\188\143\229\155\190\230\160\135")
    local hassOpenCode = false
    if opencode == 1 then
      hassOpenCode = true
    else
      hassOpenCode = false
    end
    local hasMod = false
    if not itemData.saveMapInfo then
      if AccountManager:isExistMod(worldid) then
        hasMod = true
      else
        hasMod = false
      end
    end
    print("\229\164\132\231\144\134\230\143\146\228\187\182\229\155\190\230\160\135\230\152\190\231\164\186")
    local hasMaterial = false
    local materialType = 0
    local materialUUID = ""
    if not itemData.saveMapInfo then
      materialUUID, materialType = AccountManager:GetNotDefaultModMaterialUUID(worldid, materialUUID, materialType)
      if materialUUID == "" then
        hasMaterial = false
      elseif isTutorialMap or mapowneruin ~= AccountManager:getUin() or materialType == 0 then
        hasMaterial = false
      else
        hasMaterial = true
      end
    end
    print("\229\164\132\231\144\134\230\157\144\232\180\168\229\140\133\230\152\190\231\164\186\231\155\184\229\133\179")
    local tagStatusText = ""
    local tagStatusEnum = MapStatusEnum.UNUPLOAD
    local isShowTag = false
    self:GetChild("Tag", cell):Hide()
    self:GetChild("TagName", cell):Hide()
    print("\233\187\152\232\174\164tag\232\131\140\230\153\175\229\146\140tag\231\154\132\230\150\135\229\173\151\233\154\144\232\151\143")
    local cid = worldid
    local slot = itemIndex
    local standby1 = 0
    if not isDownLoadMap then
      if 0 < worldopen then
        self:GetChild("Tag", cell):SetTextureHuiresXml("ui/mobile/texture0/common.xml")
        if worldopen == 1 then
          tagStatusText = GetS(25807)
          tagStatusEnum = MapStatusEnum.UPLOADED
          self:GetChild("Tag", cell):SetTexUV("label_information_green")
          standby1 = 2
        elseif worldopen == 2 then
          tagStatusText = GetS(13208)
          tagStatusEnum = MapStatusEnum.SAVED
          self:GetChild("Tag", cell):SetTexUV("label_information_bg")
          standby1 = 1
        end
        if GetInst("CloudArchiveService"):CheckIsCloudArchiveEnable() or IsStandAloneMode() then
          local isMine = GetInst("CloudArchiveService"):IsMyCloudArchive(worldDesc.worldid) or worldDesc.iCloudArchive == 1
          if isMine then
            local status = GetInst("CloudArchiveService"):GetArchiveStatus(worldDesc.worldid)
            status = tonumber(status)
            tagStatusText = GetS(55157)
            if status == 1 then
              tagStatusText = GetS(55170)
              self:GetChild("Tag", cell):SetTexUV("label_information_actived")
            else
              self:GetChild("Tag", cell):SetTexUV("label_information_unactived")
            end
            tagStatusEnum = MapStatusEnum.UPLOADED
            standby1 = 2
          end
        end
      end
      local checkid = fromowid
      if checkid == 0 then
        checkid = worldid
      end
      local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(checkid)
      local mapAppealStatus = MapAppealStatus(checkid)
      if worldopen ~= 0 and (mapIsBreakLaw == 2 or opensvr == 4 or opensvr == 14) then
        tagStatusText = GetS(32042)
        tagStatusEnum = MapStatusEnum.BAN
        self:GetChild("Tag", cell):SetTextureHuiresXml("ui/mobile/texture0/common.xml")
        self:GetChild("Tag", cell):SetTexUV("label_information_grey")
        standby1 = 7
      end
      if env_ < 10 and worldopen == 1 and not isDownLoadMap and opensvr == 2 then
        self:GetChild("Tag", cell):SetTextureHuiresXml("ui/mobile/texture0/common.xml")
        self:GetChild("Tag", cell):SetTexUV("label_information_share")
        tagStatusText = GetS(25811)
        tagStatusEnum = MapStatusEnum.CANMODIFY
        standby1 = 3
      end
      if not (not (env_ < 10) or worldopen ~= 1 or isDownLoadMap) and opensvr == 9 or worldopen ~= 0 and (mapIsBreakLaw == 1 or mapAppealStatus == 0) then
        self:GetChild("Tag", cell):SetTextureHuiresXml("ui/mobile/texture0/common.xml")
        self:GetChild("Tag", cell):SetTexUV("label_information_download")
        tagStatusText = GetS(10656)
        tagStatusEnum = MapStatusEnum.RE_EXAMINE
        standby1 = 4
      end
      if env_ < 10 and worldopen == 1 and not isDownLoadMap and opensvr == 0 then
        self:GetChild("Tag", cell):SetTextureHuiresXml("ui/mobile/texture0/common.xml")
        self:GetChild("Tag", cell):SetTexUV("label_information_purple")
        tagStatusText = GetS(20309)
        tagStatusEnum = MapStatusEnum.REVIEW
        standby1 = 6
      end
    end
    if MapStatusEnum.UNUPLOAD ~= tagStatusEnum then
      self:GetChild("Tag", cell):Show()
      self:GetChild("TagName", cell):Show()
      local absWdith = self:GetChild("TagName", cell):GetTextExtentWidth(tagStatusText)
      local absHeight = self:GetChild("TagName", cell):GetTextExtentHeight(tagStatusText)
      local scale = UIFrameMgr:GetScreenScale()
      local realWidth = math.ceil(absWdith / scale)
      local realHeight = math.ceil(absHeight / scale)
      self:GetChild("TagName", cell):SetSize(realWidth, realHeight + 4)
      self:GetChild("TagName", cell):SetText(tagStatusText)
      self:GetChild("Tag", cell):SetWidth(realWidth + 12)
    end
    if MapStatusEnum.BAN == tagStatusEnum and iCloudArchive == 1 then
      self:GetChild("MapThumbnail", cell):SetTexture("ui/snap_jubao.png")
    end
    print("\230\149\176\230\141\174\229\159\139\231\130\185 1 \232\129\148\230\156\186\231\187\188\229\144\136\229\134\133\229\174\185 \229\156\176\229\155\190\229\134\133\229\174\185\229\141\161 view")
    if self.statusContent and self.statusContent[worldid] then
      self.statusContent[worldid] = {
        worldid = worldid,
        slot = slot,
        cid = cid,
        standby1 = standby1
      }
    end
    print("\228\184\138\230\138\165")
    if not self.isNeedArea and not self.define.WoldChange then
      self:MapContentReport(filterType, worldid, "view")
    end
    print("isDownLoadMap")
    if isDownLoadMap then
      self:GetChild("Tag", cell):Hide()
      self:GetChild("TagName", cell):Hide()
      tagStatusEnum = MapStatusEnum.DOWNLOAD
    end
    print("isVideoMode")
    local isVideoMode = false
    if worldDesc.worldtype == 9 and GetRecordPkgManager():canRecordVideo() then
      isVideoMode = true
    end
    local TempEnum = worldDesc.TempType
    local isLocal = worldDesc.openpushtype < 3
    print("self.define.StatusTextDic")
    if not itemData.saveMapInfo then
      self.define.StatusTextDic[worldid] = {
        text = tagStatusText,
        enum = tagStatusEnum,
        opencode = hassOpenCode,
        mod = hasMod,
        material = hasMaterial,
        videoMode = isVideoMode,
        useTemp = TempEnum,
        download = isLocal
      }
    else
      print("set fromowid is ", fromowid)
      self.define.StatusTextDic[fromowid] = {
        text = tagStatusText,
        enum = MapStatusEnum.DOWNLOAD,
        opencode = hassOpenCode,
        mod = hasMod,
        material = hasMaterial,
        videoMode = isVideoMode,
        useTemp = TempEnum,
        download = isLocal
      }
    end
  end
  self:GetChild("NotDownloadBg", cell):Hide()
  self:GetChild("NotDownloadIcon", cell):Hide()
  print("\229\164\132\231\144\134\229\156\176\229\155\190\229\173\152\230\161\163\233\128\137\228\184\173\230\152\190\231\164\186")
  local selectedIndex = GetInst("lobbyDataManager"):GetCurSelectedArchiveIndex()
  if selectedIndex == itemIndex then
    self:GetChild("SelectedBkg", cell):Show()
  else
    self:GetChild("SelectedBkg", cell):Hide()
  end
  print("set map item complete")
end

function lobbyMapArchiveListView:SaveCurSelectedCellStatus(worldid)
  local status = self.define.StatusTextDic[worldid]
  if not status then
    local worldInfo = AccountManager:findWorldDesc(worldid)
    if worldInfo then
      if worldid == worldInfo.fromowid then
        status = self.define.StatusTextDic[worldInfo.worldid]
      else
        status = self.define.StatusTextDic[worldInfo.fromowid]
      end
      if not status then
        print("====statua is null========")
        status = {}
      end
    end
  end
  GetInst("lobbyDataManager"):SetMapArchiveStatus(status)
end

function lobbyMapArchiveListView:InitRoleView()
  self.roleView:setCameraWidthFov(30)
  self.roleView:setCameraLookAt(0, 220, -1200, 0, 128, 0)
  self.roleView:setActorPosition(-35, -10, -250)
end

function lobbyMapArchiveListView:GetRoleView()
  return self.roleView
end

function lobbyMapArchiveListView:GetListView()
  return self.myArchiveBox
end

function lobbyMapArchiveListView:CleanStatusContentReport()
  self.statusContent = {}
end

function lobbyMapArchiveListView:StartReport()
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "-", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "MyMap", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "DownloadMap", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "HistoryMap", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "CollectionMap", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "CreateMap", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "MoreMap", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "Close", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "Upload", "view")
end

function lobbyMapArchiveListView:NotifyEnterReport(filterType, archiveMapDataList)
  local listview = self:GetListView()
  local indexs = {}
  for i = 1, 999 do
    local cell = listview:cellAtIndex(i - 1)
    if cell and cell:IsShownSelf() then
      table.insert(indexs, cell:GetClientUserData(0))
    end
  end
  local selectedIndex = GetInst("lobbyDataManager"):GetCurSelectedArchiveIndex()
  for _, v in pairs(indexs) do
    local data = archiveMapDataList[v]
    if data then
      if selectedIndex == v then
        self:MapContentReport(filterType, data.worldid, "click")
      end
      self:MapContentReport(filterType, data.worldid, "view")
    end
  end
end

function lobbyMapArchiveListView:MapContentReport(filterType, worldid, reportType)
  for _, v in pairs(self.define.MAP_STATUS_CONTENT) do
    if v.filterType == filterType then
      local eventTb = {}
      for _, val in pairs(self.statusContent) do
        if val.worldid == worldid then
          eventTb = val
          break
        end
      end
      if not v.isStandby then
        eventTb.standby1 = nil
      end
      standReportEvent("4", v.cID, v.oID, reportType, eventTb)
      self:filterReportEventToAppsFlyer("4", v.cID, v.oID, reportType)
    end
  end
end

function lobbyMapArchiveListView:updateCellSelect(index, totalNum)
  for i = 0, totalNum - 1 do
    local cell = self.myArchiveBox:cellAtIndex(i)
    if cell then
      if not IsShowFguiStartMain() then
        if i == index then
          self:GetChild("SelectedBkg", cell):Show()
        else
          self:GetChild("SelectedBkg", cell):Hide()
        end
      elseif i == index then
        self:GetChild("NewSelectedBkg", cell):Show()
      else
        self:GetChild("NewSelectedBkg", cell):Hide()
      end
    end
  end
end

function lobbyMapArchiveListView:ShowGuide(step)
  print("my_print:ShowGuide:", step)
  self.Guide.root:Hide()
  self.Guide.Finger:Hide()
  self.Guide.Content:Show()
  self.Guide.Finger:Show()
  self.Guide.Mask:Show()
  local lineParentName = self.Guide.Square:GetName()
  local createBtnName = "lobbyMapArchiveListArchiveFrameCreateMapEnterBtn"
  local fingerParentName = createBtnName
  local createBtn = getglobal(createBtnName)
  local cell = getglobal("lobbyMapArchiveListArchiveFrameArchiveBoxItem1")
  local angel = 45
  local w = 158
  local linex, liney = -55, -58
  local maxLevel = 2200
  local text = ""
  if step == 1 then
    self.Guide.Mask:SetFrameLevel(maxLevel - 2)
    self.Guide.Content:SetFrameLevel(maxLevel - 1)
    if createBtn then
      createBtn:SetFrameLevel(maxLevel)
    end
    self.Guide.root:Show()
    text = GetS(974)
    self.Guide.Content:SetPoint("bottomleft", "lobbyMapArchiveListGuide", "bottom", -168, -224)
    self.Guide.Square:SetPoint("bottomleft", createBtnName, "top", 0, 0)
    self.Guide.LineH:SetPoint("center", lineParentName, "center", -276, -113)
  elseif step == 2 then
    self.Guide.Mask:SetFrameLevel(maxLevel + 1)
    self.Guide.Content:SetFrameLevel(maxLevel + 3)
    if cell then
      cell:SetFrameLevel(maxLevel + 2)
    end
    self.Guide.root:Show()
    text = GetS(973)
    createBtnName = "lobbyMapArchiveListArchiveFrameArchiveBoxItem1"
    fingerParentName = createBtnName
    linex, liney = -61, 58
    angel = -45
    self.Guide.Content:SetPoint("bottomleft", "lobbyMapArchiveListGuide", "bottom", -552, -105)
    self.Guide.Square:SetPoint("bottomleft", createBtnName, "bottom", -5, 8)
    self.Guide.LineH:SetPoint("center", lineParentName, "center", -282, 113)
  elseif step == 3 then
    fingerParentName = "MapDetailInfoContentPanelIntroduceStarGameBtn"
    self.Guide.root:Show()
    self.Guide.Content:Hide()
    self.Guide.Mask:Hide()
  else
    return
  end
  local fingerParentBtn = getglobal(fingerParentName)
  if fingerParentBtn then
    self.Guide.Finger:SetPoint("center", fingerParentBtn:GetName(), "center", 20, 20)
  end
  self.Guide.Line:SetTexture("ui/mobile/texture0/noviceguide/img_line_white_novice1.png")
  self.Guide.Line:SetPoint("center", lineParentName, "center", linex, liney)
  self.Guide.Line:SetAngle(angel)
  self.Guide.Line:SetWidth(w)
  self.Guide.Text:SetText(text)
end

function lobbyMapArchiveListView:GetFinger()
  return self.Guide.Finger
end

function lobbyMapArchiveListView:IsGuideSHow()
  return self.Guide.root:IsShown()
end

function lobbyMapArchiveListView:SliderBkgShow(isShow)
  local bkg = self:GetChild("SliderBkg", self.myArchiveBox)
  if not bkg then
    return
  end
  if isShow then
    bkg:Show()
  else
    bkg:Hide()
  end
end

function lobbyMapArchiveListView:UpdateWorld(owid, archiveList, filterType)
  local listview = self.myArchiveBox
  for i = 1, #archiveList do
    local cell = listview:cellAtIndex(i - 1)
    if cell and archiveList[i] then
      local index = cell:GetClientUserData(0)
      if index == i and archiveList[i].worldid == owid then
        self:UpdateCellInfo(cell, archiveList[index], filterType)
        break
      else
      end
    end
  end
end

function lobbyMapArchiveListView:reFreshUploadAndDownloadProgress(owid, cell)
  local worldInfo = AccountManager:findWorldDesc(owid)
  if worldInfo ~= nil then
    local isDownLoad = GetInst("lobbyDataManager"):IsDownLoadMapArchive(worldInfo)
    local isMyMapArchive = GetInst("lobbyDataManager"):IsMyOwnMapArchive(worldInfo)
    local StarOnlineBtn = self:GetChild("StarOnlineBtn", cell)
    local StartGameBtn = self:GetChild("StarGameBtn", cell)
    local DownLoadBtn = self:GetChild("DownLoadBtn", cell)
    local PauseDownLoadBtn = self:GetChild("PauseDownLoadBtn", cell)
    local ResumDownLoadBtn = self:GetChild("ResumDownLoadBtn", cell)
    local loadDownloadBkg = self:GetChild("ProgressBarBkg", PauseDownLoadBtn)
    local loadDownloadBar = self:GetChild("UploadProgressTex", PauseDownLoadBtn)
    local DownloadBar = self:GetChild("UploadProgressTex", DownLoadBtn)
    if worldInfo.openpushtype == 6 then
      loadDownloadBkg = self:GetChild("ProgressBarBkg", ResumDownLoadBtn)
      loadDownloadBar = self:GetChild("UploadProgressTex", ResumDownLoadBtn)
    end
    PauseDownLoadBtn:Hide()
    ResumDownLoadBtn:Hide()
    DownLoadBtn:Hide()
    StartGameBtn:Show()
    StarOnlineBtn:Show()
    loadDownloadBkg:Hide()
    loadDownloadBar:Hide()
    loadDownloadBar:SetWidth(0)
    DownloadBar:SetWidth(0)
    if IsNewbieWorld(worldInfo.worldid) then
      PauseDownLoadBtn:Hide()
      ResumDownLoadBtn:Hide()
    elseif isDownLoad then
      if worldInfo.openpushtype >= 4 then
        loadDownloadBkg:Show()
        loadDownloadBar:Show()
        local process = worldInfo.openpushprocess
        loadDownloadBar:SetWidth(1.91 * process)
        DownloadBar:SetWidth(1.91 * process)
        if worldInfo.openpushtype == 4 or worldInfo.openpushtype == 5 then
          self:GetChild("Name", PauseDownLoadBtn):SetText(GetS(3840))
          PauseDownLoadBtn:Show()
          StartGameBtn:Hide()
          StarOnlineBtn:Hide()
        elseif worldInfo.openpushtype == 6 then
          self:GetChild("Name", ResumDownLoadBtn):SetText(GetS(3975))
          ResumDownLoadBtn:Show()
          StartGameBtn:Hide()
          StarOnlineBtn:Hide()
          DownLoadBtn:Hide()
        end
      end
    elseif 0 < worldInfo.open and worldInfo.openpushtype >= 4 then
      local process = AccountManager:checkLoadWorld(worldInfo.worldid)
      loadDownloadBar:SetWidth(1.91 * process)
      DownloadBar:SetWidth(1.91 * process)
      loadDownloadBkg:Show()
      loadDownloadBar:Show()
      if worldInfo.openpushtype == 4 or worldInfo.openpushtype == 5 then
        self:GetChild("Name", PauseDownLoadBtn):SetText(GetS(3840))
        PauseDownLoadBtn:Show()
        StartGameBtn:Hide()
        StarOnlineBtn:Hide()
      elseif worldInfo.openpushtype == 6 then
        PauseDownLoadBtn:Hide()
        StartGameBtn:Hide()
        StarOnlineBtn:Hide()
        DownLoadBtn:Hide()
        self:GetChild("Name", ResumDownLoadBtn):SetText(GetS(3975))
        ResumDownLoadBtn:Show()
      end
    end
    self:GetChild("Name", StartGameBtn):SetText(GetS(3767))
    StartGameBtn:SetClientUserData(0, 1)
    
    local function isShowResum()
      if worldInfo.openpushtype == 6 then
        ResumDownLoadBtn:Show()
        DownLoadBtn:Hide()
      else
        ResumDownLoadBtn:Hide()
        DownLoadBtn:Show()
      end
    end
    
    if isDownLoadMap and worldInfo.openpushtype >= 4 and worldInfo.openpushtype == 6 then
      DownLoadBtn:SetClientUserData(0, 2)
      StarOnlineBtn:Hide()
      StartGameBtn:Hide()
      PauseDownLoadBtn:Hide()
      isShowResum()
    end
    if 0 < worldInfo.open and (worldInfo.openpushtype == 3 or worldInfo.openpushtype == 6) then
      DownLoadBtn:SetClientUserData(0, 2)
      StarOnlineBtn:Hide()
      StartGameBtn:Hide()
      PauseDownLoadBtn:Hide()
      isShowResum()
    end
  end
end

function lobbyMapArchiveListView:GetDateFormatAutoFix(lastLoginTime)
  local curTime = os.time()
  local timestamp = curTime - lastLoginTime
  local day = math.floor(timestamp / 60 / 60 / 24)
  local hour = math.floor(timestamp / 60 / 60 % 24)
  local min = math.floor(timestamp / 60 % 60)
  local sec = math.floor(timestamp % 60)
  local dayFont = GetS(1100023)
  local hourFont = GetS(1100024)
  local minFont = GetS(1100025)
  local secFont = GetS(1100026)
  if 1 <= day then
    return day .. dayFont
  end
  if 1 <= hour then
    return hour .. hourFont
  end
  if 1 <= min then
    return min .. minFont
  end
  return secFont
end

function lobbyMapArchiveListView:GetIsPopularBtnShow()
  return self.bPopularBtnCanShow
end

function lobbyMapArchiveListView:SetPopularBtnShow(bShow)
  self.bPopularBtnCanShow = bShow
end

function lobbyMapArchiveListView:SetMoreBtnText(txt)
  local text = self:GetChild("Title", self.moreChoiceBtn)
  text:SetText(txt)
end

function lobbyMapArchiveListView:ShowRefreshBubble()
  self:ShowRecommendBubble(self.Popular.xRefreshPos, self.Popular.yRefreshPos, GetS(50386), self.RecommendBubbleAnimCallback)
end

function lobbyMapArchiveListView:ShowTapBubble()
  self:ShowRecommendBubble(self.Popular.xTapPos, self.Popular.yTapPos, GetS(50385))
end

function lobbyMapArchiveListView:refreshTopSelectMyAll()
  self:GetChild("Checked", self.myMapArchiveList):Show()
  self:GetChild("Title", self.myMapArchiveList):Show()
  self:GetChild("UnCheckTitle", self.myMapArchiveList):Hide()
  self:GetChild("TagIcon", self.myMapArchiveList):SetTexUV("icon_create_o")
  self:GetChild("Checked", self.myDownLoadMapArchiveList):Hide()
  self:GetChild("Title", self.myDownLoadMapArchiveList):Hide()
  self:GetChild("UnCheckTitle", self.myDownLoadMapArchiveList):Show()
  self:GetChild("TagIcon", self.myDownLoadMapArchiveList):SetTexUV("icon_download_b")
  self:GetChild("Checked", self.myHistoryMapArchiveList):Hide()
  self:GetChild("Title", self.myHistoryMapArchiveList):Hide()
  self:GetChild("UnCheckTitle", self.myHistoryMapArchiveList):Show()
  self:GetChild("TagIcon", self.myHistoryMapArchiveList):SetTexUV("icon_record_b")
  self:GetChild("Checked", self.myFavoritesMapArchiveList):Hide()
  self:GetChild("Title", self.myFavoritesMapArchiveList):Hide()
  self:GetChild("UnCheckTitle", self.myFavoritesMapArchiveList):Show()
  self:GetChild("TagIcon", self.myFavoritesMapArchiveList):SetTexUV("icon_like_b")
  self:GetChild("ExpansionText", self.ArchiveFrame):Show()
  self:GetChild("ExpansionBtn", self.ArchiveFrame):Show()
  self.updateBtn:Show()
  self.updateBtn:SetPoint("topright", "lobbyMapArchiveListArchiveFrame", "topright", -20, 71)
  self.expansionBtn:SetPoint("topright", "lobbyMapArchiveListArchiveFrame", "topright", -152, 71)
  self.clearAllBtn:Hide()
  self.CleanBtn:Hide()
end

function lobbyMapArchiveListView:refreshTopSelectMyDownLoad()
  self:GetChild("Checked", self.myMapArchiveList):Hide()
  self:GetChild("Title", self.myMapArchiveList):Hide()
  self:GetChild("UnCheckTitle", self.myMapArchiveList):Show()
  self:GetChild("TagIcon", self.myMapArchiveList):SetTexUV("icon_create_b")
  self:GetChild("Checked", self.myDownLoadMapArchiveList):Show()
  self:GetChild("Title", self.myDownLoadMapArchiveList):Show()
  self:GetChild("UnCheckTitle", self.myDownLoadMapArchiveList):Hide()
  self:GetChild("TagIcon", self.myDownLoadMapArchiveList):SetTexUV("icon_download_o")
  self:GetChild("Checked", self.myHistoryMapArchiveList):Hide()
  self:GetChild("Title", self.myHistoryMapArchiveList):Hide()
  self:GetChild("UnCheckTitle", self.myHistoryMapArchiveList):Show()
  self:GetChild("TagIcon", self.myHistoryMapArchiveList):SetTexUV("icon_record_b")
  self:GetChild("Checked", self.myFavoritesMapArchiveList):Hide()
  self:GetChild("Title", self.myFavoritesMapArchiveList):Hide()
  self:GetChild("UnCheckTitle", self.myFavoritesMapArchiveList):Show()
  self:GetChild("TagIcon", self.myFavoritesMapArchiveList):SetTexUV("icon_like_b")
  self:GetChild("ExpansionText", self.ArchiveFrame):Show()
  self:GetChild("ExpansionBtn", self.ArchiveFrame):Show()
  self.updateBtn:Hide()
  if IsUserOuterChecker(AccountManager:getUin()) then
    self.clearAllBtn:Show()
    self.CleanBtn:Hide()
    self.clearAllBtn:SetPoint("topright", "lobbyMapArchiveListArchiveFrame", "topright", -76, 71)
    self.expansionBtn:SetPoint("topright", "lobbyMapArchiveListArchiveFrame", "topright", -177, 71)
  else
    if self:checkCleanBtnShow() then
      self.CleanBtn:Show()
      self.CleanBtn:SetPoint("topright", "lobbyMapArchiveListArchiveFrame", "topright", -37, 71)
    end
    self.clearAllBtn:Hide()
    self.expansionBtn:SetPoint("topright", "lobbyMapArchiveListArchiveFrame", "topright", -152, 71)
  end
end

function lobbyMapArchiveListView:refreshTopSelectMyHistory()
  self:GetChild("Checked", self.myMapArchiveList):Hide()
  self:GetChild("Title", self.myMapArchiveList):Hide()
  self:GetChild("UnCheckTitle", self.myMapArchiveList):Show()
  self:GetChild("TagIcon", self.myMapArchiveList):SetTexUV("icon_create_b")
  self:GetChild("Checked", self.myDownLoadMapArchiveList):Hide()
  self:GetChild("Title", self.myDownLoadMapArchiveList):Hide()
  self:GetChild("UnCheckTitle", self.myDownLoadMapArchiveList):Show()
  self:GetChild("TagIcon", self.myDownLoadMapArchiveList):SetTexUV("icon_download_b")
  self:GetChild("Checked", self.myHistoryMapArchiveList):Show()
  self:GetChild("Title", self.myHistoryMapArchiveList):Show()
  self:GetChild("UnCheckTitle", self.myHistoryMapArchiveList):Hide()
  self:GetChild("TagIcon", self.myHistoryMapArchiveList):SetTexUV("icon_record_o")
  self:GetChild("Checked", self.myFavoritesMapArchiveList):Hide()
  self:GetChild("Title", self.myFavoritesMapArchiveList):Hide()
  self:GetChild("UnCheckTitle", self.myFavoritesMapArchiveList):Show()
  self:GetChild("TagIcon", self.myFavoritesMapArchiveList):SetTexUV("icon_like_b")
  self:GetChild("ExpansionText", self.ArchiveFrame):Hide()
  self:GetChild("ExpansionBtn", self.ArchiveFrame):Hide()
  self.updateBtn:Hide()
  self.expansionBtn:SetPoint("topright", "lobbyMapArchiveListArchiveFrame", "topright", -37, 71)
  self.clearAllBtn:Hide()
  self.CleanBtn:Hide()
end

function lobbyMapArchiveListView:refreshTopSelectMyFavorites()
  self:GetChild("Checked", self.myMapArchiveList):Hide()
  self:GetChild("Title", self.myMapArchiveList):Hide()
  self:GetChild("UnCheckTitle", self.myMapArchiveList):Show()
  self:GetChild("TagIcon", self.myMapArchiveList):SetTexUV("icon_create_b")
  self:GetChild("Checked", self.myDownLoadMapArchiveList):Hide()
  self:GetChild("Title", self.myDownLoadMapArchiveList):Hide()
  self:GetChild("UnCheckTitle", self.myDownLoadMapArchiveList):Show()
  self:GetChild("TagIcon", self.myDownLoadMapArchiveList):SetTexUV("icon_download_b")
  self:GetChild("Checked", self.myHistoryMapArchiveList):Hide()
  self:GetChild("Title", self.myHistoryMapArchiveList):Hide()
  self:GetChild("UnCheckTitle", self.myHistoryMapArchiveList):Show()
  self:GetChild("TagIcon", self.myHistoryMapArchiveList):SetTexUV("icon_record_b")
  self:GetChild("Checked", self.myFavoritesMapArchiveList):Show()
  self:GetChild("Title", self.myFavoritesMapArchiveList):Show()
  self:GetChild("UnCheckTitle", self.myFavoritesMapArchiveList):Hide()
  self:GetChild("TagIcon", self.myFavoritesMapArchiveList):SetTexUV("icon_like_o")
  self:GetChild("ExpansionText", self.ArchiveFrame):Hide()
  self:GetChild("ExpansionBtn", self.ArchiveFrame):Hide()
  self.updateBtn:Hide()
  self.expansionBtn:SetPoint("topright", "lobbyMapArchiveListArchiveFrame", "topright", -37, 71)
  self.clearAllBtn:Hide()
  self.CleanBtn:Hide()
end

function lobbyMapArchiveListView:checkCleanBtnShow()
  local canShow = true
  if not ns_version.hidden_map_delete or not ns_version.hidden_map_delete.open then
    return false
  end
  if tonumber(ns_version.hidden_map_delete.open) == 2 then
    return true
  end
  canShow = canShow and tonumber(ns_version.hidden_map_delete.open) == 1
  canShow = canShow and check_apiid_ver_conditions(ns_version.hidden_map_delete)
  canShow = canShow and not IsUserOuterChecker(AccountManager:getUin())
  return canShow
end

function lobbyMapArchiveListView:PopularBtnVisible()
  if self.bPopularBtnCanShow then
    self.tapPopularBtn:Show()
  else
    self.tapPopularBtn:Hide()
  end
end

function lobbyMapArchiveListView:ShowRecommendBubble(xPos, yPos, textTip, callback)
  do return end
  local newUI = GetInst("MiniUIManager"):GetUI("LobbyMapArchive_BubbleMain")
  if not newUI then
    GetInst("MiniUIManager"):OpenUI("GuideBubble_Tumeimei_Left", "miniui/miniworld/guideu1", "LobbyMapArchive_BubbleMain")
    newUI = GetInst("MiniUIManager"):GetUI("LobbyMapArchive_BubbleMain")
  end
  newUI:Display(xPos, yPos, callback)
  newUI:SetText(textTip)
end

function lobbyMapArchiveListView:RecommendBubbleAnimCallback()
  GetInst("MiniUIManager"):CloseUI("LobbyMapArchive_BubbleMain")
end

function lobbyMapArchiveListView:AjustScreenScaleX(x)
  local m = x or 0
  local screenScaleX = UIFrameMgr:GetScreenScaleX()
  if 0 < screenScaleX then
    m = m / screenScaleX
  end
  return m
end

function lobbyMapArchiveListView:AjustScreenScaleY(y)
  local m = y or 0
  local screenScaleY = UIFrameMgr:GetScreenScaleY()
  if 0 < screenScaleY then
    m = m / screenScaleY
  end
  return m
end

function lobbyMapArchiveListView:IsNewUser()
  return GetInst("MiniUIGuideMgr"):IsNewOptimizeGuideAndFinished()
end

function lobbyMapArchiveListView:CanShowTapBubble()
  if self:IsNewUser() then
    local showTimes = getkv("showTapBubble") or 0
    if showTimes <= 0 then
      setkv("showTapBubble", 1)
      return true
    end
  end
  return false
end

function lobbyMapArchiveListView:HideNotDownloadIcon(cell)
  self:GetChild("NotDownloadBg", cell):Hide()
  self:GetChild("NotDownloadIcon", cell):Hide()
end

function lobbyMapArchiveListView:UpdatePopularCellInfo(cell, itemData, filterType)
  local itemIndex = itemData.index
  local worldDesc = AccountManager:findWorldDesc(itemData.worldid)
  local serMapInfo
  if not worldDesc then
    serMapInfo = mapservice.mapInfoCache[itemData.worldid]
    if not serMapInfo then
      return
    end
  end
  if not worldDesc and serMapInfo then
    self:GetChild("TutorialTitle", cell):Hide()
    self:GetChild("Tag", cell):Hide()
    self:GetChild("TagName", cell):Hide()
    local nameText = serMapInfo.name
    local multilangname = serMapInfo.multilangname
    if multilangname and multilangname ~= "" then
      local lang_now = get_game_lang()
      nameText = SignManagerGetInstance():parseTextFromLanguageJson(multilangname, lang_now)
      if not nameText or not (0 < #nameText) then
        nameText = worldname
      end
    else
      self:GetChild("MapName", cell):SetText(ReplaceFilterString(nameText))
    end
    local tagStatusEnum = MapStatusEnum.DOWNLOAD
    local hassOpenCode = false
    if serMapInfo.open_code == 1 then
      hassOpenCode = true
    else
      hassOpenCode = false
    end
    local hasMod = false
    if serMapInfo.have_mod then
      hasMod = true
    else
      hasMod = false
    end
    local TempEnum = serMapInfo.temptype
    local isVideoMode = false
    if serMapInfo.worldtype == 9 and GetRecordPkgManager():canRecordVideo() then
      isVideoMode = true
    end
    self:SetNotDownloadThumbnail(cell, itemData)
    self:GetChild("NotDownloadBg", cell):Show()
    self:GetChild("NotDownloadIcon", cell):Show()
    local favorite = GetInst("lobbyDataManager"):IsDownloadFavouriteArchiveMap(serMapInfo)
    if favorite then
      tagStatusEnum = MapStatusEnum.COLLECT
    end
    local hasMaterial = false
    self.define.StatusTextDic[itemData.worldid] = {
      text = "",
      enum = tagStatusEnum,
      opencode = hassOpenCode,
      mod = hasMod,
      material = hasMaterial,
      videoMode = isVideoMode,
      useTemp = TempEnum,
      download = false
    }
  else
    local worldid = itemData.worldid
    local worldtype = worldDesc.worldtype
    local worldname = worldDesc.worldname
    local multilangname = worldDesc.multilangname
    local mapowneruin = worldDesc.owneruin
    local maprealowneruin = worldDesc.realowneruin
    local translate_currentlang = get_game_lang()
    local opencode = worldDesc.OpenCode
    local cloudserverid = worldDesc.cloudServerID
    local fromowid = worldDesc.fromowid
    local worldopen = worldDesc.open
    local openpushtype = worldDesc.openpushtype
    local gamelabel = worldDesc.gameLabel
    local opensvr = worldDesc.OpenSvr
    local mapFileSize = worldDesc.fileSize
    local env_ = get_game_env()
    local recently_openworldid = 0
    if AccountManager:getMyWorldList().getRecentlyOpenedWorldId then
      recently_openworldid = AccountManager:getMyWorldList():getRecentlyOpenedWorldId()
    end
    local isTutorialMap = IsNewbieWorld(worldid)
    local isDownLoadMap = maprealowneruin ~= 0 and maprealowneruin ~= 1 and mapowneruin ~= maprealowneruin
    local isRecordMap = worldtype == 9
    if gamelabel == 0 or worldtype == 9 then
      gamelabel = GetLabel2Owtype(worldtype)
    end
    self:SetNotDownloadThumbnail(cell, itemData)
    local nameText = worldname
    if mapowneruin ~= maprealowneruin and not isEducationalVersion and multilangname and multilangname ~= "" then
      local lang_now = translate_currentlang
      nameText = SignManagerGetInstance():parseTextFromLanguageJson(multilangname, lang_now)
      if not nameText or not (0 < #nameText) then
        nameText = worldname
      end
    end
    self:GetChild("MapName", cell):SetText(ReplaceFilterString(nameText))
    local hassOpenCode = false
    if opencode == 1 then
      hassOpenCode = true
    else
      hassOpenCode = false
    end
    local hasMod = false
    if AccountManager:isExistMod(worldid) then
      hasMod = true
    else
      hasMod = false
    end
    local hasMaterial = false
    local materialType = 0
    local materialUUID = ""
    materialUUID, materialType = AccountManager:GetNotDefaultModMaterialUUID(worldid, materialUUID, materialType)
    if materialUUID == "" then
      hasMaterial = false
    elseif isTutorialMap or mapowneruin ~= AccountManager:getUin() or materialType == 0 then
      hasMaterial = false
    else
      hasMaterial = true
    end
    local tagStatusText = ""
    local tagStatusEnum = MapStatusEnum.UNUPLOAD
    self:GetChild("Tag", cell):Hide()
    self:GetChild("TagName", cell):Hide()
    self:GetChild("TagName", cell):SetText(tagStatusText)
    local cid = worldid
    local slot = itemIndex
    local standby1 = 0
    if self.statusContent then
      self.statusContent[worldid] = {
        worldid = worldid,
        slot = slot,
        cid = cid,
        standby1 = standby1
      }
    end
    if not self.isNeedArea and not self.define.WoldChange then
      self:MapContentReport(filterType, worldid, "view")
    end
    if isDownLoadMap then
      self:GetChild("Tag", cell):Hide()
      self:GetChild("TagName", cell):Hide()
      tagStatusEnum = MapStatusEnum.DOWNLOAD
      self:GetChild("NotDownloadBg", cell):Hide()
      self:GetChild("NotDownloadIcon", cell):Hide()
    else
      self:GetChild("NotDownloadBg", cell):Show()
      self:GetChild("NotDownloadIcon", cell):Show()
    end
    local isVideoMode = false
    if worldDesc.worldtype == 9 and GetRecordPkgManager():canRecordVideo() then
      isVideoMode = true
    end
    local TempEnum = worldDesc.TempType
    local isLocal = worldDesc.openpushtype < 3
    self.define.StatusTextDic[worldid] = {
      text = tagStatusText,
      enum = tagStatusEnum,
      opencode = hassOpenCode,
      mod = hasMod,
      material = hasMaterial,
      videoMode = isVideoMode,
      useTemp = TempEnum,
      download = isLocal
    }
  end
  self:ShowPopularCell(cell)
  self:SetPopularCellText(cell, itemData.playerCount, itemData.collectCount, itemData.downCount)
  standReportEvent(4, "MINI_ARCHIVEMAP_RECOMMENDATION_1", "SmallContentCard", "view", {
    slot = itemIndex,
    cid = itemData.worldid
  })
  local selectedIndex = GetInst("lobbyDataManager"):GetCurSelectedArchiveIndex()
  if selectedIndex == itemIndex then
    self:GetChild("SelectedBkg", cell):Show()
    self:MapContentReport(filterType, itemData.worldid, "click")
  else
    self:GetChild("SelectedBkg", cell):Hide()
  end
end

function lobbyMapArchiveListView:SetNotDownloadThumbnail(cell, itemData)
  local pic = self:GetChild("MapThumbnail", cell)
  if itemData.thumbnail and itemData.thumbnail ~= "" then
    local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(itemData.thumbnail)
    if getFileExt(thumbnail_) == "png" then
      thumbnail_ = thumbnail_ .. "_"
    end
    ns_http.func.downloadPng(itemData.thumbnail, thumbnail_, nil, pic:GetName())
  end
end

function lobbyMapArchiveListView:ShowPopularCell(cell)
  self:GetChild("MapKindIcon", cell):Hide()
  self:GetChild("MapKindName", cell):Hide()
  self:GetChild("TutorialTitle", cell):Hide()
  self:GetChild("MapSize", cell):Hide()
  self:GetChild("PlayerIcon", cell):Show()
  self:GetChild("PlayerNum", cell):Show()
  self:GetChild("LikeIcon", cell):Show()
  self:GetChild("LikeNum", cell):Show()
  self:GetChild("DownloadIcon", cell):Show()
  self:GetChild("DownloadNum", cell):Show()
end

function lobbyMapArchiveListView:SetPopularCellText(cell, playerNum, likeNum, downloadNum)
  self:GetChild("PlayerNum", cell):SetText(self:FixBigNum(playerNum))
  self:GetChild("LikeNum", cell):SetText(self:FixBigNum(likeNum))
  self:GetChild("DownloadNum", cell):SetText(self:FixBigNum(downloadNum))
end

function lobbyMapArchiveListView:FixBigNum(num)
  if 1000000 < num then
    return string.format("%.2f", num / 1000000) .. "M"
  end
  return tostring(num)
end

function lobbyMapArchiveListView:HidePopularCell(cell)
  self:GetChild("PlayerIcon", cell):Hide()
  self:GetChild("PlayerNum", cell):Hide()
  self:GetChild("LikeIcon", cell):Hide()
  self:GetChild("LikeNum", cell):Hide()
  self:GetChild("DownloadIcon", cell):Hide()
  self:GetChild("DownloadNum", cell):Hide()
end

function lobbyMapArchiveListView:filterReportEventToAppsFlyer(sceneID, cardID, oID, event_code)
  if cardID == "MINI_ARCHIVEMAP_DOWNLOADMAP_1" and oID == "SmallContentCard" and event_code == "click" then
    ReportEventToAppsFlyer(sceneID, cardID, oID, event_code)
  end
end

local NewMapDetailView = Class("NewMapDetailView", ClassList.UIBaseView)

function NewMapDetailView:Create(param)
  return ClassList.NewMapDetailView.new(param)
end

function NewMapDetailView:Init(param)
  self.imgUrlHead = "ui://mainv2maparchivelist/image/"
  self.coverIcon = self.root:getChild("CoverIcon")
  self.mapName = self.root:getChild("titleTxt")
  self.mapDesc = self.root:getChild("MapDesc")
  self.youPlayed = self.root:getChild("PlayedTimeValue")
  self.lastTime = self.root:getChild("LastTimeValue")
  self.lastTimeLabel = self.root:getChild("LastTimeTitle")
  self.multiplayerBtn = self.root:getChild("MultiplayerBtn")
  self.continueBtn = self.root:getChild("ContinueBtn")
  self.downloadBtn = self.root:getChild("DownloadBtn")
  self.progressBar = self.root:getChild("DownloadPB")
  self.progressTxt = self.progressBar:getChild("progressTxt")
  self.SettingPanelShow = self.root:getController("SettingPanelShow")
  self.MapStatusCtrl = self.root:getController("MapStatusCtrl")
  self.MapStatusCtrl:setSelectedIndex(0)
  self.mapNameMaxWidth = 290
  self.componentList = {}
end

function NewMapDetailView:StartReport()
end

function NewMapDetailView:Start()
  DebugMapArchiveLog("NewMapDetailView:Start")
  self:StopRefitWinSizeTimer()
  local ScrollTextControl = ClassList.ScrollTextControl.new()
  ScrollTextControl:SetListViewNode(self.widgets.ScrollTextView)
  ScrollTextControl:SetCellNode(self.widgets.ScrollTextCell)
  ScrollTextControl:SetTextNode(self.widgets.ScrollText)
  ScrollTextControl:SetMaxLength(self.mapNameMaxWidth)
  ScrollTextControl:SetScrollSpeed(1)
  ScrollTextControl:SetDefaultPos(1)
  ScrollTextControl:SetName("detail")
  ScrollTextControl:SetScrollEnable(true)
  ScrollTextControl:SetAutoSizeDisplayArea(true)
  self:AddComponent("ScrollTextControl", ScrollTextControl)
end

function NewMapDetailView:AddComponent(name, component)
  self.componentList[name] = component
end

function NewMapDetailView:StopRefitWinSizeTimer()
  if self.FrameResizeTimer then
    GetInst("MiniUIScheduler"):unreg(self.FrameResizeTimer)
  end
end

function NewMapDetailView:RefitWinSize()
  if not tolua.isnull(self.root) then
    local pos = self.root:getPosition()
    self.root:setPosition(0, pos.y)
  end
end

function NewMapDetailView:RelationDisplayArea(displayArea)
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  self.root:addRelation(scence, Right_Right_RelationType)
  local mainRoot = displayArea
  local commentRoot = self.root
  local height = mainRoot:getHeight()
  local width = mainRoot:getWidth()
  local pos = mainRoot:getPosition()
  if mainRoot:getChildIndex(commentRoot) < 0 then
    mainRoot:addChildAt(commentRoot, 0)
    commentRoot:setHeight(height)
    commentRoot:setWidth(width)
    commentRoot:setPosition(0, 0)
    commentRoot:addRelation(mainRoot, Size_RelationType)
  end
end

function NewMapDetailView:updateCellSelect()
end

function NewMapDetailView:RefreshMapDetailInfo(refreshData, viewData)
  DebugMapArchiveLog("RefreshMapDetailInfo start")
  self:RefitWinSize()
  local serverMapInfo = refreshData.serverMapData
  local localMapInfo = AccountManager:findWorldDesc(refreshData.localMapData)
  local worldInfo = localMapInfo
  local mapArchiveStatus = viewData.mapArchiveStatus
  if not worldInfo and serverMapInfo then
    DebugMapArchiveToast("worldInfo is nil")
  elseif worldInfo then
    local isDownLoadMap = GetInst("lobbyDataManager"):IsDownLoadMapArchive(localMapInfo)
    if IsNewbieWorld(worldInfo.worldid) then
      self:ShowSingleBtn()
    else
      self:HideProgressBar()
    end
    DebugMapArchiveLog("RefreshMapDetailInfo mapArchiveStatus.videoMode", mapArchiveStatus.videoMode)
    if mapArchiveStatus.videoMode then
      self:ShowVideoEditBtn()
    else
      if isDownLoadMap then
        if worldInfo.openpushtype == OPENPUSH_DOWNLOADING then
          self:ShowProgressBar()
        elseif worldInfo.openpushtype == OPENPUSH_DOWNLOAD_PAUSED then
          self:ShowDownBtn()
        end
      end
      if worldInfo.open > 0 then
        if worldInfo.openpushtype == OPENPUSH_DOWNLOADING then
          self:ShowProgressBar()
        elseif worldInfo.openpushtype == OPENPUSH_EMPTYWORLD or worldInfo.openpushtype == OPENPUSH_DOWNLOAD_PAUSED then
          self:ShowDownBtn()
        end
      end
    end
    if AccountManager:getUin() == serverMapInfo.author_uin or AccountManager:getUin() == localMapInfo.realowneruin then
      local head_frame_id_ = getkv("head_frame_id")
      if head_frame_id_ and 0 < head_frame_id_ then
        self.headFrame:setIcon(HeadFrameCtrl:getTexPath(head_frame_id_))
      end
    else
      self.headFrame:setIcon(HeadFrameCtrl:getTexPath(serverMapInfo.author_frame_id))
      DebugMapArchiveLog("RefreshMapDetailInfo headFrame:setIcon", serverMapInfo.author_frame_id)
    end
    if self.headFrame then
      self.headFrame:setVisible(true)
    end
    if viewData.mapArchiveStatus and viewData.mapArchiveStatus.tagIsShow and viewData.mapArchiveStatus.tagStatusText and viewData.mapArchiveStatus.tagTextUV then
      self.widgets.TagName:setText(viewData.mapArchiveStatus.tagStatusText)
      self.widgets.TagBg:setURL("ui://common/common0/" .. viewData.mapArchiveStatus.tagTextUV)
      self.widgets.TagName:setVisible(true)
      self.widgets.TagBg:setVisible(true)
    else
      self.widgets.TagName:setVisible(false)
      self.widgets.TagBg:setVisible(false)
    end
    local memoText = localMapInfo.memo
    if localMapInfo and localMapInfo.owneruin ~= localMapInfo.realowneruin and localMapInfo.multilangdesc then
      local lang_now = localMapInfo.translate_currentlang
      memoText = SignManagerGetInstance():parseTextFromLanguageJson(localMapInfo.multilangdesc, lang_now)
      if not memoText or not (0 < #memoText) then
        memoText = localMapInfo.memo
      end
    end
    if memoText == "" then
      memoText = GetS(55456)
    end
    self.mapDesc:setText(memoText)
    if self.componentList.ScrollTextControl then
      self.componentList.ScrollTextControl:SetString(localMapInfo.worldname)
    end
    local worldid = refreshData.localMapData
    self:SetCover(mapArchiveStatus)
    local savedLastTime = getkv(G_V2MapArchiveConstants.LOCAL_KV_KEY.LAST_PLAY_TIME .. tostring(worldid))
    if savedLastTime then
      self.lastTimeLabel:setVisible(true)
      self.lastTime:setVisible(true)
      self.lastTime:setText(os.date("%Y-%m-%d", savedLastTime))
    else
      self.lastTimeLabel:setVisible(false)
      self.lastTime:setVisible(false)
    end
    local totalPlayTime = getkv(G_V2MapArchiveConstants.LOCAL_KV_KEY.TOTAL_PLAY_TIME .. tostring(worldid))
    totalPlayTime = totalPlayTime or 0
    local playTimeStr
    if totalPlayTime < 60 then
      playTimeStr = "1" .. " " .. GetS(55442)
    elseif totalPlayTime < 3600 then
      playTimeStr = tostring(math.floor(totalPlayTime / 60)) .. " " .. GetS(55442)
    else
      playTimeStr = string.format("%.1f", totalPlayTime / 60 / 60) .. " " .. GetS(55443)
    end
    self.youPlayed:setText(playTimeStr)
  end
end

function NewMapDetailView:SetCover(mapArchiveStatus)
  self.coverIcon:setURL(mapArchiveStatus.imgPath)
end

function NewMapDetailView:ReFreshUploadAndDownloadProgress(owid)
  local worldInfo = AccountManager:findWorldDesc(owid)
  if worldInfo ~= nil then
    local isDownLoad = GetInst("lobbyDataManager"):IsDownLoadMapArchive(worldInfo)
    local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
    if worldid ~= worldInfo.worldid then
      return
    end
    if IsNewbieWorld(worldInfo.worldid) then
    elseif isDownLoad then
      if worldInfo.openpushtype >= 4 then
        local process = worldInfo.openpushprocess
        self.progressBar:setValue(1 * process)
        self.progressTxt:setText(tostring(process) .. "%")
      end
    elseif worldInfo.open > 0 and worldInfo.openpushtype >= 4 then
      local process = AccountManager:checkLoadWorld(worldInfo.worldid)
      self.progressBar:setValue(1 * process)
      self.progressTxt:setText(tostring(process) .. "%")
    end
    local process = AccountManager:checkLoadWorld(worldInfo.worldid)
    if GetIsStartDownload() and 100 <= process then
      SetIsStartDownload(false)
      Snapshot:updateSnapshotInfo(worldInfo.worldid)
    end
  else
  end
end

function NewMapDetailView:SetDownloadProgress(process)
  self.progressBar:setValue(1 * process)
  self.progressTxt:setText(tostring(process) .. "%")
end

function NewMapDetailView:ShowProgressBar()
  DebugMapArchiveLog("NewMapDetailView:ShowVideoEditBtn 1")
  self.MapStatusCtrl:setSelectedIndex(1)
end

function NewMapDetailView:ShowDownBtn()
  DebugMapArchiveLog("NewMapDetailView:ShowVideoEditBtn 2")
  self.MapStatusCtrl:setSelectedIndex(2)
end

function NewMapDetailView:HideProgressBar()
  DebugMapArchiveLog("NewMapDetailView:ShowVideoEditBtn 0")
  self.MapStatusCtrl:setSelectedIndex(0)
end

function NewMapDetailView:ShowVideoEditBtn()
  DebugMapArchiveLog("NewMapDetailView:ShowVideoEditBtn 4")
  self.MapStatusCtrl:setSelectedIndex(4)
end

function NewMapDetailView:SetSettingPanelVisible(isShow)
  self.SettingPanelShow:setSelectedIndex(isShow and 0 or 1)
end

function NewMapDetailView:GetSettingPanelIsShow()
  local idx = self.SettingPanelShow:getSelectedIndex()
  return idx == 0
end

function NewMapDetailView:ShowSingleBtn()
  self.MapStatusCtrl:setSelectedIndex(3)
end

function NewMapDetailView:SetControlListNum(num)
  DebugMapArchiveLog("NewMapDetailView:SetControlListNum", num)
  self.widgets.MapControlList:setNumItems(num)
  self.widgets.MapControlList:setHeight(60 * num)
end

function NewMapDetailView:SetControlListVisible(isShow)
  self.widgets.MapControlList:setVisible(isShow)
end

function NewMapDetailView:UpdateMapControlListItem(item, cellData, clickFn)
  if not cellData then
    DebugMapArchiveLog("UpdateCell fail, data is null")
    return
  end
  local icon = item:getChild("icon")
  local name = item:getChild("name")
  name:setText(cellData.titleName)
  if cellData.iconTextUV then
    local fullIconPath = self.imgUrlHead .. cellData.iconTextUV
    icon:setURL(fullIconPath)
  end
end

function NewMapDetailView:setHeadIcon(uin, roleInfo)
  DebugMapArchiveLog("NewMapDetailView:setHeadIcon", uin, roleInfo ~= nil)
  
  local function callBack(ret)
    if ret and ret.ret then
      if ret.ret == 1 then
        return
      elseif ret.ret == 404 then
      end
      local realowneruin = uin
      t_exhibition.setRetToPoolByUin(ret, realowneruin)
      local profile = ret.profile
      if profile then
        local playerInfo = {}
        DebugMapArchiveLog("GetPlayerProfileByUin RoleInfo", profile.RoleInfo)
        if profile.RoleInfo then
          playerInfo.NickName = profile.RoleInfo.NickName or ""
          playerInfo.SkinID = profile.RoleInfo.SkinID or 0
          playerInfo.Model = profile.RoleInfo.Model or 0
          if 0 >= playerInfo.Model then
            playerInfo.Model = 2
          end
        end
        HeadCtrl:SetPlayerHeadByUin(self.headIcon, realowneruin, playerInfo.Model, playerInfo.SkinID)
      end
    end
  end
  
  if roleInfo then
    DebugMapArchiveLog("SetPlayerHeadByUin", self.headIcon, uin, roleInfo.head_id, roleInfo.SkinID, roleInfo.HasAvatar)
    if AccountManager:getUin() == uin then
      HeadCtrl:CurrentIconHead(self.headIcon)
    else
      HeadCtrl:SetPlayerHeadByUin(self.headIcon, uin, roleInfo.head_id, roleInfo.SkinID, roleInfo.HasAvatar)
    end
  else
    t_exhibition:GetPlayerProfileByUin(uin, callBack, nil)
  end
end

function NewMapDetailView:SetTouchMaskEnable(enableTouch)
  self.widgets.touchMask:setTouchable(enableTouch)
end

function NewMapDetailView:getHeadIcon()
  return self.headIcon
end

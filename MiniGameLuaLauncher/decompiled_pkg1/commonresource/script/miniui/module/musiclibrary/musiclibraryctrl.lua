local musicLibraryCtrl = Class("musicLibraryCtrl", ClassList.UIBaseCtrl)

function musicLibraryCtrl:Create(param)
  return ClassList.musicLibraryCtrl.new(param)
end

function musicLibraryCtrl:Init(param)
  self.super:Init(param)
end

function musicLibraryCtrl:Start()
  if CurWorld then
    self.worldid = CurWorld:getOWID()
  end
  self.define.leftInfos = {
    {
      title = GetS(37013),
      type = self.model.LISTTYPE.RECOMMEND
    },
    {
      title = GetS(26049) .. GetS(15397),
      type = self.model.LISTTYPE.NEAR
    }
  }
  local param = {
    parent = self,
    model = self.model
  }
  self.model:InitData(param)
  self.view:InitUI(param)
  if not self.schedulerKey then
    self.lastTime = os.time()
    self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self:DoUpdate()
    end, 0.1, 864000000, nil, false)
  end
  standReportEvent("411", "MINICLUB_SONG", "-", "view", {
    cid = tostring(self.worldid)
  })
end

function musicLibraryCtrl:OnAddMusic(song_id, cmd)
  self:GetMusicDetailInfo(song_id, function(item)
    if not item then
      return
    end
    self:OnSynMusicList(cmd, function()
      GetIWorldConfig():setGameData("musicopen", 0)
      GetClientInfo():appalyGameSetData()
      self:RefreshLeftList()
      self:RefreshMusicList()
      self.view:showData()
    end)
    local currentType = self.model:GetListType()
    self.model:AddRecentPlay(item)
    self:SaveRecentPlay()
  end)
end

function musicLibraryCtrl:OnSynMusicList(data, callback)
  local id_list = self.model:filterRequestMusicId(data.musicList)
  if #id_list == 0 then
    if callback then
      callback()
    end
    return
  end
  self:ReqMusicListDetail(id_list, function()
    if callback then
      callback()
    end
  end)
end

function musicLibraryCtrl:GetMusicDetailInfo(song_id, callback)
  local detail = self.model:GetMusicDetailByID(song_id)
  local isReq = false
  if detail == nil or self:isUrlExpire(detail) then
    isReq = true
  end
  if isReq then
    self:ReqMusicListDetail(song_id, function()
      local detail = self.model:GetMusicDetailByID(song_id)
      if callback then
        callback(detail)
      end
    end)
  elseif callback then
    callback(detail)
  end
end

function musicLibraryCtrl:isUrlExpire(detail)
  if detail.expire_time and detail.expire_time > os.time() then
    return false
  end
  return true
end

function musicLibraryCtrl:SaveRecentPlay()
  local data = self.model:GetMusicList(self.model.LISTTYPE.NEAR)
  if data then
    self:WriteFile(self:GetRecentFilePath(), data)
  end
end

function musicLibraryCtrl:GetRecentFilePath()
  local uin = AccountManager:getUin() or get_default_uin()
  return "data/u" .. uin .. "recentmusic2.plist"
end

function musicLibraryCtrl:WriteFile(filepath, tabledata)
  if filepath and tabledata == nil then
    return
  end
  local jsonStr = JSON:encode(tabledata)
  gFunc_writeTxtFile(filepath, jsonStr)
end

function musicLibraryCtrl:ReadFile(filepath)
  local s_ = gFunc_readTxtFile(filepath)
  if s_ == "" then
    return false, nil
  end
  local ret, data = pcall(JSON.decode, JSON, s_)
  return ret, data
end

function musicLibraryCtrl:Refresh()
  self.model:InitUserData()
  local listType = self.model:GetListType()
  self.view:RefreshLeftList(listType, self.define.leftInfos, self.OnClickLeftItem)
  self.view:RefreshPlayMode()
  self.view:RefreshCanChooseSongBtn()
  self.view:UpdatePresetNumTitle()
  self.view:UpdateBtnTickStatus()
  self:UpdateBtnEmptyStatus()
  self:OnClickLeftItem(listType)
end

function musicLibraryCtrl:Reset()
end

function musicLibraryCtrl:FGUIHandleEvent(eventName)
end

function musicLibraryCtrl:OnClose()
  GetInst("musicLibraryManager"):StopQQMusic()
  self.model:SetPlaying(false)
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  GetInst("MiniUIManager"):CloseUI("QQMusicTriggerAutoGen")
end

function musicLibraryCtrl:DoUpdate()
  local deltaTime = os.time() - self.lastTime
  self:OnUpdate(deltaTime)
  self.lastTime = os.time()
end

function musicLibraryCtrl:OnUpdate(deltaTime)
  if self.view and self.view.OnUpdate then
    self.view:OnUpdate(deltaTime)
  end
end

function musicLibraryCtrl:OnClickLeftItem(listType)
  self.model:SetListType(listType)
  if self.model.LISTTYPE.RECOMMEND == listType then
    self:RequestRecommendList()
  elseif self.model.LISTTYPE.NEAR == listType then
    self:RefreshMusicList()
  end
end

function musicLibraryCtrl:RefreshMusicList()
  local listType = self.model:GetListType()
  local musicList = self.model:GetMusicList(listType)
  if listType == self.model.LISTTYPE.SEARCH then
    musicList = musicList.list
  end
  self.view:RefreshMusicList(musicList, listType)
  self.view:UpdatePresetNumTitle()
end

function musicLibraryCtrl:RefreshLeftList()
  local listType = self.model:GetListType()
  self.view:SelectLeftItem(listType)
end

function musicLibraryCtrl:GetMusicDataByIndex(idx)
  local data
  local listType = self.model:GetListType()
  local musicList = self.model:GetMusicList(listType)
  if listType == self.model.LISTTYPE.SEARCH then
    musicList = musicList.list
  end
  if musicList and musicList[idx] then
    data = self.model:GetMusicDetailByID(musicList[idx].song_id)
  end
  return data
end

function musicLibraryCtrl:GetMusicByID(id)
  local data = self.model:GetMusicDetailByID(id)
  return data
end

function musicLibraryCtrl:RequestRecommendList()
  if GetInst("QQMusicPlayerManager") then
    local recommend_list = GetInst("QQMusicPlayerManager"):GetRecommendList()
    local request_list = self.model:filterRequestMusicId(recommend_list)
    if request_list and 0 < #request_list then
      self:ReqMusicListDetail(recommend_list, function()
        self:RefreshMusicList()
      end)
    elseif recommend_list and 0 < #recommend_list then
      self:RefreshMusicList()
    end
  end
end

function musicLibraryCtrl:ReqMusicListDetail(id_or_list, callback)
  if GetInst("QQMusicPlayerManager") and id_or_list then
    local typename = type(id_or_list)
    if typename == "table" then
      GetInst("QQMusicPlayerManager"):GetMusicDetail(id_or_list, function(ret)
        self:RespMusicListDetail(ret)
        if callback then
          callback()
        end
      end, {plugin_from = 2})
    else
      GetInst("QQMusicPlayerManager"):GetMusicDetailById(id_or_list, function(song_id, detail)
        self.model:AddDetailMusic(detail)
        if callback then
          callback()
        end
      end, {plugin_from = 2})
    end
  end
end

function musicLibraryCtrl:SearchMusic(text)
  if text == nil or text == "" then
    if self.model.LISTTYPE.SEARCH ~= self.model:GetListType() then
      self.oldListType = self.model:GetListType()
    end
    self.model:SetListType(self.model.LISTTYPE.SEARCH)
    self:RefreshMusicList()
    self:RefreshLeftList()
    return
  end
  local strlen, bdef = getStringLength(text, 30)
  if bdef then
    text = string.sub(text, 1, strlen)
  end
  local oldText = self.model:GetSearchText()
  if oldText == text then
    if self.model:GetListType() == self.model.LISTTYPE.SEARCH then
      self:RefreshMusicList()
      self:RefreshLeftList()
      return
    end
    if self.model.LISTTYPE.SEARCH ~= self.model:GetListType() then
      self.oldListType = self.model:GetListType()
    end
    self.model:SetListType(self.model.LISTTYPE.SEARCH)
    self:RefreshMusicList()
    self:RefreshLeftList()
    return
  end
  if self.model.LISTTYPE.SEARCH ~= self.model:GetListType() then
    self.oldListType = self.model:GetListType()
  end
  self.model:SetListType(self.model.LISTTYPE.SEARCH)
  self.model:SetSearchText(text)
  self.model:ClearSearchList()
  ShowLoadLoopFrame(true, "musicLibraryCtrl:SearchMusic")
  self:GetSearchList(text)
end

function musicLibraryCtrl:GetSearchList(str)
  if GetInst("QQMusicPlayerManager") then
    local data = self.model:GetMusicList(self.model.LISTTYPE.SEARCH)
    if data and (data.count < data.total_count or 0 == data.total_count) then
      local page = math.floor(data.count / 20) + 1
      GetInst("QQMusicPlayerManager"):GetMusicSearch(str, page, 20, function(ret, user_data)
        self:respSearchList(ret, user_data)
      end, {plugin_from = 2})
      self.model:SetIsSearching(true)
    end
  end
end

function musicLibraryCtrl:respSearchList(ret, user_data)
  ShowLoadLoopFrame(false)
  self.model:SetIsSearching(false)
  if ret == nil or user_data == nil then
    ShowGameTipsWithoutFilter(GetS(37), 3)
    return
  end
  if ret.code ~= 0 then
    ShowGameTipsWithoutFilter(ret.msg or GetS(21678), 3)
    return
  end
  local isNoData = false
  if ret.data and ret.data.list and #ret.data.list == 0 then
    ShowGameTipsWithoutFilter(GetS(21858), 3)
    isNoData = true
  end
  local searchlist = self.model:GetMusicList(self.model.LISTTYPE.SEARCH)
  if not isNoData and searchlist.count > (user_data.page - 1) * user_data.page_size then
    return
  end
  if not isNoData then
    self.model:SetMusicList(self.model.LISTTYPE.SEARCH, ret.data)
    self.model:AddDetailMusicList(ret.data.list)
  end
  if self.model:GetListType() == self.model.LISTTYPE.SEARCH then
    self:RefreshMusicList()
    self:RefreshLeftList()
  end
end

function musicLibraryCtrl:RespMusicListDetail(ret)
  local isSuccuess = true
  if ret == nil then
    ShowGameTipsWithoutFilter(GetS(37), 3)
    isSuccuess = false
  end
  if ret.code ~= 0 then
    ShowGameTipsWithoutFilter(ret.msg or GetS(21678), 3)
    isSuccuess = false
  end
  if not isSuccuess then
    return
  end
  if ret.data and ret.data.list then
    self.model:AddDetailMusicList(ret.data.list)
  end
end

function musicLibraryCtrl:OnSearchClose()
  if self.view.widget.buttonSearchClose then
    self.view.widget.buttonSearchClose:setVisible(false)
  end
  self.model:SetListType(self.oldListType)
  self:RefreshMusicList()
  self:RefreshLeftList()
end

function musicLibraryCtrl:SetSelectMusic(data)
  self.model:SetSelectMusic(data)
end

function musicLibraryCtrl:GetSelectMusic()
  return self.model:GetSelectMusic()
end

function musicLibraryCtrl:OnClickMusicSure()
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam and incomingParam.callbackSelectMusic then
    local param = {}
    if self:GetSelectMusic() then
      local data = self:GetSelectMusic()
      param.musicId = data.song_id
      param.musicName = data.song_name
      param.authName = data.singer_name
      incomingParam.callbackSelectMusic(param)
    else
      ShowGameTips(GetS(13079))
    end
  end
  self:OnClose()
end

function musicLibraryCtrl:loadAlbumPic(info)
  if info and info.song_id then
    local filePath = self:GetMusicPhotoFileName(info.song_id)
    if not gFunc_isFileExist(filePath) then
      self:DownloadAlbumPic(info, filePath)
    else
      self:refreshAlbumPic(filePath)
    end
  end
end

function musicLibraryCtrl:refreshAlbumPic(filePath)
  self.view:RefreshRecord(filePath)
end

function musicLibraryCtrl:GetMusicPhotoFileName(song_id)
  return g_photo_root .. "qqmusic_" .. tostring(song_id) .. ".jpg_"
end

function musicLibraryCtrl:SetPlayingMusic(data, index)
  self.model:SetPlayingMusic(data, index)
  self.model:SetPlaying(false)
  GetInst("musicLibraryManager"):PlayQQMusic(data.song_id, 1, false, function(isLoading, isPlaying)
    self.view:SetLoading(isLoading)
    if isPlaying then
      self.model:SetPlaying(true)
      self:RefreshMusicList()
    end
  end)
end

function musicLibraryCtrl:GetPlayingMusic()
  return self.model:GetPlayingMusic()
end

function musicLibraryCtrl:OnButtonStateChange(buttonState)
  if buttonState == self.model.PLAYSTATE.PLAY then
    GetInst("musicLibraryManager"):ResumeQQMusic()
    self.model:SetPlaying(true)
  elseif buttonState == self.model.PLAYSTATE.PAUSE then
    GetInst("musicLibraryManager"):PauseQQMusic()
    self.model:SetPlaying(false)
  end
end

function musicLibraryCtrl:DownloadAlbumPic(info, filePath)
  local function downloadFinish(userdata, retVal)
    if retVal == 0 and userdata.filePath then
      if userdata and gFunc_isStdioFileExist(userdata.filePath) then
        gFunc_renameStdioPath(userdata.filePath, filePath)
      end
      self:refreshAlbumPic(filePath)
    else
      self.view:RefreshRecord()
    end
  end
  
  local filepathTemp = filePath .. ".tmp"
  if gFunc_isStdioFileExist(filepathTemp) then
    gFunc_deleteStdioFile(filepathTemp)
  end
  if info.album_pic then
    ns_http.func.downloadFile(info.album_pic, filepathTemp, nil, downloadFinish, {filePath = filepathTemp})
  else
    Log("[XyangError]--musicLibraryCtrl:DownloadAlbumPic:info.album_pic is nil!")
  end
end

function musicLibraryCtrl:Btn_saveClick()
  standReportEvent("411", "MINICLUB_SONG", "SaveButton", "click", {
    cid = tostring(self.worldid)
  })
  GetInst("musicLibraryManager"):SetPlayMode(self.model:GetPlayMode())
  GetInst("musicLibraryManager"):SetCanChooseSong(self.model:GetCanChooseSong())
  GetInst("musicLibraryManager"):SetPresetSongList(self.model:GetPresetSongList())
  GetInst("MiniUIManager"):CloseUI("musicLibraryAutoGen")
  local node = GetInst("MiniUIManager"):GetUI("MiniClubAreaSetAutoGen")
  if node.ctrl and node.ctrl.view then
    node.ctrl.view:UpdatePresetSongNum({
      presetSongList = self.model:GetPresetSongList()
    })
  end
end

function musicLibraryCtrl:Btn_returnClick()
  if self.model:GetListType() == self.model.LISTTYPE.SEARCH then
    self:OnSearchClose()
  else
    self:OnClose()
    self:Btn_saveClick()
  end
end

function musicLibraryCtrl:Btn_tickClick(obj, context)
  local bSelected = obj:isSelected()
  if not bSelected then
    self.model:SetCanChooseSong(bSelected)
    standReportEvent("411", "MINICLUB_SONG", "CloseButton", "click", {
      cid = tostring(self.worldid)
    })
  else
    standReportEvent("411", "MINICLUB_SONG", "OpenButton", "click", {
      cid = tostring(self.worldid)
    })
    obj:setSelected(false)
    MessageBox(5, GetS(111556), function(btn)
      if btn == "left" then
        obj:setSelected(true)
      else
        obj:setSelected(false)
      end
      local bSelected = obj:isSelected()
      self.model:SetCanChooseSong(bSelected)
    end)
  end
end

function musicLibraryCtrl:Btn_presetList(obj, context)
  if self.view.widget.presetListLayer:isVisible() then
    self.view:HidePresetListLayer()
  else
    self.view:ShowPresetListLayer()
  end
  self:UpdateBtnEmptyStatus()
end

function musicLibraryCtrl:UpdateBtnEmptyStatus()
  if self.view.widget.presetListLayer:isVisible() then
    self.view.widgets.btn_empty:setVisible(true)
  else
    self.view.widgets.btn_empty:setVisible(false)
  end
end

function musicLibraryCtrl:Btn_emptyClick(obj, context)
  if self.view.widget.presetListLayer:isVisible() then
    self.view:HidePresetListLayer()
    self:UpdateBtnEmptyStatus()
  end
end

return musicLibraryCtrl

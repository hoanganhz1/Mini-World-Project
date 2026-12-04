local musicLibraryView = Class("musicLibraryView", ClassList.UIBaseView)

function musicLibraryView:Create(param)
  return ClassList.musicLibraryView.new(param)
end

function musicLibraryView:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_HIGH)
    self.root:SetFrameLevel(6999)
  end
end

function musicLibraryView:OnUpdate(deltaTime)
  self:DealProgress(deltaTime)
end

function musicLibraryView:InitUI(param)
  self.data = {}
  self.data.musicAllTime = 0
  self.data.musicPlayTime = 0
  self.data.interval = 0
  self.parent = param.parent
  self.model = param.model
  self.widget = {}
  self.list = {}
  self.sureData = {}
  self.widget.player = self.root
  self.widget.mask = self.root:getChild("m_mask")
  self.BUTTONSTATE = {STOP = 0, PLAY = 1}
  self.SEARCHSTATE = {NORMAL = 0, SEARCH = 1}
  self.data.playModeText = {
    [0] = GetS(37019),
    [1] = GetS(37020)
  }
  self.data.loadingSpeed = 10
  self.widget.leftList = self.widget.player:getChild("tleftList")
  self.widget.musicList = self.widget.player:getChild("tmusicList")
  if self.widget.musicList then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.musicList, UIEventType_ClickItem, function(obj, context)
      self:OnClickMusicItem(context)
    end)
    GetInst("MiniUIComponents"):setCallback(self.widget.musicList, "GList.itemRenderer", function(comp, idx, obj)
      self:RenderItemNode(idx, obj)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.musicList, UIEventType_Scroll, function(obj, context)
      self:OnListScroll(context)
    end)
    self.widget.musicList:setVirtual()
  end
  if self.widget.mask then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.mask, UIEventType_Click, function(obj, context)
      self.parent:OnClose()
    end)
  end
  self.widget.bouttonSure = self.widget.player:getChild("btn_save")
  if self.widget.bouttonSure then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.bouttonSure, UIEventType_Click, function(obj, context)
      self:OnClickMusicSure()
    end)
  end
  self.widget.bouttonSure:getChild("title"):setText(GetS(3934))
  self.widget.buttonOrder = self.root:getChild("buttonOrder")
  if self.widget.buttonOrder then
    self.buttonOrderController = self.widget.buttonOrder:getController("ButtonOrder")
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.buttonOrder, UIEventType_Click, function(obj, context)
      self:OnDropdownChanged(obj, context)
    end)
  end
  self.widget.musicIcon = self.widget.player:getChild("musicIcon")
  if self.widget.musicIcon then
    self.widget.musicIcon:setIcon("ui://QQMusicPlayer/icon_music_defaultmap")
    self.oldIcon = self.widget.musicIcon:getIcon()
    self.widget.musicIcon:setMaskTexture("miniui/miniworld/QQMusicPlayer_HeadMask.png")
  end
  self.widget.search = self.widget.player:getChild("search")
  self.widget.buttonSearch = self.widget.search:getChild("buttonSearch")
  self.widget.searchEdit = self.widget.search:getChild("edit")
  if self.widget.buttonSearch then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.buttonSearch, UIEventType_Click, function(obj, context)
      self:OnSearchMusic()
    end)
  end
  self.widget.buttonSearchClose = self.widget.search:getChild("buttonSearchClose")
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.buttonSearchClose, UIEventType_Click, function(obj, context)
    self:OnSearchClose()
  end)
  self.widget.searchEdit:setMaxLength(10)
  self.controllerSearch = self.widget.player:getController("SearchStatus")
  self.widget.searchText = self.widget.player:getChild("searchText")
  self.widget.notipText = self.widget.player:getChild("notipText")
  self.widget.notipImage = self.widget.player:getChild("notipImage")
  self.widget.loadingbkg = self.widget.player:getChild("loadingbkg")
  self.widget.loading = self.widget.player:getChild("loading")
  self.widget.title_song = self.widget.player:getChild("title_musicname_play"):getChild("title_song")
  self.widget.title_song:setText("")
  self.widget.title_singer = self.widget.player:getChild("title_musicname_play"):getChild("title_singer")
  self.widget.title_singer:setText("")
  self.widget.presetListLayer = self.root:getChild("presetList_layer")
  self.widget.player:getChild("musicTime"):setText("")
end

function musicLibraryView:DealProgress(deltaTime)
  if self.model:IsPlaying() then
    self.data.musicPlayTime = self.data.musicPlayTime + deltaTime
    if self.data.musicPlayTime > self.data.musicAllTime then
      self.data.musicPlayTime = self.data.musicAllTime
      if self.model:GetPlayState() == self.model.PLAYSTATE.PLAY then
        self.model:SetPlayState(self.model.PLAYSTATE.STOP)
        self.model.playingData = nil
        self.widget.player:getChild("title_musicname_play"):getChild("title_song"):setText("")
        self.widget.player:getChild("title_musicname_play"):getChild("title_singer"):setText("")
        self:RefreshRecord()
        self.widget.player:getChild("loading"):setVisible(false)
        self.widget.player:getChild("musicTime"):setVisible(false)
        self.parent:RefreshMusicList()
      end
    end
    self.data.interval = self.data.interval + 0.1
    if self.data.interval >= 1 then
      self:RefreshTime()
      self.data.interval = 0
    end
  end
  if self.widget.loading and self.widget.loading:isVisible() then
    local angle = self.widget.loading:getRotation()
    angle = angle + self.data.loadingSpeed
    if 360 < angle then
      angle = angle - 360
    end
    self.widget.loading:setRotation(angle)
  end
end

function musicLibraryView:RefreshTime()
  if self.widget.player:getChild("musicTime") then
    self.widget.player:getChild("musicTime"):setText(self:FormatTime(self.data.musicPlayTime) .. "/" .. self:FormatTime(self.data.musicAllTime))
  end
end

function musicLibraryView:RefreshLeftList(listType, leftInfos, clickLeftItemCallBack)
  if self.widget.leftList and listType and leftInfos then
    self.widget.leftList:removeChildren()
    self.leftItems = {}
    for index, val in ipairs(leftInfos) do
      local item = self.widget.leftList:addItemFromPool()
      if item then
        local curType = val.type
        self.leftItems[curType] = item
        local title = item:getChild("title")
        if title then
          title:setText(val.title)
        end
        GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
          if self.parent and self.parent.OnClickLeftItem then
            self.parent:OnClickLeftItem(curType)
          end
          self:SelectLeftItem(curType)
        end)
      end
    end
    self:SelectLeftItem(listType)
  end
end

function musicLibraryView:SelectLeftItem(listType)
  for index, value in pairs(self.leftItems) do
    local curType = index
    local item = value
    local selected = item:getChild("selected")
    local title = item:getChild("title")
    if selected and title then
      if curType == listType then
        selected:setVisible(true)
      else
        selected:setVisible(false)
      end
    end
  end
end

function musicLibraryView:RefreshMusicList(dataList, listType)
  local count = #dataList
  self.musicCount = 0 < count and count + 1 or count
  self.widget.musicList:setNumItems(self.musicCount)
  if #dataList == 0 then
    self.widget.notipText:setVisible(true)
    self.widget.notipImage:setVisible(true)
  else
    self.widget.notipText:setVisible(false)
    self.widget.notipImage:setVisible(false)
  end
  if self.model.LISTTYPE.SEARCH == listType then
    self.controllerSearch:setSelectedIndex(self.SEARCHSTATE.SEARCH)
  else
    self.controllerSearch:setSelectedIndex(self.SEARCHSTATE.NORMAL)
  end
  local playingData = self.parent:GetPlayingMusic()
  if self.widget.bouttonPlay then
    self.widget.bouttonPlay:setTouchable(playingData ~= nil)
  end
end

function musicLibraryView:RenderItemNode(idx, obj)
  idx = idx or arg1
  idx = idx + 1
  obj = tolua.cast(obj, "miniui.GButton")
  local itemNode = obj or tolua.cast(arg2, "miniui.GButton")
  local showMark = self.musicCount == idx
  if self.parent then
    local data = self.parent:GetMusicDataByIndex(idx)
    self:RefreshMusicListItem(itemNode, idx, data, showMark)
  end
  local isSelect = itemNode:getChild("select")
  if isSelect and showMark then
    isSelect:setVisible(false)
  end
end

function musicLibraryView:OnListScroll(context)
  local scroll = self.widget.musicList:getScrollPane()
  if scroll and scroll.isBottomMost then
    local b = scroll:isBottomMost()
    if b then
      local listType = self.model:GetListType()
      local bSearching = self.model:GetIsSearching()
      if self.model.LISTTYPE.SEARCH == listType and not bSearching then
        local data = self.model:GetMusicList(listType)
        if data.count < data.total_count and self.parent then
          local str = self.model:GetSearchText()
          self.parent:GetSearchList(str)
        end
      end
    end
  end
end

function musicLibraryView:RefreshMusicListItem(item, index, data, showMark)
  if item then
    local bkg = item:getChild("bkg")
    local rank = item:getChild("rank")
    local musicName = item:getChild("musicName"):getChild("title_song")
    local authorName = item:getChild("musicName"):getChild("title_singer")
    local playIcon = item:getChild("playIcon")
    local buttonSelect = item:getChild("buttonSelect")
    local buttonSelect2 = item:getChild("buttonSelect2")
    local mark = item:getChild("qqmark")
    local isSelect = item:getChild("select")
    local icon_play = item:getChild("icon_play")
    local icon_pause = item:getChild("icon_pause")
    if bkg then
      if index % 2 == 0 then
        bkg:setVisible(false)
      else
        bkg:setVisible(true)
      end
      if showMark then
        bkg:setVisible(false)
      end
    end
    if rank then
      rank:setVisible(not showMark)
      rank:setText(index)
    end
    if mark then
      mark:setVisible(showMark)
    end
    if item:getChild("musicName") then
      item:getChild("musicName"):setVisible(not showMark)
    end
    if musicName then
      musicName:setVisible(not showMark)
    end
    if authorName then
      authorName:setVisible(not showMark)
    end
    if buttonSelect then
      buttonSelect:setVisible(not showMark)
    end
    if buttonSelect2 then
      buttonSelect2:setVisible(not showMark)
    end
    if data then
      item:setCustomData(data.song_id)
      local alhpa = data.playable == 1 and 1 or 0.5
      if data.playable ~= 1 then
        item:setCustomData(0)
      end
      rank:setAlpha(alhpa)
      musicName:setAlpha(alhpa)
      authorName:setAlpha(alhpa)
      if buttonSelect then
        buttonSelect:setAlpha(alhpa)
        buttonSelect:setTouchable(data.playable == 1)
        buttonSelect2:setAlpha(alhpa)
        buttonSelect2:setTouchable(data.playable == 1)
        icon_play:setAlpha(alhpa)
      end
      item:setVisible(data ~= nil or showMark)
      if musicName and data.song_name and data.singer_name then
        local showName = tostring(data.song_name) .. " - " .. tostring(data.singer_name)
        local strLength, bDefault = getStringLength(showName, 48)
        if bDefault then
          showName = string.sub(showName, 1, strLength) .. "..."
        end
        musicName:setText(showName)
      end
      if authorName then
        local musicTime = self:FormatTime(data.song_play_time)
        authorName:setText(tostring(musicTime))
      end
      if buttonSelect then
        if buttonSelect.buttonkey then
          GetInst("MiniUIEventDispatcher"):removeEventListener(buttonSelect, buttonSelect.buttonkey)
          buttonSelect.buttonkey = nil
        end
        buttonSelect.buttonkey = GetInst("MiniUIEventDispatcher"):addEventListener(buttonSelect, UIEventType_Click, function(obj, context)
          local curPlayingData = self.model:GetPlayingMusic()
          if curPlayingData and curPlayingData.song_id == data.song_id then
            local state = self.model:GetPlayState()
            local changeState
            if state == self.model.PLAYSTATE.PLAY then
              changeState = self.model.PLAYSTATE.PAUSE
            else
              changeState = self.model.PLAYSTATE.PLAY
            end
            self.model:SetPlayState(changeState)
            self.parent:OnButtonStateChange(changeState)
          else
            self.data.musicPlayTime = 0
            self.model:SetPlayState(self.model.PLAYSTATE.PLAY)
            self.parent:RefreshMusicList()
            self:OnPlayIcon(obj, index)
            self:showData()
            self.parent:OnAddMusic(data.song_id, data)
            if self.widget.bouttonPlay then
              self.widget.bouttonPlay:getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.PLAY)
            end
          end
        end)
      end
      if buttonSelect2 then
        if buttonSelect2.buttonkey then
          GetInst("MiniUIEventDispatcher"):removeEventListener(buttonSelect2, buttonSelect2.buttonkey)
          buttonSelect2.buttonkey = nil
        end
        buttonSelect2.buttonkey = GetInst("MiniUIEventDispatcher"):addEventListener(buttonSelect2, UIEventType_Click, function(obj, context)
          if not self.model:isPresetSong(data.song_id) then
            if self.model:AddPresetSong(data) then
              buttonSelect2:setTitle(GetS(111550))
              buttonSelect2:setAlpha(0.3)
            else
              ShowGameTips(GetS(111552))
              buttonSelect2:setTitle(GetS(111551))
              buttonSelect2:setAlpha(1)
            end
          else
            self.model:RemovePresetSong(data)
            buttonSelect2:setTitle(GetS(111551))
            buttonSelect2:setAlpha(1)
          end
        end)
        if not self.model:isPresetSong(data.song_id) then
          buttonSelect2:setTitle(GetS(111551))
          if data.playable == 1 then
            buttonSelect2:setAlpha(1)
          end
        else
          buttonSelect2:setTitle(GetS(111550))
          buttonSelect2:setAlpha(0.3)
        end
      end
      if index >= self.musicCount then
        return
      end
      local selectData = self.parent:GetSelectMusic()
      if selectData then
        if data.song_id == selectData.song_id then
          if isSelect then
            isSelect:setVisible(true)
          end
        elseif isSelect then
          isSelect:setVisible(false)
        end
        self.list[data.song_id] = item
      elseif isSelect then
        isSelect:setVisible(false)
      end
      local playingData = self.parent:GetPlayingMusic()
      if playingData then
        if data.song_id == playingData.song_id and index < self.musicCount then
          local state = self.model:GetPlayState()
          if state == self.model.PLAYSTATE.PLAY then
            playIcon:setPlaying(true)
            icon_play:setVisible(false)
            icon_pause:setVisible(true)
            playIcon:setVisible(true)
            rank:setVisible(false)
          else
            playIcon:setPlaying(false)
            icon_play:setVisible(true)
            icon_pause:setVisible(false)
            playIcon:setVisible(false)
            rank:setVisible(true)
          end
          if self.loadingState then
            playIcon:setPlaying(false)
          end
        else
          playIcon:setVisible(false)
          rank:setVisible(true)
          icon_play:setVisible(true)
          icon_pause:setVisible(false)
        end
      else
        playIcon:setVisible(false)
        icon_play:setVisible(true)
        icon_pause:setVisible(false)
      end
    end
    if showMark then
      if isSelect then
        isSelect:setVisible(false)
      end
      icon_play:setVisible(false)
      icon_pause:setVisible(false)
      playIcon:setVisible(false)
    end
  end
end

function musicLibraryView:OnClickMusicItem(context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  local song_id = item:getCustomData()
  if 0 == index then
    return
  end
  local data = self.parent:GetMusicByID(song_id)
  if nil == song_id then
    return
  end
  self.parent:SetSelectMusic(data)
  self.selectItem = item
  self.parent:RefreshMusicList()
end

function musicLibraryView:FormatTime(time)
  time = math.floor(time)
  local hour = math.floor(time / 3600)
  time = time % 3600
  local minute = math.floor(time / 60)
  time = time % 60
  local second = time
  local minuteStr = tostring(minute)
  if minute < 10 then
    minuteStr = "0" .. tostring(minute)
  end
  local secondStr = tostring(second)
  if second < 10 then
    secondStr = "0" .. tostring(second)
  end
  return minuteStr .. ":" .. secondStr
end

function musicLibraryView:OnSearchMusic()
  if self.widget.searchEdit then
    local text = self.widget.searchEdit:getText()
    if self.parent then
      self.widget.musicList:setNumItems(0)
      self.parent:SearchMusic(text)
      self.widget.searchText:setText("")
    end
    if self.widget.buttonSearchClose then
      self.widget.buttonSearchClose:setVisible(true)
    end
  end
end

function musicLibraryView:OnSearchClose()
  self.parent:OnSearchClose()
end

function musicLibraryView:OnPlayIcon(obj, index)
  local data = self.parent:GetMusicDataByIndex(index)
  self.parent:SetPlayingMusic(data, index)
end

function musicLibraryView:showData()
  self.widget.player:getChild("musicTime"):setVisible(true)
  local data = self.parent:GetPlayingMusic()
  local showName = tostring(data.song_name) .. " - " .. tostring(data.singer_name)
  self.widget.title_song:setText(showName)
  self.widget.title_singer:setText("")
  if self.loadingState then
    self.widget.title_song:setText(GetS(25781))
    self.widget.title_singer:setText("")
  end
  self.data.musicAllTime = data.song_play_time
  self:RefreshTime()
  local picData = self.parent:GetMusicByID(data.song_id)
  if picData then
    self.parent:loadAlbumPic(picData)
  end
end

function musicLibraryView:RefreshButtonState(state)
  self.model:SetPlayState(state)
  self.parent:OnButtonStateChange(state)
  self.parent:RefreshMusicList()
end

function musicLibraryView:bouttonState()
  if self.widget.bouttonPlay and self.widget.bouttonPlay:getController("ButtonPlay"):getSelectedIndex() == self.BUTTONSTATE.STOP then
    self:RefreshButtonState(self.model.PLAYSTATE.PLAY)
  else
    self:RefreshButtonState(self.model.PLAYSTATE.STOP)
  end
end

function musicLibraryView:NextMusic()
end

function musicLibraryView:RefreshRecord(filePath)
  if self.widget.musicIcon then
    if filePath then
      self.widget.musicIcon:setIcon(filePath)
    elseif self.oldIcon then
      self.widget.musicIcon:setIcon(self.oldIcon)
    end
  end
end

function musicLibraryView:OnClickMusicSure()
  self.parent:OnClickMusicSure()
end

function musicLibraryView:SetLoading(state)
  self.loadingState = state
  self.widget.loadingbkg:setVisible(state)
  self.widget.loading:setVisible(state)
  self:showData()
end

function musicLibraryView:OnDropdownChanged(obj, context)
  local oldMode = self.parent.model:GetPlayMode()
  local mode = self.parent.model.PLAYMODE.LISTLOOP
  if self.parent.model.PLAYMODE.SEQUENTIAL == oldMode then
    mode = self.parent.model.PLAYMODE.LISTLOOP
    standReportEvent("411", "MINICLUB_SONG", "SequencePlay", "click", {
      cid = tostring(self.parent.worldid)
    })
  elseif self.parent.model.PLAYMODE.LISTLOOP == oldMode then
    mode = self.parent.model.PLAYMODE.SEQUENTIAL
    self.parent.model:SetCanChooseSong(false)
    self.root:getChild("btn_tick"):setSelected(false)
    standReportEvent("411", "MINICLUB_SONG", "RecurrentPlay", "click", {
      cid = tostring(self.parent.worldid)
    })
  end
  self.parent.model:SetPlayMode(mode)
  self:RefreshPlayMode()
  self:UpdateBtnTickStatus()
end

function musicLibraryView:UpdateBtnTickStatus()
  local playMode = self.parent.model:GetPlayMode()
  if playMode == self.parent.model.PLAYMODE.SEQUENTIAL then
    self.root:getChild("btn_tick"):setVisible(false)
    self.root:getChild("textAllow"):setVisible(false)
  elseif playMode == self.parent.model.PLAYMODE.LISTLOOP then
    self.root:getChild("btn_tick"):setVisible(true)
    self.root:getChild("textAllow"):setVisible(true)
  end
end

function musicLibraryView:RefreshPlayMode()
  if self.parent.model and self.buttonOrderController then
    local playMode = self.parent.model:GetPlayMode()
    self.buttonOrderController:setSelectedIndex(playMode)
    if self.widget.buttonOrder and self.data.playModeText[playMode] then
      self.widget.buttonOrder:setTitle(self.data.playModeText[playMode])
    end
  end
end

function musicLibraryView:RefreshCanChooseSongBtn()
  if self.parent.model and self.widgets.btn_tick then
    local bGetCanChooseSong = self.parent.model:GetCanChooseSong()
    self.widgets.btn_tick:setSelected(bGetCanChooseSong)
  end
end

function musicLibraryView:ShowPresetListLayer()
  self:UpdatePresetList()
  self.widget.presetListLayer:setVisible(true)
end

function musicLibraryView:HidePresetListLayer()
  self.widget.presetListLayer:setVisible(false)
end

function musicLibraryView:RenderPresetListItemNode(idx, obj)
  idx = idx or arg1
  idx = idx + 1
  obj = tolua.cast(obj, "miniui.GButton")
  local item = obj or tolua.cast(arg2, "miniui.GButton")
  local presetListData = self.model:GetPresetSongList()
  local data = presetListData[idx]
  if item and data then
    local rank = item:getChild("rank")
    rank:setText(string.format("%02d", idx))
    local showName = tostring(data.song_name) .. " - " .. tostring(data.singer_name)
    local song = item:getChild("title_song")
    song:setText(showName)
    local btn_top = item:getChild("btn_top")
    local btn_delete = item:getChild("btn_delete")
    if btn_top then
      btn_top:setVisible(idx ~= 1)
      if btn_top.buttonkey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(btn_top, btn_top.buttonkey)
        btn_top.buttonkey = nil
      end
      btn_top.buttonkey = GetInst("MiniUIEventDispatcher"):addEventListener(btn_top, UIEventType_Click, function(obj, context)
        self.model:TopPresetSong(data)
        self:UpdatePresetList()
      end)
    end
    if btn_delete then
      if btn_delete.buttonkey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(btn_delete, btn_delete.buttonkey)
        btn_delete.buttonkey = nil
      end
      btn_delete.buttonkey = GetInst("MiniUIEventDispatcher"):addEventListener(btn_delete, UIEventType_Click, function(obj, context)
        MessageBox(5, GetS(111554, data.song_name), function(btn)
          if btn == "left" then
            self.model:RemovePresetSong(data)
            self:UpdatePresetList()
            self.parent:RefreshMusicList()
          end
        end)
      end)
    end
  end
end

function musicLibraryView:UpdatePresetNumTitle()
  local preset_title = self.root:getChild("preset_title")
  preset_title:setText(string.format("%d/15", #self.model:GetPresetSongList()))
end

function musicLibraryView:UpdatePresetList()
  self:UpdatePresetNumTitle()
  local presetList = self.widget.presetListLayer:getChild("list")
  if presetList then
    GetInst("MiniUIComponents"):setCallback(presetList, "GList.itemRenderer", function(comp, idx, obj)
      self:RenderPresetListItemNode(idx, obj)
    end)
    presetList:setVirtual()
    presetList:setNumItems(#self.model:GetPresetSongList())
  end
end

return musicLibraryView

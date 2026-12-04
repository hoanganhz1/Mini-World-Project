local QQMusicTriggerView = Class("QQMusicTriggerView", ClassList.UIBaseView)

function QQMusicTriggerView:Create(param)
  return ClassList.QQMusicTriggerView.new(param)
end

function QQMusicTriggerView:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameLevel(2700)
  end
end

function QQMusicTriggerView:OnUpdate(deltaTime)
  if self.model:IsCloseUI() then
    return
  end
  self:DealProgress(deltaTime)
end

function QQMusicTriggerView:InitUI(param)
  self.data = {}
  self.data.musicAllTime = 0
  self.data.musicPlayTime = 0
  self.data.interval = 0
  self.parent = param.parent
  self.model = param.model
  self.widget = {}
  self.list = {}
  self.sureData = {}
  self.widget.player = self.root:getChild("m_player")
  self.widget.mask = self.root:getChild("m_mask")
  self.BUTTONSTATE = {STOP = 0, PLAY = 1}
  self.SEARCHSTATE = {NORMAL = 0, SEARCH = 1}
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
  self.widget.bouttonClose = self.widget.player:getChild("bouttonClose")
  if self.widget.bouttonClose then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.bouttonClose, UIEventType_Click, function(obj, context)
      if self.parent and self.parent.OnClose then
        self.parent:OnClose()
      end
    end)
  end
  if self.widget.mask then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.mask, UIEventType_Click, function(obj, context)
      self.parent:OnClose()
    end)
  end
  self.widget.bouttonSure = self.widget.player:getChild("bouttonSure")
  if self.widget.bouttonSure then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.bouttonSure, UIEventType_Click, function(obj, context)
      self:OnClickMusicSure()
    end)
  end
  self.widget.bouttonPlay = self.widget.player:getChild("buttonPlay")
  if self.widget.bouttonPlay then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.bouttonPlay, UIEventType_Click, function(obj, context)
      local playingData = self.parent:GetPlayingMusic()
      local selectData = self.parent:GetSelectMusic()
      self:bouttonState()
      if playingData.song_id == selectData.song_id then
        self:showData()
      end
    end)
  end
  self.widget.bouttonNext = self.widget.player:getChild("buttonNext")
  self.widget.bouttonNext:setVisible(false)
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
  self.widget.buttonSearchClose = self.widget.player:getChild("buttonSearchClose")
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.buttonSearchClose, UIEventType_Click, function(obj, context)
    self:OnSearchClose()
  end)
  self.controllerSearch = self.widget.player:getController("SearchStatus")
  self.widget.searchText = self.widget.player:getChild("searchText")
  self.widget.notipText = self.widget.player:getChild("notipText")
  self.widget.notipText:setText(GetS(37037))
  self.widget.notipImage = self.widget.player:getChild("notipImage")
  self.widget.loadingbkg = self.widget.player:getChild("loadingbkg")
  self.widget.loading = self.widget.player:getChild("loading")
  self.widget.musicName = self.widget.player:getChild("musicName")
  self.widget.musicName:setText(GetS(25781))
end

function QQMusicTriggerView:DealProgress(deltaTime)
  if self.model:IsPlaying() then
    self.data.musicPlayTime = self.data.musicPlayTime + deltaTime
    if self.data.musicPlayTime > self.data.musicAllTime then
      self.data.musicPlayTime = self.data.musicAllTime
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

function QQMusicTriggerView:RefreshTime()
  if self.model:IsCloseUI() then
    return
  end
  if self.widget.player:getChild("musicTime") then
    self.widget.player:getChild("musicTime"):setText(self:FormatTime(self.data.musicPlayTime) .. "/" .. self:FormatTime(self.data.musicAllTime))
  end
end

function QQMusicTriggerView:RefreshLeftList(listType, leftInfos, clickLeftItemCallBack)
  if self.model:IsCloseUI() then
    return
  end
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

function QQMusicTriggerView:SelectLeftItem(listType)
  if self.model:IsCloseUI() then
    return
  end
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

function QQMusicTriggerView:RefreshMusicList(dataList, listType)
  if self.model:IsCloseUI() then
    return
  end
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
  self.widget.bouttonPlay:setTouchable(playingData ~= nil)
end

function QQMusicTriggerView:RenderItemNode(idx, obj)
  if self.model:IsCloseUI() then
    return
  end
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
  if showMark then
    isSelect:setVisible(false)
  end
end

function QQMusicTriggerView:OnListScroll(context)
  if self.model:IsCloseUI() then
    return
  end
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

function QQMusicTriggerView:RefreshMusicListItem(item, index, data, showMark)
  if self.model:IsCloseUI() then
    return
  end
  if item then
    local bkg = item:getChild("bkg")
    local rank = item:getChild("trank")
    local musicName = item:getChild("tmusicName")
    local authorName = item:getChild("tauthorName")
    local playIcon = item:getChild("playIcon")
    local buttonSelect = item:getChild("bouttonSelect")
    local mark = item:getChild("qqmark")
    local isSelect = item:getChild("select")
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
    if musicName then
      musicName:setVisible(not showMark)
    end
    if authorName then
      authorName:setVisible(not showMark)
    end
    if buttonSelect then
      buttonSelect:setVisible(not showMark)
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
      buttonSelect:setAlpha(alhpa)
      buttonSelect:setTouchable(data.playable == 1)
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
          self.data.musicPlayTime = 0
          self:RefreshButtonState(self.model.PLAYSTATE.PLAY)
          self:OnPlayIcon(obj, index)
          self:showData()
          self.parent:OnAddMusic(data.song_id, data)
          self.widget.bouttonPlay:getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.PLAY)
        end)
      end
      if index >= self.musicCount then
        return
      end
      local selectData = self.parent:GetSelectMusic()
      if selectData then
        if data.song_id == selectData.song_id then
          isSelect:setVisible(true)
        else
          isSelect:setVisible(false)
        end
        self.list[data.song_id] = item
      else
        isSelect:setVisible(false)
      end
      local playingData = self.parent:GetPlayingMusic()
      if playingData then
        if data.song_id == playingData.song_id and index < self.musicCount then
          local state = self.model:GetPlayState()
          if state == self.model.PLAYSTATE.PLAY then
            playIcon:setPlaying(true)
          else
            playIcon:setPlaying(false)
          end
          playIcon:setVisible(true)
          rank:setVisible(false)
          if self.loadingState then
            playIcon:setPlaying(false)
          end
        else
          playIcon:setVisible(false)
          rank:setVisible(true)
        end
      else
        playIcon:setVisible(false)
      end
    end
    if showMark then
      isSelect:setVisible(false)
    end
  end
end

function QQMusicTriggerView:OnClickMusicItem(context)
  if self.model:IsCloseUI() then
    return
  end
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

function QQMusicTriggerView:FormatTime(time)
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

function QQMusicTriggerView:OnSearchMusic()
  if self.model:IsCloseUI() then
    return
  end
  if self.widget.searchEdit then
    local text = self.widget.searchEdit:getText()
    if self.parent then
      self.widget.musicList:setNumItems(0)
      self.parent:SearchMusic(text)
      self.widget.searchText:setText(GetS(13078, text))
    end
  end
end

function QQMusicTriggerView:OnSearchClose()
  self.parent:OnSearchClose()
end

function QQMusicTriggerView:OnPlayIcon(obj, index)
  local data = self.parent:GetMusicDataByIndex(index)
  self.parent:SetPlayingMusic(data, index)
end

function QQMusicTriggerView:showData()
  if self.model:IsCloseUI() then
    return
  end
  local data = self.parent:GetPlayingMusic()
  local showName = tostring(data.song_name) .. " - " .. tostring(data.singer_name)
  self.widget.musicName:setText(showName)
  if self.loadingState then
    self.widget.musicName:setText(GetS(25781))
  end
  self.data.musicAllTime = data.song_play_time
  self:RefreshTime()
  local picData = self.parent:GetMusicByID(data.song_id)
  if picData then
    self.parent:loadAlbumPic(picData)
  end
end

function QQMusicTriggerView:RefreshButtonState(state)
  if self.model:IsCloseUI() then
    return
  end
  if state == self.model.PLAYSTATE.PLAY then
    self.widget.bouttonPlay:getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.PLAY)
    self.model:SetPlayState(self.model.PLAYSTATE.PLAY)
  else
    self.widget.bouttonPlay:getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.STOP)
    self.model:SetPlayState(self.model.PLAYSTATE.STOP)
  end
  self.parent:OnButtonStateChange(state)
  self.parent:RefreshMusicList()
end

function QQMusicTriggerView:bouttonState()
  if self.model:IsCloseUI() then
    return
  end
  if self.widget.bouttonPlay:getController("ButtonPlay"):getSelectedIndex() == self.BUTTONSTATE.STOP then
    self:RefreshButtonState(self.model.PLAYSTATE.PLAY)
  else
    self:RefreshButtonState(self.model.PLAYSTATE.STOP)
  end
end

function QQMusicTriggerView:NextMusic()
end

function QQMusicTriggerView:RefreshRecord(filePath)
  if self.model:IsCloseUI() then
    return
  end
  if self.widget.musicIcon then
    if filePath then
      self.widget.musicIcon:setIcon(filePath)
    elseif self.oldIcon then
      self.widget.musicIcon:setIcon(self.oldIcon)
    end
  end
end

function QQMusicTriggerView:OnClickMusicSure()
  self.parent:OnClickMusicSure()
end

function QQMusicTriggerView:SetLoading(state)
  self.loadingState = state
  self.widget.loadingbkg:setVisible(state)
  self.widget.loading:setVisible(state)
  self:showData()
end

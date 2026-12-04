local QQMusicPlayNode = ClassEx("QQMusicPlayNode")

function QQMusicPlayNode:Init(param)
  if param then
    self.parent = param.parent
    self.rootNode = param.rootNode
    self.model = param.model
  end
end

function QQMusicPlayNode:InitUI()
  self.widget = {}
  self.data = {}
  self.BUTTONSTATE = {STOP = 0, PLAY = 1}
  self.SEARCHSTATE = {NORMAL = 0, SEARCH = 1}
  self.VOICESTATE = {VOICE = 0, MUTE = 1}
  self.data.leftInfos = {}
  self.data.noTips = {}
  if self.model then
    self.data.leftInfos = {
      {
        title = GetS(37012),
        type = self.model.LISTTYPE.MUSIC
      },
      {
        title = GetS(37013),
        type = self.model.LISTTYPE.RECOMMEND
      },
      {
        title = GetS(37014),
        type = self.model.LISTTYPE.NEAR
      }
    }
    self.data.noTips = {
      [self.model.LISTTYPE.MUSIC] = GetS(37015),
      [self.model.LISTTYPE.RECOMMEND] = GetS(37016),
      [self.model.LISTTYPE.NEAR] = GetS(37017),
      [self.model.LISTTYPE.SEARCH] = GetS(37018)
    }
    self.data.playModeText = {
      [0] = GetS(37019),
      [1] = GetS(37020)
    }
  end
  self.leftItems = {}
  self.data.musicAllTime = 0
  self.data.musicPlayTime = 0
  self.data.interval = 0
  self.data.angleSpeed = 0.1
  self.data.loadingSpeed = 10
  if self.rootNode then
    self.controllerSearch = self.rootNode:getController("SearchStatus")
    self.controllerShowPlay = self.rootNode:getController("ShowPlay")
    self.widget.leftList = self.rootNode:getChild("leftList")
    self.widget.buttonPlay = self.rootNode:getChild("buttonPlay")
    if self.widget.buttonPlay then
      self.buttonPlayController = self.widget.buttonPlay:getController("ButtonPlay")
    end
    self.widget.buttonNext = self.rootNode:getChild("buttonNext")
    self.widget.musicIcon = self.rootNode:getChild("musicIcon")
    self.widget.musicName = self.rootNode:getChild("musicName")
    self.widget.musicTime = self.rootNode:getChild("musicTime")
    self.widget.musicList = self.rootNode:getChild("musicList")
    self.widget.notipText = self.rootNode:getChild("notipText")
    self.widget.notipImage = self.rootNode:getChild("notipImage")
    self.widget.search = self.rootNode:getChild("search")
    self.widget.textAllow = self.rootNode:getChild("textAllow")
    self.widget.buttonHelp = self.rootNode:getChild("buttonHelp")
    self.widget.buttonMute = self.rootNode:getChild("buttonMute")
    if self.widget.buttonMute then
      self.buttonMuteController = self.widget.buttonMute:getController("ButtonMute")
      GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.buttonMute, UIEventType_Click, function(obj, context)
        self:OnButtonMuteDown(obj, context)
      end)
    end
    GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "PlayerHelp", "view")
    if self.widget.search then
      self.widget.searchEdit = self.widget.search:getChild("edit")
      self.widget.buttonSearch = self.widget.search:getChild("buttonSearch")
      GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.buttonSearch, UIEventType_Click, function(obj, context)
        self:OnSearchMusic()
      end)
      self.widget.buttonSearchClose = self.widget.search:getChild("buttonSearchClose")
      GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.buttonSearchClose, UIEventType_Click, function(obj, context)
        self:OnSearchClose()
      end)
      self.widget.searchEdit:setMaxLength(10)
    end
    self.widget.buttonOrder = self.rootNode:getChild("buttonOrder")
    if self.widget.buttonOrder then
      self.buttonOrderController = self.widget.buttonOrder:getController("ButtonOrder")
      GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.buttonOrder, UIEventType_Click, function(obj, context)
        self:OnDropdownChanged(obj, context)
      end)
    end
    self.widget.itemLast = self.rootNode:getChild("itemLast")
    if self.widget.itemLast then
      self.itemLastURL = self.widget.itemLast:getResourceURL()
    end
    self.widget.buttonAllow = self.rootNode:getChild("buttonAllow")
    if self.widget.buttonAllow then
      GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.buttonAllow, UIEventType_Click, function(obj, context)
        self:OnButtonAllowDown(obj, context)
      end)
    end
    self.widget.gou = self.rootNode:getChild("gou")
    self.widget.gouBkg = self.rootNode:getChild("gouBkg")
    if self.widget.musicList then
      GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.musicList, UIEventType_ClickItem, function(obj, context)
        self:OnClickItem(obj, context)
      end)
      GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.musicList, UIEventType_Scroll, function(obj, context)
        self:OnListScroll(context)
      end)
      GetInst("MiniUIComponents"):setCallback(self.widget.musicList, "GList.itemRenderer", function(comp, idx, obj)
        self:RenderItemNode(idx, obj)
      end)
      self.widget.musicList:setVirtual()
    end
    if self.widget.musicIcon then
      self.widget.musicIcon:setIcon("ui://QQMusicPlayer/icon_music_defaultmap")
      self.oldIcon = self.widget.musicIcon:getIcon()
      self.widget.musicIcon:setMaskTexture("miniui/miniworld/QQMusicPlayer_HeadMask.png")
    end
    self.widget.helpbtn = self.rootNode:getChild("buttonHelp")
    if self.widget.helpbtn then
      GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.helpbtn, UIEventType_Click, function(obj, context)
        GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "PlayerHelp", "click")
        self:OnClickHelp(obj, context)
      end)
    end
    self.widget.allowAllInsertTip = self.rootNode:getChild("allAllowTip")
    if self.widget.allowAllInsertTip then
      self.widget.allowAllInsertTip:setText(GetS(37021))
      self.widget.allowAllInsertTip:setVisible(false)
    end
    self.widget.loadingbkg = self.rootNode:getChild("loadingbkg")
    self.widget.loading = self.rootNode:getChild("loading")
  end
  self:ResetRecommendList()
  self:AdjustViewPosForIos()
  self:OnStopMusic()
end

function QQMusicPlayNode:OnRemove()
  self.buttonDeleteKey = nil
  if self.recommendTimer then
    GetInst("MiniUIScheduler"):unreg(self.schedHandler)
    self.recommendTimer = nil
  end
  self.refreshRecommend = false
  self:EscKeyBoardPressListenerEnable(false)
end

function QQMusicPlayNode:OnUpdate(deltaTime)
  self:DealProgress(deltaTime)
end

function QQMusicPlayNode:OnPlayMusic(info)
  if self.widget.musicTime then
    self.widget.musicTime:setVisible(true)
  end
  if self.widget.musicName and self.widget.musicIcon then
    local iconY = self.widget.musicIcon:getY()
    self.widget.musicName:setY(iconY)
    self.widget.musicName:setColor({
      r = 1,
      g = 1,
      b = 1
    })
  end
  if self.widget.musicName and info.song_name and info.singer_name then
    self.widget.musicName:setText("" .. info.song_name .. " - " .. info.singer_name)
  end
  if info.song_play_time then
    self.data.musicAllTime = info.song_play_time
  end
  if info.startPos then
    self.data.musicPlayTime = info.startPos
  end
  self:RefreshTime()
  if self.buttonPlayController then
    self.buttonPlayController:setSelectedIndex(self.BUTTONSTATE.PLAY)
  end
end

function QQMusicPlayNode:OnPauseMusic()
  if self.buttonPlayController then
    self.buttonPlayController:setSelectedIndex(self.BUTTONSTATE.STOP)
  end
end

function QQMusicPlayNode:OnStopMusic()
  if self.widget.musicName then
    if self.model:IsLastMusic() then
      self.widget.musicName:setText(GetS(37029))
    else
      self.widget.musicName:setText("")
    end
  end
  if self.widget.musicName and self.widget.musicIcon then
    local iconY = self.widget.musicIcon:getY()
    self.widget.musicName:setY(iconY + self.widget.musicIcon:getHeight() / 2 - self.widget.musicName:getHeight() / 2)
    self.widget.musicName:setColor({
      r = 166,
      g = 166,
      b = 166
    })
  end
  if self.widget.musicTime then
    self.widget.musicTime:setVisible(false)
  end
  self.data.musicPlayTime = 0
  self.data.musicAllTime = 0
  self:RefreshTime()
  if self.buttonPlayController then
    self.buttonPlayController:setSelectedIndex(self.BUTTONSTATE.STOP)
  end
  self:SetLoading(false)
end

function QQMusicPlayNode:DealProgress(deltaTime)
  if self.model and self.model:IsPlaying() and not self.model:IsLoading() then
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

function QQMusicPlayNode:RefreshTime()
  if self.widget.musicTime then
    self.widget.musicTime:setText(self:FormatTime(self.data.musicPlayTime) .. "/" .. self:FormatTime(self.data.musicAllTime))
  end
end

function QQMusicPlayNode:FormatTime(time)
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

function QQMusicPlayNode:RefreshUI(first)
  if self.model:GetPlayState() == nil or self.model:GetPlayState() == self.model.PLAYSTATE.STOP then
    self:RefreshRecord()
  end
  self:RefreshPlayMode()
  if self.model:IsMusicListEmpty() then
    self.model:SetListType(self.model.LISTTYPE.RECOMMEND)
  end
  local volume = self.model:GetVolume()
  if 0 == volume then
    self.buttonMuteController:setSelectedIndex(self.VOICESTATE.MUTE)
  else
    self.buttonMuteController:setSelectedIndex(self.VOICESTATE.VOICE)
  end
  self:RefreshLeftList(first)
  self:RefreshOwner(first)
  self:EscKeyBoardPressListenerEnable(true)
end

function QQMusicPlayNode:EscKeyBoardPressListenerEnable(enable)
  if not GetClientInfo():isPC() then
    return
  end
  if type(enable) ~= "boolean" then
    return
  end
  if not enable then
    if self.model.data.escKeyboardId then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.rootNode:getRoot(), self.model.data.escKeyboardId)
      self.model.data.escKeyboardId = nil
    end
    if self.model.data.touchMoveId then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.rootNode:getRoot(), self.model.data.touchMoveId)
      self.model.data.touchMoveId = nil
    end
    return
  end
  if self.model.data.escKeyboardId then
    Log("EscKeyBoardPressListenerEnable state is wrong")
    return
  end
  self.model.data.escKeyboardId = GetInst("MiniUIEventDispatcher"):addEventListener(self.rootNode:getRoot(), UIEventType_KeyDown, function(obj, context)
    if not self.rootNode:isVisible() then
      return
    end
    if context:getType() == UIEventType_KeyDown and context:getDataValue() == 27 and self.parent.M_playerButtonReturnClick then
      self.parent:M_playerButtonReturnClick(obj, context)
      context:preventDefault()
    elseif context:getType() == UIEventType_KeyDown and context:getDataValue() == 192 then
      context:preventDefault()
    elseif context:getType() == UIEventType_KeyDown then
    end
  end)
  self.model.data.touchMoveId = GetInst("MiniUIEventDispatcher"):addEventListener(self.rootNode:getRoot(), UIEventType_TouchMove, function(obj, context)
    if not self.rootNode:isVisible() then
      return
    end
    context:preventDefault()
  end)
end

function QQMusicPlayNode:RefreshLeftList(first)
  if self.widget.leftList then
    self.widget.leftList:removeChildren()
    self.leftItems = {}
    for index, val in ipairs(self.data.leftInfos) do
      local item = self.widget.leftList:addItemFromPool()
      if item then
        self.leftItems[index] = item
        local title = item:getChild("title")
        if title then
          title:setText(val.title)
        end
        GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
          self:OnClickLeftItem(index)
          if self.model.LISTTYPE.MUSIC == index then
            GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "MusicPlay", "click")
            GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAY_LIST", "-", "view")
          elseif self.model.LISTTYPE.RECOMMEND == index then
            GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "RecommendMusic", "click")
            GetInst("QQMusicPlayerManager"):StandReportEvent("RECOMMEND_MUSIC_LIST", "-", "view")
          elseif self.model.LISTTYPE.NEAR == index then
            GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "RecentlyPlayed", "click")
            GetInst("QQMusicPlayerManager"):StandReportEvent("RECENTLY_PLAYED_LIST", "-", "view")
          elseif self.model.LISTTYPE.SEARCH == index then
            GetInst("QQMusicPlayerManager"):StandReportEvent("SEARCH_RESULT_LIST", "-", "view")
          end
        end)
      end
    end
    if self.model then
      local currentType = self.model:GetListType()
      self:OnClickLeftItem(currentType)
      if first then
        if self.model.LISTTYPE.MUSIC == currentType then
          GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAY_LIST", "-", "view")
        elseif self.model.LISTTYPE.RECOMMEND == currentType then
          GetInst("QQMusicPlayerManager"):StandReportEvent("RECOMMEND_MUSIC_LIST", "-", "view")
        elseif self.model.LISTTYPE.NEAR == currentType then
          GetInst("QQMusicPlayerManager"):StandReportEvent("RECENTLY_PLAYED_LIST", "-", "view")
        elseif self.model.LISTTYPE.SEARCH == currentType then
          GetInst("QQMusicPlayerManager"):StandReportEvent("SEARCH_RESULT_LIST", "-", "view")
        end
        GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "MusicPlay", "view")
        GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "RecommendMusic", "view")
        GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "RecentlyPlayed", "view")
      end
    end
  end
end

function QQMusicPlayNode:RefreshRecord(filePath)
  if self.widget.musicIcon then
    if filePath then
      self.widget.musicIcon:setIcon(filePath)
    elseif self.oldIcon then
      self.widget.musicIcon:setIcon(self.oldIcon)
    end
  end
end

function QQMusicPlayNode:RefreshOwner(first)
  self:RefreshAllowInset(first)
  self.widget.searchEdit:setText("")
  self:RefreshButtonPlay(first)
  local currentType = self.model:GetListType()
  if self.model.LISTTYPE.SEARCH == currentType then
    self:RefreshSearch()
  end
end

function QQMusicPlayNode:RefreshButtonPlay(first)
  if self.parent then
    local canShow = self.parent:IsControlAuth()
    local hasMusic = not self.parent:IsMusicListEmpty()
    if canShow and hasMusic then
      if first or not self.widget.buttonPlay:isVisible() then
        GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "Play", "view")
      end
      if first or not self.widget.buttonNext:isVisible() then
        GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "NextSong", "view")
      end
    end
    self.widget.buttonOrder:setVisible(hasMusic)
    local isLoading = self.model:IsLoading()
    self.widget.buttonOrder:setTouchable(canShow and not isLoading)
    if canShow and hasMusic then
      self.controllerShowPlay:setSelectedIndex(0)
      self.widget.buttonPlay:setVisible(true)
      self.widget.buttonNext:setVisible(true)
    else
      self.controllerShowPlay:setSelectedIndex(1)
    end
    local buttonOrderBkg = self.widget.buttonOrder:getChild("bkg")
    if buttonOrderBkg then
      buttonOrderBkg:setVisible(canShow)
    end
    if hasMusic and (first or not self.widget.buttonMute:isVisible()) then
      if self.VOICESTATE.VOICE == self.buttonMuteController:getSelectedIndex() then
        GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "OpenMute", "view")
      else
        GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "CloseMute", "view")
      end
    end
    self.widget.buttonMute:setVisible(hasMusic)
  end
end

function QQMusicPlayNode:OnClickLeftItem(currentType)
  if self.parent then
    self.parent:OnClickLeftItem(currentType)
  end
  self:SelectLeftItem(currentType)
  self:RefreshMusicList(currentType)
end

function QQMusicPlayNode:SelectLeftItem(currentType)
  for index, value in pairs(self.leftItems) do
    local item = value
    local selected = item:getChild("selected")
    local title = item:getChild("title")
    if selected and title then
      if index == currentType then
        selected:setVisible(true)
        title:setColor({
          r = 255,
          g = 255,
          b = 255
        })
      else
        selected:setVisible(false)
        title:setColor({
          r = 51,
          g = 51,
          b = 51
        })
      end
    end
  end
  self.recommendCount = 20
  self.refreshRecommend = false
end

function QQMusicPlayNode:RefreshMusicListItem(item, index, value, currentType, showMark)
  if item then
    local bkg = item:getChild("bkg")
    local rank = item:getChild("rank")
    local musicName = item:getChild("musicName")
    local authorName = item:getChild("authorName")
    local playIcon = item:getChild("playIcon")
    local buttonDelete = item:getChild("buttonDelete")
    local buttonSelect = item:getChild("buttonSelect")
    local mark = item:getChild("qqmark")
    local buttonTop = item:getChild("buttonTop")
    item:setVisible(value ~= nil or showMark)
    if bkg then
      if index % 2 == 0 then
        bkg:setVisible(false)
      else
        bkg:setVisible(true)
      end
    end
    if mark then
      mark:setVisible(showMark)
    end
    rank:setVisible(not showMark)
    musicName:setVisible(not showMark)
    authorName:setVisible(not showMark)
    playIcon:setVisible(not showMark)
    buttonDelete:setVisible(not showMark)
    buttonSelect:setVisible(not showMark)
    buttonTop:setVisible(not showMark)
    if value then
      local alhpa = value.playable == 1 and 1 or 0.5
      rank:setAlpha(alhpa)
      musicName:setAlpha(alhpa)
      authorName:setAlpha(alhpa)
      buttonSelect:setAlpha(alhpa)
      buttonSelect:setTouchable(value.playable == 1)
    end
    if showMark then
      bkg:setVisible(not showMark)
      return
    end
    if rank then
      rank:setText(index)
    end
    if musicName and value and value.song_name and value.singer_name then
      local showName = tostring(value.song_name) .. " - " .. tostring(value.singer_name)
      local strLength, bDefault = getStringLength(showName, 48)
      if bDefault then
        showName = string.sub(showName, 1, strLength) .. "..."
      end
      musicName:setText(showName)
    end
    if authorName then
      if self.model.LISTTYPE.MUSIC == currentType then
        local username = ""
        if value and value.song_id and QQMusicPlayerIns then
          username = QQMusicPlayerIns:getNicknameById(value.song_id)
        elseif self.model.LISTTYPE.NEAR == currentType then
          username = AccountManager:getNickName()
        end
        authorName:setText(username)
      elseif (self.model.LISTTYPE.RECOMMEND == currentType or self.model.LISTTYPE.SEARCH == currentType or self.model.LISTTYPE.NEAR == currentType) and value then
        authorName:setText(self:FormatTime(value.song_play_time))
      end
    end
    if playIcon and rank then
      if self.model.LISTTYPE.MUSIC == currentType then
        local curID = 0
        if self.model and self.model.GetCurMusicID then
          curID = self.model:GetCurMusicID()
        end
        if value then
          playIcon:setVisible(curID == value.song_id)
          rank:setVisible(curID ~= value.song_id)
        end
        local isplaying = self.model:IsPlaying()
        playIcon:setPlaying(isplaying)
      else
        playIcon:setVisible(false)
        rank:setVisible(true)
      end
    end
    if buttonDelete then
      local canShow = false
      if self.model.LISTTYPE.MUSIC == currentType and self.parent then
        canShow = self.parent:IsControlAuth()
      end
      buttonDelete:setVisible(canShow)
      local isLoading = self.model:IsLoading()
      buttonDelete:setAlpha(isLoading and 0.5 or 1)
      buttonDelete:setTouchable(not isLoading)
      if self.model.LISTTYPE.MUSIC == currentType then
        if buttonDelete.click_cb_key then
          GetInst("MiniUIEventDispatcher"):removeEventListener(buttonDelete, buttonDelete.click_cb_key)
          buttonDelete.click_cb_key = nil
        end
        buttonDelete.click_cb_key = GetInst("MiniUIEventDispatcher"):addEventListener(buttonDelete, UIEventType_Click, function(obj, context)
          if value then
            self:OnDeleteMusic(value.song_id)
          end
        end)
      end
    end
    if buttonSelect then
      local canShow = false
      if self.model.LISTTYPE.MUSIC ~= currentType and self.parent then
        canShow = self.parent:IsInsertAuth()
      end
      buttonSelect:setVisible(canShow)
      if self.model.LISTTYPE.MUSIC ~= currentType then
        if buttonSelect.click_cb_key then
          GetInst("MiniUIEventDispatcher"):removeEventListener(buttonSelect, buttonSelect.click_cb_key)
          buttonSelect.click_cb_key = nil
        end
        buttonSelect.click_cb_key = GetInst("MiniUIEventDispatcher"):addEventListener(buttonSelect, UIEventType_Click, function(obj, context)
          if value then
            self:OnSelectMusic(value)
          end
        end)
      end
    end
    if buttonTop then
      local canShow = false
      if self.model.LISTTYPE.MUSIC == currentType and self.parent then
        canShow = self.parent:IsControlAuth()
      end
      local curID = 0
      if self.model and self.model.GetCurMusicID then
        curID = self.model:GetCurMusicID()
      end
      local playMode = self.model:GetPlayMode()
      if playMode == 0 then
        buttonTop:setVisible(canShow and curID ~= value.song_id)
        local isLoading = self.model:IsLoading()
        buttonTop:setAlpha(isLoading and 0.5 or 1)
        buttonTop:setTouchable(not isLoading)
        if self.model.LISTTYPE.MUSIC == currentType then
          if buttonTop.click_cb_key then
            GetInst("MiniUIEventDispatcher"):removeEventListener(buttonTop, buttonTop.click_cb_key)
            buttonTop.click_cb_key = nil
          end
          buttonTop.click_cb_key = GetInst("MiniUIEventDispatcher"):addEventListener(buttonTop, UIEventType_Click, function(obj, context)
            if value then
              self:OnTopMusic(value.song_id)
            end
          end)
        end
      else
        buttonTop:setVisible(false)
      end
    end
  end
end

function QQMusicPlayNode:RefreshAllowInset(first)
  if self.model and self.parent then
    local canShow = self.parent:IsShowInsertUI()
    if self.widget.buttonAllow then
      self.widget.buttonAllow:setTouchable(canShow)
    end
    if self.widget.gouBkg then
      self.widget.gouBkg:setVisible(canShow)
    end
    if self.widget.textAllow then
      self.widget.textAllow:setVisible(canShow)
    end
    if self.widget.gou then
      self.widget.gou:setVisible(canShow and self.model:GetAllowInsert())
    end
    if self.widget.allowAllInsertTip then
      local isClient = self.parent:IsClientPlayer()
      self.widget.allowAllInsertTip:setVisible(isClient)
      if self.model:GetAllowInsert() then
        self.widget.allowAllInsertTip:setText(GetS(37026))
      else
        self.widget.allowAllInsertTip:setText(GetS(37027))
      end
    end
    if first then
      if canShow and self.model:GetAllowInsert() then
        GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "OpenStaffAddSong", "view")
      else
        GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "CloseStaffAddSong", "view")
      end
    end
  end
end

function QQMusicPlayNode:RefreshPlayMode()
  if self.model and self.buttonOrderController then
    local playMode = self.model:GetPlayMode()
    self.buttonOrderController:setSelectedIndex(playMode)
    if self.widget.buttonOrder and self.data.playModeText[playMode] then
      self.widget.buttonOrder:setTitle(self.data.playModeText[playMode])
    end
  end
end

function QQMusicPlayNode:OnSelectMusic(musicItem)
  if self.parent then
    self.parent:OnSelectMusic(musicItem)
    local currentType = self.model:GetListType()
    if self.model.LISTTYPE.MUSIC == currentType then
    elseif self.model.LISTTYPE.RECOMMEND == currentType then
      GetInst("QQMusicPlayerManager"):StandReportEventWithParam("RECOMMEND_MUSIC_LIST", "AddSuccess", "view")
    elseif self.model.LISTTYPE.NEAR == currentType then
      GetInst("QQMusicPlayerManager"):StandReportEventWithParam("RECENTLY_PLAYED_LIST", "AddSuccess", "view")
    elseif self.model.LISTTYPE.SEARCH == currentType then
      GetInst("QQMusicPlayerManager"):StandReportEventWithParam("SEARCH_RESULT_LIST", "AddSuccess", "view")
    end
  end
end

function QQMusicPlayNode:OnDeleteMusic(musicID)
  self:OnButtonDeleteSure(musicID)
end

function QQMusicPlayNode:OnTopMusic(musicID)
  if self.parent then
    self.parent:ReqTopMusic(musicID)
    GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAY_LIST", "UpSony", "click")
  end
end

function QQMusicPlayNode:OnButtonDeleteSure(musicID)
  if nil ~= self.buttonDeleteKey then
    ShowGameTipsWithoutFilter(GetS(100980))
    return
  else
    local interval = 5
    if self.parent and self.parent.define and self.parent.define.BUTTON_INTERVAL then
      interval = self.parent.define.BUTTON_INTERVAL
    end
    self.buttonDeleteKey = GetInst("MiniUIScheduler"):regGloabel(function()
      GetInst("MiniUIScheduler"):unreg(self.buttonDeleteKey)
      self.buttonDeleteKey = nil
    end, interval, 1, nil, false)
  end
  if self.parent then
    self.parent:ReqRemoveMusic(musicID)
  end
  GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAY_LIST", "DeteleSony", "click")
  GetInst("MINIUIMessageBox"):HideMessageBox()
end

function QQMusicPlayNode:OnButtonDeleteCancel()
  GetInst("MINIUIMessageBox"):HideMessageBox()
end

function QQMusicPlayNode:OnSearchMusic()
  if self.widget.searchEdit then
    local text = self.widget.searchEdit:getText()
    if self.parent then
      self.parent:SearchMusic(text)
      GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "Search", "click")
      self:RefreshSearch()
    end
  end
end

function QQMusicPlayNode:OnSearchClose()
  GetInst("QQMusicPlayerManager"):StandReportEvent("SEARCH_RESULT_LIST", "Exit", "click")
  self.controllerSearch:setSelectedIndex(self.SEARCHSTATE.NORMAL)
  if self.widget.buttonSearchClose then
    self.widget.buttonSearchClose:setVisible(false)
  end
  if self.widget.buttonHelp then
    self.widget.buttonHelp:setVisible(true)
    GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "PlayerHelp", "view")
  end
  if self.parent and self.parent.oldListType then
    if self.model.LISTTYPE.SEARCH == self.parent.oldListType then
      self.parent.oldListType = self.model.LISTTYPE.MUSIC
    end
    self:OnClickLeftItem(self.parent.oldListType)
  end
  self:RefreshOwner()
  self:RefreshButtonPlay()
  self:RefreshAllowInset()
end

function QQMusicPlayNode:RefreshSearch()
  self.controllerSearch:setSelectedIndex(self.SEARCHSTATE.SEARCH)
  if self.widget.buttonSearchClose then
    self.widget.buttonSearchClose:setVisible(true)
  end
  if self.widget.buttonHelp then
    self.widget.buttonHelp:setVisible(false)
  end
  if self.widget.buttonPlay then
    self.widget.buttonPlay:setVisible(false)
  end
  if self.widget.buttonNext then
    self.widget.buttonNext:setVisible(false)
  end
  if self.widget.allowAllInsertTip then
    self.widget.allowAllInsertTip:setVisible(false)
  end
  if self.widget.buttonAllow then
    self.widget.buttonAllow:setTouchable(false)
  end
  if self.widget.gouBkg then
    self.widget.gouBkg:setVisible(false)
  end
  if self.widget.textAllow then
    self.widget.textAllow:setVisible(false)
  end
  if self.widget.gou then
    self.widget.gou:setVisible(false)
  end
  if self.widget.buttonMute then
    self.widget.buttonMute:setVisible(false)
  end
end

function QQMusicPlayNode:OnClickHelp()
  if self.parent then
    self.parent:OnClickHelp()
  end
end

function QQMusicPlayNode:OnDropdownChanged(obj, context)
  if self.parent then
    self.parent:ReqChangePlayMode()
  end
  local playMode = self.model:GetPlayMode()
  if playMode == self.model.PLAYMODE.SEQUENTIAL then
    GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "RecurrentPlay", "click")
    GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "SequencePlay", "view")
  elseif playMode == self.model.PLAYMODE.LISTLOOP then
    GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "SequencePlay", "click")
    GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "RecurrentPlay", "view")
  end
end

function QQMusicPlayNode:OnButtonAllowDown(obj, context)
  if not GetInst("QQMusicPlayerManager"):IsAllowChangeAuthAddMusic() then
    ShowGameTipsWithoutFilter(GetS(37031))
    return
  end
  if self.model:GetAllowInsert() then
    GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "CloseStaffAddSong", "click")
    GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "CloseStaffAddSong", "view")
  else
    GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "OpenStaffAddSong", "click")
    GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "OpenStaffAddSong", "view")
  end
  if self.parent then
    self.parent:ReqAddAuth(not self.model:GetAllowInsert())
  end
end

function QQMusicPlayNode:OnClickItem(obj, context)
end

function QQMusicPlayNode:ResetRecommendList()
  local recommendList = self.model:GetMusicList(self.model.LISTTYPE.RECOMMEND)
  local count = #recommendList
  for i, v in ipairs(recommendList) do
    local randomIndex = math.random(1, count)
    local temp = recommendList[i]
    recommendList[i] = recommendList[randomIndex]
    recommendList[randomIndex] = temp
  end
  self.recommendList = recommendList
  self.recommendCount = 20
  self.refreshRecommend = false
  self.questQueue = {}
end

function QQMusicPlayNode:OnListScroll(context)
  local scroll = self.widget.musicList:getScrollPane()
  if scroll and scroll.isBottomMost then
    local b = scroll:isBottomMost()
    if b then
      local currentType = self.model:GetListType()
      if self.model.LISTTYPE.RECOMMEND == currentType and self.recommendCount < #self.recommendList and not self.refreshRecommend then
        self.refreshRecommend = true
        if self.recommendTimer then
          GetInst("MiniUIScheduler"):unreg(self.recommendTimer)
          self.recommendTimer = nil
        end
        self.recommendTimer = GetInst("MiniUIScheduler"):regGloabel(function()
          self.refreshRecommend = false
          self.recommendTimer = nil
          self.recommendCount = math.min(self.recommendCount + 20, #self.recommendList)
          local curType = self.model:GetListType()
          if self.model.LISTTYPE.RECOMMEND == curType then
            self:RefreshMusicList(curType)
          end
        end, 0.3, 1, nil, false)
      end
    end
  end
end

function QQMusicPlayNode:RefreshMusicList(currentType, loading)
  if self.model and self.widget.musicList then
    local musicList = self.model:GetMusicList(currentType)
    if self.model.LISTTYPE.SEARCH == currentType then
      musicList = musicList.list
    end
    local count = #musicList
    if self.model.LISTTYPE.RECOMMEND == currentType then
      musicList = self.recommendList
      count = self.recommendCount
      local target_list = {}
      for i = 1, count do
        if self.recommendList[i] and not self.questQueue[self.recommendList[i]] then
          table.insert(target_list, self.recommendList[i])
          self.questQueue[self.recommendList[i]] = true
        end
      end
      local request_list = self.model:filterRequestMusicId(target_list)
      if request_list and 0 < #request_list then
        self.parent:RequestRecommendList(request_list, function(ret)
          local isSuccuess = true
          if ret == nil then
            ShowGameTipsWithoutFilter(GetS(37), 3)
            isSuccuess = false
          end
          if ret.code ~= 0 then
            ShowGameTipsWithoutFilter(ret.msg or GetS(21678), 3)
            isSuccuess = false
          end
          if ret.data and next(ret.data.list) == nil then
            isSuccuess = false
          end
          if not isSuccuess then
            return
          end
          for _, v in ipairs(target_list) do
            self.questQueue[v] = nil
          end
        end)
      end
    end
    if self.widget.musicList.setNumItems then
      self.widget.musicList:setNumItems(0 < count and count + 1 or count)
    end
    if #musicList == 0 then
      self.widget.notipText:setVisible(true)
      self.widget.notipImage:setVisible(true)
      if self.data.noTips[currentType] and not loading then
        self.widget.notipText:setText(self.data.noTips[currentType])
      end
      if loading then
        self.widget.notipText:setVisible(false)
      end
    else
      self.widget.notipText:setVisible(false)
      self.widget.notipImage:setVisible(false)
    end
    self:RefreshButtonPlay()
    local currentType = self.model:GetListType()
    if self.model.LISTTYPE.SEARCH == currentType then
      self:RefreshSearch()
    end
  end
end

function QQMusicPlayNode:RenderItemNode(idx, obj)
  idx = idx or arg1
  idx = idx + 1
  obj = tolua.cast(obj, "miniui.GButton")
  local itemNode = obj or tolua.cast(arg2, "miniui.GButton")
  local currentType = self.model:GetListType()
  local value
  local count = -1
  if currentType == self.model.LISTTYPE.SEARCH then
    local data = self.model:GetMusicList(currentType)
    if idx + 10 == data.count and data.count < data.total_count and self.parent then
      local str = self.model:GetSearchText()
      self.parent:GetSearchList(str)
    end
    value = data.list[idx]
    count = #data.list
  elseif currentType == self.model.LISTTYPE.MUSIC then
    local data = self.model:GetMusicList(currentType)
    value = data[idx]
    count = #data
  elseif currentType == self.model.LISTTYPE.RECOMMEND then
    count = self.recommendCount
    if idx <= self.recommendCount then
      value = self.model:GetMusicDetailByID(self.recommendList[idx])
    end
  elseif currentType == self.model.LISTTYPE.NEAR then
    local data = self.model:GetMusicList(currentType)
    count = #data
    if idx <= count then
      value = data[count - idx + 1]
    end
  end
  if value then
    self:RefreshMusicListItem(itemNode, idx, value, currentType, false)
  elseif count + 1 == idx then
    self:RefreshMusicListItem(itemNode, idx, nil, currentType, true)
  else
    self:RefreshMusicListItem(itemNode, idx, nil, currentType, false)
  end
end

function QQMusicPlayNode:isSearchViewShow()
  if self.controllerSearch:getSelectedIndex() == self.SEARCHSTATE.SEARCH then
    return true
  end
  return false
end

function QQMusicPlayNode:AdjustViewPosForIos()
  if not GetClientInfo():isApple() then
    return
  end
  local iOSNotchHeight = 44
  local leftListBkg = self.rootNode:getChild("n56")
  leftListBkg:setWidth(iOSNotchHeight + 194)
  self.widget.leftList:setWidth(iOSNotchHeight + 193)
  local listChildren = self.widget.leftList:getChildren()
  local numItems = self.widget.leftList:getNumItems()
  for index = 1, numItems do
    local childView = listChildren[index]
    childView:setWidth(iOSNotchHeight + 193)
  end
end

function QQMusicPlayNode:SetLoading(state)
  self.widget.loadingbkg:setVisible(state)
  self.widget.loading:setVisible(state)
  self.widget.buttonPlay:setAlpha(state and 0.5 or 1)
  self.widget.buttonPlay:setTouchable(not state)
  self.widget.buttonNext:setAlpha(state and 0.5 or 1)
  self.widget.buttonNext:setTouchable(not state)
  self.widget.buttonMute:setAlpha(state and 0.5 or 1)
  self.widget.buttonMute:setTouchable(not state)
  local isHost = self.parent:IsControlAuth()
  self.widget.buttonOrder:setTouchable(isHost and not state)
end

function QQMusicPlayNode:OnButtonMuteDown()
  if self.buttonMuteController and self.model then
    if self.VOICESTATE.VOICE == self.buttonMuteController:getSelectedIndex() then
      self.buttonMuteController:setSelectedIndex(self.VOICESTATE.MUTE)
      self.model:SetVolume(0)
      GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "OpenMute", "click")
      GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "CloseMute", "view")
    else
      self.buttonMuteController:setSelectedIndex(self.VOICESTATE.VOICE)
      self.model:SetVolume(1)
      GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "CloseMute", "click")
      GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "OpenMute", "view")
    end
    if self.parent then
      self.parent:OnButtonVoice()
    end
  end
end

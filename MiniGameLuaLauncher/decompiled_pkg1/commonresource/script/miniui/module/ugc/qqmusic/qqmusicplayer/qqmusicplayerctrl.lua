local QQMusicPlayerCtrl = Class("QQMusicPlayerCtrl", ClassList.UIBaseCtrl)

function QQMusicPlayerCtrl:Create(param)
  return ClassList.QQMusicPlayerCtrl.new(param)
end

function QQMusicPlayerCtrl:Init(param)
  self.components = {}
  self.define.MSG_TYPE = {
    QQT_PLAY = 0,
    QQT_ADD = 1,
    QQT_REMOVE = 2,
    QQT_PAUSE = 3,
    QQT_RESUME = 4,
    QQT_SETVOLUME = 5,
    QQT_ADDAUTHORITY = 6,
    QQT_ENCODE_RESULT = 7,
    QQT_BROADCAST = 8,
    QQT_STOP = 9,
    QQT_NEXT = 10,
    QQT_CHANGEPLAYMODE = 11,
    QQT_QUIT = 12,
    QQT_OPEN = 13,
    QQT_SYNDATA = 14,
    QQT_TOP = 15
  }
  self.define.preloadRunning = false
  self.define.BUTTON_INTERVAL = 1
end

function QQMusicPlayerCtrl:Start()
  self:InitData()
  self.view:GetMusicPlayer()
  self:InitComponents()
  self.view:InitUI(self.components)
  self:InitCallBacks()
  self.playQueue = {}
  self.isIdle = true
  self.curPlayData = {}
end

function QQMusicPlayerCtrl:Refresh()
  if not self.schedulerKey then
    self.lastTime = os.time()
    self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self:DoUpdate()
    end, 0.1, 864000000, nil, false)
  end
  self:RefreshMusicList(true)
  self:RefreshLeftList()
  if GetInst("QQMusicPlayerManager") then
    GetInst("QQMusicPlayerManager"):refreshBkgMusic()
  end
  self:SetMediaVolume()
  self.view:HideMusicPlayer()
  self.view:HideRoomBuoy()
end

function QQMusicPlayerCtrl:SetMediaVolume(val)
  val = val or self.model:GetVolume()
  if 0 <= val and val <= 1 then
    self.model:SetVolume(val)
    self:OnButtonVoice()
  end
end

function QQMusicPlayerCtrl:GetMediaVolume()
  return self.model:GetVolume()
end

function QQMusicPlayerCtrl:Reset()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
    self.lastTime = 0
  end
  if GetClientInfo():isPC() then
    getglobal("PhraseLibraryFrameMask"):Hide()
  end
  self:RemoveComp(self.components.helpNode)
  self:RemoveComp(self.components.buoyNode)
  self:RemoveComp(self.components.buoyNodeRight)
  self:RemoveComp(self.components.playerNode)
end

function QQMusicPlayerCtrl:RemoveComp(comp)
  if comp and comp.OnRemove then
    comp:OnRemove()
  end
end

function QQMusicPlayerCtrl:DoUpdate()
  local deltaTime = os.time() - self.lastTime
  self:OnUpdate(deltaTime)
  self.lastTime = os.time()
end

function QQMusicPlayerCtrl:OnUpdate(deltaTime)
  self:ExecutePlayQueue()
  if self.components.buoyNode and self.components.buoyNode.OnUpdate then
    self.components.buoyNode:OnUpdate(deltaTime)
  end
  if self.components.buoyNodeRight and self.components.buoyNodeRight.OnUpdate then
    self.components.buoyNodeRight:OnUpdate(deltaTime)
  end
  if self.components.playerNode and self.components.playerNode.OnUpdate then
    self.components.playerNode:OnUpdate(deltaTime)
  end
  if self.model:IsLoading() and QQMusicPlayerIns then
    local isReady = QQMusicPlayerIns:IsMusicReady()
    print("QQMusicPlayerCtrl:OnUpdate", isReady)
    if isReady == true then
      self:SetLoading(false)
    end
  end
end

function QQMusicPlayerCtrl:FGUIHandleEvent(eventName)
end

function QQMusicPlayerCtrl:InitComponents()
  self.components.buoyNode = ClassList.QQMusicBuoyNode.new({
    parent = self,
    rootNode = self.view.widgets.m_buoy,
    model = self.model
  })
  self.components.buoyNodeRight = ClassList.QQMusicBuoyNodeRight.new({
    parent = self,
    rootNode = self.view.widgets.m_buoy_right,
    model = self.model
  })
  self.components.playerNode = ClassList.QQMusicPlayNode.new({
    parent = self,
    rootNode = self.view.widgets.m_player,
    model = self.model
  })
  self.components.helpNode = ClassList.QQMusicHelpNode.new({
    parent = self,
    rootNode = self.view.widgets.m_help,
    model = self.model
  })
end

function QQMusicPlayerCtrl:InitCallBacks()
  self.view.widgets.m_mask:setClickPass(true)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_mask, UIEventType_Click, function(obj, context)
    self:OnMaskDown()
  end)
  self.view.widgets.m_mask_right:setClickPass(true)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_mask_right, UIEventType_Click, function(obj, context)
    self:OnMaskDown()
  end)
end

function QQMusicPlayerCtrl:InitData()
  self.model:InitData()
end

function QQMusicPlayerCtrl:OnMaskDown()
  if self.components.buoyNode then
    self.components.buoyNode:OnMaskDown()
  end
  if self.components.buoyNodeRight then
    self.components.buoyNodeRight:OnMaskDown()
  end
  self:HideMask()
  self:HideMaskRight()
end

function QQMusicPlayerCtrl:ShowMask()
  self.view:ShowMask()
end

function QQMusicPlayerCtrl:HideMask()
  self.view:HideMask()
end

function QQMusicPlayerCtrl:ShowMaskRight()
  self.view:ShowMaskRight()
end

function QQMusicPlayerCtrl:HideMaskRight()
  self.view:HideMaskRight()
end

function QQMusicPlayerCtrl:ReqPlayCurrMusic()
  local item = self.model:GetCurMusic()
  if item then
    self:ReqPlayMusic(item.song_id)
  end
end

function QQMusicPlayerCtrl:ReqPlayMusic(musicID)
  self:SendOperaterMsg(self.define.MSG_TYPE.QQT_PLAY, {song_id = musicID})
end

function QQMusicPlayerCtrl:OnPlayMusicBySongId(song_id)
  self.isIdle = false
  self.model:SetCurMusicID(song_id)
  local detail = self.model:GetMusicDetailByID(song_id)
  if detail then
    self:loadAlbumPic(detail)
    self:refreshPlayView()
    self:MediaPlay(detail)
  end
end

function QQMusicPlayerCtrl:ReqTopMusic(musicID)
  self:SendOperaterMsg(self.define.MSG_TYPE.QQT_TOP, {song_id = musicID})
end

function QQMusicPlayerCtrl:OnTopMusic(musicID, cmd)
  if self.model:IsInPlayList(musicID) then
    self:OnSynMusicList(cmd, function()
      self:RefreshMusicList()
    end)
  end
end

function QQMusicPlayerCtrl:ReqRemoveMusic(musicID)
  if not self.model:IsInPlayList(musicID) then
    ShowGameTipsWithoutFilter(GetS(37003))
  end
  self:SendOperaterMsg(self.define.MSG_TYPE.QQT_REMOVE, {song_id = musicID})
end

function QQMusicPlayerCtrl:OnRemoveMusic(musicID, cmd)
  if self.model:IsInPlayList(musicID) then
    self:OnSynMusicList(cmd, function()
      self:RefreshMusicList()
    end)
  end
end

function QQMusicPlayerCtrl:ReqResumeMusic()
  self:SendOperaterMsg(self.define.MSG_TYPE.QQT_RESUME)
end

function QQMusicPlayerCtrl:OnResumeMusic()
  self.model:SetPlaying(true)
  self:ChangePlayState(self.model.PLAYSTATE.PLAY)
end

function QQMusicPlayerCtrl:ReqPauseMusic()
  self:SendOperaterMsg(self.define.MSG_TYPE.QQT_PAUSE)
end

function QQMusicPlayerCtrl:OnPauseMusic()
  self.model:SetPlaying(false)
  self:ChangePlayState(self.model.PLAYSTATE.PAUSE)
end

function QQMusicPlayerCtrl:ReqAddAuth(allow)
  self:SendOperaterMsg(self.define.MSG_TYPE.QQT_ADDAUTHORITY, {state = allow})
end

function QQMusicPlayerCtrl:OnAddAuth(state)
  self.model:SetAllowInsert(state)
  self.view:RefreshAllowInset()
end

function QQMusicPlayerCtrl:ReqNextMusic()
  self:SendOperaterMsg(self.define.MSG_TYPE.QQT_NEXT)
end

function QQMusicPlayerCtrl:ReqChangePlayMode()
  local oldMode = self.model:GetPlayMode()
  local mode = self.model.PLAYMODE.LISTLOOP
  if self.model.PLAYMODE.SEQUENTIAL == oldMode then
    mode = self.model.PLAYMODE.LISTLOOP
  elseif self.model.PLAYMODE.LISTLOOP == oldMode then
    mode = self.model.PLAYMODE.SEQUENTIAL
  end
  self:SendOperaterMsg(self.define.MSG_TYPE.QQT_CHANGEPLAYMODE, {playMode = mode})
end

function QQMusicPlayerCtrl:OnChangePlayMode(mode, cmd)
  local oldMode = self.model:GetPlayMode()
  self.model:SetPlayMode(mode)
  self:OnSynMusicList(cmd, function()
    self:RefreshMusicList()
    self.view:RefreshPlayMode()
  end)
end

function QQMusicPlayerCtrl:ReqQuit()
  self:SendOperaterMsg(self.define.MSG_TYPE.QQT_QUIT)
end

function QQMusicPlayerCtrl:OnQuit()
  self:OnStopMusic()
  self.model:ResetData()
  self.view:ResetUI()
  self.playQueue = {}
  self.isIdle = true
  self.buttonNextKey = nil
  self.curPlayData = {}
  GetInst("QQMusicPlayerManager"):HideUI()
end

function QQMusicPlayerCtrl:ReqSwitch(open)
  self:SendOperaterMsg(self.define.MSG_TYPE.QQT_OPEN, {isOpen = open})
end

function QQMusicPlayerCtrl:OnSwitch(isOpen)
  if isOpen == false then
    local openStatus = GetInst("QQMusicPlayerManager"):GetOpenStatus()
    GetInst("QQMusicPlayerManager"):SetOpenStatus(2, true)
    if self:IsClientPlayer() and ClientCurGame and ClientCurGame:isInGame() then
      self:OnQuit()
      if openStatus ~= 2 and GetInst("QQMusicPlayerManager"):IsMusicPlayerOpened() then
        MessageBox(4, GetS(37030), function()
        end)
      end
    else
      self:OnQuit()
    end
  else
    GetInst("QQMusicPlayerManager"):StandReportEventWithParam("SUAPENSION_WINDOW", "SettingOpenPlayer", "view")
    GetInst("QQMusicPlayerManager"):SetOpenStatus(1, true)
  end
end

function QQMusicPlayerCtrl:OnStopMusic()
  self.model:SetPlaying(false)
  self:ChangePlayState(self.model.PLAYSTATE.STOP)
  self.curPlayData = {}
end

function QQMusicPlayerCtrl:ChangePlayState(state, startPos)
  self.model:SetPlayState(state)
  self:RefreshViewByPlayState(startPos)
end

function QQMusicPlayerCtrl:RefreshViewByPlayState(startPos)
  local state = self.model:GetPlayState()
  self:refreshPlayView(startPos)
  if state == self.model.PLAYSTATE.PLAY then
    self:refreshAlbumPic()
    self:RefreshMusicList()
  elseif state == self.model.PLAYSTATE.PAUSE then
    self:RefreshMusicList()
  elseif state == self.model.PLAYSTATE.STOP then
    self.view:RefreshRecord()
  end
end

function QQMusicPlayerCtrl:refreshPlayView(startPos)
  local info = self.model:GetCurMusic()
  local state = self.model:GetPlayState()
  local PLAYSTATE = self.model.PLAYSTATE
  if info and startPos and startPos ~= 0 then
    info.startPos = startPos
  end
  self.view:refreshPlayStateView(info, state, PLAYSTATE)
end

function QQMusicPlayerCtrl:loadAlbumPic(info)
  if info and info.song_id then
    local filePath = self:GetMusicPhotoFileName(info.song_id)
    if not gFunc_isFileExist(filePath) then
      self:DownloadAlbumPic(info, filePath)
    else
      self:refreshAlbumPic()
    end
  end
end

function QQMusicPlayerCtrl:refreshAlbumPic()
  local info = self.model:GetCurMusic()
  if info and info.song_id then
    local filePath = self:GetMusicPhotoFileName(info.song_id)
    if gFunc_isFileExist(filePath) then
      self.view:RefreshRecord(filePath)
    else
    end
  end
end

function QQMusicPlayerCtrl:OpenMusicPlayer()
  if not self.isLoadRecent then
    self:LoadRecentPlay()
  end
  self.view:OpenMusicPlayer()
end

function QQMusicPlayerCtrl:M_playerButtonReturnClick(obj, context)
  if self.view:isSearchViewShow() then
    self.components.playerNode:OnSearchClose()
  else
    self.view:HideMusicPlayer()
    GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "Exit", "click")
  end
end

function QQMusicPlayerCtrl:M_playerButtonPlayClick()
  local state = self.model:GetPlayState()
  if state == self.model.PLAYSTATE.PLAY then
    self:ReqPauseMusic()
    GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "Pause", "click")
  else
    if self.model:IsMusicListEmpty() then
      ShowGameTipsWithoutFilter(GetS(37004))
      return
    elseif state == self.model.PLAYSTATE.PAUSE then
      self:ReqResumeMusic()
    else
      self:ReqPlayCurrMusic()
    end
    GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "Play", "click")
  end
end

function QQMusicPlayerCtrl:M_playerButtonNextClick()
  if self.model:IsMusicListEmpty() then
    return
  end
  if nil ~= self.buttonNextKey then
    ShowGameTipsWithoutFilter(GetS(100980))
    return
  else
    self.buttonNextKey = GetInst("MiniUIScheduler"):regGloabel(function()
      GetInst("MiniUIScheduler"):unreg(self.buttonNextKey)
      self.buttonNextKey = nil
    end, self.define.BUTTON_INTERVAL, 1, nil, false)
  end
  self:ReqNextMusic()
  GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "NextSong", "click")
end

function QQMusicPlayerCtrl:RefreshMusicList(loading)
  local currentType = self.model:GetListType()
  self.view:RefreshMusicList(currentType, loading)
end

function QQMusicPlayerCtrl:RefreshLeftList()
  local currentType = self.model:GetListType()
  self.view:RefreshLeftList(currentType)
end

function QQMusicPlayerCtrl:LoadRecentPlay()
  local path = self:GetRecentFilePath()
  local isSuccuess, data = self:ReadFile(path)
  if isSuccuess and data then
    local musicList = {}
    for k, v in ipairs(data or {}) do
      if v.unplayable_code then
        v.playable = v.unplayable_code == 0 and 1 or 0
      end
      table.insert(musicList, v.song_id)
    end
    local addVal = 3
    GetInst("QQMusicPlayerManager"):GetMusicDetail(musicList or {}, function(ret)
      self:RespDetailRecent(ret)
    end, {plugin_from = 1, add = addVal})
  end
end

function QQMusicPlayerCtrl:RespDetailRecent(ret)
  local isSuccuess = true
  if ret == nil then
    isSuccuess = false
  end
  if ret.code ~= 0 then
    isSuccuess = false
  end
  if not isSuccuess then
    return
  end
  self.isLoadRecent = true
  if ret.data and ret.data.list then
    self.model:SetMusicList(self.model.LISTTYPE.NEAR, ret.data.list)
  end
  self:RefreshMusicList()
end

function QQMusicPlayerCtrl:SaveRecentPlay()
  local data = self.model:GetMusicList(self.model.LISTTYPE.NEAR)
  if data then
    self:WriteFile(self:GetRecentFilePath(), data)
  end
end

function QQMusicPlayerCtrl:GetRecentFilePath()
  local uin = AccountManager:getUin() or get_default_uin()
  return "data/u" .. uin .. "recentmusic.plist"
end

function QQMusicPlayerCtrl:WriteFile(filepath, tabledata)
  if filepath and tabledata == nil then
    return
  end
  local jsonStr = JSON:encode(tabledata)
  gFunc_writeTxtFile(filepath, jsonStr)
end

function QQMusicPlayerCtrl:ReadFile(filepath)
  local s_ = gFunc_readTxtFile(filepath)
  if s_ == "" then
    return false, nil
  end
  local ret, data = pcall(JSON.decode, JSON, s_)
  return ret, data
end

function QQMusicPlayerCtrl:OnButtonVoice()
  local vol = self.model:GetVolume()
  local uin = AccountManager:getUin() or get_default_uin()
  if QQMusicPlayerIns then
    QQMusicPlayerIns:SetMusicVolume(vol, uin)
  end
end

function QQMusicPlayerCtrl:OnClickLeftItem(currentType)
  self.model:SetListType(currentType)
  if self.model.LISTTYPE.MUSIC == currentType then
  elseif self.model.LISTTYPE.RECOMMEND == currentType then
    self:RefreshMusicList()
  elseif self.model.LISTTYPE.NEAR == currentType then
  end
end

function QQMusicPlayerCtrl:OnClickHelp()
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(37001),
    textContent = GetS(37005)
  })
end

function QQMusicPlayerCtrl:SetRecommendList(list)
  self.model:SetMusicList(self.model.LISTTYPE.RECOMMEND, list, true)
end

function QQMusicPlayerCtrl:SetSearchList(data)
  self.model:SetMusicList(self.model.LISTTYPE.SEARCH, data, true)
end

function QQMusicPlayerCtrl:OnSelectMusic(item)
  if item == nil then
    return
  end
  if item.playable ~= 1 then
    return
  end
  local list = self.model:GetMusicList(self.model.LISTTYPE.MUSIC)
  if 15 <= #list then
    ShowGameTipsWithoutFilter(GetS(37006))
    return
  end
  if self.model:IsInPlayList(item.song_id) then
    ShowGameTipsWithoutFilter(GetS(37007))
    return
  end
  local uin = AccountManager:getUin() or get_default_uin()
  if self:IsClientPlayer() then
    if not GetInst("QQMusicPlayerManager"):GetIsAllowAddMusic() then
      ShowGameTipsWithoutFilter(GetS(37008))
      return
    end
    local ucount = 0
    for k, item in ipairs(list) do
      if QQMusicPlayerIns and QQMusicPlayerIns:getUinById(item.song_id) == uin then
        ucount = ucount + 1
      end
    end
    if 3 <= ucount then
      ShowGameTipsWithoutFilter(GetS(37009))
      return
    end
  end
  self:ReqAddMusic(item.song_id)
end

function QQMusicPlayerCtrl:ReqAddMusic(id)
  self:SendOperaterMsg(self.define.MSG_TYPE.QQT_ADD, {song_id = id})
end

function QQMusicPlayerCtrl:createMusicItem(item)
  local newitem = {}
  newitem.song_id = item.song_id
  newitem.song_name = item.song_name
  newitem.singer_name = item.singer_name
  newitem.song_play_time = item.song_play_time
  newitem.playable = item.playable
  newitem.album_pic = item.album_pic
  return newitem
end

function QQMusicPlayerCtrl:OnAddMusic(song_id, cmd)
  self:GetMusicDetailInfo(song_id, function(item)
    if not item then
      return
    end
    self:OnSynMusicList(cmd, function()
      self:RefreshLeftList()
      self:RefreshMusicList()
    end)
    local currentType = self.model:GetListType()
    if self.model.LISTTYPE.MUSIC == currentType then
    elseif self.model.LISTTYPE.RECOMMEND == currentType then
      GetInst("QQMusicPlayerManager"):StandReportEventWithParam("RECOMMEND_MUSIC_LIST", "AddSong", "click")
    elseif self.model.LISTTYPE.NEAR == currentType then
      GetInst("QQMusicPlayerManager"):StandReportEventWithParam("RECENTLY_PLAYED_LIST", "AddSong", "click")
    elseif self.model.LISTTYPE.SEARCH == currentType then
      GetInst("QQMusicPlayerManager"):StandReportEventWithParam("SEARCH_RESULT_LIST", "AddSong", "click")
    end
    if GetInst("QQMusicPlayerManager"):GetOpenStatus() == 1 and GetInst("MiniClubPlayerManager") and not GetInst("MiniClubPlayerManager"):IsOpen() and cmd.uin == AccountManager:getUin() then
      ShowGameTipsWithoutFilter(GetS(37010))
    end
    if QQMusicPlayerIns and QQMusicPlayerIns:getUinById(song_id) == AccountManager:getUin() then
      self.model:AddRecentPlay(item)
      self:SaveRecentPlay()
    end
  end)
end

function QQMusicPlayerCtrl:SearchMusic(text)
  if text == nil or text == "" then
    if self.model.LISTTYPE.SEARCH ~= self.model:GetListType() then
      self.oldListType = self.model:GetListType()
    end
    self.model:SetListType(self.model.LISTTYPE.SEARCH)
    self:ResetSearchList()
    self:RefreshMusicList()
    return
  end
  local strlen, bdef = getStringLength(text, 30)
  if bdef then
    text = string.sub(text, 1, strlen)
  end
  local oldText = self.model:GetSearchText()
  if oldText == text then
    if self.model:GetListType() == self.model.LISTTYPE.SEARCH then
      return
    end
    if self.model.LISTTYPE.SEARCH ~= self.model:GetListType() then
      self.oldListType = self.model:GetListType()
    end
    self.model:SetListType(self.model.LISTTYPE.SEARCH)
    self:RefreshMusicList()
    return
  end
  if self.model.LISTTYPE.SEARCH ~= self.model:GetListType() then
    self.oldListType = self.model:GetListType()
  end
  self.model:SetListType(self.model.LISTTYPE.SEARCH)
  self.model:SetSearchText(text)
  self:ResetSearchList()
  ShowLoadLoopFrame(true, "QQMusicPlayerCtrl:SearchMusic")
  self:GetSearchList(text)
end

function QQMusicPlayerCtrl:ResetSearchList()
  self.model:ClearSearchList()
  self:RefreshMusicList(true)
end

function QQMusicPlayerCtrl:isUrlExpire(detail)
  if detail.expire_time and detail.expire_time > os.time() then
    return false
  end
  return true
end

function QQMusicPlayerCtrl:SendOperaterMsg(type, data)
  print("QQMusicPlayerCtrl:SendOperaterMsg", type, data)
  if QQMusicPlayerIns == nil then
    return
  end
  local myUin = AccountManager and AccountManager:getUin() or 0
  if type == self.define.MSG_TYPE.QQT_PLAY then
    if data and data.song_id then
      QQMusicPlayerIns:PlayMusicById(data.song_id, myUin)
    end
  elseif type == self.define.MSG_TYPE.QQT_ADD then
    if data and data.song_id then
      QQMusicPlayerIns:AddMusicById(data.song_id, myUin)
    end
  elseif type == self.define.MSG_TYPE.QQT_REMOVE then
    if data and data.song_id then
      QQMusicPlayerIns:RemoveMusicById(data.song_id, myUin)
    end
  elseif type == self.define.MSG_TYPE.QQT_PAUSE then
    QQMusicPlayerIns:PausePlayingMusic(myUin)
  elseif type == self.define.MSG_TYPE.QQT_RESUME then
    QQMusicPlayerIns:ResumePlayingMusic(myUin)
  elseif type == self.define.MSG_TYPE.QQT_ADDAUTHORITY then
    if data and data.state ~= nil then
      QQMusicPlayerIns:SetALLUserAddAuthority(data.state, myUin)
    end
  elseif type == self.define.MSG_TYPE.QQT_NEXT then
    QQMusicPlayerIns:PlayNext(myUin)
  elseif type == self.define.MSG_TYPE.QQT_CHANGEPLAYMODE then
    if data and data.playMode then
      QQMusicPlayerIns:ChangePlayMode(data.playMode, myUin)
    end
  elseif type == self.define.MSG_TYPE.QQT_QUIT then
    QQMusicPlayerIns:Quit()
  elseif type == self.define.MSG_TYPE.QQT_OPEN then
    if data and data.isOpen ~= nil then
      QQMusicPlayerIns:Open(data.isOpen, myUin)
    end
  elseif type == self.define.MSG_TYPE.QQT_TOP and data and data.song_id then
    QQMusicPlayerIns:TopMusicById(data.song_id, myUin)
  end
end

function QQMusicPlayerCtrl:RecvOperaterMsg(cmd)
  if cmd == nil then
    return
  end
  print("QQMusicPlayerCtrl:RecvOperaterMsg", cmd.type)
  if cmd.type == self.define.MSG_TYPE.QQT_PLAY then
    self:ChangePlayState(self.model.PLAYSTATE.PLAY)
    table.insert(self.playQueue, cmd)
  elseif cmd.type == self.define.MSG_TYPE.QQT_ADD then
    self:OnAddMusic(cmd.musicId, cmd)
  elseif cmd.type == self.define.MSG_TYPE.QQT_REMOVE then
    self:OnRemoveMusic(cmd.musicId, cmd)
  elseif cmd.type == self.define.MSG_TYPE.QQT_PAUSE then
    self:OnPauseMusic()
  elseif cmd.type == self.define.MSG_TYPE.QQT_RESUME then
    self:OnResumeMusic()
  elseif cmd.type == self.define.MSG_TYPE.QQT_ADDAUTHORITY then
    self:OnAddAuth(cmd.state)
  elseif cmd.type == self.define.MSG_TYPE.QQT_STOP then
    self:OnStopMusic()
  elseif cmd.type == self.define.MSG_TYPE.QQT_CHANGEPLAYMODE then
    self:OnChangePlayMode(cmd.playMode, cmd)
  elseif cmd.type == self.define.MSG_TYPE.QQT_BROADCAST then
    self:OnMusicStateBroadcast(cmd)
  elseif cmd.type == self.define.MSG_TYPE.QQT_ENCODE_RESULT then
    self:OnEncodeResult(cmd.musicId)
  elseif cmd.type == self.define.MSG_TYPE.QQT_QUIT then
    self:OnQuit()
    GetInst("QQMusicPlayerManager"):SetOpenStatus(nil)
  elseif cmd.type == self.define.MSG_TYPE.QQT_OPEN then
    self:OnSwitch(cmd.isOpen)
    SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionMusicPlayerTitle", cmd.isOpen and 37039 or 37038)
  elseif cmd.type == self.define.MSG_TYPE.QQT_TOP then
    self:OnTopMusic(cmd.musicId, cmd)
  end
end

function QQMusicPlayerCtrl:ExecutePlayQueue()
  if self.isIdle == false then
    return
  end
  if #self.playQueue == 0 then
    self.isIdle = true
    return
  end
  local lastData = self.playQueue[#self.playQueue]
  if lastData.type == self.define.MSG_TYPE.QQT_PLAY or lastData.type == self.define.MSG_TYPE.QQT_BROADCAST then
    local isInList = self.model:IsInPlayList(lastData.musicId)
    if not isInList then
      return
    end
  end
  local data = table.remove(self.playQueue)
  self.playQueue = {}
  if data.type == self.define.MSG_TYPE.QQT_PLAY or data.type == self.define.MSG_TYPE.QQT_BROADCAST then
    self.curPlayData = data
    self:OnPlayMusicBySongId(data.musicId)
  else
    self.isIdle = true
  end
end

function QQMusicPlayerCtrl:OnSynMusicList(data, callback)
  if data == nil then
    if callback then
      callback()
    end
    return
  end
  if data.musicList == nil then
    if callback then
      callback()
    end
    return
  end
  
  local function synMusicList()
    self.model:ClearMusicList()
    for k, songid in ipairs(data.musicList) do
      local detail = self.model:GetMusicDetailByID(songid)
      if detail then
        local newitem = self:createMusicItem(detail)
        self.model:AddMusicToPlayList(newitem)
      end
    end
  end
  
  local id_list = self.model:filterRequestMusicId(data.musicList)
  if #id_list == 0 then
    synMusicList()
    if callback then
      callback()
    end
    return
  end
  self:ReqMusicListDetail(id_list, function()
    synMusicList()
    if callback then
      callback()
    end
  end)
end

function QQMusicPlayerCtrl:OnMusicStateBroadcast(data)
  GetInst("QQMusicPlayerManager"):SetOpenStatus(data.isOpen and 1 or 2, true, true)
  self.model:SetAllowInsert(data.state)
  self.model:SetPlayMode(data.playMode)
  self.view:RefreshPlayerNodeAllowInset()
  self.view:RefreshPlayMode()
  self:ChangePlayState(self.model.PLAYSTATE.STOP)
  if data.musicList and #data.musicList > 0 then
    self:OnSynMusicList(data, function()
      if data.musicId > 0 then
        local detail = self.model:GetMusicDetailByID(data.musicId)
        if detail == nil then
          return
        end
        table.insert(self.playQueue, data)
        if data.isPaused then
          self:ChangePlayState(self.model.PLAYSTATE.PAUSE)
        else
          self:ChangePlayState(self.model.PLAYSTATE.PLAY)
        end
      end
    end)
  end
  self.view:RefreshEnterRoom()
end

function QQMusicPlayerCtrl:TransCodeAndPlayMusic(savePath, fileFormat, song_id)
  local result = GetInst("QQMusicPlayerManager"):TransCodeAndPlayMusic(savePath, fileFormat, song_id, function(...)
    self:OnEncodeResult(...)
  end)
  if result ~= 0 then
    ShowGameTipsWithoutFilter(GetS(37011) .. tostring(result))
    self.isIdle = true
    self:SetLoading(false)
  else
    self.define.currEncodeSongId = song_id
    self.define.currEncodeTime = os.time()
  end
  return result
end

function QQMusicPlayerCtrl:OnEncodeResult(iRet, song_id, destPath)
  print("QQMusicPlayerCtrl:OnEncodeResult", iRet, song_id, destPath, gFunc_isFileExist(destPath), self.define.currEncodeSongId, #self.playQueue)
  self.isIdle = true
  if self.define.currEncodeSongId == song_id then
    if #self.playQueue == 0 then
      if iRet == 0 and gFunc_isFileExist(destPath) then
        self:PlayMusicOperate(destPath, 1)
      else
        self:PlayMusicOperateError(destPath, 1)
      end
    else
      self:SetLoading(false)
    end
  else
    self:SetLoading(false)
  end
  if self.define.currEncodeTime then
    local costTime = os.time() - self.define.currEncodeTime
    self.define.currEncodeTime = nil
    print("QQMusicPlayerCtrl:OnEncodeResult costtime:", costTime)
  end
  self.define.currEncodeSongId = nil
end

function QQMusicPlayerCtrl:GetMusicDetailInfo(song_id, callback)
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

function QQMusicPlayerCtrl:PlayMuiscByUrl(detail)
  if detail == nil then
    self.isIdle = true
    return
  end
  local url = detail.song_play_url
  if url == nil or url == "" then
    print("PlayMuiscByUrl url err:", tostring(url))
    self.isIdle = true
    return
  end
  local format = self:GetFormat(detail.song_play_url)
  if format == ".mp3" then
    self:PlayMusicOperate(detail.song_play_url, 0)
    self.isIdle = true
    return
  elseif format == ".m4a" then
    local savePath = "data/http/qqmusic/" .. tostring(detail.song_id)
    local oggPath = savePath .. ".ogg"
    local m4aPath = savePath .. ".m4a"
    local existM4aFile = gFunc_isStdioFileExist(m4aPath)
    if not existM4aFile and gFunc_isStdioFileExist(oggPath) then
      self:PlayMusicOperate(oggPath, 1)
      self.isIdle = true
      return
    end
    if existM4aFile then
      self:TransCodeAndPlayMusic(savePath, format, detail.song_id)
      return
    else
      local function _callback(data, val)
        if val == 0 then
          if data and data.savePath then
            self:TransCodeAndPlayMusic(data.savePath, data.fileFormat, detail.song_id)
          end
        else
          ShowGameTipsWithoutFilter(GetS(37011) .. "," .. tostring(val))
          local qmCtrl = GetInst("MiniUIManager"):GetCtrl("QQMusicPlayer")
          if qmCtrl then
            qmCtrl.isIdle = true
            qmCtrl:SetLoading(false)
          end
        end
      end
      
      GetInst("QQMusicPlayerManager"):DownloadQQMusic(detail.song_id, url, _callback)
      return
    end
  end
  return
end

function QQMusicPlayerCtrl:GetFormat(url)
  local ret = string.find(url or "", ".m4a?", 1, true)
  if ret then
    return ".m4a"
  end
  return ".mp3"
end

function QQMusicPlayerCtrl:DownloadAlbumPic(info, filePath)
  local function downloadFinish(userdata, retVal)
    if retVal == 0 then
      if userdata and gFunc_isStdioFileExist(userdata.filePath) then
        gFunc_renameStdioPath(userdata.filePath, filePath)
      end
      self:refreshAlbumPic()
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
  end
end

function QQMusicPlayerCtrl:GetMusicPhotoFileName(song_id)
  return g_photo_root .. "qqmusic_" .. tostring(song_id) .. ".jpg_"
end

function QQMusicPlayerCtrl:RequestRecommendList(request_list, callback)
  if request_list and 0 < #request_list then
    self:ReqMusicListDetail(request_list, function(ret)
      if callback then
        callback(ret)
      end
      self:RefreshMusicList()
    end, true)
  end
end

function QQMusicPlayerCtrl:GetSearchList(str)
  if GetInst("QQMusicPlayerManager") then
    local data = self.model:GetMusicList(self.model.LISTTYPE.SEARCH)
    if data and (data.count < data.total_count or 0 == data.total_count) then
      local page = math.floor(data.count / 20) + 1
      GetInst("QQMusicPlayerManager"):GetMusicSearch(str, page, 20, function(ret, user_data)
        self:respSearchList(ret, user_data)
      end, {plugin_from = 1})
    end
  end
end

function QQMusicPlayerCtrl:respSearchList(ret, user_data)
  ShowLoadLoopFrame(false)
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
    self:SetSearchList(ret.data)
  end
  if self.model:GetListType() == self.model.LISTTYPE.SEARCH then
    self:RefreshMusicList()
  end
end

function QQMusicPlayerCtrl:ReqMusicListDetail(id_or_list, callback, isRecommend)
  if GetInst("QQMusicPlayerManager") and id_or_list then
    local addVal
    if isRecommend then
      addVal = 2
    end
    local typename = type(id_or_list)
    if typename == "table" then
      GetInst("QQMusicPlayerManager"):GetMusicDetail(id_or_list, function(ret)
        self:RespMusicListDetail(ret)
        if callback then
          callback(ret)
        end
      end, {plugin_from = 1, add = addVal})
    else
      if QQMusicPlayerIns and QQMusicPlayerIns:getUinById(id_or_list) == AccountManager:getUin() and not isRecommend then
        addVal = 1
      end
      GetInst("QQMusicPlayerManager"):GetMusicDetailById(id_or_list, function(song_id, detail)
        self.model:AddDetailMusic(detail)
        if callback then
          callback()
        end
      end, {plugin_from = 1, add = addVal})
    end
  end
end

function QQMusicPlayerCtrl:RespMusicListDetail(ret)
  local isSuccuess = true
  if ret == nil then
    ShowGameTipsWithoutFilter(GetS(37), 3)
    isSuccuess = false
  end
  if ret.code ~= 0 then
    isSuccuess = false
  end
  if not isSuccuess then
    return
  end
  if ret.data and ret.data.list then
    self.model:AddDetailMusicList(ret.data.list)
  end
end

function QQMusicPlayerCtrl:StandReportEvent(cID, oID, event, eventTb)
  local sceneID = "49"
  standReportEvent(sceneID, cID, oID, event, eventTb)
end

function QQMusicPlayerCtrl:IsControlAuth()
  local mode = GetInst("QQMusicPlayerManager"):GetGameMode()
  if 3 == mode then
    if GetInst("QQMusicPlayerManager"):IsCloudServerRoomRuleOwner() then
      return true
    else
      return false
    end
  elseif 2 == mode then
    if IsRoomOwner() then
      return true
    else
      return false
    end
  elseif 1 == mode then
    return true
  end
  return false
end

function QQMusicPlayerCtrl:IsShowInsertUI()
  return GetInst("QQMusicPlayerManager"):IsShowInsertUI()
end

function QQMusicPlayerCtrl:IsOperateInsertUIAuth()
  return GetInst("QQMusicPlayerManager"):IsAllowChangeAuthAddMusic()
end

function QQMusicPlayerCtrl:IsInsertAuth()
  local mode = GetInst("QQMusicPlayerManager"):GetGameMode()
  if 1 == mode then
    return true
  elseif 2 == mode then
    if IsRoomOwner() then
      return true
    else
      return self.model:GetAllowInsert()
    end
  elseif 3 == mode then
    if GetInst("QQMusicPlayerManager"):IsCloudServerRoomRuleOwner() then
      return true
    else
      return self.model:GetAllowInsert()
    end
  end
end

function QQMusicPlayerCtrl:IsClientPlayer()
  local mode = GetInst("QQMusicPlayerManager"):GetGameMode()
  if mode == 2 then
    if IsRoomOwner() then
      return false
    else
      return true
    end
  elseif mode == 3 then
    if GetInst("QQMusicPlayerManager"):IsCloudServerRoomRuleOwner() then
      return false
    else
      return true
    end
  end
  return false
end

function QQMusicPlayerCtrl:MediaPlay(detail)
  self:SetLoading(true)
  if GetClientInfo():isPC() then
    self:PlayMuiscByUrl(detail)
  else
    self:PlayMusicOperate(detail.song_play_url, 1)
    self.isIdle = true
  end
end

function QQMusicPlayerCtrl:PlayMusicOperate(url, type)
  local startPos = 0
  print("QQMusicPlayerCtrl:PlayMusicOperate", self.curPlayData)
  if self.model:GetPlayState() == self.model.PLAYSTATE.PAUSE then
    if QQMusicPlayerIns then
      QQMusicPlayerIns:PlayMusicOperate(url, type, startPos)
    end
    self.model:SetPlaying(true)
    self:ChangePlayState(self.model.PLAYSTATE.PLAY, startPos)
    if QQMusicPlayerIns then
      QQMusicPlayerIns:PauseMusicOperate()
    end
    self.model:SetPlaying(false)
    self:ChangePlayState(self.model.PLAYSTATE.PAUSE)
  elseif self.model:GetPlayState() == self.model.PLAYSTATE.PLAY then
    if QQMusicPlayerIns then
      QQMusicPlayerIns:PlayMusicOperate(url, type, startPos)
    end
    self.model:SetPlaying(true)
    self:RefreshViewByPlayState(startPos)
    if self.view then
      self.view:OnChangeMusic()
    end
  elseif self.model:GetPlayState() == self.model.PLAYSTATE.STOP then
    self.model:SetPlaying(false)
    self:RefreshViewByPlayState()
  end
end

function QQMusicPlayerCtrl:PlayMusicOperateError(url, type)
  self:SetLoading(false)
  if self.model:GetPlayState() == self.model.PLAYSTATE.PAUSE then
    self.model:SetPlaying(false)
    self:ChangePlayState(self.model.PLAYSTATE.PAUSE)
  elseif self.model:GetPlayState() == self.model.PLAYSTATE.PLAY then
    self.model:SetPlaying(true)
    self:RefreshViewByPlayState()
  elseif self.model:GetPlayState() == self.model.PLAYSTATE.STOP then
    self.model:SetPlaying(false)
    self:RefreshViewByPlayState()
  end
end

function QQMusicPlayerCtrl:IsMusicListEmpty()
  return self.model:IsMusicListEmpty()
end

function QQMusicPlayerCtrl:SetLoading(state)
  self.model:SetLoading(state)
  self.view:SetLoading(state)
  self:RefreshMusicList()
end

function QQMusicPlayerCtrl:ShowRoomBuoy()
  self.view:ShowRoomBuoy()
end

function QQMusicPlayerCtrl:HideRoomBuoy()
  self.view:HideRoomBuoy()
end

function QQMusicPlayerCtrl:GetIsAllowAddMusic()
  return GetInst("QQMusicPlayerManager"):GetIsAllowAddMusic()
end

function QQMusicPlayerCtrl:GetOpenStatus()
  return GetInst("QQMusicPlayerManager"):GetOpenStatus()
end

function QQMusicPlayerCtrl:OnLeaderRefreshNotify()
  self.view:OnLeaderRefreshNotify()
end

function QQMusicPlayerCtrl:IsCanShowBuoy()
  return self:GetIsAllowAddMusic() or not self:IsClientPlayer()
end

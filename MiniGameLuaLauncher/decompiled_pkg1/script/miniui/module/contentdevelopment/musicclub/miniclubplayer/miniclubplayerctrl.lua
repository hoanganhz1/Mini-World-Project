local MiniClubPlayerCtrl = Class("MiniClubPlayerCtrl", ClassList.UIBaseCtrl)

function MiniClubPlayerCtrl:Create(param)
  return ClassList.MiniClubPlayerCtrl.new(param)
end

function MiniClubPlayerCtrl:Init(param)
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
    QQT_OPEN = 13
  }
  self.define.preloadRunning = false
  self.define.BUTTON_INTERVAL = 1
end

function MiniClubPlayerCtrl:Start()
  self:InitData()
  self:LoadRecentPlay()
  self.view:GetMusicPlayer()
  self:InitComponents()
  self.view:InitUI(self.components)
  self:InitCallBacks()
  self.playQueue = {}
  self.isIdle = true
  self.curPlayData = {}
  if not self.schedulerKey then
    self.lastTime = os.time()
    local comp = self.view.root:getChild("m_player")
    self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(comp, function()
      self:DoUpdate()
    end, 0.1, 864000000, nil, false)
  end
end

function MiniClubPlayerCtrl:Refresh()
  self:RefreshMusicList(true)
  self:RefreshLeftList()
  if GetInst("MiniClubPlayerManager") then
    GetInst("MiniClubPlayerManager"):refreshBkgMusic()
  end
  self:SetMediaVolume()
  self.view:HideMusicPlayer()
end

function MiniClubPlayerCtrl:UpdatePlayModeNode()
  if GetInst("musicLibraryManager") then
    local playMode = GetInst("musicLibraryManager"):ReadUserData().playMode
    if playMode then
      self:SendOperaterMsg(self.define.MSG_TYPE.QQT_CHANGEPLAYMODE, {playMode = playMode, isPreset = true})
    end
  end
end

function MiniClubPlayerCtrl:UpdateAddAuth()
  if self:IsShowInsertUI() and GetInst("musicLibraryManager") then
    local data = GetInst("musicLibraryManager"):ReadUserData()
    if data.bCanChooseSong ~= nil then
      self.model:SetAllowInsert(not data.bCanChooseSong)
      self:ReqAddAuth(not data.bCanChooseSong)
    end
  end
end

function MiniClubPlayerCtrl:AddPresetList()
  if GetInst("musicLibraryManager") then
    local data = GetInst("musicLibraryManager"):ReadUserData()
    data.presetSongList = data.presetSongList or {}
    local comp = self.view.root:getChild("m_player")
    for i, v in ipairs(data.presetSongList) do
      GetInst("MiniUIScheduler"):regPrivate(comp, function()
        self:SendOperaterMsg(self.define.MSG_TYPE.QQT_ADD, {
          song_id = v.song_id
        })
      end, 0, 0, 0.1 * i, false)
    end
  end
end

function MiniClubPlayerCtrl:SetMediaVolume(val)
  val = val or self.model:GetVolume()
  if 0 <= val and val <= 1 then
    self.model:SetVolume(val)
    self:OnButtonVoice()
  end
end

function MiniClubPlayerCtrl:GetMediaVolume()
  return self.model:GetVolume()
end

function MiniClubPlayerCtrl:Reset()
  if GetClientInfo():isPC() then
    getglobal("PhraseLibraryFrameMask"):Hide()
  end
  if self.components.helpNode and self.components.helpNode.OnRemove then
    self.components.helpNode:OnRemove()
  end
end

function MiniClubPlayerCtrl:DoUpdate()
  local deltaTime = os.time() - self.lastTime
  self:OnUpdate(deltaTime)
  self.lastTime = os.time()
end

function MiniClubPlayerCtrl:OnUpdate(deltaTime)
  self:ExecutePlayQueue()
  if self.components.buoyNode and self.components.buoyNode.OnUpdate then
    self.components.buoyNode:OnUpdate(deltaTime)
  end
  if self.components.playerNode and self.components.playerNode.OnUpdate then
    self.components.playerNode:OnUpdate(deltaTime)
  end
  if self.model:IsLoading() and MiniClubMusicIns then
    local isReady = MiniClubMusicIns:IsMusicReady()
    print("MiniClubPlayerCtrl:OnUpdate", isReady)
    if isReady == true then
      self:SetLoading(false)
    end
  end
end

function MiniClubPlayerCtrl:FGUIHandleEvent(eventName)
end

function MiniClubPlayerCtrl:InitComponents()
  self.components.buoyNode = ClassList.QQMusicBuoyNode.new({
    parent = self,
    rootNode = self.view.widgets.m_buoy,
    model = self.model
  })
  self.components.playerNode = ClassList.MiniClubPlayNode.new({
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

function MiniClubPlayerCtrl:InitCallBacks()
  self.view.widgets.m_mask:setClickPass(true)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_mask, UIEventType_Click, function(obj, context)
    self:OnMaskDown()
  end)
end

function MiniClubPlayerCtrl:InitData()
  self.model:InitData()
end

function MiniClubPlayerCtrl:OnMaskDown()
  if self.components.buoyNode then
    self.components.buoyNode:OnMaskDown()
  end
  self:HideMask()
end

function MiniClubPlayerCtrl:ShowMask()
  self.view:ShowMask()
end

function MiniClubPlayerCtrl:HideMask()
  self.view:HideMask()
end

function MiniClubPlayerCtrl:ReqPlayCurrMusic()
  local item = self.model:GetCurMusic()
  if item then
    self:ReqPlayMusic(item.song_id)
  end
end

function MiniClubPlayerCtrl:ReqPlayMusic(musicID)
  self:SendOperaterMsg(self.define.MSG_TYPE.QQT_PLAY, {song_id = musicID})
end

function MiniClubPlayerCtrl:OnPlayMusicBySongId(song_id)
  self.isIdle = false
  self.model:SetCurMusicID(song_id)
  local detail = self.model:GetMusicDetailByID(song_id)
  if detail then
    self:loadAlbumPic(detail)
    self:refreshPlayView()
    self:MediaPlay(detail)
    GetInst("MiniClubPlayerManager"):SetMiniClubMsg(false)
  end
end

function MiniClubPlayerCtrl:ReqRemoveMusic(musicID)
  if not self.model:IsInPlayList(musicID) then
    ShowGameTipsWithoutFilter(GetS(37003))
  end
  self:SendOperaterMsg(self.define.MSG_TYPE.QQT_REMOVE, {song_id = musicID})
end

function MiniClubPlayerCtrl:OnRemoveMusic(musicID, cmd)
  if self.model:IsInPlayList(musicID) then
    self:OnSynMusicList(cmd, function()
      self:RefreshMusicList()
    end)
  end
end

function MiniClubPlayerCtrl:ReqResumeMusic()
  self:SendOperaterMsg(self.define.MSG_TYPE.QQT_RESUME)
end

function MiniClubPlayerCtrl:OnResumeMusic()
  self.model:SetPlaying(true)
  self:ChangePlayState(self.model.PLAYSTATE.PLAY)
end

function MiniClubPlayerCtrl:ReqPauseMusic()
  self:SendOperaterMsg(self.define.MSG_TYPE.QQT_PAUSE)
end

function MiniClubPlayerCtrl:OnPauseMusic()
  self.model:SetPlaying(false)
  self:ChangePlayState(self.model.PLAYSTATE.PAUSE)
end

function MiniClubPlayerCtrl:ReqAddAuth(allow)
  self:SendOperaterMsg(self.define.MSG_TYPE.QQT_ADDAUTHORITY, {state = allow})
end

function MiniClubPlayerCtrl:OnAddAuth(state)
  self.model:SetAllowInsert(state)
  self.view:RefreshAllowInset()
end

function MiniClubPlayerCtrl:ReqNextMusic()
  self:SendOperaterMsg(self.define.MSG_TYPE.QQT_NEXT)
end

function MiniClubPlayerCtrl:ReqChangePlayMode()
  local oldMode = self.model:GetPlayMode()
  local mode = self.model.PLAYMODE.LISTLOOP
  if self.model.PLAYMODE.SEQUENTIAL == oldMode then
    mode = self.model.PLAYMODE.LISTLOOP
  elseif self.model.PLAYMODE.LISTLOOP == oldMode then
    mode = self.model.PLAYMODE.SEQUENTIAL
  end
  self:SendOperaterMsg(self.define.MSG_TYPE.QQT_CHANGEPLAYMODE, {playMode = mode})
end

function MiniClubPlayerCtrl:OnChangePlayMode(mode, cmd)
  local oldMode = self.model:GetPlayMode()
  self.model:SetPlayMode(mode)
  self:OnSynMusicList(cmd, function()
    self:RefreshMusicList()
    self.view:RefreshPlayMode()
  end)
end

function MiniClubPlayerCtrl:ReqQuit()
  self:SendOperaterMsg(self.define.MSG_TYPE.QQT_QUIT)
end

function MiniClubPlayerCtrl:OnQuit()
  self:OnStopMusic()
  self.model:ResetData()
  self.view:ResetUI()
  self.playQueue = {}
  self.isIdle = true
  self.buttonNextKey = nil
  self.curPlayData = {}
  GetInst("MiniClubPlayerManager"):HideUI()
end

function MiniClubPlayerCtrl:ReqSwitch(open)
  self:SendOperaterMsg(self.define.MSG_TYPE.QQT_OPEN, {isOpen = open})
end

function MiniClubPlayerCtrl:OnSwitch(isOpen)
  if isOpen == false then
    GetInst("MiniClubPlayerManager"):SetOpenStatus(2, true)
    if self:IsClientPlayer() and ClientCurGame and ClientCurGame:isInGame() then
      self:OnQuit()
      MessageBox(4, GetS(37030), function()
      end)
    else
      self:OnQuit()
    end
  else
    GetInst("MiniClubPlayerManager"):StandReportEventWithParam("SUAPENSION_WINDOW", "SettingOpenPlayer", "view")
    GetInst("MiniClubPlayerManager"):SetOpenStatus(1, true)
  end
end

function MiniClubPlayerCtrl:OnStopMusic()
  self.model:SetPlaying(false)
  self:ChangePlayState(self.model.PLAYSTATE.STOP)
  self.curPlayData = {}
  if not GetClientInfo():isPureServer() then
    if MiniClubMusicIns then
      local nextMusicId = MiniClubMusicIns:GetNextMusicId()
      if not nextMusicId or nextMusicId == 0 then
        GetIWorldConfig():setGameData("musicopen", 1)
        if GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetCtrl("clubMain") then
          GetInst("MiniUIManager"):GetCtrl("clubMain"):PlayMusic()
        end
        self.model:SetCurMusicID(0)
        GetInst("MiniClubPlayerManager"):SetMiniClubMsg(true)
      end
    end
    GetInst("MiniClubInterface"):StopAllMiniClubEffect()
    if GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetCtrl("clubMain") then
      GetInst("MiniUIManager"):GetCtrl("clubMain"):ShowReadyMsg("", false)
    end
  end
end

function MiniClubPlayerCtrl:ChangePlayState(state, startPos)
  self.model:SetPlayState(state)
  self:RefreshViewByPlayState(startPos)
end

function MiniClubPlayerCtrl:RefreshViewByPlayState(startPos)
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

function MiniClubPlayerCtrl:refreshPlayView(startPos)
  local info = self.model:GetCurMusic()
  local state = self.model:GetPlayState()
  local PLAYSTATE = self.model.PLAYSTATE
  if info and startPos and startPos ~= 0 then
    info.startPos = startPos
  end
  self.view:refreshPlayStateView(info, state, PLAYSTATE)
end

function MiniClubPlayerCtrl:loadAlbumPic(info)
  if info and info.song_id then
    local filePath = self:GetMusicPhotoFileName(info.song_id)
    if not gFunc_isFileExist(filePath) then
      self:DownloadAlbumPic(info, filePath)
    else
      self:refreshAlbumPic()
    end
  end
end

function MiniClubPlayerCtrl:refreshAlbumPic()
  local info = self.model:GetCurMusic()
  if info and info.song_id then
    local filePath = self:GetMusicPhotoFileName(info.song_id)
    if gFunc_isFileExist(filePath) then
      self.view:RefreshRecord(filePath)
    else
    end
  end
end

function MiniClubPlayerCtrl:OpenMusicPlayer()
  self.view:OpenMusicPlayer()
end

function MiniClubPlayerCtrl:M_playerButtonReturnClick(obj, context)
  if self.view:isSearchViewShow() then
    self.components.playerNode:OnSearchClose()
  else
    self.view:HideMusicPlayer()
    GetInst("MiniClubPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "Exit", "click")
  end
end

function MiniClubPlayerCtrl:M_playerButtonPlayClick()
  local state = self.model:GetPlayState()
  if state == self.model.PLAYSTATE.PLAY then
    self:ReqPauseMusic()
    GetInst("MiniClubPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "Pause", "click")
  else
    if self.model:IsMusicListEmpty() then
      ShowGameTipsWithoutFilter(GetS(37004))
      return
    elseif state == self.model.PLAYSTATE.PAUSE then
      self:ReqResumeMusic()
    else
      self:ReqPlayCurrMusic()
    end
    GetInst("MiniClubPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "Play", "click")
  end
end

function MiniClubPlayerCtrl:M_playerButtonNextClick()
  if self.model:IsMusicListEmpty() then
    return
  end
  if nil ~= self.buttonNextKey then
    ShowGameTipsWithoutFilter(GetS(100980))
    return
  else
    self.buttonNextKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self.buttonNextKey = nil
    end, self.define.BUTTON_INTERVAL, 1, nil, false)
  end
  self:ReqNextMusic()
  GetInst("MiniClubPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "NextSong", "click")
end

function MiniClubPlayerCtrl:RefreshMusicList(loading)
  local currentType = self.model:GetListType()
  self.view:RefreshMusicList(currentType, loading)
end

function MiniClubPlayerCtrl:RefreshLeftList()
  local currentType = self.model:GetListType()
  self.view:RefreshLeftList(currentType)
end

function MiniClubPlayerCtrl:LoadRecentPlay()
  local path = self:GetRecentFilePath()
  local isSuccuess, data = self:ReadFile(path)
  if isSuccuess and data then
    for k, v in ipairs(data or {}) do
      if v.unplayable_code then
        v.playable = v.unplayable_code == 0 and 1 or 0
      end
    end
    self.model:SetMusicList(self.model.LISTTYPE.NEAR, data)
  end
end

function MiniClubPlayerCtrl:SaveRecentPlay()
  local data = self.model:GetMusicList(self.model.LISTTYPE.NEAR)
  if data then
    self:WriteFile(self:GetRecentFilePath(), data)
  end
end

function MiniClubPlayerCtrl:GetRecentFilePath()
  local uin = AccountManager:getUin() or get_default_uin()
  return "data/u" .. uin .. "recentmusic.plist"
end

function MiniClubPlayerCtrl:WriteFile(filepath, tabledata)
  if filepath and tabledata == nil then
    return
  end
  local jsonStr = JSON:encode(tabledata)
  gFunc_writeTxtFile(filepath, jsonStr)
end

function MiniClubPlayerCtrl:ReadFile(filepath)
  local s_ = gFunc_readTxtFile(filepath)
  if s_ == "" then
    return false, nil
  end
  local ret, data = pcall(JSON.decode, JSON, s_)
  return ret, data
end

function MiniClubPlayerCtrl:OnButtonVoice()
  local vol = self.model:GetVolume()
  local uin = AccountManager:getUin() or get_default_uin()
  if MiniClubMusicIns then
    MiniClubMusicIns:SetMusicVolume(vol, uin)
  end
end

function MiniClubPlayerCtrl:OnClickLeftItem(currentType)
  self.model:SetListType(currentType)
  if self.model.LISTTYPE.MUSIC == currentType then
  elseif self.model.LISTTYPE.RECOMMEND == currentType then
    self:RequestRecommendList()
  elseif self.model.LISTTYPE.NEAR == currentType then
  end
end

function MiniClubPlayerCtrl:OnClickHelp()
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(37001),
    textContent = GetS(37005)
  })
end

function MiniClubPlayerCtrl:SetRecommendList(list)
  self.model:SetMusicList(self.model.LISTTYPE.RECOMMEND, list, true)
end

function MiniClubPlayerCtrl:SetSearchList(data)
  self.model:SetMusicList(self.model.LISTTYPE.SEARCH, data, true)
end

function MiniClubPlayerCtrl:OnSelectMusic(item)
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
    if not GetInst("MiniClubPlayerManager"):GetIsAllowAddMusic() then
      ShowGameTipsWithoutFilter(GetS(37008))
      return
    end
    local ucount = 0
    for k, item in ipairs(list) do
      if MiniClubMusicIns and MiniClubMusicIns:getUinById(item.song_id) == uin then
        ucount = ucount + 1
      end
    end
    if 3 <= ucount then
      ShowGameTipsWithoutFilter(GetS(37009))
      return
    end
  end
  self.isClickAddMusicBtn = true
  self:ReqAddMusic(item.song_id)
end

function MiniClubPlayerCtrl:ReqAddMusic(id)
  self:SendOperaterMsg(self.define.MSG_TYPE.QQT_ADD, {song_id = id})
end

function MiniClubPlayerCtrl:createMusicItem(item)
  local newitem = {}
  newitem.song_id = item.song_id
  newitem.song_name = item.song_name
  newitem.singer_name = item.singer_name
  newitem.song_play_time = item.song_play_time
  newitem.playable = item.playable
  newitem.album_pic = item.album_pic
  return newitem
end

function MiniClubPlayerCtrl:OnAddMusic(song_id, cmd)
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
      GetInst("MiniClubPlayerManager"):StandReportEventWithParam("RECOMMEND_MUSIC_LIST", "AddSong", "click")
    elseif self.model.LISTTYPE.NEAR == currentType then
      GetInst("MiniClubPlayerManager"):StandReportEventWithParam("RECENTLY_PLAYED_LIST", "AddSong", "click")
    elseif self.model.LISTTYPE.SEARCH == currentType then
      GetInst("MiniClubPlayerManager"):StandReportEventWithParam("SEARCH_RESULT_LIST", "AddSong", "click")
    end
    if GetInst("MiniClubPlayerManager"):GetOpenStatus() == 1 and self.isClickAddMusicBtn then
      ShowGameTipsWithoutFilter(GetS(37010))
      self.isClickAddMusicBtn = false
    end
    if MiniClubMusicIns and MiniClubMusicIns:getUinById(song_id) == AccountManager:getUin() then
      self.model:AddRecentPlay(item)
      self:SaveRecentPlay()
    end
  end)
end

function MiniClubPlayerCtrl:SearchMusic(text)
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
  ShowLoadLoopFrame(true, "MiniClubPlayerCtrl:SearchMusic")
  self:GetSearchList(text)
end

function MiniClubPlayerCtrl:ResetSearchList()
  self.model:ClearSearchList()
  self:RefreshMusicList(true)
end

function MiniClubPlayerCtrl:isUrlExpire(detail)
  if detail.expire_time and detail.expire_time > os.time() then
    return false
  end
  return true
end

function MiniClubPlayerCtrl:SendOperaterMsg(type, data)
  print("MiniClubPlayerCtrl:SendOperaterMsg", type, data)
  if MiniClubMusicIns == nil then
    return
  end
  local myUin = AccountManager and AccountManager:getUin() or 0
  if type == self.define.MSG_TYPE.QQT_PLAY then
    if data and data.song_id then
      MiniClubMusicIns:PlayMusicById(data.song_id, myUin)
    end
  elseif type == self.define.MSG_TYPE.QQT_ADD then
    if data and data.song_id then
      MiniClubMusicIns:AddMusicById(data.song_id, myUin)
    end
  elseif type == self.define.MSG_TYPE.QQT_REMOVE then
    if data and data.song_id then
      MiniClubMusicIns:RemoveMusicById(data.song_id, myUin)
    end
  elseif type == self.define.MSG_TYPE.QQT_PAUSE then
    MiniClubMusicIns:PausePlayingMusic(myUin)
  elseif type == self.define.MSG_TYPE.QQT_RESUME then
    MiniClubMusicIns:ResumePlayingMusic(myUin)
  elseif type == self.define.MSG_TYPE.QQT_ADDAUTHORITY then
    if data and data.state ~= nil then
      MiniClubMusicIns:SetALLUserAddAuthority(data.state, myUin)
    end
  elseif type == self.define.MSG_TYPE.QQT_NEXT then
    MiniClubMusicIns:PlayNext(myUin)
  elseif type == self.define.MSG_TYPE.QQT_CHANGEPLAYMODE then
    if data and data.playMode then
      if data.isPreset and ClientCurGame.getHostUin then
        CurMainPlayer:setUin(ClientCurGame:getHostUin())
        MiniClubMusicIns:ChangePlayMode(data.playMode, myUin)
        CurMainPlayer:setUin(myUin)
      else
        MiniClubMusicIns:ChangePlayMode(data.playMode, myUin)
      end
    end
  elseif type == self.define.MSG_TYPE.QQT_QUIT then
    MiniClubMusicIns:Quit()
  elseif type == self.define.MSG_TYPE.QQT_OPEN and data and data.isOpen ~= nil then
    MiniClubMusicIns:Open(data.isOpen, myUin)
  end
end

function MiniClubPlayerCtrl:RecvOperaterMsg(cmd)
  if cmd == nil then
    return
  end
  print("MiniClubPlayerCtrl:RecvOperaterMsg", cmd.type)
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
    GetInst("MiniClubPlayerManager"):SetOpenStatus(nil)
  elseif cmd.type == self.define.MSG_TYPE.QQT_OPEN then
    self:OnSwitch(cmd.isOpen)
  end
end

function MiniClubPlayerCtrl:ExecutePlayQueue()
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
  print("MiniClubPlayerCtrl:ExecutePlayQueue", data.type)
  if data.type == self.define.MSG_TYPE.QQT_PLAY or data.type == self.define.MSG_TYPE.QQT_BROADCAST then
    self.curPlayData = data
    self:OnPlayMusicBySongId(data.musicId)
  else
    self.isIdle = true
  end
end

function MiniClubPlayerCtrl:OnSynMusicList(data, callback)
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

function MiniClubPlayerCtrl:OnMusicStateBroadcast(data)
  self.model:SetAllowInsert(data.state)
  self.model:SetPlayMode(data.playMode)
  self.view:RefreshAllowInset()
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
  if not GetInst("MiniClubPlayerManager").isAddPresetList then
    GetInst("MiniClubPlayerManager").isAddPresetList = true
    self.isClickAddMusicBtn = false
    self:UpdatePlayModeNode()
    self:UpdateAddAuth()
    if data.musicList and #data.musicList == 0 then
      self:AddPresetList()
    end
  end
end

function MiniClubPlayerCtrl:TransCodeAndPlayMusic(savePath, fileFormat, song_id)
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

function MiniClubPlayerCtrl:OnEncodeResult(iRet, song_id, destPath)
  print("MiniClubPlayerCtrl:OnEncodeResult", iRet, self.define.currEncodeSongId, #self.playQueue)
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
    print("MiniClubPlayerCtrl:OnEncodeResult costtime:", costTime)
  end
  self.define.currEncodeSongId = nil
end

function MiniClubPlayerCtrl:GetMusicDetailInfo(song_id, callback)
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

function MiniClubPlayerCtrl:PlayMuiscByUrl(detail)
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
          self.isIdle = true
          self:SetLoading(false)
        end
      end
      
      GetInst("QQMusicPlayerManager"):DownloadQQMusic(detail.song_id, url, _callback)
      return
    end
  end
  return
end

function MiniClubPlayerCtrl:GetFormat(url)
  local ret = string.find(url or "", ".m4a?", 1, true)
  if ret then
    return ".m4a"
  end
  return ".mp3"
end

function MiniClubPlayerCtrl:DownloadAlbumPic(info, filePath)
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

function MiniClubPlayerCtrl:GetMusicPhotoFileName(song_id)
  return g_photo_root .. "qqmusic_" .. tostring(song_id) .. ".jpg_"
end

function MiniClubPlayerCtrl:RequestRecommendList()
  if GetInst("MiniClubPlayerManager") then
    local recommend_list = GetInst("MiniClubPlayerManager"):GetRecommendList()
    local request_list = self.model:filterRequestMusicId(recommend_list)
    if request_list and 0 < #request_list then
      self:ReqMusicListDetail(recommend_list, function()
        self:RefreshMusicList()
      end, true)
    elseif recommend_list and 0 < #recommend_list then
      self:RefreshMusicList()
    end
  end
end

function MiniClubPlayerCtrl:GetSearchList(str)
  if GetInst("MiniClubPlayerManager") then
    local data = self.model:GetMusicList(self.model.LISTTYPE.SEARCH)
    if data and (data.count < data.total_count or 0 == data.total_count) then
      local page = math.floor(data.count / 20) + 1
      GetInst("QQMusicPlayerManager"):GetMusicSearch(str, page, 20, function(ret, user_data)
        self:respSearchList(ret, user_data)
      end, {plugin_from = 3})
    end
  end
end

function MiniClubPlayerCtrl:respSearchList(ret, user_data)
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

function MiniClubPlayerCtrl:ReqMusicListDetail(id_or_list, callback, isRecommend)
  if GetInst("MiniClubPlayerManager") and id_or_list then
    local addVal
    if isRecommend then
      addVal = 2
    end
    local typename = type(id_or_list)
    if typename == "table" then
      GetInst("QQMusicPlayerManager"):GetMusicDetail(id_or_list, function(ret)
        self:RespMusicListDetail(ret)
        if callback then
          callback()
        end
      end, {plugin_from = 3, add = addVal})
    else
      if MiniClubMusicIns and MiniClubMusicIns:getUinById(id_or_list) == AccountManager:getUin() and not isRecommend then
        addVal = 1
      end
      GetInst("QQMusicPlayerManager"):GetMusicDetailById(id_or_list, function(song_id, detail)
        self.model:AddDetailMusic(detail)
        if callback then
          callback()
        end
      end, {plugin_from = 3, add = addVal})
    end
  end
end

function MiniClubPlayerCtrl:RespMusicListDetail(ret)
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

function MiniClubPlayerCtrl:StandReportEvent(cID, oID, event, eventTb)
end

function MiniClubPlayerCtrl:IsControlAuth()
  local mode = GetInst("MiniClubPlayerManager"):GetGameMode()
  if 3 == mode then
    if IsCloudServerRoomOwner() then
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

function MiniClubPlayerCtrl:IsShowInsertUI()
  return GetInst("MiniClubPlayerManager"):IsShowInsertUI()
end

function MiniClubPlayerCtrl:IsOperateInsertUIAuth()
  return GetInst("MiniClubPlayerManager"):IsAllowChangeAuthAddMusic()
end

function MiniClubPlayerCtrl:IsInsertAuth()
  local mode = GetInst("MiniClubPlayerManager"):GetGameMode()
  if 1 == mode then
    return true
  elseif 2 == mode then
    if IsRoomOwner() then
      return true
    else
      return self.model:GetAllowInsert()
    end
  elseif 3 == mode then
    if IsCloudServerRoomOwner() then
      return true
    else
      return self.model:GetAllowInsert()
    end
  end
end

function MiniClubPlayerCtrl:IsClientPlayer()
  local mode = GetInst("MiniClubPlayerManager"):GetGameMode()
  if mode == 2 then
    if IsRoomOwner() then
      return false
    else
      return true
    end
  elseif mode == 3 then
    if IsCloudServerRoomOwner() then
      return false
    else
      return true
    end
  end
  return false
end

function MiniClubPlayerCtrl:MediaPlay(detail)
  self:SetLoading(true)
  if GetClientInfo():isPC() then
    self:PlayMuiscByUrl(detail)
  else
    self:PlayMusicOperate(detail.song_play_url, 1)
    self.isIdle = true
  end
end

function MiniClubPlayerCtrl:PlayMusicOperate(url, type)
  local startPos = 0
  if self.curPlayData and self.curPlayData.startPos then
    print("MiniClubPlayerCtrl PlayMusicOperate curPlayData\239\188\154", self.curPlayData)
    startPos = math.ceil(self.curPlayData.startPos / 1000)
  end
  if self.model:GetPlayState() == self.model.PLAYSTATE.PAUSE then
    if MiniClubMusicIns then
      MiniClubMusicIns:PlayMusicOperate(url, type, startPos)
      GetInst("MiniClubInterface"):PlayAllMiniClubEffect()
    end
    if not GetClientInfo():isPureServer() then
      GetIWorldConfig():setGameData("musicopen", 0)
      if GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetCtrl("clubMain") then
        GetInst("MiniUIManager"):GetCtrl("clubMain"):StopMusic()
      end
    end
    self.model:SetPlaying(true)
    self:ChangePlayState(self.model.PLAYSTATE.PLAY, startPos)
    if MiniClubMusicIns then
      MiniClubMusicIns:PauseMusicOperate()
      GetInst("MiniClubInterface"):StopAllMiniClubEffect()
    end
    self.model:SetPlaying(false)
    self:ChangePlayState(self.model.PLAYSTATE.PAUSE)
  elseif self.model:GetPlayState() == self.model.PLAYSTATE.PLAY then
    if MiniClubMusicIns then
      MiniClubMusicIns:PlayMusicOperate(url, type, startPos)
      GetInst("MiniClubInterface"):PlayAllMiniClubEffect()
    end
    if not GetClientInfo():isPureServer() then
      GetIWorldConfig():setGameData("musicopen", 0)
      if GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetCtrl("clubMain") then
        GetInst("MiniUIManager"):GetCtrl("clubMain"):StopMusic()
      end
    end
    self.model:SetPlaying(true)
    self:RefreshViewByPlayState(startPos)
  elseif self.model:GetPlayState() == self.model.PLAYSTATE.STOP then
    self.model:SetPlaying(false)
    self:RefreshViewByPlayState()
    GetInst("MiniClubInterface"):StopAllMiniClubEffect()
    if not GetClientInfo():isPureServer() then
      GetIWorldConfig():setGameData("musicopen", 1)
      if GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetCtrl("clubMain") then
        GetInst("MiniUIManager"):GetCtrl("clubMain"):PlayMusic()
      end
    end
  end
end

function MiniClubPlayerCtrl:PlayMusicOperateError(url, type)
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

function MiniClubPlayerCtrl:IsMusicListEmpty()
  return self.model:IsMusicListEmpty()
end

function MiniClubPlayerCtrl:SetLoading(state)
  self.model:SetLoading(state)
  self.view:SetLoading(state)
  self:RefreshMusicList()
end

return MiniClubPlayerCtrl

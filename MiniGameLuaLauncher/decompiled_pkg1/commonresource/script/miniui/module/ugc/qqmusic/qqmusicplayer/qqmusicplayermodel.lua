local QQMusicPlayerModel = Class("QQMusicPlayerModel", ClassList.UIBaseModel)

function QQMusicPlayerModel:Create(param)
  return ClassList.QQMusicPlayerModel.new(param)
end

function QQMusicPlayerModel:Init(param)
  self.LISTTYPE = {
    MUSIC = 1,
    RECOMMEND = 2,
    NEAR = 3,
    SEARCH = 4
  }
  self.PLAYSTATE = {
    STOP = 1,
    PLAY = 2,
    PAUSE = 3
  }
  self.PLAYMODE = {SEQUENTIAL = 0, LISTLOOP = 1}
  self.data.musicList = {}
  self.data.musicList[self.LISTTYPE.MUSIC] = {}
  self.data.musicList[self.LISTTYPE.RECOMMEND] = {}
  self.data.musicList[self.LISTTYPE.NEAR] = {}
  self.data.musicList[self.LISTTYPE.SEARCH] = {
    list = {},
    total_count = 0,
    count = 0
  }
  self.data.allDetailMusicList = {}
  self.data.playState = self.PLAYSTATE.INIT
  self.data.playMode = self.PLAYMODE.SEQUENTIAL
  self.data.volume = 1
  self.data.curMusicID = 0
  self.data.listType = self.LISTTYPE.MUSIC
  self.data.maxMusicNum = 15
  self.data.searchText = ""
  self.data.preLoadList = {}
  self.data.preLoadMap = {}
  self.data.escKeyboardId = nil
  self.data.touchMoveId = nil
  self.data.isPlaying = false
  self.data.isLoading = false
end

function QQMusicPlayerModel:InitData()
end

function QQMusicPlayerModel:ResetData()
  self.data.playState = self.PLAYSTATE.STOP
  self.data.playMode = self.PLAYMODE.SEQUENTIAL
  self.data.curMusicID = 0
  self.data.listType = self.LISTTYPE.MUSIC
  self.data.searchText = ""
  self.data.escKeyboardId = nil
  self.data.isLoading = false
  self:ClearMusicList()
end

function QQMusicPlayerModel:AddPreLoadList(song_id)
  for k, v in ipairs(self.data.preLoadList) do
    if v == song_id then
      return
    end
  end
  table.insert(self.data.preLoadList, song_id)
end

function QQMusicPlayerModel:RemovePreLoadList(song_id)
  for k, v in ipairs(self.data.preLoadList) do
    if v == song_id then
      table.remove(self.data.preLoadList, k)
      break
    end
  end
end

function QQMusicPlayerModel:GetPreLoadList()
  return self.data.preLoadList
end

function QQMusicPlayerModel:IsPreloadMusic(song_id)
  return self.data.preLoadMap[song_id]
end

function QQMusicPlayerModel:AddPreloadMusic(song_id)
  self:RemovePreLoadList(song_id)
  self.data.preLoadMap[song_id] = true
end

function QQMusicPlayerModel:SetLoading(state)
  self.data.isLoading = state
end

function QQMusicPlayerModel:IsLoading()
  return self.data.isLoading
end

function QQMusicPlayerModel:SetPlayState(state)
  if state >= self.PLAYSTATE.STOP and state <= self.PLAYSTATE.PAUSE then
    self.data.playState = state
  end
end

function QQMusicPlayerModel:GetPlayState()
  return self.data.playState
end

function QQMusicPlayerModel:IsPlaying()
  return self.data.isPlaying
end

function QQMusicPlayerModel:SetPlaying(isPlaying)
  self.data.isPlaying = isPlaying
end

function QQMusicPlayerModel:GetVolume()
  return self.data.volume
end

function QQMusicPlayerModel:SetVolume(volume)
  if 0 <= volume and volume <= 1 then
    self.data.volume = volume
  end
end

function QQMusicPlayerModel:SetListType(type)
  self.data.listType = type
end

function QQMusicPlayerModel:GetListType()
  return self.data.listType
end

function QQMusicPlayerModel:GetCurMusic()
  for index, value in ipairs(self.data.musicList[self.LISTTYPE.MUSIC]) do
    if value.song_id == self.data.curMusicID then
      return value
    end
  end
  return nil
end

function QQMusicPlayerModel:GetCurMusicID()
  return self.data.curMusicID
end

function QQMusicPlayerModel:SetCurMusicID(id)
  self.data.curMusicID = id
end

function QQMusicPlayerModel:GetMusicList(type)
  if type == self.LISTTYPE.RECOMMEND then
    return GetInst("QQMusicPlayerManager"):GetRecommendList()
  end
  return self.data.musicList[type]
end

function QQMusicPlayerModel:SetMusicList(type, data, bAdd)
  if data == nil then
    return
  end
  if type == self.LISTTYPE.SEARCH then
    if data.list == nil then
      return
    end
    local listdata = self.data.musicList[type] or {}
    listdata.list = listdata.list or {}
    listdata.count = listdata.count or 0
    listdata.total_count = data.total_count or 0
    data.list = data.list or {}
    for k, v in ipairs(data.list) do
      v.song_id = tonumber(v.song_id) or 0
      table.insert(listdata.list, v)
    end
    listdata.count = #listdata.list
    self.data.musicList[type] = listdata
  else
    self.data.musicList[type] = data
  end
end

function QQMusicPlayerModel:AddMusicToPlayList(item)
  local bFirst = false
  if 0 == #self.data.musicList[self.LISTTYPE.MUSIC] then
    bFirst = true
  end
  table.insert(self.data.musicList[self.LISTTYPE.MUSIC], item)
  return bFirst
end

function QQMusicPlayerModel:ClearMusicList()
  if self.data.musicList then
    self.data.musicList[self.LISTTYPE.MUSIC] = {}
  end
end

function QQMusicPlayerModel:AddRecentPlay(item)
  if item == nil then
    return
  end
  local list = self.data.musicList[self.LISTTYPE.NEAR]
  for k, v in ipairs(list) do
    if v.song_id == item.song_id then
      table.remove(list, k)
      break
    end
  end
  if 20 <= #list then
    repeat
      table.remove(list, 1)
    until #list < 20
  end
  table.insert(list, item)
end

function QQMusicPlayerModel:GetPlayMode()
  return self.data.playMode
end

function QQMusicPlayerModel:SetPlayMode(mode)
  self.data.playMode = mode
end

function QQMusicPlayerModel:SetAllowInsert(bAllow)
  GetInst("QQMusicPlayerManager"):SetIsAllowAddMusic(bAllow)
end

function QQMusicPlayerModel:GetAllowInsert()
  return GetInst("QQMusicPlayerManager"):GetIsAllowAddMusic()
end

function QQMusicPlayerModel:IsMusicListEmpty()
  return 0 == #self.data.musicList[self.LISTTYPE.MUSIC]
end

function QQMusicPlayerModel:IsLastMusic()
  return 1 == #self.data.musicList[self.LISTTYPE.MUSIC]
end

function QQMusicPlayerModel:IsMusicListFull()
  return self.data.maxMusicNum <= #self.data.musicList[self.LISTTYPE.MUSIC]
end

function QQMusicPlayerModel:SetSearchText(text)
  self.data.searchText = text
end

function QQMusicPlayerModel:GetSearchText()
  return self.data.searchText
end

function QQMusicPlayerModel:ClearSearchList()
  self.data.musicList[self.LISTTYPE.SEARCH] = {
    list = {},
    total_count = 0,
    count = 0
  }
end

function QQMusicPlayerModel:GetMusicDetailByID(musicID)
  if musicID and self.data.allDetailMusicList[musicID] then
    return self.data.allDetailMusicList[musicID]
  end
  return nil
end

function QQMusicPlayerModel:filterRequestMusicId(id_list)
  if self.data.allDetailMusicList then
    local request_list = {}
    for k, song_id in ipairs(id_list or {}) do
      if not self.data.allDetailMusicList[song_id] then
        table.insert(request_list, song_id)
      end
    end
    return request_list
  end
  return id_list
end

function QQMusicPlayerModel:AddDetailMusicList(list)
  for k, v in ipairs(list) do
    v.song_id = tonumber(v.song_id) or 0
    self.data.allDetailMusicList[v.song_id] = v
  end
end

function QQMusicPlayerModel:AddDetailMusic(detail)
  if not detail then
    return
  end
  detail.song_id = tonumber(detail.song_id) or 0
  self.data.allDetailMusicList[detail.song_id] = detail
end

function QQMusicPlayerModel:DeleteMusicFromPlayList(musicID)
  local removeIndex = -1
  for index, value in ipairs(self.data.musicList[self.LISTTYPE.MUSIC]) do
    if value.song_id == musicID then
      table.remove(self.data.musicList[self.LISTTYPE.MUSIC], index)
      return true
    end
  end
  return false
end

function QQMusicPlayerModel:IsInPlayList(musicID)
  local bIn = false
  for key, value in ipairs(self.data.musicList[self.LISTTYPE.MUSIC]) do
    if value.song_id == musicID then
      bIn = true
      break
    end
  end
  return bIn
end

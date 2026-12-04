local musicLibraryModel = Class("musicLibraryModel", ClassList.UIBaseModel)

function musicLibraryModel:Create(param)
  return ClassList.musicLibraryModel.new(param)
end

function musicLibraryModel:Init(param)
  self.LISTTYPE = {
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
end

function musicLibraryModel:InitData(param)
  self.parent = param.parent
  self.data.playState = self.PLAYSTATE.STOP
  self.data.listType = self.LISTTYPE.RECOMMEND
  self.data.musicList = {}
  self.data.musicList[self.LISTTYPE.RECOMMEND] = {}
  self.data.musicList[self.LISTTYPE.NEAR] = {}
  self.data.musicList[self.LISTTYPE.SEARCH] = {
    list = {},
    total_count = 0,
    count = 0
  }
  self.data.allDetailMusicList = {}
  self:LoadRecentPlay()
  self:LoadCommendPlay()
  self.selectData = nil
  self.playingData = nil
  self.playingIndex = nil
  self.data.isPlaying = false
  self.data.isSearching = false
  self.data.playMode = self.PLAYMODE.SEQUENTIAL
  self.data.bCanChooseSong = false
  self.data.presetSongList = {}
end

function musicLibraryModel:SetPlayState(state)
  if state >= self.PLAYSTATE.STOP and state <= self.PLAYSTATE.PAUSE then
    self.data.playState = state
  end
end

function musicLibraryModel:IsPlaying()
  return self.data.isPlaying
end

function musicLibraryModel:SetPlaying(isPlaying)
  self.data.isPlaying = isPlaying
end

function musicLibraryModel:GetPlayState()
  return self.data.playState
end

function musicLibraryModel:SetListType(type)
  self.data.listType = type
end

function musicLibraryModel:GetListType()
  return self.data.listType
end

function musicLibraryModel:LoadRecentPlay()
  local path = self.parent:GetRecentFilePath()
  local isSuccuess, data = self:ReadFile(path)
  if isSuccuess and data then
    for k, v in ipairs(data or {}) do
      if v.unplayable_code then
        v.playable = v.unplayable_code == 0 and 1 or 0
      end
    end
    self:SetMusicList(self.LISTTYPE.NEAR, data)
    self:AddDetailMusicList(data)
  end
end

function musicLibraryModel:LoadCommendPlay()
  local musicList = GetInst("QQMusicPlayerManager"):GetRecommendList()
  local data = {}
  local songIdTbl = {}
  for key, value in pairs(musicList) do
    if not songIdTbl[value] then
      table.insert(data, {song_id = value})
      songIdTbl[value] = true
    end
  end
  self:SetMusicList(self.LISTTYPE.RECOMMEND, data)
end

function musicLibraryModel:GetMusicList(type)
  local musicList = self.data.musicList[type]
  return musicList
end

function musicLibraryModel:SetMusicList(type, data)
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

function musicLibraryModel:AddRecentPlay(item)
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
      table.remove(list)
    until #list < 20
  end
  table.insert(list, 1, item)
end

function musicLibraryModel:AddDetailMusicList(list)
  for k, v in ipairs(list) do
    v.song_id = tonumber(v.song_id) or 0
    self.data.allDetailMusicList[v.song_id] = v
  end
end

function musicLibraryModel:AddDetailMusic(detail)
  if detail then
    detail.song_id = tonumber(detail.song_id) or 0
    self.data.allDetailMusicList[detail.song_id] = detail
  end
end

function musicLibraryModel:GetMusicDetailByID(musicID)
  if musicID and self.data.allDetailMusicList[musicID] then
    return self.data.allDetailMusicList[musicID]
  end
  return nil
end

function musicLibraryModel:filterRequestMusicId(id_list)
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

function musicLibraryModel:ReadFile(filepath)
  local s_ = gFunc_readTxtFile(filepath)
  if s_ == "" then
    return false, nil
  end
  local ret, data = pcall(JSON.decode, JSON, s_)
  return ret, data
end

function musicLibraryModel:SetSelectMusic(data)
  self.selectData = data
end

function musicLibraryModel:GetSelectMusic()
  return self.selectData
end

function musicLibraryModel:SetPlayingMusic(data, index)
  self.playingData = table.clone(data)
  self.playingIndex = index
end

function musicLibraryModel:GetPlayingMusic()
  return self.playingData
end

function musicLibraryModel:GetPlayingMusicIndex()
  return self.playingIndex
end

function musicLibraryModel:SetSearchText(text)
  self.data.searchText = text
end

function musicLibraryModel:GetSearchText()
  return self.data.searchText
end

function musicLibraryModel:SetIsSearching(bs)
  self.data.isSearching = bs
end

function musicLibraryModel:GetIsSearching()
  return self.data.isSearching
end

function musicLibraryModel:ClearSearchList()
  self.data.musicList[self.LISTTYPE.SEARCH] = {
    list = {},
    total_count = 0,
    count = 0
  }
end

function musicLibraryModel:GetPlayMode()
  return self.data.playMode
end

function musicLibraryModel:SetPlayMode(mode)
  self.data.playMode = mode
end

function musicLibraryModel:GetCanChooseSong()
  return self.data.bCanChooseSong
end

function musicLibraryModel:SetCanChooseSong(bl)
  self.data.bCanChooseSong = bl
end

function musicLibraryModel:GetPresetSongList()
  return self.data.presetSongList or {}
end

function musicLibraryModel:isPresetSong(id)
  for i, v in ipairs(self.data.presetSongList) do
    if v.song_id == id then
      return true
    end
  end
  return false
end

function musicLibraryModel:AddPresetSong(data)
  self.data.presetSongList = self.data.presetSongList or {}
  if #self.data.presetSongList >= 15 then
    return false
  end
  if not self:isPresetSong(data.song_id) then
    self.data.presetSongList[#self.data.presetSongList + 1] = {
      song_id = data.song_id,
      song_name = data.song_name,
      singer_name = data.singer_name,
      play_uin = AccountManager:getUin()
    }
    return true
  end
  return false
end

function musicLibraryModel:RemovePresetSong(data)
  self.data.presetSongList = self.data.presetSongList or {}
  for i, v in ipairs(self.data.presetSongList) do
    if v.song_id == data.song_id then
      table.remove(self.data.presetSongList, i)
      break
    end
  end
end

function musicLibraryModel:TopPresetSong(data)
  self.data.presetSongList = self.data.presetSongList or {}
  for i, v in ipairs(self.data.presetSongList) do
    if v.song_id == data.song_id then
      table.remove(self.data.presetSongList, i)
      table.insert(self.data.presetSongList, 1, data)
      break
    end
  end
end

function musicLibraryModel:InitUserData()
  self.data.playMode = GetInst("musicLibraryManager"):GetPlayMode() or self.PLAYMODE.SEQUENTIAL
  self.data.bCanChooseSong = GetInst("musicLibraryManager"):GetCanChooseSong() or false
  self.data.presetSongList = table.clone(GetInst("musicLibraryManager"):GetPresetSongList()) or {}
end

return musicLibraryModel

local QQMusicTriggerModel = Class("QQMusicTriggerModel", ClassList.UIBaseModel)

function QQMusicTriggerModel:Create(param)
  return ClassList.QQMusicTriggerModel.new(param)
end

function QQMusicTriggerModel:Init(param)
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
  self.isCloseUI = false
end

function QQMusicTriggerModel:SetIsCloseUI(isClose)
  self.isCloseUI = isClose
end

function QQMusicTriggerModel:IsCloseUI()
  return self.isCloseUI
end

function QQMusicTriggerModel:InitData(param)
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
end

function QQMusicTriggerModel:SetPlayState(state)
  if state >= self.PLAYSTATE.STOP and state <= self.PLAYSTATE.PAUSE then
    self.data.playState = state
  end
end

function QQMusicTriggerModel:IsPlaying()
  return self.data.isPlaying
end

function QQMusicTriggerModel:SetPlaying(isPlaying)
  self.data.isPlaying = isPlaying
end

function QQMusicTriggerModel:GetPlayState()
  return self.data.playState
end

function QQMusicTriggerModel:SetListType(type)
  self.data.listType = type
end

function QQMusicTriggerModel:GetListType()
  return self.data.listType
end

function QQMusicTriggerModel:LoadRecentPlay()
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

function QQMusicTriggerModel:LoadCommendPlay()
  local musicList = GetInst("QQMusicPlayerManager"):GetRecommendList()
  local data = {}
  for key, value in pairs(musicList) do
    table.insert(data, {song_id = value})
  end
  self:SetMusicList(self.LISTTYPE.RECOMMEND, data)
end

function QQMusicTriggerModel:GetMusicList(type)
  local musicList = self.data.musicList[type]
  return musicList
end

function QQMusicTriggerModel:SetMusicList(type, data)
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

function QQMusicTriggerModel:AddRecentPlay(item)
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

function QQMusicTriggerModel:AddDetailMusicList(list)
  for k, v in ipairs(list) do
    v.song_id = tonumber(v.song_id) or 0
    self.data.allDetailMusicList[v.song_id] = v
  end
end

function QQMusicTriggerModel:AddDetailMusic(detail)
  if detail then
    detail.song_id = tonumber(detail.song_id) or 0
    self.data.allDetailMusicList[detail.song_id] = detail
  end
end

function QQMusicTriggerModel:GetMusicDetailByID(musicID)
  if musicID and self.data.allDetailMusicList[musicID] then
    return self.data.allDetailMusicList[musicID]
  end
  return nil
end

function QQMusicTriggerModel:filterRequestMusicId(id_list)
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

function QQMusicTriggerModel:ReadFile(filepath)
  local s_ = gFunc_readTxtFile(filepath)
  if s_ == "" then
    return false, nil
  end
  local ret, data = pcall(JSON.decode, JSON, s_)
  return ret, data
end

function QQMusicTriggerModel:SetSelectMusic(data)
  self.selectData = data
end

function QQMusicTriggerModel:GetSelectMusic()
  return self.selectData
end

function QQMusicTriggerModel:SetPlayingMusic(data, index)
  self.playingData = data
  self.playingIndex = index
end

function QQMusicTriggerModel:GetPlayingMusic()
  return self.playingData
end

function QQMusicTriggerModel:GetPlayingMusicIndex()
  return self.playingIndex
end

function QQMusicTriggerModel:SetSearchText(text)
  self.data.searchText = text
end

function QQMusicTriggerModel:GetSearchText()
  return self.data.searchText
end

function QQMusicTriggerModel:SetIsSearching(bs)
  self.data.isSearching = bs
end

function QQMusicTriggerModel:GetIsSearching()
  return self.data.isSearching
end

function QQMusicTriggerModel:ClearSearchList()
  self.data.musicList[self.LISTTYPE.SEARCH] = {
    list = {},
    total_count = 0,
    count = 0
  }
end

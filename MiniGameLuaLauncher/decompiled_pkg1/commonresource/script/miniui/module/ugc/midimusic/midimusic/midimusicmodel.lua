local MidiMusicModel = Class("MidiMusicModel", ClassList.UIBaseModel)

function MidiMusicModel:Create(param)
  return ClassList.MidiMusicModel.new(param)
end

function MidiMusicModel:Init(param)
  self.super:Init(param)
  self.PLAYSTATE = {
    STOP = 1,
    PLAY = 2,
    PAUSE = 3
  }
  self.PLAYTYPE = {
    ALL = 1,
    STRACK = 2,
    STOP = 3
  }
end

function MidiMusicModel:InitData(param)
  self.data.playState = self.PLAYSTATE.STOP
  self.data.isPlaying = false
  self.data.PlayType = self.PLAYTYPE.ALL
  self.data.supportInstrumentCode = {}
  self.data.MidiList = {}
  self.data.TrackCode = {}
  self.data.TrackIcon = {}
  self.data.oldTrackList = {}
  self.data.MainTrack = 0
  self.data.PlayingTrack = nil
  self:ReadFile()
  self:InitSupportInstrumentCode()
  self:ChangeOldTrackList()
end

function MidiMusicModel:InitSupportInstrumentCode()
  for i = 0, 127 do
    local def = DefMgr:getMusicalDefByCode(i)
    if def then
      table.insert(self.data.supportInstrumentCode, def)
    end
  end
end

function MidiMusicModel:IsSupportInstrumentCode(instrumentCode)
  for k, v in ipairs(self.data.supportInstrumentCode) do
    if v.Midinumber == instrumentCode then
      return true
    end
  end
  return false
end

function MidiMusicModel:CountSupportInstrument()
  return #self.data.supportInstrumentCode
end

function MidiMusicModel:GetSupportInstrumentByIndex(index)
  return self.data.supportInstrumentCode[index]
end

function MidiMusicModel:GetSupportInstrumentList(name)
  local list = {}
  local i = 2
  local b_sort = false
  for idx = 1, #self.data.supportInstrumentCode do
    if name == self.data.supportInstrumentCode[idx].Name then
      list[1] = {}
      list[1].Name = self.data.supportInstrumentCode[idx].Name
      local def = DefMgr:getInstrumentDef(self.data.supportInstrumentCode[idx].Midinumber)
      list[1].Icon = def.Icon
      list[1].TrackCode = self.data.supportInstrumentCode[idx].Midinumber
      b_sort = true
    else
      list[i] = {}
      list[i].Name = self.data.supportInstrumentCode[idx].Name
      local def = DefMgr:getInstrumentDef(self.data.supportInstrumentCode[idx].Midinumber)
      list[i].Icon = def.Icon
      list[i].TrackCode = self.data.supportInstrumentCode[idx].Midinumber
      i = i + 1
    end
  end
  if not b_sort then
    list = {}
    for index, value in ipairs(self.data.supportInstrumentCode) do
      local data = {}
      data.Name = value.Name
      local def = DefMgr:getInstrumentDef(value.Midinumber)
      data.Icon = def.Icon
      data.TrackCode = value.Midinumber
      table.insert(list, data)
    end
  end
  return list, b_sort
end

function MidiMusicModel:getSupportList()
end

function MidiMusicModel:IsPlaying()
  return self.data.isPlaying
end

function MidiMusicModel:SetPlaying(isPlaying)
  self.data.isPlaying = isPlaying
end

function MidiMusicModel:SetPlayState(state)
  if state >= self.PLAYSTATE.STOP and state <= self.PLAYSTATE.PAUSE then
    self.data.playState = state
  end
end

function MidiMusicModel:SetPlayType(type)
  self.data.PlayType = type
end

function MidiMusicModel:GetPlayType()
  return self.data.PlayType
end

function MidiMusicModel:SetPlayingTrack(data)
  self.data.PlayingTrack = data
end

function MidiMusicModel:GetPlayingTrack()
  return self.data.PlayingTrack
end

function MidiMusicModel:ReadFile()
  local parameter = self:GetIncomingParam()
  local num = g_MidiFileInfo:getTracks(parameter.path)
  self.data.MainTrack = g_MidiFileInfo:getThemeTrackID(parameter.path)
  local firstEffectTrack = -1
  for i = 1, num do
    local id = g_MidiFileInfo:getInstrumentCode(parameter.path, i - 1)
    self.data.TrackCode[i] = id
    local oldTrack = {}
    oldTrack.TrackCode = id
    if id ~= -1 then
      local def = DefMgr:getInstrumentDef(id)
      self.data.MidiList[i] = def.Name
      if def.Icon == "" or def.Icon == nil then
        self.data.TrackIcon[i] = "icon_nothing"
        oldTrack.Icon = "icon_nothing"
      else
        self.data.TrackIcon[i] = def.Icon
        oldTrack.Icon = def.Icon
      end
      if firstEffectTrack == -1 then
        firstEffectTrack = i - 1
      end
      oldTrack.Name = def.Name
    else
      self.data.MidiList[i] = GetS(4896)
      self.data.TrackIcon[i] = "icon_nothing"
      oldTrack.Name = GetS(4896)
      oldTrack.Icon = "icon_nothing"
    end
    self.data.oldTrackList[i] = oldTrack
  end
  if self.data.TrackCode[self.data.MainTrack + 1] == -1 and firstEffectTrack ~= -1 then
    self.data.MainTrack = firstEffectTrack
    g_MidiFileInfo:setThemeTrackID(parameter.path, self.data.MainTrack)
  end
end

function MidiMusicModel:ChangeOldTrackList()
  for idx, value in ipairs(self.data.oldTrackList) do
    if self:IsSupportInstrumentCode(value.TrackCode) then
    else
      self.data.oldTrackList[idx].Name = self.data.oldTrackList[idx].Name .. GetS(120118)
    end
  end
end

function MidiMusicModel:GetMidiList()
  return self.data.MidiList
end

function MidiMusicModel:GetMidiTrackCode()
  return self.data.TrackCode
end

function MidiMusicModel:GetMidiTrackIcon()
  return self.data.TrackIcon
end

function MidiMusicModel:GetTime()
  local parameter = self:GetIncomingParam()
  if parameter then
    local time = g_MidiFileInfo:getPlayTime(parameter.path)
    if time then
      return time
    end
    return 0
  end
  return 0
end

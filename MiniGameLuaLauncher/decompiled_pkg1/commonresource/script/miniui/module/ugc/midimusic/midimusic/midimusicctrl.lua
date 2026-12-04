local MidiMusicCtrl = Class("MidiMusicCtrl", ClassList.UIBaseCtrl)

function MidiMusicCtrl:Create(param)
  return ClassList.MidiMusicCtrl.new(param)
end

function MidiMusicCtrl:Init(param)
  self.super:Init(param)
end

function MidiMusicCtrl:Start()
  self.super:Start()
  local param = {
    parent = self,
    model = self.model
  }
  self.model:InitData(param)
  self.view:InitUI(param)
  self.midiData = {}
  local midiList = self.model:GetMidiList()
  self.view:RefreshMidiList(midiList)
end

function MidiMusicCtrl:OnClose()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  GetInst("MiniUIManager"):CloseUI("MidiMusicAutoGen")
end

function MidiMusicCtrl:DoUpdata()
  local deltaTime = g_curtime - self.lastTime
  self:OnUpdata(deltaTime)
  self.lastTime = os.time()
end

function MidiMusicCtrl:OnButtonStateChange(buttonState)
  if buttonState == self.model.PLAYSTATE.PLAY then
    self.model:SetPlaying(true)
  elseif buttonState == self.model.PLAYSTATE.STOP then
    self.model:SetPlaying(false)
  end
end

function MidiMusicCtrl:OnUpdata(deltaTime)
  if self.view then
    self.view:OnUpdata(deltaTime)
  end
end

function MidiMusicCtrl:Refresh()
  self.super:Refresh()
  if not self.schedulerKey then
    self.lastTime = os.time()
    self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self:DoUpdata()
    end, 0.1, 864000000, nil, false)
  end
end

function MidiMusicCtrl:SetPlayType(type)
  self.model:SetPlayType(type)
end

function MidiMusicCtrl:GetPlayType()
  return self.model:GetPlayType()
end

function MidiMusicCtrl:GetName()
  return self.model:GetName()
end

function MidiMusicCtrl:GetMidiDataByIndex(idx)
  local data
  local midiList = self.model:GetMidiList()
  if midiList and midiList[idx] then
    data = midiList
  end
  return data
end

function MidiMusicCtrl:SetPlayingTrack(data)
  self.model:SetPlayingTrack(data)
end

function MidiMusicCtrl:GetPlayingTrack()
  return self.model:GetPlayingTrack()
end

function MidiMusicCtrl:Reset()
  self.super:Reset()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  self.view:OnReset()
end

function MidiMusicCtrl:ResetScreenSize()
  self.view:ResetScreenSize()
end

function MidiMusicCtrl:midiPlay2dPreview(path, trackId, instrumentCode)
  if path == nil or FmodSoundSystemEX == nil then
    return
  end
  FmodSoundSystemEX:GetSingletonPtr():playTriggerMidiSound2D(path, trackId or -1, instrumentCode or 0)
end

function MidiMusicCtrl:midiSeekPos2dPreview(position)
  if position == nil or FmodSoundSystemEX == nil then
    return
  end
  FmodSoundSystemEX:GetSingletonPtr():setTriggerSoundPosition(position)
  self.model:SetPlaying(true)
end

function MidiMusicCtrl:midiResume2dPrevew()
  if FmodSoundSystemEX then
    FmodSoundSystemEX:GetSingletonPtr():pauseTriggerSound(false)
    self.model:SetPlaying(true)
  end
end

function MidiMusicCtrl:midiPause2dPrevew()
  if FmodSoundSystemEX then
    FmodSoundSystemEX:GetSingletonPtr():pauseTriggerSound(true)
    self.model:SetPlaying(false)
  end
end

function MidiMusicCtrl:FGUIHandleEvent(eventName)
end

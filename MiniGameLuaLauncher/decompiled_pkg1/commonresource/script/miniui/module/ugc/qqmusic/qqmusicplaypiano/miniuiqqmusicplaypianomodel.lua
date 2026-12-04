local MiniUIQQMusicPlayPianoModel = Class("MiniUIQQMusicPlayPianoModel")

function MiniUIQQMusicPlayPianoModel:Init(param)
  self.data = {}
  self:setIncomingParam(param)
  self.data.PlayType = {
    ONE_ROW = 1,
    TWO_ROW = 2,
    THREE_ROW = 3
  }
  self.data.VocalRange = {
    BIG_WORD_ONE = 1,
    BIG_WORD = 2,
    SMALL_WORD = 3,
    SMALL_WORD_ONE = 4,
    SMALL_WORD_TWO = 5,
    SMALL_WORD_THREE = 6,
    SMALL_WORD_FOUR = 7
  }
  self.data.ViewMode = {
    CAMERA_FPS = 0,
    CAMERA_TPS_BACK = 1,
    CAMERA_TPS_FRONT = 2,
    CAMERA_TPS_BACK_2 = 3,
    CAMERA_TPS_OVERLOOK = 4,
    CAMERA_CUSTOM_VIEW = 5,
    CAMERA_THIRD_SHOULDER = 6,
    CAMERA_TPS_SIDE = 7,
    CAMERA_MAX_MODE = 8
  }
  self.data.keyPrefix = "qqmusic_virtual_piano"
  self.data.firstVocalRangeType = self.data.VocalRange.SMALL_WORD_ONE
  self.data.playRangeMode = self.data.PlayType.ONE_ROW
  self.data.blackKeyVisible = true
  if GetClientInfo():isPC() then
    self.data.blackKeyVisible = false
  end
  self.data.shortCutKeyVisible = true
  self.data.slideLimit = 20
  self.data.startPos = nil
  self.data.isOtherSoundEnable = true
  self.data.isBkgMusicEnable = false
  self.data.isBkgSoundEffectEnable = false
  self.data.isNeedConvertFps = false
  self.data.preFov = 0
  self.data.preViewMode = 0
  self.data.particleNumLimitSync = 8
  self.data.particleLiveTicks = 20
  self.data.isShowPlayQQMusicView = false
  self.data.curParticleObjSync = {}
  self.data.scheduleKey = nil
  self.data.bolAutoPlay = false
  self.data.numAutoPlay = 0
  self.data.scheduleAutoPlayKey = nil
  self.data.autoPlayID = 1
  self.data.countStartTime = 0
  self.data.recordItemId = 0
  self:InitSetData()
end

function MiniUIQQMusicPlayPianoModel:InitSetData()
  local setConfig = getkv(self.data.keyPrefix)
  if not setConfig then
    return
  end
  if setConfig.first_range_type ~= nil then
    self.data.firstVocalRangeType = setConfig.first_range_type
  end
  if setConfig.play_range_mode ~= nil then
    self.data.playRangeMode = setConfig.play_range_mode
  end
  if setConfig.black_key_visible ~= nil then
    self.data.blackKeyVisible = setConfig.black_key_visible
  end
  if setConfig.short_cut_key_visible ~= nil then
    self.data.shortCutKeyVisible = setConfig.short_cut_key_visible
  end
  if setConfig.other_volume_enable ~= nil then
    self.data.isOtherSoundEnable = setConfig.other_volume_enable
  end
end

function MiniUIQQMusicPlayPianoModel:SaveSetData()
  local setConfig = {}
  setConfig.first_range_type = self.data.firstVocalRangeType
  setConfig.play_range_mode = self.data.playRangeMode
  setConfig.black_key_visible = self.data.blackKeyVisible
  setConfig.short_cut_key_visible = self.data.shortCutKeyVisible
  setConfig.other_volume_enable = self.data.isOtherSoundEnable
  setkv(self.data.keyPrefix, setConfig)
end

function MiniUIQQMusicPlayPianoModel:ReSetAutoPlay()
  self.data.numAutoPlay = 0
  self.data.bolAutoPlay = false
end

function MiniUIQQMusicPlayPianoModel:GetNumAutoPlay()
  return self.data.numAutoPlay
end

function MiniUIQQMusicPlayPianoModel:GetBolAutoPlay()
  return self.data.bolAutoPlay
end

function MiniUIQQMusicPlayPianoModel:GetAutoPlayID()
  return self.data.autoPlayID
end

function MiniUIQQMusicPlayPianoModel:SetAutoPlayID(n)
  self.data.autoPlayID = n
end

function MiniUIQQMusicPlayPianoModel:GetRecordItemId()
  return self.data.recordItemId
end

function MiniUIQQMusicPlayPianoModel:SetRecordItemId(n)
  self.data.recordItemId = n
end

function MiniUIQQMusicPlayPianoModel:SetCountStartTime(n)
  self.data.countStartTime = n
end

function MiniUIQQMusicPlayPianoModel:GetCountStartTime()
  return self.data.countStartTime
end

function MiniUIQQMusicPlayPianoModel:SetScheduleKey(key)
  self.data.scheduleKey = key
end

function MiniUIQQMusicPlayPianoModel:GetScheduleKey()
  return self.data.scheduleKey
end

function MiniUIQQMusicPlayPianoModel:SetAutoPlayScheduleKey(key)
  self.data.scheduleAutoPlayKey = key
end

function MiniUIQQMusicPlayPianoModel:GetAutoPlayScheduleKey()
  return self.data.scheduleAutoPlayKey
end

function MiniUIQQMusicPlayPianoModel:IsShowPlayQQMusicView()
  return self.data.isShowPlayQQMusicView
end

function MiniUIQQMusicPlayPianoModel:SetShowPlayQQMusicView(visible)
  if type(visible) ~= "boolean" then
    return
  end
  self.data.isShowPlayQQMusicView = visible
end

function MiniUIQQMusicPlayPianoModel:GetPreFov()
  return self.data.preFov
end

function MiniUIQQMusicPlayPianoModel:SetPreFov(fov)
  if type(fov) == "number" then
    self.data.preFov = fov
  end
end

function MiniUIQQMusicPlayPianoModel:GetPreViewMode()
  return self.data.preViewMode
end

function MiniUIQQMusicPlayPianoModel:SetPreViewMode(viewMode)
  if type(viewMode) == "number" then
    self.data.preViewMode = viewMode
  end
end

function MiniUIQQMusicPlayPianoModel:AddParticleObj()
  if #self.data.curParticleObjSync < self.data.particleNumLimitSync then
    table.insert(self.data.curParticleObjSync, self.data.particleLiveTicks)
    return true
  end
  return false
end

function MiniUIQQMusicPlayPianoModel:SubParticleObjNum()
  if GetClientInfo():isAndroid() then
    local print = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
    print("SubParticleObjNum" .. #self.data.curParticleObjSync)
  end
  if #self.data.curParticleObjSync == 0 then
    return
  end
  local deleteIndexArr = {}
  for index = 1, #self.data.curParticleObjSync do
    local liveTicks = self.data.curParticleObjSync[index]
    if liveTicks <= 0 then
      table.insert(deleteIndexArr, index)
    elseif 0 < liveTicks then
      self.data.curParticleObjSync[index] = liveTicks - 1
    end
  end
  for index = 1, #deleteIndexArr do
    local particleIndex = deleteIndexArr[index]
    table.remove(self.data.curParticleObjSync, particleIndex)
  end
end

function MiniUIQQMusicPlayPianoModel:AutoPlayNum()
  if GetClientInfo():isAndroid() then
    local print = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
    print("numAutoPlay" .. self.data.numAutoPlay)
  end
  self.data.numAutoPlay = self.data.numAutoPlay + 1
  if self.data.bolAutoPlay then
  elseif self.data.numAutoPlay == self.data.countStartTime then
    self.data.bolAutoPlay = true
  end
  if self:GetBolAutoPlay() and self:GetNumAutoPlay() == self:GetCountStartTime() then
    local lenMusics = GetInst("MiniUIQQMusicPlayPianoConfig").PlayAutoPianoSoundsLen
    local keyId = math.random(lenMusics)
    self:SetAutoPlayID(keyId)
    GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain"):PlayPianoSoundAndParticleEffect(keyId, 0, 2)
  end
end

function MiniUIQQMusicPlayPianoModel:IsNeedConvertFps()
  return self.data.isNeedConvertFps
end

function MiniUIQQMusicPlayPianoModel:SetNeedConvertFps(isNeed)
  if type(isNeed) ~= "boolean" then
    return
  end
  self.data.isNeedConvertFps = isNeed
end

function MiniUIQQMusicPlayPianoModel:GetMoveRangeShortKey()
  return {"<-", "->"}
end

function MiniUIQQMusicPlayPianoModel:SetShortCutKeyVisible(visible)
  if not GetClientInfo():isPC() then
    return
  end
  if type(visible) ~= "boolean" then
    return
  end
  self.data.shortCutKeyVisible = visible
end

function MiniUIQQMusicPlayPianoModel:GetShortCutKeyVisible()
  if not GetClientInfo():isPC() then
    return false
  end
  return self.data.shortCutKeyVisible
end

function MiniUIQQMusicPlayPianoModel:IsBkgMusicEnable()
  return self.data.isBkgMusicEnable
end

function MiniUIQQMusicPlayPianoModel:SetBkgMusicEnable(enable)
  if type(enable) ~= "boolean" then
    return
  end
  self.data.isBkgMusicEnable = enable
end

function MiniUIQQMusicPlayPianoModel:IsBkgSoundEffectEnable()
  return self.data.isBkgSoundEffectEnable
end

function MiniUIQQMusicPlayPianoModel:SetBkgSoundEffectEnable(enable)
  if type(enable) ~= "boolean" then
    return
  end
  self.data.isBkgSoundEffectEnable = enable
end

function MiniUIQQMusicPlayPianoModel:IsOtherSoundEnable()
  return self.data.isOtherSoundEnable
end

function MiniUIQQMusicPlayPianoModel:SetOtherSoundEnable(enable)
  if type(enable) ~= "boolean" then
    return
  end
  self.data.isOtherSoundEnable = enable
end

function MiniUIQQMusicPlayPianoModel:SetStartPos(pos)
  if type(pos) ~= "table" then
    return
  end
  self.data.startPos = pos
end

function MiniUIQQMusicPlayPianoModel:GetStartPos()
  return self.data.startPos
end

function MiniUIQQMusicPlayPianoModel:GetSlideLimit()
  return self.data.slideLimit
end

function MiniUIQQMusicPlayPianoModel:SetPlayRangeMode(playMode)
  if type(playMode) ~= "number" or playMode < self.data.PlayType.ONE_ROW or playMode > self.data.PlayType.THREE_ROW then
    return
  end
  self.data.playRangeMode = playMode
end

function MiniUIQQMusicPlayPianoModel:GetPlayRangeMode()
  return self.data.playRangeMode
end

function MiniUIQQMusicPlayPianoModel:SetFirstVocalRangeType(vocalRangeType)
  if type(vocalRangeType) ~= "number" then
    return
  end
  if vocalRangeType < self.data.VocalRange.BIG_WORD_ONE or vocalRangeType > self.data.VocalRange.SMALL_WORD_FOUR then
    return
  end
  self.data.firstVocalRangeType = vocalRangeType
end

function MiniUIQQMusicPlayPianoModel:GetFirstVocalRangeType()
  return self.data.firstVocalRangeType
end

function MiniUIQQMusicPlayPianoModel:SetBlackKeyVisible(visible)
  if type(visible) ~= "boolean" then
    return
  end
  self.data.blackKeyVisible = visible
end

function MiniUIQQMusicPlayPianoModel:GetBlackKeyVisible()
  return self.data.blackKeyVisible
end

function MiniUIQQMusicPlayPianoModel:GetMaxVocalRange()
  if self.data.playRangeMode == self.data.PlayType.TWO_ROW then
    return self.data.VocalRange.SMALL_WORD_THREE
  elseif self.data.playRangeMode == self.data.PlayType.THREE_ROW then
    return self.data.VocalRange.SMALL_WORD_TWO
  else
    return self.data.VocalRange.SMALL_WORD_FOUR
  end
end

function MiniUIQQMusicPlayPianoModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIQQMusicPlayPianoModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUIQQMusicPlayPianoModel:isAutoPlayOpen()
  if ns_version and ns_version.piano_demo then
    return check_apiid_ver_conditions2(ns_version.piano_demo)
  end
  return false
end

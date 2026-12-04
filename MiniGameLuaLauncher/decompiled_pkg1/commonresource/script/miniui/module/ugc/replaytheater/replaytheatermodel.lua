local ReplayTheaterModel = Class("ReplayTheaterModel", ClassList.UIBaseModel)

function ReplayTheaterModel:Create(param)
  return ClassList.ReplayTheaterModel.new(param)
end

function ReplayTheaterModel:Init()
  self.t_Edit_music = {
    "sounds/music/bgm1.ogg",
    "sounds/music/bgm2.ogg",
    "sounds/music/bgm3.ogg",
    "sounds/music/bgm4.ogg",
    "sounds/music/bgm5.ogg",
    "sounds/music/bgm6.ogg",
    "sounds/music/bgm7.ogg",
    "sounds/music/bgm8.ogg"
  }
  self.itemMaxNum = 40
  self.SETTING_TYPE = {
    LENS = 0,
    SUBTITLE = 1,
    MUSIC = 2,
    EFFECT = 3,
    HIDEALL = 4,
    EMPTY = 5
  }
  self.EFFECTSETTING_STATE = {NORMAL = 0, EMPTY = 1}
  self.mainParam = {
    sumTime = 0,
    sumWidth = 958,
    bIsPreview = false,
    nPreviewTime = 0,
    bIsPause = false
  }
  self.videoRecodParam = {
    curSpeed = 1,
    Init = function(self)
      self.curSpeed = 1
    end
  }
  self.lensParam = {
    titleName = GetS(7525),
    curLenNum = 0,
    curBtnIndex = 1,
    bDirty = false,
    paramSet = {}
  }
  self.subtitleParam = {
    titleName = GetS(7540),
    curBtnIndex = 1,
    curStringNum = 0,
    paramSet = {}
  }
  self.specialEffectsParam = {
    titleName = GetS(7575),
    sumTime = 0,
    sumSpecialEffectsNum = 0,
    curBtnIndex = 1,
    curPlayingIndex = 0,
    paramSet = {}
  }
  self.musicParam = {
    titleName = GetS(7552),
    sumTime = 0,
    sumMusicNum = 0,
    curBtnIndex = 1,
    curPlayingIndex = 0,
    paramSet = {}
  }
  self.specialEffectsList = {
    GetS(7578),
    GetS(7579),
    GetS(7580),
    GetS(7582)
  }
  self.specialEffectsListIcon = {
    "luzhi_bd_bubble",
    "luzhi_bd_yunwu",
    "luzhi_bd_star",
    "luzhi_bd_flower"
  }
  self.videoRecordStringParam = {
    curSpeed = 1,
    Init = function(self)
      self.curSpeed = 1
    end
  }
end

function ReplayTheaterModel:InitMapEditParam()
end

function ReplayTheaterModel:Refresh()
  self.mainParam.sumTime = GetRecordPkgManager():getTotalTime()
  self.mainParam.bIsPause = true
end

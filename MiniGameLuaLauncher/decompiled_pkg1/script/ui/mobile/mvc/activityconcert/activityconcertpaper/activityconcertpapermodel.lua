local ActivityConcertPaperModel = Class("ActivityConcertPaperModel", ClassList.UIBaseModel)

function ActivityConcertPaperModel:Create(params)
  local obj = ClassList.ActivityConcertPaperModel.new(params)
  obj:AfterInit()
  return obj
end

function ActivityConcertPaperModel:Init(param)
  self.super:Init(param)
end

function ActivityConcertPaperModel:AfterInit()
  print("=======ActivityConcertPaperModel:AfterInit()=======")
  self.data.letterCfg = {}
  self.data.playerData = {}
  self.data.curModelViewAngle = 0
end

function ActivityConcertPaperModel:SetIncomingParam(param)
  self.super:SetIncomingParam(param)
end

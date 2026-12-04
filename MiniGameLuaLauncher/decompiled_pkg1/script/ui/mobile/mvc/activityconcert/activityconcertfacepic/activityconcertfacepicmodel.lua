local ActivityConcertFacePicModel = Class("ActivityConcertFacePicModel", ClassList.UIBaseModel)

function ActivityConcertFacePicModel:Create(params)
  local obj = ClassList.ActivityConcertFacePicModel.new(params)
  obj:AfterInit()
  return obj
end

function ActivityConcertFacePicModel:Init(param)
  self.super:Init(param)
end

function ActivityConcertFacePicModel:AfterInit()
  print("=======ActivityConcertFacePicModel:AfterInit()=======")
  self.data.letterCfg = {}
  self.data.playerData = {}
  self.data.curModelViewAngle = 0
end

function ActivityConcertFacePicModel:SetIncomingParam(param)
  self.super:SetIncomingParam(param)
end

local TeamVocieNewbieGuideModel = Class("TeamVocieNewbieGuideModel", ClassList.UIBaseModel)

function TeamVocieNewbieGuideModel:Create(param)
  return ClassList.TeamVocieNewbieGuideModel.new(param)
end

function TeamVocieNewbieGuideModel:Init(param)
  self.super:Init(param)
end

function TeamVocieNewbieGuideModel:GetNode()
  return self:GetIncomingParam().node
end

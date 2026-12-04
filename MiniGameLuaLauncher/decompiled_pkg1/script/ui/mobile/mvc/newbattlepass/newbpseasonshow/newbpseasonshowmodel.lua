local NewBPSeasonShowModel = Class("NewBPSeasonShowModel", ClassList.UIBaseModel)

function NewBPSeasonShowModel:Create(param)
  return ClassList.NewBPSeasonShowModel.new(param)
end

function NewBPSeasonShowModel:Init(param)
  self:Reset()
end

function NewBPSeasonShowModel:Reset()
  self.data.ActorViewAngle_Right = 0
  self.data.ActorViewAngle = 0
end

function NewBPSeasonShowModel:SetActorViewAngle(angle)
  self.data.ActorViewAngle = angle
end

function NewBPSeasonShowModel:GetActorViewAngle()
  return self.data.ActorViewAngle
end

function NewBPSeasonShowModel:SetShowStep(step)
  self.data.ShowStep = step
end

function NewBPSeasonShowModel:GetShowStep()
  return self.data.ShowStep
end

function NewBPSeasonShowModel:SetActorViewAngle_Right(angle)
  self.data.ActorViewAngle_Right = angle
end

function NewBPSeasonShowModel:GetActorViewAngle_Right()
  return self.data.ActorViewAngle_Right
end

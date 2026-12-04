local SimpleCreateTeamBoxModel = Class("SimpleCreateTeamBoxModel", ClassList.UIBaseModel)

function SimpleCreateTeamBoxModel:Create(param)
  return ClassList.SimpleCreateTeamBoxModel.new(param)
end

function SimpleCreateTeamBoxModel:Init(param)
  self.super:Init(param)
end

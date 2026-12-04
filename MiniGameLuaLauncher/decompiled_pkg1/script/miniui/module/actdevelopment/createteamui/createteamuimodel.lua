local CreateTeamUiModel = Class("CreateTeamUiModel", ClassList.UIBaseModel)

function CreateTeamUiModel:Create(param)
  return ClassList.CreateTeamUiModel.new(param)
end

function CreateTeamUiModel:Init(param)
  self.super:Init(param)
  self.CreateTeamData = {}
  self.CreateTeamData.playerNum = 6
  self.CreateTeamData.isPublic = true
end

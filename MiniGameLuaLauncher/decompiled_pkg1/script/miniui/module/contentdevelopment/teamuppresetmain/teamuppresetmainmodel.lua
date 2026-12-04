local TeamupPreSetMainModel = Class("TeamupPreSetMainModel", ClassList.UIBaseModel)

function TeamupPreSetMainModel:Create(param)
  return ClassList.TeamupPreSetMainModel.new(param)
end

function TeamupPreSetMainModel:Init(param)
  self.super:Init(param)
  self.defaultTeamName = AccountManager:getNickName() .. GetS(26114)
end

return TeamupPreSetMainModel

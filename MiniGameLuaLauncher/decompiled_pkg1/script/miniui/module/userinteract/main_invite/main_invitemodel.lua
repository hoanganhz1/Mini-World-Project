local main_inviteModel = Class("main_inviteModel", ClassList.UIBaseModel)

function main_inviteModel:Create(param)
  return ClassList.main_inviteModel.new(param)
end

function main_inviteModel:Init(param)
  self.super:Init(param)
end

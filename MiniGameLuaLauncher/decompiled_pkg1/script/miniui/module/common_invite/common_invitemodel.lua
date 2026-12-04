local common_inviteModel = Class("common_inviteModel", ClassList.UIBaseModel)

function common_inviteModel:Create(param)
  return ClassList.common_inviteModel.new(param)
end

function common_inviteModel:Init(param)
  self.super:Init(param)
end

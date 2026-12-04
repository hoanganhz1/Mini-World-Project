local actorInviteTipModel = Class("actorInviteTipModel", ClassList.UIBaseModel)

function actorInviteTipModel:Create(param)
  return ClassList.actorInviteTipModel.new(param)
end

function actorInviteTipModel:Init(param)
  self.super:Init(param)
end

return actorInviteTipModel

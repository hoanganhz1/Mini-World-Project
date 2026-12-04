local TeamupMsgBoxModel = Class("TeamupMsgBoxModel", ClassList.UIBaseModel)

function TeamupMsgBoxModel:Create(param)
  return ClassList.TeamupMsgBoxModel.new(param)
end

function TeamupMsgBoxModel:Init(param)
  self.super:Init(param)
end

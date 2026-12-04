local Party_mainModel = Class("Party_mainModel", ClassList.UIBaseModel)

function Party_mainModel:Create(param)
  return ClassList.Party_mainModel.new(param)
end

function Party_mainModel:Init(param)
  self.super:Init(param)
end

return Party_mainModel

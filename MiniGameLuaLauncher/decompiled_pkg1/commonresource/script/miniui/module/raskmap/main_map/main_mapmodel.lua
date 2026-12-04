local pixelmapModel = Class("pixelmapModel", ClassList.UIBaseModel)

function pixelmapModel:Create(param)
  return ClassList.pixelmapModel.new(param)
end

function pixelmapModel:Init(param)
  self.super:Init(param)
end

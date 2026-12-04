local localTestToolModel = Class("localTestToolModel", ClassList.UIBaseModel)

function localTestToolModel:Create(param)
  return ClassList.localTestToolModel.new(param)
end

function localTestToolModel:Init(param)
  self.super:Init(param)
end

local BlockSetGravityModel = Class("BlockSetGravityModel", ClassList.UIBaseModel)

function BlockSetGravityModel:Create(param)
  return ClassList.BlockSetGravityModel.new(param)
end

function BlockSetGravityModel:Init()
  self.data = {}
end

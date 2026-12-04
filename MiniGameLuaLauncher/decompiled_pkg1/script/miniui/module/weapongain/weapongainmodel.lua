local weaponGainModel = Class("weaponGainModel", ClassList.UIBaseModel)

function weaponGainModel:Create(param)
  return ClassList.weaponGainModel.new(param)
end

function weaponGainModel:Init(param)
  self.super:Init(param)
end

return weaponGainModel

local weaponUseDescModel = Class("weaponUseDescModel", ClassList.UIBaseModel)

function weaponUseDescModel:Create(param)
  return ClassList.weaponUseDescModel.new(param)
end

function weaponUseDescModel:Init(param)
  self.super:Init(param)
end

return weaponUseDescModel

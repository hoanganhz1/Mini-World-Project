local activityTreasureHelpModel = Class("activityTreasureHelpModel", ClassList.UIBaseModel)

function activityTreasureHelpModel:Create(param)
  return ClassList.activityTreasureMainModel.new(param)
end

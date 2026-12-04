local activityTreasureRemindModel = Class("activityTreasureRemindModel", ClassList.UIBaseModel)

function activityTreasureRemindModel:Create(param)
  return ClassList.activityTreasureMainModel.new(param)
end

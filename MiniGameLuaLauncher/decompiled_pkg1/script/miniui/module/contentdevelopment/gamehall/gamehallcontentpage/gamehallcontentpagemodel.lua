local GameHallContentPageModel = ClassEx("GameHallContentPageModel", ClassList.UIBaseModel)

function GameHallContentPageModel:Create(param)
  return ClassList.GameHallContentPageModel.new(param)
end

function GameHallContentPageModel:Init(param)
  self.super:Init(param)
end

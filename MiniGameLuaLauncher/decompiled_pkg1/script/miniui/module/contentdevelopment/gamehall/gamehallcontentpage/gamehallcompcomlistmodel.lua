local GameHallCompComListModel = ClassEx("GameHallCompComListModel", ClassList.UIBaseModel)

function GameHallCompComListModel:Create(param)
  return ClassList.GameHallCompComListModel.new(param)
end

function GameHallCompComListModel:Init(param)
  self.super:Init(param)
end

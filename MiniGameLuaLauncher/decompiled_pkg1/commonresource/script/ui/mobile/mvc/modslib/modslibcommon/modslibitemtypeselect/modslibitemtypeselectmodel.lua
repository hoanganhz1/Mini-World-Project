local ModsLibItemTypeSelectModel = Class("ModsLibItemTypeSelectModel", ClassList.UIBaseModel)

function ModsLibItemTypeSelectModel:Create(param)
  return ClassList.ModsLibItemTypeSelectModel.new(param)
end

function ModsLibItemTypeSelectModel:Init()
  self.data.curIndex = 0
end

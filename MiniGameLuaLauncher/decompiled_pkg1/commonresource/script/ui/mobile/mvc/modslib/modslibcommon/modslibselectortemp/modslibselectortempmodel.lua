local ModsLibSelectorTempModel = Class("ModsLibSelectorTempModel", ClassList.UIBaseModel)

function ModsLibSelectorTempModel:Create(param)
  return ClassList.ModsLibSelectorTempModel.new(param)
end

function ModsLibSelectorTempModel:Init()
  self.data.curCellIndex = 0
end

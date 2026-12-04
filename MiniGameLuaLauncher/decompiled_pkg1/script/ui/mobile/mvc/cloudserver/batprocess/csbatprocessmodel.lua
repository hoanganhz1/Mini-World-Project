local CSBatProcessModel = Class("CSBatProcessModel", ClassList.UIBaseModel)

function CSBatProcessModel:Create(param)
  return ClassList.CSBatProcessModel.new(param)
end

function CSBatProcessModel:Init()
  self.data.LatestVersion = ""
  self.data.SelectedRoom = {}
  self.data.currFilterIndex = 0
  self.data.showFilterBtns = false
  self.data.allPick = false
end

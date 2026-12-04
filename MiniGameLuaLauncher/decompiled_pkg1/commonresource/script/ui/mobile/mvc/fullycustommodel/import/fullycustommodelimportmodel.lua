local FullyCustomModelImportModel = Class("FullyCustomModelImportModel", ClassList.UIBaseModel)

function FullyCustomModelImportModel:Create(param)
  return ClassList.FullyCustomModelImportModel.new(param)
end

function FullyCustomModelImportModel:Init()
  self.data.classes = {}
  self.data.callBack = nil
  self.data.curModel = nil
  self.data.curType = 1
  self.data.modelType = nil
  self.data.mapModelClass = {}
  self.data.resModelClass = {}
  self.data.maxClassNum = 0
end

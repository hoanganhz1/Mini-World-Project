local FCMImportModel = Class("FCMImportModel", ClassList.UIBaseModel)

function FCMImportModel:Create(param)
  return ClassList.FCMImportModel.new(param)
end

function FCMImportModel:Init(param)
  self.super:Init(param)
  self.data.classes = {}
  self.data.callBack = nil
  self.data.curModel = nil
  self.data.curType = 1
  self.data.modelType = nil
  self.data.mapModelClass = {}
  self.data.resModelClass = {}
  self.data.maxClassNum = 0
end

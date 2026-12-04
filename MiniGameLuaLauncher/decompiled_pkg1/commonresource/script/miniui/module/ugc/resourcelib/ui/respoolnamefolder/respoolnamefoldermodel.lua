local ResPoolNameFolderModel = Class("ResPoolNameFolderModel", ClassList.UIBaseModel)

function ResPoolNameFolderModel:Create(param)
  return ClassList.ResPoolNameFolderModel.new(param)
end

function ResPoolNameFolderModel:Init(param)
  self.super:Init(param)
end

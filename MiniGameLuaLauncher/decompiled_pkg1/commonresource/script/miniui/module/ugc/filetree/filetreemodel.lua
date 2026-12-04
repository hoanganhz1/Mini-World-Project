local FileTreeModel = Class("FileTreeModel", ClassList.UIBaseModel)

function FileTreeModel:Create(param)
  return ClassList.FileTreeModel.new(param)
end

function FileTreeModel:Init(param)
  self.super:Init(param)
  self.fileData = {}
end

function FileTreeModel:AddData(data)
  table.insert(self.fileData, data)
end

function FileTreeModel:GetDataCount()
  return #self.fileData
end

function FileTreeModel:GetDataByIndex(index)
  return self.fileData[index]
end

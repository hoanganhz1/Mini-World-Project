local UnactiveCloudArchiveModel = Class("UnactiveCloudArchiveModel", ClassList.UIBaseModel)

function UnactiveCloudArchiveModel:Create(param)
  return ClassList.UnactiveCloudArchiveModel.new(param)
end

function UnactiveCloudArchiveModel:Init(param)
  self.mapSelectStatus = {}
end

function UnactiveCloudArchiveModel:UpdateMapSelectStatus(worldid, isSelect)
  self.mapSelectStatus[worldid] = isSelect
end

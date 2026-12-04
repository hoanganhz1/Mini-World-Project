local DataCenterWorkDetailModel = Class("DataCenterWorkDetailModel", ClassList.UIBaseModel)

function DataCenterWorkDetailModel:Create(param)
  return ClassList.DataCenterWorkDetailModel.new(param)
end

function DataCenterWorkDetailModel:Init(param)
  self.super:Init(param)
end

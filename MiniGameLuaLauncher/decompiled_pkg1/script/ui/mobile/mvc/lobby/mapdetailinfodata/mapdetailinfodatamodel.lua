local MapDetailInfoDataModel = Class("MapDetailInfoDataModel", ClassList.UIBaseModel)

function MapDetailInfoDataModel:Create(param)
  return ClassList.MapDetailInfoDataModel.new(param)
end

function MapDetailInfoDataModel:Init(param)
  self.data = param
end

function MapDetailInfoDataModel:GetData()
  return self.data
end

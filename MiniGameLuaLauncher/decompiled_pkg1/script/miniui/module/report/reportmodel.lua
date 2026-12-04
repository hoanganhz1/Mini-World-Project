local ReportModel = Class("ReportModel", ClassList.UIBaseModel)

function ReportModel:Create(param)
  return ClassList.ReportModel.new(param)
end

function ReportModel:Init(param)
  self.super:Init(param)
end

return ReportModel

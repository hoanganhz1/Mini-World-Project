local MiniWorksTemplateModel = Class("MiniWorksTemplateModel", ClassList.UIBaseModel)

function MiniWorksTemplateModel:Create(param)
  return ClassList.MiniWorksTemplateModel.new(param)
end

function MiniWorksTemplateModel:Init()
  self.data.CurLable = 1
  self.data.CurOrder = 1
  self.data.MapTemplateList = {}
end

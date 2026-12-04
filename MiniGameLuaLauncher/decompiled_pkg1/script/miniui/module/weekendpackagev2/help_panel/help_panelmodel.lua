local help_panelModel = Class("help_panelModel", ClassList.UIBaseModel)

function help_panelModel:Create(param)
  return ClassList.help_panelModel.new(param)
end

function help_panelModel:Init(param)
  self.super:Init(param)
end

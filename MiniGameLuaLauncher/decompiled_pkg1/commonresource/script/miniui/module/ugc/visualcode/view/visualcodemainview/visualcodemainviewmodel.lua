local VisualCodeMainViewModel = Class("VisualCodeMainViewModel", ClassList.UIBaseModel)

function VisualCodeMainViewModel:Create(param)
  return ClassList.VisualCodeMainViewModel.new(param)
end

function VisualCodeMainViewModel:Init(param)
  self.super:Init(param)
end

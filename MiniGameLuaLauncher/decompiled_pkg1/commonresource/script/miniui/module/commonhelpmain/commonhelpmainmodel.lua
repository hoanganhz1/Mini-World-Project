local commonHelpMainModel = Class("commonHelpMainModel", ClassList.UIBaseModel)

function commonHelpMainModel:Create(param)
  return ClassList.commonHelpMainModel.new(param)
end

function commonHelpMainModel:Init(param)
  self.super:Init(param)
end

return commonHelpMainModel

local lettersFramePageModel = Class("lettersFramePageModel", ClassList.UIBaseModel)

function lettersFramePageModel:Create(param)
  return ClassList.lettersFramePageModel.new(param)
end

function lettersFramePageModel:Init(param)
  self.super:Init(param)
end

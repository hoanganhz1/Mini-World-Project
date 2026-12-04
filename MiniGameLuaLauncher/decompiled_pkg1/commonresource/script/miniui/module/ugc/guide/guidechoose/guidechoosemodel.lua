local GuideChooseModel = Class("GuideChooseModel", ClassList.UIBaseModel)

function GuideChooseModel:Create(param)
  return ClassList.GuideChooseModel.new(param)
end

function GuideChooseModel:Init(param)
  self.super:Init(param)
end

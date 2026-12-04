local HouseFromCommentModel = Class("HouseFromCommentModel", ClassList.UIBaseModel)

function HouseFromCommentModel:Create(param)
  return ClassList.HouseFromCommentModel.new(param)
end

function HouseFromCommentModel:Init(param)
  self.super:Init(param)
end

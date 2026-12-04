local FeedbackModel = Class("FeedbackModel", ClassList.UIBaseModel)

function FeedbackModel:Create(param)
  return ClassList.FeedbackModel.new(param)
end

function FeedbackModel:Init()
  self.data.selectTick = 0
end

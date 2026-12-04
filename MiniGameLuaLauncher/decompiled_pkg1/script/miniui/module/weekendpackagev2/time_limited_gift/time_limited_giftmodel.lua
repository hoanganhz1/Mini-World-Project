local Time_limited_giftModel = Class("Time_limited_giftModel", ClassList.UIBaseModel)

function Time_limited_giftModel:Create(param)
  return ClassList.Time_limited_giftModel.new(param)
end

function Time_limited_giftModel:Init(param)
  self.super:Init(param)
end

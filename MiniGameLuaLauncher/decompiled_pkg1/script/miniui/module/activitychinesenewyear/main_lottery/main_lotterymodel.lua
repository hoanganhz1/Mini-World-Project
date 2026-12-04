local main_lotteryModel = Class("main_lotteryModel", ClassList.UIBaseModel)

function main_lotteryModel:Create(param)
  return ClassList.main_lotteryModel.new(param)
end

function main_lotteryModel:Init(param)
  self.super:Init(param)
end

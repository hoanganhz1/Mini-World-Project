local MisraDiscountMallModel = Class("MisraDiscountMallModel", ClassList.UIBaseModel)

function MisraDiscountMallModel:Create(param)
  return ClassList.MisraDiscountMallModel.new(param)
end

function MisraDiscountMallModel:Init(param)
  self.super:Init(param)
  self.curGroupIndex = 0
end

function MisraDiscountMallModel:setCurGroupIndex(index)
  self.curGroupIndex = index
end

function MisraDiscountMallModel:getCurGroupIndex()
  return self.curGroupIndex
end

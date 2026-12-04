local TopTipLayerModel = Class("TopTipLayerModel", ClassList.UIBaseModel)

function TopTipLayerModel:Create(param)
  return ClassList.TopTipLayerModel.new(param)
end

function TopTipLayerModel:Init(param)
  self.super:Init(param)
end

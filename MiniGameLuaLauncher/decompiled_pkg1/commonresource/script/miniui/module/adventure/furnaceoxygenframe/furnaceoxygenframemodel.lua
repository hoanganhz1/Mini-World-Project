local furnaceOxygenFrameModel = Class("furnaceOxygenFrameModel", ClassList.UIBaseModel)

function furnaceOxygenFrameModel:Create(param)
  return ClassList.furnaceOxygenFrameModel.new(param)
end

function furnaceOxygenFrameModel:Init(param)
  self.super:Init(param)
end

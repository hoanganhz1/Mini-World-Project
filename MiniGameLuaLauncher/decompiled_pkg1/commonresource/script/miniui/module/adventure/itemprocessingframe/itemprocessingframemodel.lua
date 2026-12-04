local ItemProcessingFrameModel = ClassEx("ItemProcessingFrameModel", ClassList.UIBaseModel)

function ItemProcessingFrameModel:Create(param)
  return ClassList.ItemProcessingFrameModel.new(param)
end

function ItemProcessingFrameModel:Init(param)
  self.super:Init(param)
end

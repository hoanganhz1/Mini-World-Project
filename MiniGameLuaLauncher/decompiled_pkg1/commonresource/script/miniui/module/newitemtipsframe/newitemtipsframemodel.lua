local newItemTipsFrameModel = ClassEx("newItemTipsFrameModel", ClassList.UIBaseModel)

function newItemTipsFrameModel:Create(param)
  return ClassList.newItemTipsFrameModel.new(param)
end

function newItemTipsFrameModel:Init(param)
  self.super:Init(param)
end

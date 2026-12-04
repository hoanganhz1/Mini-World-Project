local NpcTradeFrameModel = Class("NpcTradeFrameModel", ClassList.UIBaseModel)

function NpcTradeFrameModel:Create(param)
  return ClassList.NpcTradeFrameModel.new(param)
end

function NpcTradeFrameModel:Init(param)
  self.super:Init(param)
end

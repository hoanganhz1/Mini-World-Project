local signalParserFrameModel = Class("signalParserFrameModel", ClassList.UIBaseModel)

function signalParserFrameModel:Create(param)
  return ClassList.signalParserFrameModel.new(param)
end

function signalParserFrameModel:Init(param)
  self.super:Init(param)
end

local InstructionParserFramePageModel = Class("InstructionParserFramePageModel", ClassList.UIBaseModel)

function InstructionParserFramePageModel:Create(param)
  return ClassList.InstructionParserFramePageModel.new(param)
end

function InstructionParserFramePageModel:Init(param)
  self.super:Init(param)
end

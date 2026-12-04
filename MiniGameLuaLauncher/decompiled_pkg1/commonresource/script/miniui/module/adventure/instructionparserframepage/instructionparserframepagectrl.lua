local InstructionParserFramePageCtrl = Class("InstructionParserFramePageCtrl", ClassList.UIBaseCtrl)

function InstructionParserFramePageCtrl:Create(param)
  return ClassList.InstructionParserFramePageCtrl.new(param)
end

function InstructionParserFramePageCtrl:Init(param)
  self.super:Init(param)
end

function InstructionParserFramePageCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function InstructionParserFramePageCtrl:Refresh()
  self.super:Refresh()
end

function InstructionParserFramePageCtrl:Reset()
  self.super:Reset()
end

function InstructionParserFramePageCtrl:Remove()
  self.super:Reset()
end

function InstructionParserFramePageCtrl:FGUIHandleEvent(eventName)
end

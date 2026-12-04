local ExplainFrameCtrl = ClassEx("ExplainFrameCtrl", ClassList.UIBaseCtrl)

function ExplainFrameCtrl:Create(param)
  return ClassList.ExplainFrameCtrl.new(param)
end

function ExplainFrameCtrl:Init(param)
end

function ExplainFrameCtrl:Start()
end

function ExplainFrameCtrl:Refresh()
  local incomingParam = self.model:GetIncomingParam()
  self.view:Update(incomingParam)
end

function ExplainFrameCtrl:Reset()
end

function ExplainFrameCtrl:CloseBtnClicked()
  GetInst("MiniUIManager"):CloseUI("ExplainFrameAutoGen")
end

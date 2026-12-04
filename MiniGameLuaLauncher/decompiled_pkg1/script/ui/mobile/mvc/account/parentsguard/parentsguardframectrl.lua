local ParentsGuardFrameCtrl = Class("ParentsGuardFrameCtrl", ClassList.UIBaseCtrl)

function ParentsGuardFrameCtrl:Create(param)
  return ClassList.ParentsGuardFrameCtrl.new(param)
end

function ParentsGuardFrameCtrl:Init(param)
  self.isGotoLoginFrame = false
end

function ParentsGuardFrameCtrl:Start()
end

function ParentsGuardFrameCtrl:Refresh()
  local param = self.model:GetIncomingParam() or {}
  local msgText = param.msgText or ""
  self.isGotoLoginFrame = param.isGotoLoginFrame or false
  self.view:UpdateUI(msgText)
end

function ParentsGuardFrameCtrl:Reset()
  self.isGotoLoginFrame = false
end

function ParentsGuardFrameCtrl:CloseBtnClicked()
  local gotoLoginFrame = self.isGotoLoginFrame
  GetInst("UIManager"):Close(self.define.uiName)
  if gotoLoginFrame then
    g_returnToLoginFrame()
  end
end

function OpenParentsGuardFrame(msgText, isGotoLoginFrame)
  GetInst("UIManager"):Open("ParentsGuardFrame", {msgText = msgText, isGotoLoginFrame = isGotoLoginFrame})
end

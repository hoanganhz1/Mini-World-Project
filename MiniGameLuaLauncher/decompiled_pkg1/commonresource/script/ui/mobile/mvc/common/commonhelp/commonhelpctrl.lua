local CommonHelpCtrl = Class("CommonHelpCtrl", ClassList.UIBaseCtrl)

function CommonHelpCtrl:Create(param)
  return ClassList.CommonHelpCtrl.new(param)
end

function CommonHelpCtrl:Init(param)
end

function CommonHelpCtrl:Start()
end

function CommonHelpCtrl:Refresh()
  self.define.incomingParam = self.model:GetIncomingParam()
  self.view:InitLayout()
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(true)
  end
  if self.define.incomingParam and self.define.incomingParam.popupCallfn then
    self.define.incomingParam.popupCallfn()
  end
end

function CommonHelpCtrl:Reset()
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(false)
  end
end

function CommonHelpCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function CommonHelpCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
end

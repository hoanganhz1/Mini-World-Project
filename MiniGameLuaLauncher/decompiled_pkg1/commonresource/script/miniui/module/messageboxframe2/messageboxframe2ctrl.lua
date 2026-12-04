local MessageBoxFrame2Ctrl = Class("MessageBoxFrame2Ctrl", ClassList.UIBaseCtrl)

function MessageBoxFrame2Ctrl:Create(param)
  return ClassList.MessageBoxFrame2Ctrl.new(param)
end

function MessageBoxFrame2Ctrl:Init(param)
  self.super:Init(param)
end

function MessageBoxFrame2Ctrl:Start()
  self.super:Start()
end

function MessageBoxFrame2Ctrl:Refresh()
  self.super:Refresh()
  if ClientCurGame and ClientCurGame:isInGame() then
    ClientCurGame:setOperateUI(true)
  end
  local param = self.model:GetIncomingParam()
  self.view:Refresh(param)
end

function MessageBoxFrame2Ctrl:Reset()
  self.super:Reset()
  if ClientCurGame and ClientCurGame:isInGame() then
    ClientCurGame:setOperateUI(false)
  end
end

function MessageBoxFrame2Ctrl:FGUIHandleEvent(eventName)
end

function MessageBoxFrame2Ctrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("MessageBoxFrame2AutoGen", true)
end

function MessageBoxFrame2Ctrl:Btn_leftClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("MessageBoxFrame2AutoGen", true)
  if MessageBoxFrame2.CallBack then
    MessageBoxFrame2.CallBack("left")
    MessageBoxFrame2.CallBack = nil
  end
end

function MessageBoxFrame2Ctrl:Btn_centerClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("MessageBoxFrame2AutoGen", true)
  if MessageBoxFrame2.CallBack then
    MessageBoxFrame2.CallBack("left")
    MessageBoxFrame2.CallBack = nil
  end
end

function MessageBoxFrame2Ctrl:Btn_rightClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("MessageBoxFrame2AutoGen", true)
  if MessageBoxFrame2.CallBack then
    MessageBoxFrame2.CallBack("right")
    MessageBoxFrame2.CallBack = nil
  end
end

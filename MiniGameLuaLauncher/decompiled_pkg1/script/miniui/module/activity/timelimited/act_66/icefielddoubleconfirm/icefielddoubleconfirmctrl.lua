local IceFieldDoubleConfirmCtrl = Class("IceFieldDoubleConfirmCtrl", ClassList.UIBaseCtrl)

function IceFieldDoubleConfirmCtrl:Create(param)
  return ClassList.IceFieldDoubleConfirmCtrl.new(param)
end

function IceFieldDoubleConfirmCtrl:Init(param)
  self.super:Init(param)
end

function IceFieldDoubleConfirmCtrl:Start()
  self.super:Start()
  self.view:InitView()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bgMask, UIEventType_Click, function(obj, context)
    self:CloseView()
  end)
end

function IceFieldDoubleConfirmCtrl:CloseView()
  GetInst("MiniUIManager"):CloseUI("IceFieldDoubleConfirmAutoGen")
end

function IceFieldDoubleConfirmCtrl:Refresh()
  self.super:Refresh()
  self:RefreshView()
end

function IceFieldDoubleConfirmCtrl:RefreshView()
  local incoming = self.model:GetIncomingParam()
  if not incoming or incoming.tipsString then
  end
end

function IceFieldDoubleConfirmCtrl:Reset()
  self.super:Reset()
end

function IceFieldDoubleConfirmCtrl:Remove()
  self.super:Reset()
end

function IceFieldDoubleConfirmCtrl:FGUIHandleEvent(eventName)
end

function IceFieldDoubleConfirmCtrl:OnClickCancel(obj, context)
  self:CloseView()
  local incoming = self.model:GetIncomingParam()
  if incoming and incoming.cancelFn then
    incoming.cancelFn()
  end
end

function IceFieldDoubleConfirmCtrl:OnClickEnter(obj, context)
  self:CloseView()
  local incoming = self.model:GetIncomingParam()
  if incoming and incoming.enterFn then
    incoming.enterFn()
  end
end

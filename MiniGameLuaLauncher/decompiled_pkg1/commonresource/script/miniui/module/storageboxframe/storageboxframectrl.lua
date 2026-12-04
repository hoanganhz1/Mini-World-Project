local storageBoxFrameCtrl = Class("storageBoxFrameCtrl", ClassList.UIBaseCtrl)

function storageBoxFrameCtrl:Create(param)
  return ClassList.storageBoxFrameCtrl.new(param)
end

function storageBoxFrameCtrl:Init(param)
  self.super:Init(param)
end

function storageBoxFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function storageBoxFrameCtrl:Refresh()
  self.super:Refresh()
end

function storageBoxFrameCtrl:Reset()
  self.super:Reset()
  local param = self.model:GetIncomingParam()
  if param and param.hideCallback then
    param.hideCallback()
  end
end

function storageBoxFrameCtrl:FGUIHandleEvent(eventName)
end

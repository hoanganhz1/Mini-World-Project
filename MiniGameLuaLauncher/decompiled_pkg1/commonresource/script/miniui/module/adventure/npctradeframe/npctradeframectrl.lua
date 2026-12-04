local NpcTradeFrameCtrl = Class("NpcTradeFrameCtrl", ClassList.UIBaseCtrl)

function NpcTradeFrameCtrl:Create(param)
  return ClassList.NpcTradeFrameCtrl.new(param)
end

function NpcTradeFrameCtrl:Init(param)
  self.super:Init(param)
end

function NpcTradeFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function NpcTradeFrameCtrl:Refresh()
  self.super:Refresh()
end

function NpcTradeFrameCtrl:Reset()
  self.super:Reset()
end

function NpcTradeFrameCtrl:Remove()
  self.super:Reset()
end

function NpcTradeFrameCtrl:FGUIHandleEvent(eventName)
end

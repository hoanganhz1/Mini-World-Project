local actorInviteTipCtrl = Class("actorInviteTipCtrl", ClassList.UIBaseCtrl)

function actorInviteTipCtrl:Create(param)
  return ClassList.actorInviteTipCtrl.new(param)
end

function actorInviteTipCtrl:Init(param)
  self.super:Init(param)
end

function actorInviteTipCtrl:Start()
  self.super:Start()
  self:RegisterEvents()
end

function actorInviteTipCtrl:RegisterEvents()
  self:UnregisterEvents()
  local eventsTab = {
    {
      name = "actorInviteTip_close",
      callback = cc.handler(self, self.OnClose)
    }
  }
  self.eventHandlers = {}
  for _, eventInfo in pairs(eventsTab) do
    local eventName = eventInfo.name
    local callback = eventInfo.callback
    if not eventName or not callback then
      return
    end
    SandboxLua.eventDispatcher:CreateEvent(nil, eventName)
    local handler = SandboxLua.eventDispatcher:SubscribeEvent(nil, eventName, function(context)
      local param = context:GetParamData() or {}
      if not GetInst("MiniUIManager"):IsShown("actorInviteTip") then
        return
      end
      return callback(param)
    end)
    self.eventHandlers[eventName] = handler
  end
end

function actorInviteTipCtrl:UnregisterEvents()
  for eventName, handler in pairs(self.eventHandlers or {}) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, eventName, handler)
  end
  self.eventHandlers = {}
end

function actorInviteTipCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  self.view:InitView(param)
end

function actorInviteTipCtrl:Reset()
  self.super:Reset()
  self:UnregisterEvents()
end

function actorInviteTipCtrl:FGUIHandleEvent(eventName)
end

function actorInviteTipCtrl:OnClose()
  GetInst("MiniUIManager"):CloseUI("actorInviteTipAutoGen", true)
end

function actorInviteTipCtrl:ActorBeInviteBtn_OnClick()
  self:OnClose()
  GetInst("actionExpressionManager"):OpenActionExpression()
  SandboxLua.eventDispatcher:Emit(nil, "actionExpression_ShowActorInvite", MNSandbox.SandboxContext():SetData_Bool("isBeInvite", true))
end

return actorInviteTipCtrl

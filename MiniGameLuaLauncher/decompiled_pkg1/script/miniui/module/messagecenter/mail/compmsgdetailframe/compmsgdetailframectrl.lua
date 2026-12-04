local CompMsgDetailFrameCtrl = Class("CompMsgDetailFrameCtrl", ClassList.UIBaseCtrl)

function CompMsgDetailFrameCtrl:Create(param)
  return ClassList.CompMsgDetailFrameCtrl.new(param)
end

function CompMsgDetailFrameCtrl:Init(param)
  self.super:Init(param)
  self.param = param
end

function CompMsgDetailFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function CompMsgDetailFrameCtrl:Refresh()
  self.super:Refresh()
  self:RegisterEvents()
  self.view:ShowCurMsgDetail(self.param.msgType, self.param.param)
end

function CompMsgDetailFrameCtrl:Reset()
  self.super:Reset()
  self:UnregisterEvents()
  MiniUI_MailDetail.CloseUI()
  MiniUI_SysMsgDetail.CloseUI()
end

function CompMsgDetailFrameCtrl:RegisterEvents()
  self.eventHandlers = {}
  self.define.EVENT_NAME_LIST = {
    "MessageCenter_Msg_SetPreBtnVisible",
    "MessageCenter_Msg_SetNextBtnVisible",
    "MessageCenter_Msg_Delete",
    "MessageCenter_Mail_OnUpdateMailList"
  }
  for k, eventName in pairs(self.define.EVENT_NAME_LIST) do
    SandboxLua.eventDispatcher:CreateEvent(nil, eventName)
    local handler = SandboxLua.eventDispatcher:SubscribeEvent(nil, eventName, function(context)
      local param = context:GetParamData()
      if self[eventName] then
        return self[eventName](self, param)
      end
    end)
    self.eventHandlers[eventName] = handler
  end
end

function CompMsgDetailFrameCtrl:UnregisterEvents()
  for eventName, handler in pairs(self.eventHandlers) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, eventName, handler)
  end
  self.eventHandlers = {}
end

function CompMsgDetailFrameCtrl:FGUIHandleEvent(eventName)
end

function CompMsgDetailFrameCtrl:Btn_closeClick(eventName)
  MiniUI_MsgDetailFrame.CloseUI()
end

function CompMsgDetailFrameCtrl:Btn_preMsgClick()
  SandboxLua.eventDispatcher:Emit(nil, "MsgCenter_ChoosePreMsg", MNSandbox.SandboxContext())
end

function CompMsgDetailFrameCtrl:Btn_nextMsgClick()
  SandboxLua.eventDispatcher:Emit(nil, "MsgCenter_ChooseNextMsg", MNSandbox.SandboxContext())
end

function CompMsgDetailFrameCtrl:MessageCenter_Msg_SetPreBtnVisible(param)
  self.view:SetPreMsgBtnVisible(param.isVisible)
end

function CompMsgDetailFrameCtrl:MessageCenter_Msg_SetNextBtnVisible(param)
  self.view:SetNextMsgBtnVisible(param.isVisible)
end

function CompMsgDetailFrameCtrl:MessageCenter_Mail_OnUpdateMailList(param)
  self.view:SetMailTitle(self.param.msgType)
end

function CompMsgDetailFrameCtrl:MessageCenter_Msg_Delete(param)
  MiniUI_MsgDetailFrame.CloseUI()
end

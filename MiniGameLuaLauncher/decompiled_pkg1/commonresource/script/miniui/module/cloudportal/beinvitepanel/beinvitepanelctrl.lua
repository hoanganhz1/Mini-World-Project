local BeInvitePanelCtrl = Class("BeInvitePanelCtrl", ClassList.UIBaseCtrl)

function BeInvitePanelCtrl:Create(param)
  return ClassList.BeInvitePanelCtrl.new(param)
end

function BeInvitePanelCtrl:Init(param)
  self.super:Init(param)
end

function BeInvitePanelCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function BeInvitePanelCtrl:Refresh()
  self.super:Refresh()
  local rejectTime = get_cloud_tranfer_autoreject_time()
  self.tickTime = rejectTime
  local message = self.model:GetIncomingParam()
  self.view:InitMessage(message)
  self.view:OnUpdate(self.tickTime)
  if self.scheduler then
    GetInst("MiniUIScheduler"):unreg(self.scheduler)
  end
  local this = self
  local node = self.view.root
  self.scheduler = GetInst("MiniUIScheduler"):regPrivate(node, function()
    this.tickTime = this.tickTime - 1
    this:OnUpdate(this.tickTime)
  end, 1, rejectTime, nil, false)
end

function BeInvitePanelCtrl:Reset()
  self.super:Reset()
end

function BeInvitePanelCtrl:FGUIHandleEvent(eventName)
end

function BeInvitePanelCtrl:IsRoomHost(playerId)
  if WorldMgr then
    local ownerUin = WorldMgr:getWorldOwnerUin()
    return ownerUin == playerId
  end
  return false
end

function BeInvitePanelCtrl:M_refuseClick(obj, context)
  self:SendInvitedComfirmMsg("reject")
  self:CloseFrom()
end

function BeInvitePanelCtrl:M_confirmClick(obj, context)
  self:SendInvitedComfirmMsg("agree")
  self:CloseFrom()
end

function BeInvitePanelCtrl:SendInvitedComfirmMsg(status)
  local param = self.model:GetRecvData(status)
  if not param then
    return
  end
  local currUin = AccountManager:getUin()
  local beInvitedUin = param.beInvitedUin
  if currUin ~= beInvitedUin then
    return
  end
  if GetGameInfo():GetRoomHostType() ~= ROOM_SERVER_RENT and self:IsRoomHost(currUin) then
    SandboxLuaMsg.sendToClient(param.inviterUin, SANDBOX_LUAMSG_NAME.GLOBAL.TELEPORT_INVITE_CONFIRM_TOCLIENT, param)
  else
    SandboxLuaMsg.sendToHost(SANDBOX_LUAMSG_NAME.GLOBAL.TELEPORT_INVITE_CONFIRM_TOHOST, param)
  end
end

function BeInvitePanelCtrl:OnUpdate(deltaTime)
  if deltaTime < 0 then
    self:CloseFrom()
  elseif self.view and self.view.OnUpdate then
    self.view:OnUpdate(deltaTime)
  end
end

function BeInvitePanelCtrl:CloseFrom()
  if self.scheduler then
    GetInst("MiniUIScheduler"):unreg(self.scheduler)
    self.scheduler = nil
  end
  GetInst("MiniUIManager"):CloseUI("BeInvitePanelAutoGen")
end

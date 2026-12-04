local EVENTNAME = {
  DISPATCHER_BROADCAST_FROM_HOST = "DISPATCHER_BROADCAST_FROM_HOST",
  DISPATCHER_BROADCAST_FROM_CLIENT = "DISPATCHER_BROADCAST_FROM_CLIENT"
}
local BroadcastConfig = {}

function BroadcastConfig:RigisterRentServerEvent()
  self:UnRigisterRentServerEvent()
  self.handler = SandboxLuaMsg:SubscibeMsgHandle(EVENTNAME.DISPATCHER_BROADCAST_FROM_CLIENT, function(content)
    SandboxLuaMsg.sendBroadCast(EVENTNAME.DISPATCHER_BROADCAST_FROM_HOST, content)
    self:QueueMessage(content)
  end)
  self.handler_host = SandboxLuaMsg:SubscibeMsgHandle(EVENTNAME.DISPATCHER_BROADCAST_FROM_HOST, function(content)
    self:QueueMessage(content)
  end)
end

function BroadcastConfig:UnRigisterRentServerEvent()
  if self.handler then
    SandboxLuaMsg:unSubscibeMsgHandle(self.handler)
    self.handler = nil
  end
  if self.handler_host then
    SandboxLuaMsg:unSubscibeMsgHandle(self.handler_host)
    self.handler_host = nil
  end
end

function BroadcastConfig:QueueMessage(msg)
  local castMgr = GetInst("BroadcastMgr")
  if castMgr and castMgr.QueueMessage then
    castMgr:QueueMessage(msg)
  end
end

BroadcastConfig:RigisterRentServerEvent()

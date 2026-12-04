if not SandboxClass then
  assert(false)
  return
end
local CJson = require("cjson")
local SandboxLuaMsg = SandboxClass:Class("SandboxLuaMsg")

function SandboxLuaMsg:constructor()
  self.nextLuaHandle = 1
  self.pool = {}
  _G.SandboxLuaMsg = self
end

function SandboxLuaMsg:NewLuaHandle()
  local newHandle = self.nextLuaHandle
  self.nextLuaHandle = self.nextLuaHandle + 1
  return newHandle
end

function SandboxLuaMsg:NewLuaCallback(luafunction, msgname)
  local newHandle = self:NewLuaHandle()
  self.pool[newHandle] = {}
  self.pool[newHandle].function_ = luafunction
  self.pool[newHandle].msgname_ = msgname
  return newHandle
end

function SandboxLuaMsg:SubscibeMsgHandle(msgname, luafunction)
  local handle = self:NewLuaCallback(luafunction, msgname)
  if SandboxMgr then
    SandboxMgr:subscibeEx(msgname, handle)
  end
  return handle
end

function SandboxLuaMsg:unSubscibeMsgHandle(handle)
  if SandboxMgr and self.pool[handle] then
    SandboxMgr:unSubscibeEx(self.pool[handle].msgname_)
  end
  self.pool[handle] = nil
end

function SandboxLuaMsg:Execute(handle, content)
  local callback = self.pool[handle]
  if callback then
    local content_ = CJson.decode(content)
    callback.function_(content_)
  end
end

function SandboxLuaMsg.sendToClient(uin, msgname, content)
  local str = CJson.encode(content)
  if SandboxMgr then
    SandboxMgr:sendToClient(uin, msgname, str)
  end
end

function SandboxLuaMsg.sendBroadCast(msgname, content)
  local str = CJson.encode(content)
  if SandboxMgr then
    SandboxMgr:sendBroadCast(msgname, str)
  end
end

function SandboxLuaMsg.sendToHost(msgname, content)
  local str = CJson.encode(content)
  if SandboxMgr then
    SandboxMgr:sendToHost(msgname, str)
  end
end

local function sendToHostInner(msgname, content)
  if SandboxMgr then
    SandboxMgr:sendToHost(msgname, content)
  end
end

function SandboxLuaMsg.npcAiTalkSendMsg(id, content)
  local t = {}
  t.id = id
  t.content = content
  local str = CJson.encode(t)
  sendToHostInner(SANDBOX_LUAMSG_NAME.GLOBAL.SYNC_NPC_AI_TALK_SEND_MESSAGE, str)
end

function SandboxLuaMsg.npcAiTalkSendMsgRespone(content)
  if SandboxUtilsMgr then
    local str = CJson.encode(content)
    SandboxUtilsMgr:SendToUtilsMgr(SANDBOX_LUAMSG_NAME.GLOBAL.SYNC_NPC_AI_TALK_SEND_MESSAGE_RESPONE, str)
  end
end

function SandboxLuaMsg.npcAiTalkGetMsg(id)
  if SandboxUtilsMgr then
    local t = {}
    t.id = id
    local str = CJson.encode(t)
    sendToHostInner(SANDBOX_LUAMSG_NAME.GLOBAL.SYNC_NPC_AI_TALK_GET_MESSAGE, str)
  end
end

function SandboxLuaMsg.SubscribeCloudPerformanceParams(uin, open)
  local t = {}
  t.uin = uin
  t.open = open
  local str = CJson.encode(t)
  sendToHostInner(SANDBOX_LUAMSG_NAME.CLOUD.OPEN_STUDIO_CLOUD_SERVER_PERFORMANCE_TOHOST, str)
end

function SandboxLuaMsg.npcAiTalkGetMsgRespone(content)
  if SandboxUtilsMgr then
    local str = CJson.encode(content)
    SandboxUtilsMgr:SendToUtilsMgr(SANDBOX_LUAMSG_NAME.GLOBAL.SYNC_NPC_AI_TALK_GET_MESSAGE_RESPONE, str)
  end
end

function SandboxLuaMsg.cloudAnnouncement(content)
  if SandboxUtilsMgr then
    local str = CJson.encode(content)
    SandboxUtilsMgr:SendToUtilsMgr(SANDBOX_LUAMSG_NAME.GLOBAL.SYNC_CLOUD_ANNOUNCEMENT, str)
  end
end

function SandboxLuaMsg.performanceParams(content)
  if SandboxUtilsMgr then
    local str = CJson.encode(content)
    SandboxUtilsMgr:SendToUtilsMgr(SANDBOX_LUAMSG_NAME.CLOUD.SYNC_STUDIO_CLOUD_SERVER_PERFORMANCE_TOCLIENT, str)
  end
end

_G.SandboxLuaMsg = SandboxClass.SandboxLuaMsg:new()

local TeamupChatDataManager = Class("TeamupChatDataManager")
local instance

function TeamupChatDataManager:GetInst()
  if instance == nil then
    instance = ClassList.TeamupChatDataManager.instance()
  end
  return instance
end

function TeamupChatDataManager:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function TeamupChatDataManager:Init()
  if not self.define then
    self.define = {}
  end
  if not self.data then
    self.data = {}
  end
  self.define.EventType = {team_chat = "team_chat"}
  self.define.SysMsgType = {
    TimeShow = 1,
    AntiFraud = 2,
    TeamTransfer = 3,
    TeamAdd = 4,
    TeamKick = 5,
    TeamQuit = 6
  }
  self.data.EventListener = {}
  self.data.msglist = {}
  self.data.newMessageNum = 0
  self:RegisterTeamchatMsgListener()
end

function TeamupChatDataManager:AddNewGroupChatSystemMessage(msgdata)
  if not msgdata or not msgdata.groupid then
    return
  end
  local groupidx = FindGroupChatIndex(msgdata.groupid)
  if groupidx == 0 then
    return
  end
  local groupData = friendservice.group[groupidx]
  if groupData.ignoreAll then
    return
  end
  friendservice.groupmsg.lastMsgTime = msgdata.time
  if not friendservice.groupmsg.msg[msgdata.groupid] then
    friendservice.groupmsg.msg[msgdata.groupid] = {}
    friendservice.groupmsg.msg[msgdata.groupid].list = {}
  end
  local list = friendservice.groupmsg.msg[msgdata.groupid].list
  while 50 <= #list do
    table.remove(list, 1)
  end
  table.insert(list, msgdata)
end

function TeamupChatDataManager:CreateChatMsgTemplate(uin_, text_, teamid_)
  local msgdata = {}
  msgdata.uin = uin_ or 0
  msgdata.text = text_ or ""
  msgdata.teamId = teamid_ or "0"
  msgdata.time = 0
  msgdata.extra = ""
  msgdata.isSysMsg = false
  msgdata.sysMsgType = -1
  msgdata.sysTs = 0
  msgdata.isAntiFraud = false
  msgdata.is_success = true
  return msgdata
end

function TeamupChatDataManager:GetChatMessage(teamid)
  local teamid_ = tostring(teamid)
  return self.data.msglist[teamid_] or {}
end

function TeamupChatDataManager:reqTeamChat(data, call_back)
  if data.message then
    local encryptStr = GetInst("TeamupService"):EncryptStr(data.message)
    data.message = encryptStr
  else
    data.message = ""
  end
  GetInst("TeamupService"):reqTeamChat(data, call_back)
end

function TeamupChatDataManager:RegisterTeamchatMsgListener()
  GetInst("TeamupService"):RegisterMsgListener("team_chat", self:handler(self, self.TeamchatMsgHandler))
end

function TeamupChatDataManager:TeamchatMsgHandler(ret)
  local exctraInfo = GetInst("TeamupService"):UnpackChatExtra(ret.extra)
  if ret.message == "" then
    return
  end
  if ret.extra and ret.extra ~= "" and exctraInfo.Type ~= "chat_bubble" then
    return
  end
  local teamId = tostring(ret.id)
  local decryptStr = GetInst("TeamupService"):DecryptStr(ret.message) or ""
  decryptStr = DefMgr:filterString(decryptStr)
  local msgdata = self:CreateChatMsgTemplate(tonumber(ret.member), decryptStr, teamId)
  msgdata.time = ret.ts
  if exctraInfo and exctraInfo.Type == "chat_bubble" then
    msgdata.bubble = exctraInfo.id
  end
  self:AddChatMessage(teamId, msgdata)
  SandboxLua.eventDispatcher:Emit(nil, "ON_MSG_RECIVE", MNSandbox.SandboxContext():SetData_String("data", JSON:encode({channle = "TEAM", msg = msgdata})))
  if GetInst("MiniUIManager"):GetCtrl("TeamupChat") and GetInst("MiniUIManager"):IsShown("TeamupChatAutoGen") then
    GetInst("MiniUIManager"):GetCtrl("TeamupChat"):UpdateAddChatMessages(teamId, msgdata)
  end
end

function TeamupChatDataManager:NeedShowTime(teamId)
  if #self.data.msglist[teamId] == 0 then
    return true
  end
  local curtime = os.time()
  for i = #self.data.msglist[teamId], 1, -1 do
    local msgdata = self.data.msglist[teamId][i]
    if msgdata.isSysMsg and msgdata.sysMsgType == self.define.SysMsgType.TimeShow then
      return curtime - msgdata.sysTs > 300
    end
  end
  return true
end

function TeamupChatDataManager:AddChatMessage(teamId, msgdata)
  if not self.data.msglist[teamId] then
    self.data.msglist[teamId] = {}
  end
  if Check_Safety_Platform_Switch("teamup_chat", nil, true) then
    return
  end
  if self:NeedShowTime(teamId) then
    local _msgdata = self:CreateChatMsgTemplate(nil, nil, teamId)
    _msgdata.isSysMsg = true
    _msgdata.sysMsgType = self.define.SysMsgType.TimeShow
    _msgdata.sysTs = os.time()
    table.insert(self.data.msglist[teamId], _msgdata)
  end
  table.insert(self.data.msglist[teamId], msgdata)
  if not msgdata.isSysMsg and GetInst("MiniUIManager"):GetCtrl("TeamupMain") then
    threadpool:work(function()
      GetInst("MiniUIManager"):GetCtrl("TeamupMain"):updateLastMessage()
    end)
  end
  local myTeamId = GetInst("TeamupService"):GetTeamID()
  if myTeamId and tonumber(teamId) == tonumber(myTeamId) then
    if GetInst("MiniUIManager"):IsShown("TeamupChat") or GetInst("MiniUIManager"):IsShown("TeamupMain") then
      self:SetNewMessageNum(0)
    else
      local newNum = self:GetNewMessageNum() + 1
      self:SetNewMessageNum(newNum)
    end
    if GetInst("MiniUIManager"):IsShown("TeamupMin") and GetInst("MiniUIManager"):GetCtrl("TeamupMin") then
      GetInst("MiniUIManager"):GetCtrl("TeamupMin"):UpdateMessageNum()
    end
  end
end

function TeamupChatDataManager:TeamTransfer(uin)
  GetInst("TeamupService"):GetProfileByUin(tonumber(uin), function(uin, playerInfo)
    local text = GetS(9312300, playerInfo.RoleInfo.NickName)
    self:AddTeamMsgToChat(text, self.define.SysMsgType.TeamTransfer)
  end)
end

function TeamupChatDataManager:TeamQuit(uin)
  GetInst("TeamupService"):GetProfileByUin(tonumber(uin), function(uin, playerInfo)
    local text = GetS(9312301, playerInfo.RoleInfo.NickName)
    self:AddTeamMsgToChat(text, self.define.SysMsgType.TeamQuit)
  end)
end

function TeamupChatDataManager:TeamKick(uin)
  GetInst("TeamupService"):GetProfileByUin(tonumber(uin), function(uin, playerInfo)
    local text = GetS(9312302, playerInfo.RoleInfo.NickName)
    self:AddTeamMsgToChat(text, self.define.SysMsgType.TeamKick)
  end)
end

function TeamupChatDataManager:TeamAdd(uin)
  GetInst("TeamupService"):GetProfileByUin(tonumber(uin), function(uin, playerInfo)
    local text = GetS(9312303, playerInfo.RoleInfo.NickName)
    self:AddTeamMsgToChat(text, self.define.SysMsgType.TeamAdd)
    if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
      ShowGameTips(text)
    end
  end)
end

function TeamupChatDataManager:AddTeamMsgToChat(_text, _type)
  local Teamdata = GetInst("TeamupService"):GetTeamupData()
  if not Teamdata then
    return
  end
  local _msgdata = self:CreateChatMsgTemplate(nil, nil, tostring(Teamdata.id))
  _msgdata.isSysMsg = true
  _msgdata.sysMsgType = _type
  _msgdata.text = _text
  self:AddChatMessage(tostring(Teamdata.id), _msgdata)
  if GetInst("MiniUIManager"):GetCtrl("TeamupChat") and GetInst("MiniUIManager"):IsShown("TeamupChatAutoGen") then
    GetInst("MiniUIManager"):GetCtrl("TeamupChat"):UpdateAddChatMessages(tostring(Teamdata.id), _msgdata)
  end
end

function TeamupChatDataManager:PackChatBubbleExtra(bubble_id)
  local info = {
    Type = "chat_bubble",
    id = bubble_id
  }
  return GetInst("TeamupService"):EncryptStr(table.tostring(info))
end

function TeamupChatDataManager:GetNewMessageNum()
  return self.data.newMessageNum
end

function TeamupChatDataManager:SetNewMessageNum(num)
  self.data.newMessageNum = num
end

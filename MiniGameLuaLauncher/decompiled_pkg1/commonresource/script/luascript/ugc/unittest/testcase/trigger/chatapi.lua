local ChatApi = ClassEx("ChatApi", ClassList.TestCaseBase)

function ChatApi:sendChat()
  local ret = GameVM.Chat:sendChat("\228\189\160\229\165\189!", self.playerid)
  if ret == ErrorCode.OK then
    self:Log("sendChatState: true")
  else
    self:Log("sendChatState: false")
    self:SetIsSuccessEx(false)
  end
end

function ChatApi:sendSystemMsg()
  local ret = GameVM.Chat:sendChat("hello!", self.playerid)
  if ret == ErrorCode.OK then
    self:Log("sendSystemMsgState: true")
  else
    self:Log("sendSystemMsgState: false")
    self:SetIsSuccessEx(false)
  end
end

function ChatApi:OnStart()
  self.playerid = GameVM.Trigger.Player:getHost()
  self:sendChat()
  self:sendSystemMsg()
end

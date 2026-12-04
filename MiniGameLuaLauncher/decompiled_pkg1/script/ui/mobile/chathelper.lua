local ChatHelper = Class("ChatHelper")
local tabCode = "\t"
local deep = 1
local instance

function ChatHelper:GetInst()
  if instance == nil then
    instance = ClassList.ChatHelper.instance()
  end
  return instance
end

function ChatHelper:Init()
  self.MAX_SAME_MESSAGE_COUNT = 4
  self.curChatFriend = 0
  self.m_aMessages = {}
  self.m_SpamPunishTimer = TimerFactory:newLazyTimer()
end

function ChatHelper:SetCurChatFriendUin(uin)
  self.curChatFriend = uin
end

function ChatHelper:GetCurChatFriendUin()
  return self.curChatFriend
end

function TransferStrToEmoji(str, emojiSize)
  if not str or str == "" or type(str) ~= "string" then
    return ""
  end
  
  local function FindEmojiExpress(str2)
    return string.find(str2, "#A")
  end
  
  local function GetEmojiExpressFormat(str2)
    local pos = FindEmojiExpress(str2)
    local emoStr = string.sub(str2, pos, pos + 4)
    return emoStr
  end
  
  local function ReplaceEmojiExpress(emoStr)
    local emojN = g_ChatConfig.transEmoji[emoStr] or ""
    local imgUrl = string.format("<img src='ui://Chat/%s'>", emojN)
    if emojiSize then
      imgUrl = string.format("<img src='ui://Chat/%s' width='%s' height='%s'>", emojN, emojiSize.width, emojiSize.height)
    end
    return imgUrl
  end
  
  local posEmojiA, posEmojiB = FindEmojiExpress(str)
  if posEmojiA and posEmojiB then
    local preStr = string.sub(str, 1, posEmojiA - 1) or ""
    local emoStr = string.sub(str, posEmojiA, posEmojiA + 4)
    local otherStr = string.sub(str, posEmojiB + 4, -1)
    if g_ChatConfig.transEmoji[emoStr] then
      if otherStr ~= nil and otherStr ~= "" then
        local newStr = preStr .. ReplaceEmojiExpress(emoStr) .. TransferStrToEmoji(otherStr, emojiSize)
        return newStr
      else
        return preStr .. ReplaceEmojiExpress(emoStr)
      end
    else
      local newStr = preStr .. string.gsub(emoStr, "#A", "") .. TransferStrToEmoji(otherStr, emojiSize)
      return newStr
    end
  else
    return str
  end
  return str
end

function ChatHelper:OpenChatView()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/Chat",
    "miniui/miniworld/c_playercenter"
  })
  GetInst("MiniUIManager"):OpenUI("chat_view", "miniui/miniworld/Chat", "chat_viewAutoGen", {
    fullScreen = {Type = "Normal"},
    disableOperateUI = true
  })
end

function ChatHelper:isSpeakingTooFast()
  return AccountManager:getSvrTime() - self.m_iLastSendChatTime <= 0
end

function ChatHelper:SendFriendMsg(targetUin, szPlayerMsg)
  ReqSendChatMessage(AccountManager:getUin(), targetUin, szPlayerMsg)
end

function ChatHelper:OpenSpeechRecognize()
  if not GetClientInfo():isAndroid() then
    return
  end
  threadpool:work(function()
    InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("OpenSpeechRecognize"):setSignature("()V"):build():invokeStatic()
  end)
end

function ChatHelper:StopSpeechRecognize()
  if not GetClientInfo():isAndroid() then
    return
  end
  threadpool:work(function()
    InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("StopSpeechRecognize"):setSignature("()V"):build():invokeStatic()
  end)
end

function ChatHelper:CancelSpeechRecognize()
  if not GetClientInfo():isAndroid() then
    return
  end
  threadpool:work(function()
    InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("CancelSpeechRecognize"):setSignature("()V"):build():invokeStatic()
  end)
end

function ReturnRecognizeVoiceData(data)
  if not data then
    return
  end
  local params = string.split(data, "_")
  if not params then
    return
  end
  if not params[1] or not params[2] then
    return
  end
  local code = tonumber(params[1])
  local content = tostring(params[2])
  if code == 0 then
    SandboxLua.eventDispatcher:Emit(nil, g_ChatConfig.EVENT.CHAT_SPEECH_RECOGNIZE_COMPLETED, MNSandbox.SandboxContext():SetData_String("content", content))
  else
    print("ReturnRecognizeVoiceData recongize failed, error", code)
  end
end

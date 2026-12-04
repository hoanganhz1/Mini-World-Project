local HomeLandChatModel = Class("HomeLandChatModel", ClassList.UIBaseModel)
local mnw = _G.mnw_my_global
local ChatCfg = _G.HomeLandChatCfg
local MyFriendListSorter = _G.MyFriendListSorter
local MyQQFriendListSorter = _G.MyQQFriendListSorter

function HomeLandChatModel:Create(param)
  return ClassList.HomeLandChatModel.new(param)
end

function HomeLandChatModel:Init()
  self.data.curNavId = ChatCfg.NavId.HomeLand
  self.data.needRefreshView = false
  self.data.chattingFriendUin = 0
  self.data.msgList = {
    [ChatCfg.NavId.HomeLand] = {},
    [ChatCfg.NavId.QQ] = {},
    [ChatCfg.NavId.Mini] = {}
  }
  self.data.loadingFlagAnimList = {}
  self.data.sendFailList = {}
  self.data.sendFailRedList = {}
  self.data.uinSendFailedList = {}
  local propList = {
    {
      "lastHomeLandSendChatTime",
      0
    },
    {
      "lastHomeLandChatMsgId",
      0
    },
    {
      "homeLandChatSpamMsg",
      {}
    },
    {
      "homeLandMsgList",
      {}
    },
    {
      "miNiAndQQMsgList",
      {}
    }
  }
  for _, v in pairs(propList) do
    mnw.interface:make_prop(self, v[1], v[2])
  end
end

function HomeLandChatModel:addSpamMsg(msg)
  table.insert(self.homeLandChatSpamMsg, msg)
end

function HomeLandChatModel:clearSpamMsg()
  for _, value in pairs(self.homeLandChatSpamMsg) do
    value = nil
  end
  self:setLastHomeLandSendChatTime(0)
end

function HomeLandChatModel:hasSpammed()
  if not PermitsCallModuleScript("getSpamPreventionMode") then
    return false
  end
  local aMessages = self.homeLandChatSpamMsg
  local length = #aMessages
  if length < ChatCfg.MaxSameMsgCount then
    return false
  end
  for i = length - ChatCfg.MaxSameMsgCount + 2, length do
    if aMessages[i - 1] ~= aMessages[i] then
      return false
    end
  end
  return true
end

function HomeLandChatModel:curNavId()
  return self.data.curNavId
end

function HomeLandChatModel:setCurNavId(id)
  self.data.curNavId = id
end

function HomeLandChatModel:isNeedRefreshView()
  return self.data.needRefreshView
end

function HomeLandChatModel:setNeedRefreshView(need)
  self.data.needRefreshView = need
end

function HomeLandChatModel:curChattingFriendUin()
  return self.data.chattingFriendUin
end

function HomeLandChatModel:setCurChattingFriendUin(uin)
  self.data.chattingFriendUin = uin
end

function HomeLandChatModel:getItemDataIndexByUin(uin)
  if self.data.curNavId == ChatCfg.NavId.HomeLand then
    return 1
  else
    local fList = self:getCurFriendsData(self.data.curNavId)
    for index, item in ipairs(fList) do
      if item.uin == uin then
        return index
      end
    end
  end
end

function HomeLandChatModel:getItemDataUinByIndex(index)
  if self.data.curNavId == ChatCfg.NavId.HomeLand then
    return 1
  else
    local fList = self:getCurFriendsData(self.data.curNavId)
    for k, item in ipairs(fList) do
      if k == index then
        return item.uin
      end
    end
  end
  return 1
end

function HomeLandChatModel:getMsgList(navId, chatUin)
  chatUin = chatUin or self.data.chattingFriendUin
  if navId == ChatCfg.NavId.HomeLand then
    return self:getHomeLandMsgList()
  elseif navId == ChatCfg.NavId.Mini or navId == ChatCfg.NavId.QQ then
    local list = self:getMiNiAndQQMsgList()
    return list[chatUin] or {}
  end
  return {}
end

function HomeLandChatModel:getOriHomeLandMsgList()
  local msgList = RoomInteractiveData and RoomInteractiveData.m_aMaskedChatMsgs or {}
  return msgList
end

function HomeLandChatModel:setMsgList(navId, chatUin)
  if navId == ChatCfg.NavId.HomeLand then
    local msgList = self:getOriHomeLandMsgList()
    local tmp = {}
    for index, value in ipairs(msgList) do
      tmp[index] = msgList[index]
    end
    local str = GetS(3637)
    if tonumber(get_game_lang()) == 0 then
      str = LuaReomve(str, " ")
    end
    str = LuaReomve(str, "\r")
    str = LuaReomve(str, "\n")
    if not (0 < #tmp and tmp[1]) or tmp[1].type ~= "sys_msg" or tmp[1].content ~= str or tmp[1].id ~= 0 then
      table.insert(tmp, 1, {
        type = "sys_msg",
        content = str,
        id = 0
      })
    end
    self:setHomeLandMsgList(tmp)
  elseif (navId == ChatCfg.NavId.Mini or navId == ChatCfg.NavId.QQ) and chatUin then
    local msgList = friendservice.chatMessages and friendservice.chatMessages[chatUin] or {}
    SortChatMessages(msgList)
    local tmp = {}
    for index, value in ipairs(msgList) do
      tmp[index] = msgList[index]
    end
    local list = self:getMiNiAndQQMsgList()
    list[chatUin] = tmp
  end
end

function HomeLandChatModel:canRefreshMsgView()
  local msgListData = self:getMsgList(self:curNavId(), self:curChattingFriendUin())
  local endMsg
  if table.num_pairs(msgListData) == 0 then
    return true
  end
  if self:curNavId() == ChatCfg.NavId.HomeLand then
    if table.num_pairs(msgListData) == 1 then
      return true
    end
    local msgList = RoomInteractiveData and RoomInteractiveData.m_aMaskedChatMsgs or {}
    if 0 < #msgList then
      endMsg = msgList[#msgList]
    end
  else
    local msgList = friendservice.chatMessages and friendservice.chatMessages[self:curChattingFriendUin()] or {}
    if 0 < #msgList then
      endMsg = msgList[#msgList]
    end
  end
  if 0 < #msgListData then
    for _, msg in pairs(msgListData) do
      if endMsg and endMsg.time and endMsg.uin == msg.uin and endMsg.time == msg.time and endMsg.text == msg.text then
        return false
      end
    end
  end
  return true
end

function HomeLandChatModel:getCurFriendsData(idx, isDoSort)
  isDoSort = isDoSort ~= false
  local retList = {}
  if idx == ChatCfg.NavId.Mini then
    if isDoSort then
      table.sort(friendservice.myfriends, MyFriendListSorter)
    end
    EnsureHasMiniCaption()
    retList = GetFriendList()
  elseif idx == ChatCfg.NavId.QQ then
    if isDoSort then
      tableQsort(friendservice.myQQfriendUins, MyQQFriendListSorter)
    end
    retList = {}
    local friendUinList = GetQQFriendList()
    for i = 1, #friendUinList do
      local uin = friendUinList[i]
      local fridData = GetQQFriendDataByUin(uin)
      if fridData then
        table.insert(retList, fridData)
      end
    end
  end
  return retList
end

function HomeLandChatModel:DoSetDefaultCurChattingUin()
  if self.data.curNavId ~= ChatCfg.NavId.HomeLand then
    local fList = self:getCurFriendsData(self.data.curNavId)
    if fList and 0 < #fList then
      self.data.chattingFriendUin = fList[1].uin
      if fList[1].uin == ChatCfg.MiniCaptainUin and 1 < #fList then
        self.data.chattingFriendUin = fList[2].uin
      end
    else
      self.data.chattingFriendUin = 0
    end
  end
end

function HomeLandChatModel:LoadIgnoreHistory()
  ns_data = ns_data or {}
  if not ns_data.friend_ignore_list then
    ns_data.friend_ignore_list = getkv("fil", "fil") or {}
  end
end

function HomeLandChatModel:getIgnoreState(uin)
  if uin then
    self:LoadIgnoreHistory()
    if ns_data and ns_data.friend_ignore_list then
      for k, v in pairs(ns_data.friend_ignore_list) do
        if k == uin then
          return v.state
        end
      end
    end
  end
  return false
end

function HomeLandChatModel:AddOrDeleteLoadingFlagAnim(kId, v)
  if kId then
    self.data.loadingFlagAnimList[kId] = v
  end
end

function HomeLandChatModel:loadingFlagAnimList()
  return self.data.loadingFlagAnimList
end

function HomeLandChatModel:isUinHadSendFailed(uin)
  for kId, v in pairs(self.data.uinSendFailedList) do
    if string.find(tostring(uin), tostring(kId)) then
      return true
    end
  end
  return false
end

function HomeLandChatModel:isMsgSendFailed(kId)
  return kId and self.data.uinSendFailedList[kId] == true
end

function HomeLandChatModel:setMsgSendFailed(kId, bFailed)
  if kId then
    self.data.uinSendFailedList[kId] = bFailed
  end
end

function HomeLandChatModel:getMsgSendFailedList()
  return self.data.uinSendFailedList
end

function HomeLandChatModel:isHomeLandChatHadRedTag()
  if self.data.curNavId ~= ChatCfg.NavId.HomeLand then
    local msgList = self:getMsgList(ChatCfg.NavId.HomeLand)
    local oriMsgList = self:getOriHomeLandMsgList()
    if 0 < #oriMsgList and #oriMsgList >= #msgList then
      return true
    end
  end
  return false
end

function HomeLandChatModel:getHomeLandChatEndMsgId()
  local msgList = self:getMsgList(ChatCfg.NavId.HomeLand)
  local endMsgId = 0
  if msgList and 0 < #msgList then
    endMsgId = msgList[#msgList].id or 0
  end
  return endMsgId
end

function HomeLandChatModel:DoReset()
  self.data.loadingFlagAnimList = {}
  self.data.sendFailList = {}
  self:DoSetDefaultCurChattingUin()
end

function HomeLandChatModel:DoUpdate()
end

function HomeLandChatModel:__generateHomeLandTestData()
  if self.data.msgList[ChatCfg.NavId.HomeLand] and #self.data.msgList[ChatCfg.NavId.HomeLand] > 0 then
    return self.data.msgList[ChatCfg.NavId.HomeLand]
  end
  local msgList = {}
  local typeStr = {"other_msg"}
  for i = 1, 30 do
    local tStr = typeStr[i % #typeStr + 1] or "sys_msg"
    local msg = {
      uin = AccountManager:getUin(),
      type = tStr,
      content = "this is [" .. tStr .. i .. "] text..",
      speaker = "123",
      result = "agree",
      translateText = "-translateText-",
      IsTranslated = false
    }
    msgList[i] = msg
  end
  self.data.msgList[ChatCfg.NavId.HomeLand] = msgList
  return msgList
end

function HomeLandChatModel:__generateMsgListTestData(tabId, chatUin)
  if self.data.msgList[tabId] and #self.data.msgList[tabId] > 0 then
    return self.data.msgList[tabId]
  end
  local desc = {
    [ChatCfg.NavId.HomeLand] = "\229\174\182\229\155\173->",
    [ChatCfg.NavId.Mini] = "\232\191\183\228\189\160\229\165\189\229\143\139->",
    [ChatCfg.NavId.QQ] = "QQ\229\165\189\229\143\139->"
  }
  local testNum = 30
  local retList = {}
  for i = 1, testNum do
    local msgData = {
      time = 1607076484,
      isSystemMsg = false,
      isTime = false,
      text = desc[tabId] .. "<-[" .. chatUin .. "]->" .. i,
      uin = 1081499270 + i,
      not_time = 1607076484,
      is_success = false
    }
    retList[i] = msgData
  end
  self.data.msgList[tabId] = retList
  return retList
end

local SocialHallModel = Class("SocialHallModel", ClassList.UIBaseModel)

function SocialHallModel:Create(param)
  return ClassList.SocialHallModel.new(param)
end

function SocialHallModel:Init(param)
  self.super:Init(param)
  self.longPressTime = 1
  self.pressExcuteTime = 3
  self.teamUpTimeDistances = 30
  self.history_id = 0
  self.inputHistory = {}
  self.uinKeys = {}
  self.friends = {}
end

function SocialHallModel:AddLongPressTime()
  self.longPressTime = self.longPressTime + 1
  return self.longPressTime >= self.pressExcuteTime
end

function SocialHallModel:ResetLongPressTime()
  self.longPressTime = 0
end

function SocialHallModel:SetCurrentChannle(channle)
  self.curChannle = channle
end

function SocialHallModel:GetCurrentChannle()
  return self.curChannle
end

function SocialHallModel:SetFriendChatUin(uin)
  self.curChatFriendUin = uin
end

function SocialHallModel:GetFriendChatUin()
  return self.curChatFriendUin
end

function SocialHallModel:GetChatData(channle, uin, bClear)
  return GetInst("SocialHallDataMgr"):GetChannleMsg(channle, uin, bClear)
end

function SocialHallModel:GetChannleNewsCount(channle)
  if channle ~= self.define.channleKeys.FRIEND then
    local data = GetInst("SocialHallDataMgr"):GetChannleMsg(channle)
    return data
  else
    local count = 0
    local uinKeys, friends = self:GetChannleFriend()
    for k, v in pairs(uinKeys) do
      local data = GetInst("SocialHallDataMgr"):GetChannleMsg(channle, v)
      count = count + data.news
    end
    return count
  end
end

function SocialHallModel:GetFriends(check, uin)
  local force = false
  if check and uin and not self.uinKeys[uin] then
    force = true
  end
  if not next(self.uinKeys) or force then
    self:UpdateFriends()
  end
  return self.uinKeys, self.friends
end

function SocialHallModel:UpdateFriends()
  self.uinKeys, self.friends = GetInst("SocialHallDataMgr"):GetFriends()
  for k, v in pairs(self.uinKeys) do
    FriendMgr:respSearchFriendUins(k, false, false)
  end
end

function SocialHallModel:GetChannleFriend()
  local list = GetInst("SocialHallDataMgr"):GetChannlList(self.define.channleKeys.FRIEND)
  local uinKeys, friends = self:GetFriends()
  local currentList = {}
  for i, v in ipairs(list.idxlist) do
    if uinKeys[v] then
      table.insert(currentList, v)
    end
  end
  table.insert(currentList, {})
  return currentList, list.uinlist
end

function SocialHallModel:SetReportState(bState)
  self.reportState = bState
end

function SocialHallModel:GetReportState()
  return self.reportState
end

function SocialHallModel:GetReportContent(list, index)
  local content = {}
  content.index = 1
  content.list = {}
  local item = {
    list[index].uin,
    list[index].text or list[index].content
  }
  table.insert(content.list, item)
  local head, back, maxCount = 0, 0, 5
  
  local function insertItem(data, bHead)
    if data and not data.isSystemMsg then
      local insertData = {
        data.uin,
        data.text or data.content
      }
      if bHead then
        if head < maxCount then
          table.insert(content.list, 1, insertData)
          head = head + 1
          content.index = content.index + 1
        end
        return head >= maxCount
      else
        if head < maxCount then
          table.insert(content.list, insertData)
          back = back + 1
        end
        return back >= maxCount
      end
    end
    return true
  end
  
  for i = 1, #list do
    local headItem = list[index - i]
    local backItem = list[index - i]
    local isHeadMax = insertItem(headItem, true)
    local isBackMax = insertItem(backItem)
    if isHeadMax and isBackMax then
      break
    end
  end
  return JSON:encode(content)
end

function SocialHallModel:SendTeamUpEnable(updateTime)
  local current = getServerNow()
  self.teamUpTime = self.teamUpTime or 0
  local enable = current - self.teamUpTime >= self.teamUpTimeDistances
  if enable and updateTime then
    self.teamUpTime = current
  end
  return enable
end

function SocialHallModel:SaveInputHistory(text)
  if self.history_id > 0 then
    return
  end
  if text == "" then
    return
  end
  table.insert(self.inputHistory, 1, text)
end

function SocialHallModel:GetInputHistory(idx)
  return self.inputHistory[idx] or ""
end

function SocialHallModel:GetInputHistoryUp()
  self.history_id = self.history_id + 1
  self.history_id = self.history_id > #self.inputHistory and #self.inputHistory or self.history_id
  return self:GetInputHistory(self.history_id)
end

function SocialHallModel:GetInputHistoryDown()
  self.history_id = self.history_id - 1
  self.history_id = self.history_id < 1 and 1 or self.history_id
  return self:GetInputHistory(self.history_id)
end

function SocialHallModel:ResetHistoryID()
  self.history_id = 0
end

function SocialHallModel:ReqHttpWorldChatLeftCount()
  GetInst("SocialHallDataMgr"):ReqHttpWorldChatLeftCount(function(data)
    self:SetWorldChatLeftCount(data and data.lefttimes)
  end)
end

function SocialHallModel:SetWorldChatLeftCount(count)
  self.worldLeftCount = count or 0
end

function SocialHallModel:GetWorldChatLeftCount()
  return self.worldLeftCount or 0
end

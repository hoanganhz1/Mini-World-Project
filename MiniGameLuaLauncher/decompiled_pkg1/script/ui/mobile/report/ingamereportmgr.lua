local inGameReportMgr = Class("inGameReportMgr")

function inGameReportMgr:GetInst()
  if not _G.inGameReportMgr then
    _G.inGameReportMgr = ClassList.inGameReportMgr.instance()
    _G.inGameReportMgr:onInit()
  end
  return _G.inGameReportMgr
end

function inGameReportMgr:onInit()
  self.mSchedulerReport = nil
  self.mSchedulerCheckMove = nil
  self.mQuickTalkCount = 0
  self.mMoveLength = 0
  self.mLastPos = nil
end

function inGameReportMgr:beginReportScheduler()
  self:endReportScheduler()
  self:_begincheckMoveScheduler()
end

function inGameReportMgr:endReportScheduler()
  self.mQuickTalkCount = 0
  self.mMoveLength = 0
  self.mLastPos = nil
  self:_endcheckMoveScheduler()
end

function inGameReportMgr:_begincheckMoveScheduler()
  self:_endcheckMoveScheduler()
  local interval = 2
  local repeatTimes = 9999999999
  self.mSchedulerCheckMove = GetInst("MiniUIScheduler"):regGloabel(function()
    self:_checkMoveLength()
  end, interval, repeatTimes, nil, false)
end

function inGameReportMgr:_endcheckMoveScheduler()
  if self.mSchedulerCheckMove then
    GetInst("MiniUIScheduler"):unreg(self.mSchedulerCheckMove)
    self.mSchedulerCheckMove = nil
  end
end

function inGameReportMgr:_checkMoveLength()
  if CurMainPlayer then
    local x = CurMainPlayer:getBlockX()
    local y = CurMainPlayer:getBlockZ()
    local z = CurMainPlayer:getBlockY()
    if self.mLastPos ~= nil then
      self.mMoveLength = self.mMoveLength + math.sqrt((x - self.mLastPos.x) ^ 2 + (y - self.mLastPos.y) ^ 2 + (z - self.mLastPos.z) ^ 2)
    end
    self.mLastPos = {
      x = x,
      y = y,
      z = z
    }
  end
end

function inGameReportMgr:addOneQuickTalkCount()
  self.mQuickTalkCount = self.mQuickTalkCount + 1
end

function inGameReportMgr:getOneQuickTalkCount()
  return self.mQuickTalkCount
end

function inGameReportMgr:getChatData()
  local selfCount = 0
  local totalCount = 0
  if RoomInteractiveData then
    for key, value in ipairs(RoomInteractiveData.m_aMaskedChatMsgs) do
      if value.type == "own_msg" then
        selfCount = selfCount + 1
        totalCount = totalCount + 1
      end
      if value.type == "other_msg" then
        totalCount = totalCount + 1
      end
    end
  end
  return {selfCount = selfCount, totalCount = totalCount}
end

function inGameReportMgr:getMoveLength()
  return math.floor(self.mMoveLength)
end

function inGameReportMgr:resetData()
  self.mQuickTalkCount = 0
  self.mMoveLength = 0
  self.mLastPos = nil
end

inGameReportMgr:GetInst()

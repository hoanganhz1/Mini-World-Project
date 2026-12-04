local developerDataMgr = Class("developerDataMgr")
local instance

function developerDataMgr:GetInst()
  if instance == nil then
    instance = ClassList.developerDataMgr.instance()
  end
  return instance
end

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function developerDataMgr:Init()
  self.config_parse = {}
  self.config_now_parse = {}
  self.missionConfig = {}
  self.storeConfig = {}
  self.award_num = 0
  self.exchange_num = 0
  self.candidates = {}
  self.recordMissionTarget = 0
  self.recordMissionValue = 0
  self.activityType = ""
  self.oldActivityType = ""
  self.activityStage = 0
  self.typeBtnIndex = 0
  self.waitGetRewardNum = 0
  self.map_id = 0
  self.startTime = 0
  self.startEndTime = 0
  self.moreMap = nil
end

function developerDataMgr:InitPlayerData(callback)
  ShowLoadLoopFrame(true, "developerDataMgr:ReqConfig")
  GetInst("developerService"):ReqMissionLuaConfig(function(ret)
    GetInst("developerDataMgr"):ResConfig(ret, function()
      GetInst("developerDataMgr"):ReqMissionStatus(self.activityType, function()
        GetInst("developerDataMgr"):ReqListStatus(self.activityType, function()
          ShowLoadLoopFrame(false)
          if callback then
            callback()
          end
        end)
      end)
    end)
  end)
end

function developerDataMgr:openPanel()
  self:CurState()
  if self.activityType == "" then
    ShowGameTips(GetS(1001555))
    return
  end
  if self.oldActivityType ~= self.activityType then
    self.oldActivityType = self.activityType
    GetInst("developerDataMgr"):ReqMissionStatus(self.activityType, function()
      GetInst("developerDataMgr"):ReqListStatus(self.activityType, function()
        GetInst("developerService"):OpenUI({
          viewType = self.activityStage,
          activityType = self.activityType
        })
      end)
    end)
    return
  end
  GetInst("developerDataMgr"):ReqListStatus(self.activityType, function()
    GetInst("developerService"):OpenUI({
      viewType = self.activityStage,
      activityType = self.activityType
    })
  end)
end

function developerDataMgr:GetExchangeNum()
  return self.exchange_num or 0
end

function developerDataMgr:GetAwardNum()
  return self.award_num or 0
end

function developerDataMgr:GetCandidateList()
  return self.candidates
end

function developerDataMgr:GetCandidateListLen()
  return #self.candidates
end

function developerDataMgr:GetActivityType()
  return self.activityType
end

function developerDataMgr:GetActivityStage()
  return self.activityStage
end

function developerDataMgr:SetTypeBtnIndex(n)
  self.typeBtnIndex = n
end

function developerDataMgr:GetTypeBtnIndex()
  return self.typeBtnIndex
end

function developerDataMgr:GetWaitGetRewardNum()
  return self.waitGetRewardNum
end

function developerDataMgr:GetStartEndTime()
  return self.startEndTime
end

function developerDataMgr:GetMapID()
  return self.map_id
end

function developerDataMgr:GetMoreMap()
  return self.moreMap
end

local function AppIDAllow(apiid_allow)
  for i, v in ipairs(apiid_allow) do
    if v == GetClientInfo():getApiId() then
      return true
    end
  end
  return false
end

function developerDataMgr:sortCandidates(callback)
  if self.typeBtnIndex == 0 then
    if #self.candidates > 1 then
      self:randSortArr(self.candidates)
    end
  elseif self.typeBtnIndex == 1 and #self.candidates > 1 then
    table.sort(self.candidates, function(a, b)
      return a.vote > b.vote
    end)
  end
  if callback then
    callback()
  end
end

function developerDataMgr:randSortArr(arr)
  local len = #arr
  local i, tmp
  for i = 1, len - 1 do
    local index = math.random(i, len)
    if i ~= index then
      tmp = arr[index]
      arr[index] = arr[i]
      arr[i] = tmp
    end
  end
end

function developerDataMgr:getTimeStamp(str)
  local _, _, year, month, day, hour, min, sec = string.find(str, "(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)")
  if year then
    return os.time({
      year = year,
      month = month,
      day = day,
      hour = hour,
      min = min,
      sec = sec
    })
  else
    return getServerTime()
  end
end

function developerDataMgr:CurState()
  local curTimestamp = getServerTime()
  local publishTime, endTime
  if self.config_parse[10] ~= nil then
    self.startTime = self:getTimeStamp(self.config_parse[10].startTime)
    self.startEndTime = self:getTimeStamp(self.config_parse[10].startEndTime)
    if curTimestamp >= self.startTime and curTimestamp <= self.startEndTime then
      self.activityType = "contest_map"
      self.activityStage = 1
      return
    end
    publishTime = self:getTimeStamp(self.config_parse[10].publishTime)
    endTime = self:getTimeStamp(self.config_parse[10].endTime)
    if curTimestamp >= publishTime and curTimestamp <= endTime then
      self.activityType = "contest_map"
      self.activityStage = 2
      return
    end
  end
  if self.config_parse[11] ~= nil then
    self.startTime = self:getTimeStamp(self.config_parse[11].startTime)
    self.startEndTime = self:getTimeStamp(self.config_parse[11].startEndTime)
    if curTimestamp >= self.startTime and curTimestamp <= self.startEndTime then
      self.activityType = "contest_video"
      self.activityStage = 1
      return
    end
    publishTime = self:getTimeStamp(self.config_parse[11].publishTime)
    endTime = self:getTimeStamp(self.config_parse[11].endTime)
    if curTimestamp >= publishTime and curTimestamp <= endTime then
      self.activityType = "contest_video"
      self.activityStage = 2
      return
    end
  end
  if self.config_parse[12] ~= nil then
    self.startTime = self:getTimeStamp(self.config_parse[12].startTime)
    self.startEndTime = self:getTimeStamp(self.config_parse[12].startEndTime)
    if curTimestamp >= self.startTime and curTimestamp <= self.startEndTime then
      self.activityType = "contest_social"
      self.activityStage = 1
      return
    end
    publishTime = self:getTimeStamp(self.config_parse[12].publishTime)
    endTime = self:getTimeStamp(self.config_parse[12].endTime)
    if curTimestamp >= publishTime and curTimestamp <= endTime then
      self.activityType = "contest_social"
      self.activityStage = 2
      return
    end
  end
end

function developerDataMgr:ResConfig(ret, callback)
  if ret and type(ret) == "table" then
    self.config = ret
    for k, v in pairs(self.config) do
      if type(k) == "number" and type(v) == "table" then
        self.config_parse[k] = v
      end
    end
    self:CurState()
    self.oldActivityType = self.activityType
    if self.activityType == "contest_map" then
      self.config_now_parse = self.config_parse[10]
    elseif self.activityType == "contest_video" then
      self.config_now_parse = self.config_parse[11]
    elseif self.activityType == "contest_social" then
      self.config_now_parse = self.config_parse[12]
    end
    if self.activityType == "" then
      ShowLoadLoopFrame(false)
      return
    end
    if self.config_now_parse.moreMap then
      self.moreMap = self.config_now_parse.moreMap
    end
    self.missionConfig = {}
    for i, v in ipairs(self.config_now_parse.mission) do
      v.index = i
      if v.apiid_allow and AppIDAllow(v.apiid_allow) then
        table.insert(self.missionConfig, v)
      elseif not v.apiid_allow then
        table.insert(self.missionConfig, v)
      end
    end
    self.storeConfig = self.config_now_parse.store.goods
    self.candidates = self.config_now_parse.candidate
    if self.activityType == "contest_map" then
      self.map_id = self.config_now_parse.map_id
    end
    if callback then
      callback()
    end
  else
    ShowGameTips("\228\187\187\229\138\161\233\133\141\231\189\174\232\191\148\229\155\158\230\149\176\230\141\174\228\184\186\231\169\186")
  end
end

function developerDataMgr:getMissionConfig()
  return self.missionConfig
end

function developerDataMgr:getMissionLen()
  return #self.missionConfig
end

function developerDataMgr:getStoreConfig()
  return self.storeConfig
end

function developerDataMgr:getStoreLen()
  return #self.storeConfig
end

function developerDataMgr:CheckNeedReqMissionEvent(param)
  if self:GetInCompleteMission(param.event) == nil then
    return false
  end
  return true
end

function developerDataMgr:ReqMissionEvent(param, callback)
  if param and param.event and param.value and (param.event == 2 or param.event == 4 or param.event == 9 or param.event == 15 or param.event == 22 or param.event == 26) then
    if self:getMissionLen() == 0 then
      self.recordMissionTarget = param.event
      self.recordMissionValue = param.value
      return
    end
    self.recordMissionTarget = 0
    self.recordMissionValue = 0
    if not self:CheckNeedReqMissionEvent(param) then
      return
    else
      local paramMission = {}
      paramMission.mission_type = self.activityType
      paramMission.event = param.event
      paramMission.value = param.value
      GetInst("developerService"):ReqMissionEvent(paramMission, handler(self, self.ResMissionEvent), callback)
    end
  else
  end
end

function developerDataMgr:GetInCompleteMission(event)
  if self.activityStage ~= 1 then
    return nil
  end
  for i, v in ipairs(self.missionConfig) do
    if v.event == event and v.status == 0 then
      return v
    end
  end
  return nil
end

function developerDataMgr:ReqMissionStatus(missionType, callback)
  GetInst("developerService"):ReqMissionStatus(missionType, handler(self, self.ResMissionStatus), callback)
end

function developerDataMgr:ResMissionStatus(ret, callback)
  if ret.ret == 0 then
    self.award_num = ret.msg.award_num
    self.exchange_num = ret.msg.exchange_num
    self.waitGetRewardNum = 0
    for i, v in ipairs(ret.msg.tasks) do
      if 0 < #self.missionConfig then
        for key, value in pairs(self.missionConfig) do
          if value.event == v.event then
            value.progress = v.progress
            value.status = v.status
            if v.status == 1 then
              self.waitGetRewardNum = self.waitGetRewardNum + 1
            end
          end
        end
      end
    end
    if callback then
      callback()
    end
    if 0 < self.recordMissionTarget then
      self:ReqMissionEvent({
        event = self.recordMissionTarget,
        value = self.recordMissionValue
      })
    end
    self:CheckRedFlag()
  else
    ShowGameTips(ret.msg, 3)
  end
end

function developerDataMgr:ResMissionEvent(ret, callback)
  if ret.ret == 0 then
    self.award_num = ret.msg.award_num
    self.exchange_num = ret.msg.exchange_num
    self.waitGetRewardNum = 0
    for i, v in ipairs(ret.msg.tasks) do
      if 0 < #self.missionConfig then
        for key, value in pairs(self.missionConfig) do
          if value.event == v.event then
            value.progress = v.progress
            value.status = v.status
            if v.status == 1 then
              self.waitGetRewardNum = self.waitGetRewardNum + 1
            end
          end
        end
      end
    end
    self:CheckRedFlag()
    if callback then
      callback()
    end
  else
    ShowGameTips(ret.msg, 3)
  end
end

function developerDataMgr:CheckRedFlag()
  local redFlag = getglobal("MiniLobbyFrameTopActivityRoomBoxYearVoteBtnRedTag")
  if not redFlag then
    return
  end
  if self.activityStage == 1 then
    if GetInst("developerDataMgr"):GetWaitGetRewardNum() > 0 then
      redFlag:Show()
    else
      redFlag:Hide()
    end
  elseif 0 < GetInst("developerDataMgr"):GetExchangeNum() then
    redFlag:Show()
  else
    redFlag:Hide()
  end
end

function developerDataMgr:ReqGetReward(missionType, taskID, taskIndex, callback)
  GetInst("developerService"):ReqGetReward(missionType, taskID, taskIndex, handler(self, self.ResGetReward), callback)
end

function developerDataMgr:ResGetReward(ret, taskID, taskIndex, callback)
  if ret.ret == 0 then
    self.award_num = ret.msg.award_num
    self.exchange_num = ret.msg.exchange_num
    local event
    event = self.missionConfig[taskID].event
    for key, value in pairs(ret.msg.tasks) do
      if value.event == event then
        self.missionConfig[taskID].progress = value.progress
        self.missionConfig[taskID].status = value.status
        if value.status == 2 and 0 < self.waitGetRewardNum then
          self.waitGetRewardNum = self.waitGetRewardNum - 1
          self:CheckRedFlag()
          local ctrl = GetInst("MiniUIManager"):GetCtrl("developer")
          if ctrl then
            ctrl:refreshNums()
          end
          local ctrl2 = GetInst("MiniUIManager"):GetCtrl("Communitystar")
          if ctrl2 then
            ctrl2:refreshNums()
          end
          local ctrl3 = GetInst("MiniUIManager"):GetCtrl("VideoCreation")
          if ctrl3 then
            ctrl3:refreshNums()
          end
        end
      end
    end
    if callback then
      callback()
    end
  else
    ShowGameTips(ret.msg, 3)
  end
end

function developerDataMgr:ReqExchangeProp(missionType, itemId, itemNum, callback)
  GetInst("developerService"):ReqExchangeProp(missionType, itemId, itemNum, handler(self, self.ResExchangeProp), callback)
end

function developerDataMgr:ResExchangeProp(ret, param, callback)
  if ret.ret == 0 then
    self.exchange_num = ret.msg.num
    SetGameRewardFrameInfo(GetS(3403), ret.msg.t_goods, "")
    local ctrl = GetInst("MiniUIManager"):GetCtrl("developer")
    if ctrl then
      ctrl:refreshNums()
    end
    local ctrl2 = GetInst("MiniUIManager"):GetCtrl("rankPage")
    if ctrl2 then
      ctrl2:refreshNums()
    end
    local ctrl3 = GetInst("MiniUIManager"):GetCtrl("Communitystar")
    if ctrl3 then
      ctrl3:refreshNums()
    end
    local ctrl4 = GetInst("MiniUIManager"):GetCtrl("VideoCreation")
    if ctrl4 then
      ctrl4:refreshNums()
    end
    self:CheckRedFlag()
    if callback then
      callback()
    end
  else
    ShowGameTips(ret.msg, 3)
  end
end

function developerDataMgr:ReqListStatus(missionType, callback)
  GetInst("developerService"):ReqListStatus(missionType, handler(self, self.ResListStatus), callback)
end

function developerDataMgr:ResListStatus(ret, callback)
  if ret and ret.ret == 0 then
    self.award_num = ret.msg.award_num
    self.exchange_num = ret.msg.exchange_num
    for key, value in pairs(ret.msg.candidates) do
      for key2, value2 in pairs(self.candidates) do
        if value.uin == value2.uin then
          value2.vote = value.vote
          value2.attention = value.attention
          break
        end
      end
    end
    self:randSortArr(self.candidates)
    if callback then
      callback()
    end
  else
    ShowGameTips(ret.msg, 3)
  end
end

function developerDataMgr:ReqVoteCandidate(missionType, targetUin, callback)
  GetInst("developerService"):ReqVoteCandidate(missionType, targetUin, handler(self, self.ResVoteCandidate), callback)
end

function developerDataMgr:ResVoteCandidate(ret, callback)
  if ret.ret == 0 then
    self.award_num = ret.msg.award_num
    self.exchange_num = ret.msg.exchange_num
    local candidate = ret.msg.candidates[1]
    for key, value in pairs(self.candidates) do
      if value.uin == candidate.uin then
        value.vote = candidate.vote
        break
      end
    end
    if callback then
      callback()
    end
  else
    ShowGameTips(ret.msg, 3)
  end
end

function developerDataMgr:BolExistUin(uin)
  for key, value in pairs(self.candidates) do
    if value.uin == uin then
      return true
    end
  end
  return false
end

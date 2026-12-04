local countryTreasureDataMgr = Class("countryTreasureDataMgr")
local instance

function countryTreasureDataMgr:GetInst()
  if instance == nil then
    instance = ClassList.countryTreasureDataMgr.instance()
  end
  return instance
end

function countryTreasureDataMgr:Init()
  self.voteNum = 1
  self.accVoteNum = 0
  self.voteConfig = {
    {
      voteNum = 1,
      reward = {
        id = 22080,
        num = 1,
        haveGot = false
      }
    },
    {
      voteNum = 5,
      reward = {
        id = 22080,
        num = 1,
        haveGot = false
      }
    },
    {
      voteNum = 10,
      reward = {
        id = 22080,
        num = 1,
        haveGot = false
      }
    },
    {
      voteNum = 20,
      reward = {
        id = 22080,
        num = 1,
        haveGot = false
      }
    },
    {
      voteNum = 30,
      reward = {
        id = 22080,
        num = 1,
        haveGot = false
      }
    },
    {
      voteNum = 40,
      reward = {
        id = 22080,
        num = 1,
        haveGot = false
      }
    },
    {
      voteNum = 50,
      reward = {
        id = 22080,
        num = 1,
        haveGot = false
      }
    }
  }
end

function countryTreasureDataMgr:getMapList()
  local list = {}
  self.mapList = self.mapList or {}
  for i, v in ipairs(self.mapList) do
    table.insert(list, v.map_id)
  end
  return list
end

function countryTreasureDataMgr:getVoteNum(idx)
  print(" countryTreasureDataMgr:getVoteNum ", idx, self.mapList[idx].vote)
  return self.mapList[idx].vote
end

function countryTreasureDataMgr:getProgressValue()
  local perConfigValue = 1 / (#self.voteConfig - 1)
  local cnt = -1
  local offset = 0
  for i, v in ipairs(self.voteConfig) do
    if v.voteNum <= self.accVoteNum then
      cnt = cnt + 1
    else
      if i == 1 then
        return 0
      end
      local diff = v.voteNum - self.voteConfig[i - 1].voteNum
      local rest = self.accVoteNum - self.voteConfig[i - 1].voteNum
      offset = rest / diff
      break
    end
  end
  return cnt * perConfigValue + offset * perConfigValue, cnt
end

function countryTreasureDataMgr:Reset()
  self.init = false
  self:Init()
end

function countryTreasureDataMgr:InitPlayerData()
  self:ReqConfig(function(retstr)
    local ret = safe_string2table(retstr)
    print("self:relic_imitate_status callback ", ret)
    ShowLoadLoopFrame(false)
    if ret.ret == 0 then
      self.voteNum = ret.msg.ticket_count
      self.accVoteNum = ret.msg.vote_count
      self.mapList = ret.msg.map_list
      table.sort(self.mapList, function(a, b)
        return a.vote > b.vote
      end)
      for k, v in pairs(ret.msg.award_record) do
        self.voteConfig[k].reward.haveGot = true
      end
      self.init = true
    else
      print("countryTreasureDataMgr:InitPlayerData error ", ret.ret, ret.msg)
    end
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/common_comp",
      "miniui/miniworld/guobaoplan",
      "miniui/miniworld/c_guobaoplan"
    })
    GetInst("MiniUIManager"):OpenUI("countryTreasure", "miniui/miniworld/guobaoplan", "countryTreasureAutoGen")
  end)
end

function countryTreasureDataMgr:ReqConfig(callback)
  ShowLoadLoopFrame(true, "countryTreasureDataMgr:ReqConfig")
  GetInst("countryTreasureService"):ReqMissionLuaConfig(function(ret)
    GetInst("countryTreasureDataMgr"):ResConfig(ret, callback)
  end)
end

function countryTreasureDataMgr:ResConfig(ret, callback)
  if ret and type(ret) == "table" then
    self.config = ret
    local config_parse = {}
    for k, v in pairs(self.config) do
      if type(k) == "number" and type(v) == "table" then
        config_parse[k] = v
      end
    end
    self.config_parse = config_parse[7]
    print("countryTreasureDataMgr:ResConfig ", self.config_parse)
    for i, v in ipairs(self.config_parse.vote_award) do
      self.voteConfig[i].reward.id = v.bonus[1].itemId
      self.voteConfig[i].reward.num = v.bonus[1].num
      self.voteConfig[i].voteNum = v.vote_count
    end
    self.mapList = self.config_parse.vote_map
    self:ReqVoteStatus(callback)
    self:GetTaskStatus(function(retstr)
      local ret = safe_string2table(retstr)
      print("self:GetTaskStatus ", ret)
      self:getTaskList()
      if ret.ret == 0 then
        for i, v in ipairs(ret.msg.task_list) do
          for i1, v1 in pairs(self.taskList) do
            if v.task_index == v1.id then
              v1.task_status = v.task_status
              v1.task_progress = v.task_progress
            end
          end
        end
      end
      if GetInst("MiniUIManager"):GetUI("countryTreasureAutoGen") then
        GetInst("MiniUIManager"):GetUI("countryTreasureAutoGen").ctrl:UpdateTask(self:getTaskList())
      end
    end)
  else
    ShowGameTips("\231\142\169\229\174\182\229\155\189\229\174\157\228\187\187\229\138\161\233\133\141\231\189\174\232\191\148\229\155\158\230\149\176\230\141\174\228\184\186\231\169\186")
  end
end

function countryTreasureDataMgr:ReqVoteStatus(callback)
  local url = GetInst("countryTreasureService"):getRequireUrl("relic_imitate_status")
  ns_http.func.rpc_string_raw_ex(url, callback, nil, nil, true)
end

local function AppIDAllow(apiid_allow)
  for i, v in ipairs(apiid_allow) do
    if v == GetClientInfo():GetAppId() then
      return true
    end
  end
  return false
end

function countryTreasureDataMgr:getTaskList()
  if not self.config_parse then
    return
  end
  local list = {}
  if not self.taskList then
    self.taskList = {}
    for i, v in ipairs(self.config_parse.mission) do
      if v.apiid_allow and AppIDAllow(v.apiid_allow) then
        v.id = i
        self.taskList[i] = v
      elseif not v.apiid_allow then
        v.id = i
        self.taskList[i] = v
      end
    end
  end
  for k, v in pairs(self.taskList) do
    table.insert(list, v)
  end
  return list
end

function countryTreasureDataMgr:voteMap(callback, mapID)
  local url = GetInst("countryTreasureService"):getRequireUrl("relic_imitate_vote", {map_id = mapID})
  ns_http.func.rpc_string_raw_ex(url, callback, nil, nil, true)
end

function countryTreasureDataMgr:GetAward(callback, award_index)
  local url = GetInst("countryTreasureService"):getRequireUrl("relic_imitate_vote_getaward", {award_index = award_index})
  ns_http.func.rpc_string_raw_ex(url, callback, nil, nil, true)
end

function countryTreasureDataMgr:ReposrtTask(callback, param)
  local url = GetInst("countryTreasureService"):getRequireUrl("relic_imitate_task_event", param)
  if param.event == 1 then
    local mapList = self:getMapList()
    local desc = AccountManager:getCurWorldDesc()
    if not desc then
      return
    end
    local curWID = desc.fromowid
    print("countryTreasureDataMgr:ReposrtTask curWID ", curWID)
    local find = false
    for i, v in ipairs(mapList) do
      if v == curWID then
        find = true
      end
    end
    if not find then
      return
    end
  end
  if self:IsAllTaskEventFinish(param.event) then
    return
  end
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    self:TaskReportCallback(retstr)
  end, nil, nil, true)
end

function countryTreasureDataMgr:GetTaskAward(callback, task_id)
  local url = GetInst("countryTreasureService"):getRequireUrl("relic_imitate_get_vote_ticket", {task_id = task_id})
  ns_http.func.rpc_string_raw_ex(url, callback, nil, nil, true)
end

function countryTreasureDataMgr:GetTaskStatus(callback)
  local url = GetInst("countryTreasureService"):getRequireUrl("relic_imitate_task_list")
  ns_http.func.rpc_string_raw_ex(url, callback, nil, nil, true)
end

function countryTreasureDataMgr:TaskReportCallback(retstr)
  local ret = safe_string2table(retstr)
  print("countryTreasureDataMgr:TaskReportCallback ", ret)
  self:getTaskList()
  if not self.taskList then
    return
  end
  if ret.ret == 0 then
    for i, v in ipairs(ret.msg.task_list) do
      if self.taskList[v.task_index] then
        self.taskList[v.task_index].task_progress = v.task_progress
        self.taskList[v.task_index].task_status = v.task_status
      end
    end
    if GetInst("MiniUIManager"):GetUI("countryTreasureAutoGen") then
      GetInst("MiniUIManager"):GetUI("countryTreasureAutoGen").ctrl:UpdateTask(self:getTaskList())
      GetInst("MiniUIManager"):GetUI("countryTreasureAutoGen").ctrl:CheckRedDot()
    end
  end
end

function countryTreasureDataMgr:OnTaskDataUpdate(retstr)
  local ret = safe_string2table(retstr)
  print("countryTreasureDataMgr:OnTaskDataUpdate ", ret)
  if ret.ret == 0 then
    for i, v in ipairs(ret.msg.task_list) do
      if self.taskList[v.task_index] then
        self.taskList[v.task_index].task_progress = v.task_progress
        self.taskList[v.task_index].task_status = v.task_status
      end
    end
    self.voteNum = ret.msg.ticket_count
    if GetInst("MiniUIManager"):GetUI("countryTreasureAutoGen") then
      GetInst("MiniUIManager"):GetUI("countryTreasureAutoGen").ctrl:Refresh()
      GetInst("MiniUIManager"):GetUI("countryTreasureAutoGen").ctrl:UpdateTask(self:getTaskList())
    end
  end
end

function countryTreasureDataMgr:CheckTaskFinish()
  for k, v in pairs(self.taskList) do
    if v.task_status == 1 then
      return true
    end
  end
  return false
end

function countryTreasureDataMgr:IsAllTaskEventFinish(event)
  if not self.taskList then
    return true
  end
  for k, v in pairs(self.taskList) do
    if v.task_status == 0 and v.event == event then
      return false
    end
  end
  return true
end

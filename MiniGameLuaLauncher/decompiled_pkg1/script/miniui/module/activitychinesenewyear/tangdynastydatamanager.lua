local TangDynastyDataManager = Class("TangDynastyDataManager")
local instance

function TangDynastyDataManager:GetInst()
  if instance == nil then
    instance = ClassList.TangDynastyDataManager.instance()
  end
  return instance
end

function TangDynastyDataManager:Init()
end

local function AppIDAllow(apiid_allow)
  for i, v in ipairs(apiid_allow) do
    if v == GetClientInfo():getApiId() then
      return true
    end
  end
  return false
end

function TangDynastyDataManager:SortList(list)
  table.sort(list, function(a, b)
    if a.status == 1 and b.status == 1 then
      return a.id < b.id
    end
    if a.status == 1 then
      return true
    end
    if b.status == 1 then
      return false
    end
    if a.status == 0 and b.status == 0 then
      return a.id < b.id
    end
    if a.status == 0 then
      return true
    end
    if b.status == 0 then
      return false
    end
    return a.id < b.id
  end)
  return list
end

function TangDynastyDataManager:getTaskList(missionlist)
  if not self.config_parse then
    return
  end
  local list = {}
  for i, v in ipairs(missionlist) do
    if v.apiid_allow and AppIDAllow(v.apiid_allow) then
      table.insert(list, v)
    elseif not v.apiid_allow then
      table.insert(list, v)
    end
  end
  return self:SortList(list)
end

function TangDynastyDataManager:GetXiaoTangRenList()
  return self:getTaskList(self.xiaotangrenList)
end

function TangDynastyDataManager:IsEnd()
  return false
end

function TangDynastyDataManager:ReposrtTask(param, callback)
  GetInst("chinesenewyearMgr"):reqMission(2, 3, param, function(retstr)
    local ret = safe_string2table(retstr)
    self:TaskReportCallback(ret, callback)
  end)
end

function TangDynastyDataManager:GetTaskAward(callback, task_id, type)
  GetInst("chinesenewyearMgr"):reqMission(3, 3, {taskId = task_id}, function(retstr)
    local ret = safe_string2table(retstr)
    print("TangDynastyDataManager GetTaskAward ", ret)
    if ret.ret == 0 then
      self.itemNum = ret.msg.exchange_num
      self:UpdateTangPeopleTask(ret.msg)
    else
    end
    callback(ret)
  end)
end

function TangDynastyDataManager:TaskReportCallback(retstr, callback)
  local ret = retstr
  print("TangDynastyDataManager:TaskReportCallback ", ret)
  if not ret then
    return
  end
  if ret.ret == 0 then
    self.itemNum = ret.msg.exchange_num
    self:UpdateTangPeopleTask(ret.msg)
    if GetInst("MiniUIManager"):GetCtrl("main_mlbxtr") then
      GetInst("MiniUIManager"):GetCtrl("main_mlbxtr"):Refresh()
    else
    end
  end
  if callback then
    callback(ret)
  end
end

function TangDynastyDataManager:CheckTaskFinish()
  for k, v in pairs(self.taskList) do
    if v.task_status == 1 then
      return true
    end
  end
  return false
end

function TangDynastyDataManager:UpdateTangPeopleTask(msg)
  if not msg then
    return
  end
  local tasks = msg.tasks
  if not tasks then
    return
  end
  for i, v in ipairs(tasks) do
    self.xiaotangrenList[i].progress = v.progress
    self.xiaotangrenList[i].status = v.status
  end
end

function TangDynastyDataManager:InitTaskStatus(msg)
end

function TangDynastyDataManager:CheckRedTag()
end

function TangDynastyDataManager:GetTimeStamp(timeStr)
  local _, _, y, m, d, H, M, S = string.find(timeStr, "(%d+)-(%d+)-(%d+) (%d+):(%d+)")
  local stamp = os.time({
    year = y,
    month = m,
    day = d,
    hour = H,
    min = M,
    sec = 0
  })
  return stamp
end

function TangDynastyDataManager:GetTabShowTime(type)
end

function TangDynastyDataManager:GetActOpenTime(type)
end

function TangDynastyDataManager:InitMissionConfg(config_parse)
  self.config_parse = config_parse[13]
  if not self.config_parse then
    return
  end
  if self:IsEnd() then
    return
  end
  GetInst("chinesenewyearMgr").control = self.config_parse.control
  GetInst("chinesenewyearMgr").apiid = self.config_parse.apiid
  GetInst("chinesenewyearMgr").versionMin = self.config_parse.versionMin
  GetInst("chinesenewyearMgr").startTime = self.config_parse.startTime
  GetInst("chinesenewyearMgr").endTime = self.config_parse.endTime
  self.xiaotangrenList = self.config_parse.taskList[1].mission
  GetInst("chinesenewyearMgr").configMlbxtr = self.config_parse.taskList[1]
  self.shangyuan_config = self.config_parse.taskList[2]
  GetInst("chinesenewyearMgr").configShangyuan = self.config_parse.taskList[2]
  GetInst("chinesenewyearMgr").configMoneyGod = self.config_parse.taskList[3]
  GetInst("chinesenewyearMgr").configTangyear = self.config_parse.taskList[4]
  GetInst("chinesenewyearMgr").configYearbeast = self.config_parse.taskList[5]
  self.treasureBox_config = self.config_parse.taskList[6]
  GetInst("chinesenewyearMgr"):configMarketSet(self.config_parse.store)
  self.xiaotangrenMapId = tonumber(self.config_parse.taskList[1].mapId)
  for i, v in ipairs(self.xiaotangrenList) do
    v.id = i
  end
  local versionMin = self.config_parse.versionMin
  local int_curversion = GetClientInfo():clientVersionFromStr(GetClientInfo():GetClientVersion())
  local int_versionMin = GetClientInfo():clientVersionFromStr(versionMin)
  if int_curversion < int_versionMin then
    return
  end
  GetInst("TangDynastyService"):UpdateTaskStatus()
  self:ReqTreasureBoxStatus()
end

function TangDynastyDataManager:CheckOwnSkinTask()
  for i, v in ipairs(self.xiaotangrenList) do
    if v.event == 30 and v.status == 0 and v.gain_item then
      local skinTime = AccountManager:getAccountData():getSkinTime(v.gain_item)
      if skinTime ~= 0 then
        local param = {}
        param.event = 30
        param.count = v.gain_item
        param.festival_type = "music_miniw"
        self:ReposrtTask(param)
      end
    end
  end
end

function TangDynastyDataManager:GetItemNum()
  return self.itemNum or 0
end

function TangDynastyDataManager:CheckXiaoTangRenMapPlay(time, mapId)
  if mapId ~= self.xiaotangrenMapId then
    return
  end
  self.playCnt = self.playCnt or 0
  self.playCnt = self.playCnt + 1
  for i, v in ipairs(self.xiaotangrenList) do
    if v.status == 0 and v.event == 2 and self.playCnt >= 30 then
      local param = {}
      param.event = 2
      param.value = 30
      self.playCnt = 0
      GetInst("TangDynastyDataManager"):ReposrtTask(param)
      break
    end
  end
end

function TangDynastyDataManager:ReportMapEnter(mapId)
  if self:IsEnd() then
    return
  end
  if mapId ~= self.xiaotangrenMapId then
    return
  end
  local isReported = false
  for i, v in ipairs(self.xiaotangrenList) do
    if v.status == 0 and v.event == 1 and isReported == false then
      local param = {}
      param.event = 1
      param.value = 1
      isReported = true
      GetInst("TangDynastyDataManager"):ReposrtTask(param)
    end
  end
end

function TangDynastyDataManager:ReportOtherTask(event, value, type)
  if event == 21 and type == MapShareType.TangPeople then
    for i, v in ipairs(self.xiaotangrenList) do
      if v.event == 24 and v.status == 0 then
        local param = {}
        param.event = 24
        param.value = value
        GetInst("TangDynastyDataManager"):ReposrtTask(param)
      end
    end
  end
end

function TangDynastyDataManager:GetShareText()
  return GetS(102097)
end

function TangDynastyDataManager:ContainPrefix(str)
  if not self.config_parse then
    return false
  end
  local strs = self.config_parse.taskList[1].shareCode.prefix
  for i, v in ipairs(strs) do
    local s, q = string.find(str, v)
    if s and q then
      local clipInfos = string.split(str, v)
      if clipInfos[2] and string.len(clipInfos[2]) > 0 then
        return true, clipInfos[2]
      end
    end
  end
  return false
end

function TangDynastyDataManager:OnResume()
  if ClientCurGame and ClientCurGame:isInGame() then
    return
  end
  if self:IsEnd() then
    return
  end
  local clipInfo = GetClientInfo():getClipBoard()
  if clipInfo and clipInfo ~= "" then
    local succ, code = self:ContainPrefix(clipInfo)
    local splitCode = string.split(clipInfo, ":")
    code = splitCode[2] or clipInfo
    if succ then
      if self.sharecode and self.sharecode == code then
        return
      end
      if GetInst("MiniUIManager"):GetUI("main_mlbxtrAutoGen") then
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/activity_chinesenewyear"
        })
        GetInst("MiniUIManager"):OpenUI("main_sharepassword", "miniui/miniworld/activity_chinesenewyear", "main_sharepasswordAutoGen", {c_index = 2, code = code})
        GetInst("MiniUIManager"):PopupUI("main_sharepasswordAutoGen")
      else
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/activity_chinesenewyear"
        })
        GetInst("MiniUIManager"):OpenUI("main_sharepassword", "miniui/miniworld/activity_chinesenewyear", "main_sharepasswordAutoGen", {c_index = 0, code = code})
        GetInst("MiniUIManager"):PopupUI("main_sharepasswordAutoGen")
      end
      GetClientInfo():clickCopy(" ")
      standReportEvent("9922", "", "", "check_concertcode", {standby1 = 1})
    end
  end
end

function TangDynastyDataManager:ReqCodeStatus(callback, param)
  GetInst("TangDynastyService"):ReqCodeStatus(function(retstr)
    local ret = safe_string2table(retstr)
    print("TangDynastyDataManager:ReqCodeStatus ", retstr)
    if ret and ret.ret == 0 then
      self.sharecode = ret.msg.code
      if callback then
        callback(ret)
      end
    end
  end, param)
end

function TangDynastyDataManager:ReqCodeExchange(callback, param)
  GetInst("TangDynastyService"):ReqCodeExchange(function(ret)
    if callback then
      callback(ret)
    end
  end, param)
end

function TangDynastyDataManager:ReqLanternStatus(callback)
  GetInst("TangDynastyService"):ReqLanternStatus(function(ret)
    if ret and ret.ret == 0 then
      self.shangyuan_status = ret.msg
      if callback then
        callback(ret)
      end
    end
  end)
end

function TangDynastyDataManager:ReqLanternEvent(callback, param)
  GetInst("TangDynastyService"):ReqLanternEvent(function(ret)
    if ret and ret.ret == 0 then
      self.shangyuan_status = ret.msg
      if callback then
        callback(ret)
      end
    end
  end, param)
end

function TangDynastyDataManager:ReqLanternGetAward(callback, param)
  GetInst("TangDynastyService"):ReqLanternGetAward(function(ret)
    if ret and ret.ret == 0 then
      self.shangyuan_status = ret.msg
      if callback then
        callback(ret)
      end
    end
  end, param)
end

function TangDynastyDataManager:ReqTreasureBoxStatus(callback)
  GetInst("TangDynastyService"):ReqTreasureBoxStatus(function(ret)
    if ret and ret.ret == 0 then
      self.treasureBox_status = ret.msg
      if callback then
        callback(ret)
      end
    end
  end)
end

function TangDynastyDataManager:ReqTreasureBoxGetAward(callback)
  GetInst("TangDynastyService"):ReqTreasureBoxGetAward(function(ret)
    if ret and ret.ret == 0 then
      self.treasureBox_status = ret.msg
      if callback then
        callback(ret)
      end
    elseif ret and ret.ret == 7000106 then
      self.treasureBox_status.free_roll_count = 0
      self.treasureBox_status.video_roll_count = 0
    end
  end)
end

local MiNiMusicFestivalDataMgr = Class("MiNiMusicFestivalDataMgr")
local instance

function MiNiMusicFestivalDataMgr:GetInst()
  if instance == nil then
    instance = ClassList.MiNiMusicFestivalDataMgr.instance()
  end
  return instance
end

function MiNiMusicFestivalDataMgr:Init()
  self.taskType = {
    "",
    "",
    "",
    "music_xmy_appoint"
  }
end

function MiNiMusicFestivalDataMgr:ReqConfig(callback)
  ShowLoadLoopFrame(true, "MiNiMusicFestivalDataMgr:ReqConfig")
  GetInst("MiNiMusicFestivalService"):ReqMissionLuaConfig(function(ret)
    GetInst("MiNiMusicFestivalDataMgr"):ResConfig(ret, callback)
  end)
end

function MiNiMusicFestivalDataMgr:ResConfig(ret, callback)
  if ret and type(ret) == "table" then
    self.config = ret
    local config_parse = {}
    for k, v in pairs(self.config) do
      if type(k) == "number" and type(v) == "table" then
        config_parse[k] = v
      end
    end
    self.config_parse = config_parse[8]
    print("MiNiMusicFestivalDataMgr:ResConfig ", self.config_parse)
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
    end)
  else
    ShowGameTips("\231\142\169\229\174\182\229\155\189\229\174\157\228\187\187\229\138\161\233\133\141\231\189\174\232\191\148\229\155\158\230\149\176\230\141\174\228\184\186\231\169\186")
  end
end

function MiNiMusicFestivalDataMgr:ReqVoteStatus(callback)
  local url = GetInst("MiNiMusicFestivalService"):getRequireUrl("relic_imitate_status")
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

function MiNiMusicFestivalDataMgr:SortList(list)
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

function MiNiMusicFestivalDataMgr:getTaskList(missionlist)
  if not self.config_parse then
    return {}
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

function MiNiMusicFestivalDataMgr:ReposrtTask(param, callback)
  if not self.config_parse then
    return
  end
  local url = GetInst("MiNiMusicFestivalService"):getRequireUrl("concert_event", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    self:TaskReportCallback(retstr, callback)
  end, nil, nil, true)
end

function MiNiMusicFestivalDataMgr:exchangeStoreTask(param, callback)
  local url = GetInst("MiNiMusicFestivalService"):getRequireUrl("concert_store_exchange", param)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    local ret = safe_string2table(retstr)
    print("MiNiMusicFestivalDataMgr:exchangeStoreTask", ret)
    if ret.ret == 0 then
      self:SetMusicItemNum(ret.msg.note_num)
    end
    if callback then
      callback(ret)
    end
  end, nil, nil, true)
end

function MiNiMusicFestivalDataMgr:GetTaskAward(callback, task_id, type)
  local url = GetInst("MiNiMusicFestivalService"):getRequireUrl("concert_task_getaward", {task_id = task_id, festival_type = type})
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    local ret = safe_string2table(retstr)
    print("MiNiMusicFestivalDataMgr:GetTaskAward ", ret)
    if ret.ret == 0 then
      self:InitTaskStatus(ret.msg)
      self:SetMusicItemNum(ret.msg.note_num)
    end
    callback(ret)
  end, nil, nil, true)
end

function MiNiMusicFestivalDataMgr:TaskReportCallback(retstr, callback)
  local ret = safe_string2table(retstr)
  print("MiNiMusicFestivalDataMgr:TaskReportCallback ", ret)
  if not ret then
    print("MiNiMusicFestivalDataMgr:TaskReportCallback retstr", retstr)
    return
  end
  if ret.ret == 0 then
    self:InitTaskStatus(ret.msg)
  else
    ShowGameTips(ret.msg)
  end
  if GetInst("MiniUIManager"):GetCtrl("MiNiMusicFestival") then
    GetInst("MiniUIManager"):GetCtrl("MiNiMusicFestival"):Refresh()
  end
  if callback then
    callback(ret)
  end
end

function MiNiMusicFestivalDataMgr:OnTaskDataUpdate(retstr)
  local ret = safe_string2table(retstr)
  print("MiNiMusicFestivalDataMgr:OnTaskDataUpdate ", ret)
  if ret.ret == 0 then
  end
end

function MiNiMusicFestivalDataMgr:CheckTaskFinish()
  if not self.config_parse then
    return false
  end
  for k, v in pairs(self.taskList) do
    if v.task_status == 1 then
      return true
    end
  end
  return false
end

function MiNiMusicFestivalDataMgr:SetMusicMission(data)
  print(" MiNiMusicFestivalDataMgr:SetMusicMission ", data)
  self.musicMissionList = data.mission
  for i, v in ipairs(self.musicMissionList) do
    v.id = i
  end
  self.musicTabTime = data.tabTime
  self.musicOpenTime = {
    startTime = data.startTime,
    endTime = data.endTime
  }
end

function MiNiMusicFestivalDataMgr:SetXuMengYuanMission(data)
  print(" MiNiMusicFestivalDataMgr:SetXuMengYuanMission ", data)
  self.mengYuanMissionList = data.mission
  for i, v in ipairs(self.mengYuanMissionList) do
    v.id = i
  end
  self.mengyuanTabTime = data.tabTime
  self.mengyuanOpenTime = {
    startTime = data.startTime,
    endTime = data.endTime
  }
end

function MiNiMusicFestivalDataMgr:SetAiQiYiMission(data)
  print(" MiNiMusicFestivalDataMgr:SetAiQiYiMission ", data)
  self.aiqiyiMissionList = data.mission
  for i, v in ipairs(self.aiqiyiMissionList) do
    v.id = i
  end
  self.aiqiyiTabTime = data.tabTime
  self.aiqiyiOpenTime = {
    startTime = data.startTime,
    endTime = data.endTime
  }
  self.aiqiyiMapId = tonumber(data.mapId)
  self.aiqiyiTimeCnt = 0
  self.xumengyuanTimeCnt = 0
end

function MiNiMusicFestivalDataMgr:SetMusicMapMission(data)
  print(" MiNiMusicFestivalDataMgr:SetMusicMapMission ", data)
  if not data then
    return
  end
  self.musicMapMission = data.mission
  for i, v in ipairs(self.musicMapMission) do
    v.id = i
  end
  self.musicMapTabTime = data.tabTime
  self.musicMapOpenTime = {
    startTime = data.startTime,
    endTime = data.endTime
  }
  self.musicMapMapId = tonumber(data.mapId)
end

function MiNiMusicFestivalDataMgr:SetYingyueJiaNianHuaMissionText(txt)
  self.yingyueJiaNianHuaMissionTxt = txt
end

function MiNiMusicFestivalDataMgr:GetYingyueJiaNianHuaMissionText()
  return self.yingyueJiaNianHuaMissionTxt
end

function MiNiMusicFestivalDataMgr:SetXuMengYuanAppointmentMission(data)
  print(" MiNiMusicFestivalDataMgr:SetXuMengYuanAppointmentMission ", data)
  self.appointmentMissionList = data.mission
end

function MiNiMusicFestivalDataMgr:SetShopList(data)
  print(" MiNiMusicFestivalDataMgr:SetShopList ", data)
  self.shopList = data
end

function MiNiMusicFestivalDataMgr:GetMengYuanAppointmentStatus()
  self.mengyuanStatus = self.appointmentMissionList[1].status
  return self.mengyuanStatus
end

function MiNiMusicFestivalDataMgr:GetAiQiYiOpenStatus()
  if self:GetActOpenTime(1) then
    return 1
  else
    return 0
  end
end

function MiNiMusicFestivalDataMgr:GetXmyOpenStatus()
  if self:GetActOpenTime(2) then
    return 1
  else
    return 0
  end
end

function MiNiMusicFestivalDataMgr:GetXmyTabShow()
  if self:GetTabShowTime(2) then
    return 1
  else
    return 0
  end
end

function MiNiMusicFestivalDataMgr:GetMengYuanMissionList()
  return self:getTaskList(self.mengYuanMissionList)
end

function MiNiMusicFestivalDataMgr:GetAiQiYiMissionList()
  return self:getTaskList(self.aiqiyiMissionList)
end

function MiNiMusicFestivalDataMgr:GetShopList()
  return self.shopList
end

function MiNiMusicFestivalDataMgr:GetMusicMissionList()
  return self:getTaskList(self.musicMissionList)
end

function MiNiMusicFestivalDataMgr:InitTaskStatus(msg)
  local tasks = msg.tasks
  if not tasks then
    return
  end
  if tasks.music_xmy then
    for i, v in ipairs(tasks.music_xmy) do
      self.mengYuanMissionList[i].progress = v.progress
      self.mengYuanMissionList[i].status = v.status
    end
  end
  if tasks.music_iqy then
    for i, v in ipairs(tasks.music_iqy) do
      self.aiqiyiMissionList[i].progress = v.progress
      self.aiqiyiMissionList[i].status = v.status
    end
  end
  if tasks.music_miniw then
    for i, v in ipairs(tasks.music_miniw) do
      if self.musicMissionList[i] then
        self.musicMissionList[i].progress = v.progress
        self.musicMissionList[i].status = v.status
      end
    end
  end
  if tasks.music_xmy_appoint then
    for i, v in ipairs(tasks.music_xmy_appoint) do
      self.appointmentMissionList[i].progress = v.progress
      self.appointmentMissionList[i].status = v.status
    end
  end
  if tasks.music_selected_map then
    for i, v in ipairs(tasks.music_selected_map) do
      self.musicMapMission[i].progress = v.progress
      self.musicMapMission[i].status = v.status
    end
  end
  self:CheckRedTag()
end

function MiNiMusicFestivalDataMgr:CheckRedTag()
  if not getglobal("MiniLobbyFrameTopActivityRoomBoxFestivaBtnRedTag") then
    return
  end
  local canGetPrize = false
  if self.mengYuanMissionList and self:GetActOpenTime(2) then
    for i, v in ipairs(self.mengYuanMissionList) do
      if v.status == 1 then
        canGetPrize = true
      end
    end
  else
    return
  end
  if self.aiqiyiMissionList and self:GetActOpenTime(1) then
    for i, v in ipairs(self.aiqiyiMissionList) do
      if v.status == 1 then
        canGetPrize = true
      end
    end
  end
  if self.musicMissionList and self:GetActOpenTime(0) then
    for i, v in ipairs(self.musicMissionList) do
      if self.musicMissionList[i] and v.status == 1 then
        canGetPrize = true
      end
    end
  end
  if self.appointmentMissionList and not self:GetActOpenTime(2) then
    for i, v in ipairs(self.appointmentMissionList) do
      if v.status == 1 then
        print("MiNiMusicFestivalDataMgr:CheckRedTag() self.appointmentMissionList ", v.status)
        canGetPrize = true
      end
    end
  end
  if canGetPrize then
    getglobal("MiniLobbyFrameTopActivityRoomBoxFestivaBtnRedTag"):Show()
  else
    getglobal("MiniLobbyFrameTopActivityRoomBoxFestivaBtnRedTag"):Hide()
  end
end

function MiNiMusicFestivalDataMgr:SetMusicItemNum(num)
  self.musicItemNum = num
end

function MiNiMusicFestivalDataMgr:GetMusicItemNum()
  return self.musicItemNum
end

function MiNiMusicFestivalDataMgr:SetXuMengYuanOpenTime(list)
  self.xumengyuanOpenTime = list
  print(" MiNiMusicFestivalDataMgr:SetXuMengYuanOpenTime ", self.xumengyuanOpenTime)
end

function MiNiMusicFestivalDataMgr:SetXuMengYuanAppoTime(list)
  self.xumengyuanAppTime = list
  print(" MiNiMusicFestivalDataMgr:SetXuMengYuanAppoTime ", self.xumengyuanAppTime)
end

function MiNiMusicFestivalDataMgr:GetTimeStamp(timeStr)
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

function MiNiMusicFestivalDataMgr:IsInXuMengYuanConcertTime()
  if not self.xumengyuanOpenTime then
    return false
  end
  local servertime = getServerTime()
  for i, v in ipairs(self.xumengyuanOpenTime) do
    local beginTime = self:GetTimeStamp(v.startTime)
    local endTime = self:GetTimeStamp(v.endTime)
    if servertime >= beginTime and servertime < endTime then
      return true
    end
  end
  return false
end

function MiNiMusicFestivalDataMgr:IsInAiQiYiConcertTime()
  return false
end

function MiNiMusicFestivalDataMgr:GetOpenRestTimeXumengyuan()
  local servertime = getServerTime()
  local minDiff
  for i, v in ipairs(self.xumengyuanOpenTime) do
    local beginTime = self:GetTimeStamp(v.startTime)
    local endTime = self:GetTimeStamp(v.endTime)
    if not minDiff then
      minDiff = beginTime - servertime
    else
      local restTime = beginTime - servertime
      if minDiff > restTime and 0 < minDiff then
        minDiff = restTime
      end
    end
    if minDiff < 0 then
      minDiff = nil
    end
  end
  if not minDiff then
    return ""
  end
  local hour = minDiff / 3600
  local min = minDiff % 3600 / 60
  local sec = minDiff % 86400 % 60
  local str = string.format("%02d:%02d:%02d", hour, min, sec)
  return str
end

function MiNiMusicFestivalDataMgr:GetTimeXumengyuanEndTime()
  local servertime = getServerTime()
  local minDiff
  for i, v in ipairs(self.xumengyuanOpenTime) do
    local endTime = self:GetTimeStamp(v.endTime)
    if not minDiff then
      minDiff = endTime - servertime
    else
      local restTime = endTime - servertime
      if minDiff > restTime and 0 < minDiff then
        minDiff = restTime
      end
    end
    if minDiff < 0 then
      minDiff = nil
    end
  end
  if not minDiff then
    return ""
  end
  local hour = minDiff / 3600
  local min = minDiff % 3600 / 60
  local sec = minDiff % 86400 % 60
  local str = string.format("%02d:%02d:%02d", hour, min, sec)
  return str
end

function MiNiMusicFestivalDataMgr:HaveSkin()
  local data = GetInst("MiNiMusicFestivalDataMgr"):GetShopList().goods[1]
  local partIds = {}
  for i, v in ipairs(data.items) do
    local itemDef = ItemDefCsv:get(v.id)
    if itemDef then
      table.insert(partIds, itemDef.ShowId)
    end
  end
  local customSkinDef = GetInst("ShopDataManager"):GetSkinPartDefById(partIds)
  local ownedData = {}
  for i = 1, #customSkinDef do
    if customSkinDef[i].ownedTime == -1 then
      return true
    end
  end
  return false
end

function MiNiMusicFestivalDataMgr:GetTabShowTime(type)
  if not self.config_parse then
    return false
  end
  local servertime = getServerTime()
  if type == 0 then
    if not self.musicTabTime then
      return false
    end
    for i, v in ipairs(self.musicTabTime) do
      local beginTime = self:GetTimeStamp(v.startTime .. " 00:00")
      local endTime = self:GetTimeStamp(v.endTime .. " 00:00")
      if servertime >= beginTime and servertime < endTime then
        return true
      end
    end
  elseif type == 2 then
    if not self.mengyuanTabTime then
      return false
    end
    for i, v in ipairs(self.mengyuanTabTime) do
      local beginTime = self:GetTimeStamp(v.startTime .. " 00:00")
      local endTime = self:GetTimeStamp(v.endTime .. " 00:00")
      if servertime >= beginTime and servertime < endTime then
        return true
      end
    end
  elseif type == 1 then
    if not self.aiqiyiTabTime then
      return false
    end
    for i, v in ipairs(self.aiqiyiTabTime) do
      local beginTime = self:GetTimeStamp(v.startTime .. " 00:00")
      local endTime = self:GetTimeStamp(v.endTime .. " 00:00")
      if servertime >= beginTime and servertime < endTime then
        return true
      end
    end
  elseif type == 3 then
    if not self.musicMapTabTime then
      return false
    end
    for i, v in ipairs(self.musicMapTabTime) do
      local beginTime = self:GetTimeStamp(v.startTime .. " 00:00")
      local endTime = self:GetTimeStamp(v.endTime .. " 00:00")
      if servertime >= beginTime and servertime < endTime then
        return true
      end
    end
  end
  return false
end

function MiNiMusicFestivalDataMgr:GetActOpenTime(type)
  if not self.config_parse then
    return false
  end
  local servertime = getServerTime()
  if type == 0 then
    local beginTime = self:GetTimeStamp(self.musicOpenTime.startTime .. " 00:00")
    local endTime = self:GetTimeStamp(self.musicOpenTime.endTime .. " 00:00")
    if servertime >= beginTime and servertime < endTime then
      return true
    end
  elseif type == 2 then
    if not self.mengyuanOpenTime then
      return false
    end
    local beginTime = self:GetTimeStamp(self.mengyuanOpenTime.startTime .. " 00:00")
    local endTime = self:GetTimeStamp(self.mengyuanOpenTime.endTime .. " 00:00")
    if servertime >= beginTime and servertime < endTime then
      return true
    end
  elseif type == 1 then
    local beginTime = self:GetTimeStamp(self.aiqiyiOpenTime.startTime .. " 00:00")
    local endTime = self:GetTimeStamp(self.aiqiyiOpenTime.endTime .. " 00:00")
    if servertime >= beginTime and servertime < endTime then
      return true
    end
  elseif type == 3 then
    local beginTime = self:GetTimeStamp(self.musicMapOpenTime.startTime .. " 00:00")
    local endTime = self:GetTimeStamp(self.musicMapOpenTime.endTime .. " 00:00")
    if servertime >= beginTime and servertime < endTime then
      return true
    end
  end
  return false
end

function MiNiMusicFestivalDataMgr:InitMissionConfg(config_parse)
  print("MiNiMusicFestivalDataMgr:InitMissionConfg(config_parse) ", config_parse)
  if not config_parse or not config_parse[8] then
    return
  end
  local servertime = getServerTime()
  local beginTime = self:GetTimeStamp(config_parse[8].startTime .. " 00:00")
  local endTime = self:GetTimeStamp(config_parse[8].endTime .. " 00:00")
  if servertime < beginTime or servertime > endTime then
    return
  end
  self.config_parse = config_parse[8]
  if not self.config_parse then
    return
  end
  local task = self.config_parse.taskList
  self:SetMusicMission(task[1])
  self:SetAiQiYiMission(task[3])
  self:SetXuMengYuanMission(task[4])
  self:SetXuMengYuanAppointmentMission(task[5])
  self:SetYingyueJiaNianHuaMissionText(self.config_parse.shareTextPrefix)
  self:SetShopList(self.config_parse.noteStore)
  self:SetXuMengYuanOpenTime(task[4].actTime)
  self:SetXuMengYuanAppoTime(task[5].appointList)
  self:SetMusicMapMission(task[6])
  GetInst("MiNiMusicFestivalService"):UpdateTaskStatus()
end

function MiNiMusicFestivalDataMgr:CheckOwnSkinTask()
  if not self.musicMissionList then
    return
  end
  for i, v in ipairs(self.musicMissionList) do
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

function MiNiMusicFestivalDataMgr:CheckAiqiyiMapPlay(time, mapId)
  if mapId ~= self.aiqiyiMapId then
    return
  end
  self.aiqiyiTimeCnt = self.aiqiyiTimeCnt or 0
  self.aiqiyiTimeCnt = self.aiqiyiTimeCnt + 1
  for i, v in ipairs(self.aiqiyiMissionList) do
    if v.status == 0 and v.event == 2 and self.aiqiyiTimeCnt >= 30 then
      local param = {}
      param.event = 2
      param.count = 30
      param.festival_type = "music_iqy"
      self.aiqiyiTimeCnt = 0
      GetInst("MiNiMusicFestivalDataMgr"):ReposrtTask(param)
      break
    end
  end
end

function MiNiMusicFestivalDataMgr:CheckXumengyuanMapPlay(time, event)
  if not self.mengYuanMissionList then
    return
  end
  self.xumengyuanTimeCnt = self.xumengyuanTimeCnt + 1
  for i, v in ipairs(self.mengYuanMissionList) do
    if v.status == 0 and v.event == 2 and self.xumengyuanTimeCnt >= 30 then
      local param = {}
      param.event = 2
      param.count = 30
      param.festival_type = "music_xmy"
      self.xumengyuanTimeCnt = 0
      GetInst("MiNiMusicFestivalDataMgr"):ReposrtTask(param)
      break
    end
  end
  for i, v in ipairs(self.mengYuanMissionList) do
    if v.status == 0 and v.event == 1 then
      local param = {}
      param.event = 1
      param.count = v.target
      param.festival_type = "music_xmy"
      GetInst("MiNiMusicFestivalDataMgr"):ReposrtTask(param)
    end
  end
end

function MiNiMusicFestivalDataMgr:ReportMapEnter(mapId)
  if not self.musicMapMission then
    return
  end
  for i, v in ipairs(self.musicMapMission) do
    if v.status == 0 and v.event == 1 then
      if mapId ~= self.musicMapMapId then
        return
      end
      local param = {}
      param.event = 1
      param.count = 1
      param.festival_type = "music_selected_map"
      GetInst("MiNiMusicFestivalDataMgr"):ReposrtTask(param)
    end
  end
  for i, v in ipairs(self.aiqiyiMissionList) do
    if v.status == 0 and v.event == 1 then
      if mapId ~= self.aiqiyiMapId then
        return
      end
      local param = {}
      param.event = 1
      param.count = 1
      param.festival_type = "music_iqy"
      GetInst("MiNiMusicFestivalDataMgr"):ReposrtTask(param)
    end
  end
end

function MiNiMusicFestivalDataMgr:ReportOtherTask(param)
  if not self.musicMissionList then
    return
  end
  if param.event == 9 then
    for i, v in ipairs(self.musicMissionList) do
      if v.event == 9 and v.status == 0 then
        local param = {}
        param.event = 9
        param.count = 1
        param.festival_type = "music_miniw"
        GetInst("MiNiMusicFestivalDataMgr"):ReposrtTask(param)
      end
    end
  end
end

function MiNiMusicFestivalDataMgr:CheckConcertEnd(curOwid, xumengyuanOwid)
  if curOwid == xumengyuanOwid and not self:IsInXuMengYuanConcertTime() then
    ShowGameTips("\230\180\190\229\175\185\229\183\178\231\187\147\230\157\159")
  end
end

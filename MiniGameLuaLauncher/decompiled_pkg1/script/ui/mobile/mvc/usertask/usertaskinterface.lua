local UserTaskInterface = Class("UserTaskInterface")
local instance

function UserTaskInterface:GetInst()
  if instance == nil then
    instance = ClassList.UserTaskInterface.instance()
  end
  return instance
end

function UserTaskInterface:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function UserTaskInterface:Init()
  if not self.define then
    self.define = {}
  end
  self.define.EventType = {
    MapEnter = 1,
    MapPlayTime = 2,
    MapCreate = 3,
    MapDownload = 4,
    Recharge = 5,
    MapCollect = 6,
    ExtraReward = 7,
    StoreBrowse = 8,
    OnlineMapCount = 9,
    UserMiniCoinInShop = 10,
    ExchangeCDKEY = 11,
    HarvestGoldenFruit = 12,
    Topic = 15,
    OnlineMapWithFriend = 19,
    AddFriends = 20,
    ShareMaps = 21,
    OnlineTime = 22,
    BrowseShop = 23,
    EnterIDMap = 25,
    WatchAD = 26,
    Appointment = 27
  }
  self.define.max_play_duration = 30000
  self.define.interval = 1
  self.data = {}
  self.data.seq = 0
  self.data.game_start_time = 0
  self.data.last_report_time = 0
  self.data.isFirstTick = true
  self.data.cur_map_owid = 0
  self.data.newbieguide_statu = 0
  self.data.concert_info = {
    music_miniw = {mapOwid = nil},
    music_iqy = {mapOwid = nil},
    music_xmy = {mapOwid = nil}
  }
end

function UserTaskInterface:SetNewbieGuideStatu(state)
  self.data.newbieguide_statu = state
end

function UserTaskInterface:GetNewbieGuideStatu()
  return self.data.newbieguide_statu
end

function UserTaskInterface:IsFromNewbieGuide()
  return self.data.newbieguide_statu ~= 0
end

function UserTaskInterface:UserTaskReFresh(bshowmainframe)
  GetInst("UserTaskDataManager"):UserTaskReFresh(bshowmainframe)
end

function UserTaskInterface:OpenNoviceTask()
  GetInst("UserTaskDataManager"):OpenNoviceTask()
end

function UserTaskInterface:UserTaskEventReport(EventType, value)
  if not self.define.EventType[EventType] or not value then
    print(string.format("Param Error!!! ."), gDebugTraceback())
    return
  else
    local param = {}
    param.event = self.define.EventType[EventType]
    param.value = value
    GetInst("UserTaskDataManager"):ReqMissionEvent(param)
    GetInst("UserTaskDataManager"):ReqNewComeBackEvent(param)
    if param.event ~= 2 then
      GetInst("UserTaskDataManager"):ReqNationalMissionEvent(param)
    end
    if GetInst("countryTreasureDataMgr") then
      GetInst("countryTreasureDataMgr"):ReposrtTask(nil, param)
    end
    if GetInst("MiNiMusicFestivalDataMgr") then
      GetInst("MiNiMusicFestivalDataMgr"):ReportOtherTask(param)
    end
    if GetInst("UserTaskDataManager") then
      GetInst("UserTaskDataManager"):ReqNewNoviceTaskEvent(param)
    end
  end
end

function UserTaskInterface:CheckOpenNoviceTask()
  return GetInst("UserTaskDataManager"):CheckOpenNoviceTask()
end

function UserTaskInterface:PlayerEnterGame(mapFromOwid)
  if self.data.seq > 0 then
    threadpool:kick(self.data.seq)
    self.data.seq = 0
  end
  self.data.game_start_time = 0
  self.data.isFirstTick = true
  self.data.cur_map_owid = mapFromOwid
  self.data.seq = threadpool:timer(self.define.max_play_duration, self.define.interval, self:handler(self, self.Tick), self:handler(self, self.Endf))
  if self.data.seq > 0 then
    local cur_time = os.time()
    self.data.game_start_time = cur_time
    self.data.last_report_time = cur_time
  end
  local task = GetInst("UserTaskDataManager"):GetInCompleteNationalMission(25)
  local worldDesc = AccountManager:getCurWorldDesc()
  if worldDesc and task and task.specify_map == worldDesc.fromowid then
    local param = {}
    param.event = 25
    if GetInst("UserTaskDataManager") then
      GetInst("UserTaskDataManager"):ReqNationalMissionEvent(param)
    end
  end
end

function UserTaskInterface:PlayerEnterMap(mapFromOwid)
  self:UserTaskEventReport("MapEnter", 1)
  self:ReportConcertTask(mapFromOwid, "MapEnter", 1)
  if GetInst("MiNiMusicFestivalDataMgr") then
    GetInst("MiNiMusicFestivalDataMgr"):ReportMapEnter(mapFromOwid)
  end
  if GetInst("TangDynastyDataManager") then
    GetInst("TangDynastyDataManager"):ReportMapEnter(mapFromOwid)
  end
  if AccountManager and AccountManager:getMultiPlayer() <= 0 then
    return
  end
  local taskMgr = GetInst("UserTaskTriggerManager")
  taskMgr:TriggerUserTask(UserTaskReportType.MultiGamePlayDayContinue, mapFromOwid, 1)
  taskMgr:TriggerUserTask(UserTaskReportType.MultiGamePlayDayTotal, mapFromOwid, 1)
end

function UserTaskInterface:Tick()
  if self.data.game_start_time > 0 then
    if self.data.isFirstTick then
      self.data.isFirstTick = false
    else
      if os.time() - self.data.last_report_time >= 60 then
        self:UserTaskEventReport("MapPlayTime", 60)
        self.data.last_report_time = os.time()
      end
      local inCompleteTask = GetInst("UserTaskDataManager"):GetInCompleteNationalMission(self.define.EventType.MapPlayTime)
      if inCompleteTask and inCompleteTask.time and os.time() - self.data.game_start_time >= inCompleteTask.time then
        GetInst("UserTaskDataManager"):ReqNationalMissionEvent({
          event = self.define.EventType.MapPlayTime,
          value = 1
        })
      end
      self:ReportConcertTask(self.data.cur_map_owid, "MapPlayTime", os.time() - self.data.game_start_time)
      if GetInst("TangDynastyDataManager") then
        GetInst("TangDynastyDataManager"):CheckXiaoTangRenMapPlay(1, self.data.cur_map_owid)
      end
      local param = {}
      param.event = self.define.EventType.MapPlayTime
      param.value = os.time() - self.data.game_start_time
      GetInst("UserTaskDataManager"):ReqNewNoviceTaskEvent(param)
      MACheckPlayInMap(self.data.cur_map_owid, self.data.game_start_time)
      self:ReportPlayMap()
    end
  else
    self:Endf()
  end
end

function UserTaskInterface:ReportPlayMap()
  if not self.data.last_report_time_minute then
    self.data.last_report_time_minute = os.time()
    return
  end
  local playTime = os.time() - self.data.last_report_time_minute
  if playTime < 60 then
    return
  end
  playTime = playTime / 60
  local playTime = math.floor(playTime)
  if IsRoomClient() or IsRoomOwner() then
    local mapid = self.data.cur_map_owid
    local taskMgr = ClassList.UserTaskTriggerManager:GetInst()
    taskMgr:TriggerUserTask(UserTaskReportType.MultiGamePlayTime, mapid, playTime)
  end
  self.data.last_report_time_minute = os.time()
end

function UserTaskInterface:Endf()
  if self.data.seq > 0 then
    threadpool:kick(self.data.seq)
    self.data.seq = 0
  end
  self.data.game_start_time = 0
  self.data.last_report_time = 0
  self.data.cur_map_owid = 0
  self.data.isFirstTick = true
end

function UserTaskInterface:PlayerExitGame()
  if self.data.seq > 0 then
    threadpool:kick(self.data.seq)
    self.data.seq = 0
  end
  if 0 < self.data.last_report_time then
    local cur_time = os.time()
    if cur_time > self.data.last_report_time then
      self:UserTaskEventReport("MapPlayTime", cur_time - self.data.last_report_time)
    end
  end
  self.data.game_start_time = 0
  self.data.last_report_time = 0
  self.data.cur_map_owid = 0
  self.data.isFirstTick = true
end

function UserTaskInterface:OnOpenShop()
  local cnt = 1
  local inCompleteTask = GetInst("UserTaskDataManager"):GetInCompleteNationalMission(23)
  if not inCompleteTask then
    return
  end
  threadpool:work(function()
    while true do
      if cnt >= inCompleteTask.time then
        GetInst("UserTaskInterface"):UserTaskEventReport("BrowseShop", 1)
        return
      end
      threadpool:wait(1)
      cnt = cnt + 1
      if not getglobal("Shop"):IsShown() then
        return
      end
    end
  end)
end

function UserTaskInterface:ReportConcertTask(mapFromOwid, EventType, value)
  for key, tb in pairs(self.data.concert_info) do
    if tb.mapOwid == mapFromOwid then
      GetInst("MiNiMusicFestivalDataMgr"):CheckXumengyuanMapPlay(os.time() - self.data.game_start_time, self.data.cur_map_owid, self.define.EventType[EventType])
    end
  end
end

function UserTaskInterface:RegConcertMapId(taskKey, mapOwid)
  print("RegConcertMapId " .. tostring(taskKey) .. "  " .. tostring(mapOwid))
  if taskKey and self.data.concert_info[taskKey] then
    self.data.concert_info[taskKey].mapOwid = mapOwid
  end
end

function UserTaskInterface:UserTaskReFreshWithoutNewNovice(bshowmainframe)
  GetInst("UserTaskDataManager"):UserTaskReFreshWithoutNewNovice(bshowmainframe)
end

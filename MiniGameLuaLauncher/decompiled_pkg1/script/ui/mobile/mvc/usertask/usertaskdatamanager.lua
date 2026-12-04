local UserTaskDataManager = Class("UserTaskDataManager")
local Get_TaskReward_Collection = {}
local OpenNewComeBackTips = false
local push_open_novice_waiting_uin, instance

function UserTaskDataManager:GetInst()
  if instance == nil then
    instance = ClassList.UserTaskDataManager.instance()
  end
  return instance
end

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function UserTaskDataManager:Init()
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
    HarvestGoldenFruit = 12
  }
  self.define.RecordMissionStateType = {
    enable = "enable",
    disable = "disable",
    unknow = "unknow"
  }
  self.define.MissionSysFileName = "PlayerMissionSys"
  self.define.KeyName = "labelId_taskId"
  self.define.IsOpenAssertInfo = true
  self.define.MissionFinishReqIntervalTime = 0.2
  self.data = {}
  self.data.config = {}
  self.data.config_parse = {}
  self.data.ActiveMissionsState = {}
  self.data.ActiveMissionsTerm = {}
  self.data.LastRequirTime = nil
  self.data.AutoShowTaskView = false
  self.data.ActiveMissionsExtradata = {}
  self.data.MissionsFinishState = {}
  self.data.LastReqMissionFinishTime = 0
  self.data.EventListener = {
    MissionEventReq = {},
    MissionEventRes = {}
  }
  self.data.NewNoviceTaskData = {}
  self.data.NextTimeReport = {}
  self:RegisterEventListener("MissionEventRes", self.NoviceMissionEventResListener, self, {labelId = 1})
  self.nationalDayMissions = {}
  self.nationalDayTotalCoupons = 0
  self.nationalDayExchangeGift = {}
  self.NewComeBackMissions = nil
end

function UserTaskDataManager:UserTaskReFresh(autoshow, withoutNewNovice)
  MiniLobbyNoviceTaskBtn_Show(false)
  self.data.config = {}
  self.data.config_parse = {}
  self.data.ActiveMissionsState = {}
  self.data.MissionsFinishState = {}
  self.data.NextTimeReport = {}
  self:RefreshRecordMissionsState()
  self.nationalDayMissions = {}
  self.nationalDayTotalCoupons = 0
  self.nationalDayExchangeGift = {}
  GetInst("UserTaskInterface"):SetNewbieGuideStatu(0)
  GetInst("CreatorFestivalService"):OnReLogin()
  if autoshow then
    self.data.AutoShowTaskView = true
  end
  DebugMissionLog("\229\155\158\230\181\129-\230\184\133\231\144\134NewComeBackMissions")
  self.NewComeBackMissions = nil
  GetInst("UIManager"):DelCtrl("NewComeBackTask")
  ComeBackBtnRefresh()
  if not withoutNewNovice then
    self.data.NewNoviceTaskData = {}
    RefreshMiniLobbyNewNoviceTaskBtn()
  end
  threadpool:work(function()
    threadpool:wait(1)
    if not IsStandAloneMode() then
      GetInst("UserTaskService"):ReqMissionLuaConfig(nil, handler(self, self.ResMissionLuaConfig))
    end
  end)
end

function UserTaskDataManager:ReqConfig()
  GetInst("UserTaskService"):ReqMissionLuaConfig(nil, handler(self, self.ResMissionLuaConfig))
end

function UserTaskDataManager:SetNextTimeStatu(event, value)
  if type(value) == "nil" or type(value) == "number" then
    self.data.NextTimeReport[event] = value
  end
end

function UserTaskDataManager:ResMissionLuaConfig(ret, http_code, taskData)
  DebugMissionLog("ResMissionLuaConfig \232\191\148\229\155\158\228\187\187\229\138\161\230\156\141\233\133\141\231\189\174")
  local user_data = taskData and type(taskData) == "table" and taskData.user_data or nil
  if ret and type(ret) == "table" then
    self.data.config = ret
    local config_parse = {}
    for k, v in pairs(self.data.config) do
      if type(k) == "number" and type(v) == "table" then
        config_parse[k] = v
      end
    end
    self.data.config_parse = config_parse
    if self.data.config_parse[5] and self.data.config_parse[5] then
      self.nationalDayExchangeGift = self.data.config_parse[5].exchange_award
    end
    self:ReqMissionStatus()
    TechRecordUtils.RecordResp("9999", ETechRecordType.Query_Mission_List, ETechRecordCode.OK, nil, http_code, user_data)
  else
    DebugMissionLog("ResMissionLuaConfig \232\191\148\229\155\158\228\187\187\229\138\161\230\156\141\233\133\141\231\189\174-\229\164\177\232\180\165 ret=", ret)
    TechRecordUtils.RecordResp("9999", ETechRecordType.Query_Mission_List, ETechRecordCode.Data_Empty, nil, http_code, user_data)
  end
end

function UserTaskDataManager:ReqMissionStatus()
  GetInst("UserTaskService"):ReqMissionStatus(nil, handler(self, self.ResMissionStatus))
  GetInst("UserTaskService"):ReqNationalDayMissionStatus(nil, handler(self, self.ResNationalDayMissionStatus))
  GetInst("UserTaskService"):ReqNewComeBackStatus(nil, handler(self, self.ResNewComeBackStatus))
end

function UserTaskDataManager:ResNationalDayMissionStatus(retstr)
  retstr = retstr or ""
  local ret = safe_string2table(retstr)
  local config_parse = copy_table(self.data.config_parse)
  print(" UserTaskDataManager:ResNationalDayMissionStatus ", ret)
  if ret and ret.ret == 0 then
    local msg = ret.msg
    if msg.flag_qipao then
    end
    local allData = msg.all_data
    local tasks = allData.task
    if #tasks == 0 then
    end
    self.nationalDayTotalCoupons = allData.total_coupons
    for i, v in ipairs(tasks) do
      local nationalDayTask = {
        id = 0,
        name = "",
        event = 0,
        target = 0,
        coupons = 0,
        jump = 0,
        status = 0,
        do_num = 0
      }
      nationalDayTask.id = i
      nationalDayTask.name = v.name
      nationalDayTask.event = v.event
      nationalDayTask.target = v.target
      nationalDayTask.coupons = v.coupons
      nationalDayTask.status = v.status
      nationalDayTask.do_num = v.do_num
      nationalDayTask.jump = v.jump
      if v.specify_map then
        nationalDayTask.specify_map = v.specify_map
      end
      if v.time then
        nationalDayTask.time = v.time
      end
      table.insert(self.nationalDayMissions, nationalDayTask)
    end
    self.nationalDayRecommendMaps = allData.map
    if config_parse[5] then
      self.nationalDayMoreJump = config_parse[5].jump
    end
    if self:HaveNationalTaskFinished() or self:IsNationalDayCanExchangeGift() and GetInst("UserTaskDataManager"):IsNationalActivityTaskEnd() then
      getglobal("MiniLobbyFrameTopActivityRoomBoxNationalDayBtnRedTag"):Show()
    else
      getglobal("MiniLobbyFrameTopActivityRoomBoxNationalDayBtnRedTag"):Hide()
    end
  end
end

function UserTaskDataManager:UserTaskReFreshWithoutNewNovice(autoshow)
  self:UserTaskReFresh(autoshow, true)
end

G_Novice_V1_ABTest = {pailian_status = 0}

function UserTaskDataManager:GetNoviceTaskPailianStatus()
  local bshow, ret = self:CheckOpenNoviceTask()
  if false == bshow then
    return 0
  end
  if not G_Novice_V1_ABTest or not G_Novice_V1_ABTest.pailian_status then
    return 0
  end
  return G_Novice_V1_ABTest.pailian_status
end

function UserTaskDataManager:ResMissionStatus(retstr)
  retstr = retstr or ""
  local ret = safe_string2table(retstr)
  local config_parse = copy_table(self.data.config_parse)
  DebugMissionLog("ResMissionStatus \232\191\148\229\155\158\228\187\187\229\138\161\231\138\182\230\128\129")
  if ret and ret.ret == 0 then
    DebugMissionLog("ResMissionStatus \232\175\183\230\177\130\230\136\144\229\138\159")
    if ret.msg.abtest_new == 1 and config_parse[9] and next(config_parse[9]) then
      if self:checkCreateTime() then
        self:ReqAbTestConfig()
      else
        strongPopQueueSet:SetNewerTaskInfoComplete()
      end
      return
    else
      strongPopQueueSet:SetNewerTaskInfoComplete()
    end
    do return end
    G_Novice_V1_ABTest.pailian_status = ret.msg.pailian or 0
    DebugMissionLog("ResMissionStatus \228\187\187\229\138\161ABTest\228\184\173\230\161\182\231\138\182\230\128\129:", ret.msg.pailian)
    local enable_mission = ret.msg.enable and (ret.msg.enable.label or {}) or {}
    local disable_mission = ret.msg.disable and (ret.msg.disable.label or {}) or {}
    self:PersistenceMissionStatus(disable_mission, enable_mission)
    for k, v in pairs(enable_mission) do
      if not self.data.ActiveMissionsTerm[k] then
        self.data.ActiveMissionsTerm[k] = {}
      end
      self.data.ActiveMissionsTerm[k].activateTime = v.activateTime
      if self.data and self.data.config_parse and self.data.config_parse[k] then
        self.data.ActiveMissionsTerm[k].duration = self.data.config_parse[k].duration
      end
    end
    local _ActiveMissionsState = {}
    for k, v in pairs(config_parse) do
      print("\228\187\187\229\138\161\230\160\135\231\173\190id:", k)
      if enable_mission[k] then
        local labelEnable = enable_mission[k].task or {}
        local labelState = {}
        for kk, vv in ipairs(v.mission) do
          labelState[kk] = vv
          local progress = {
            value = 0,
            target = vv.target,
            status = 0,
            bonusId = 0
          }
          if labelEnable[kk] then
            progress.value = labelEnable[kk].value or progress.value
            progress.target = labelEnable[kk].target or progress.target
            progress.status = labelEnable[kk].status or progress.status
            progress.bonusId = labelEnable[kk].bonusId or progress.bonusId
          end
          labelState[kk].cur_progress = progress
          labelState[kk].labelId = k
          labelState[kk].taskId = kk
        end
        _ActiveMissionsState[k] = labelState
      end
    end
    self.data.ActiveMissionsState = _ActiveMissionsState
    self.data.LastRequirTime = os.time()
    if G_Novice_V1_ABTest.pailian_status ~= 0 then
      Check_NoviceTask_Cache()
    end
    local isOpen = self:UpdateNoviceTaskEntrance()
    if isOpen and self.data.AutoShowTaskView then
      self.data.AutoShowTaskView = false
      self:OpenNoviceTask()
    end
  else
    DebugMissionLog("ResMissionStatus \228\187\187\229\138\161\231\138\182\230\128\129 \232\175\183\230\177\130\229\164\177\232\180\165 ret=", ret)
  end
end

function UserTaskDataManager:CheckOpenNoviceTask()
  if self.data.ActiveMissionsState[1] then
    local tasks = self.data.ActiveMissionsState[1]
    local hasReward = false
    for k, v in pairs(tasks) do
      if v.cur_progress and v.cur_progress.status == 1 then
        hasReward = true
        break
      end
    end
    local param = {}
    param.activateTime = self.data.ActiveMissionsTerm[1].activateTime
    param.durationTime = self.data.ActiveMissionsTerm[1].duration * 60 * 60
    local curTime = os.time()
    if curTime > param.activateTime + param.durationTime then
      return false
    end
    param.hasReward = hasReward
    return true, param
  else
    return false
  end
end

function UserTaskDataManager:UpdateNoviceTaskEntrance()
  local bshow, ret = self:CheckOpenNoviceTask()
  if bshow and self:GetNoviceTaskPailianStatus() > 0 then
    MiniLobbyNoviceTaskBtn_Show(true, ret)
    local isShowTask = getkv and (not getkv("ShowNoviceTaskPanel") or getkv("ShowNoviceTaskPanel") == 0)
    if setkv and isShowTask then
      setkv("ShowNoviceTaskPanel", 1)
    end
  else
    MiniLobbyNoviceTaskBtn_Show(false)
  end
  return bshow, ret
end

function UserTaskDataManager:ShowNoviceTask()
end

function UserTaskDataManager:OpenNoviceTask(openType)
  self.data.ActiveMissionsExtradata[1] = nil
  if self.data.LastRequirTime then
    local last_refresh_date = os.date("*t", self.data.LastRequirTime)
    local now_date = os.date("*t", os.time())
    if last_refresh_date and last_refresh_date.day ~= now_date.day then
      self.data.AutoShowTaskView = true
      self:UserTaskReFresh()
      return
    end
  end
  local state, param = self:GetNoviceTaskData()
  local cur_time = os.time()
  if state then
    if cur_time > param.activateTime + param.durationTime then
      MiniLobbyNoviceTaskBtn_Show(false)
      ShowGameTips(GetTextByID(50180, "\230\150\176\230\137\139\228\187\187\229\138\161\230\151\182\233\151\180\229\183\178\232\191\135"))
    else
      param = param or {}
      param.openType = openType
      GetInst("UIManager"):Open("NoviceTask", param)
    end
  else
    MiniLobbyNoviceTaskBtn_Show(false)
  end
end

function UserTaskDataManager:ReFreshNoviceTask()
  local state, param = self:GetNoviceTaskData()
  if state then
    GetInst("UIManager"):GetCtrl("NoviceTask"):updateTaskInfo(param)
  else
    MiniLobbyNoviceTaskBtn_Show(false)
  end
end

function UserTaskDataManager:GetNoviceTaskData()
  if self.data.ActiveMissionsState[1] then
    local param = {}
    local normaltasks = copy_table(self.data.ActiveMissionsState[1])
    local extratask = {}
    for k, v in ipairs(normaltasks) do
      if v.event == 7 then
        local extra = table.remove(normaltasks, k)
        table.insert(extratask, extra)
        break
      end
    end
    table.sort(normaltasks, function(a, b)
      if a.cur_progress.status == b.cur_progress.status then
        return a.taskId < b.taskId
      end
      if a.cur_progress.status == 1 then
        return true
      elseif b.cur_progress.status == 1 then
        return false
      elseif a.cur_progress.status == 0 then
        return true
      elseif b.cur_progress.status == 0 then
        return false
      end
      ShowGameTips(GetTextByID(50181, "error \228\187\187\229\138\161\230\142\146\229\186\143\229\135\186\233\148\153\228\186\134"))
      return true
    end)
    param.normaltasks = normaltasks
    param.extratask = extratask
    param.activateTime = self.data.ActiveMissionsTerm[1].activateTime
    param.durationTime = self.data.ActiveMissionsTerm[1].duration * 60 * 60
    self.data.ActiveMissionsExtradata[1] = param
    return true, param
  else
    return false
  end
end

function UserTaskDataManager:CheckNeedReqMissionEvent(param)
  if self.data.NextTimeReport[param.event] then
    if self.data.NextTimeReport[param.event] < 0 then
      print("\228\184\138\230\138\165\232\162\171nextTime\230\139\146\231\187\1571")
      print(param)
      print(self.data.NextTimeReport)
      return false
    end
    local cur_time = os.time()
    if cur_time < self.data.NextTimeReport[param.event] then
      print("\228\184\138\230\138\165\232\162\171nextTime\230\139\146\231\187\1572")
      print(param)
      print(self.data.NextTimeReport)
      return false
    else
      self.data.NextTimeReport[param.event] = nil
    end
  end
  return true
end

function UserTaskDataManager:ReqMissionEvent(param)
  if param and param.event and param.value then
    if not self:CheckNeedReqMissionEvent(param) then
      return
    else
      GetInst("UserTaskService"):ReqMissionEvent(param, handler(self, self.ResMissionEvent), param)
      print(string.format("\228\187\187\229\138\161\228\184\138\230\138\165\228\184\128\230\172\161:%s,%s", param.event, param.value))
    end
  else
    ShowGameTips("\232\175\183\230\177\130\228\184\138\230\138\165\228\187\187\229\138\161 \229\143\130\230\149\176\232\175\183\230\177\130\233\148\153\232\175\175")
  end
end

function UserTaskDataManager:ReqNationalMissionEvent(param)
  if self:IsNationalActivityTaskEnd() then
    return
  end
  local eventType = param.event
  local inCompleteTask = self:GetInCompleteNationalMission(eventType)
  if not inCompleteTask then
    return
  end
  GetInst("UserTaskService"):ReqNationalMissionEvent(param, handler(self, self.ResNationalDayMissionEvent), param)
end

function UserTaskDataManager:ExistEventType(event_type)
  return false
end

function UserTaskDataManager:split(str, reps)
  local resultStrList = {}
  string.gsub(str, "[^" .. reps .. "]+", function(w)
    table.insert(resultStrList, w)
  end)
  return resultStrList
end

function UserTaskDataManager:ResMissionEvent(retstr, user_data)
  retstr = retstr or ""
  local ret = safe_string2table(retstr)
  if ret and ret.ret == 0 then
    if ret.msg and ret.msg.label then
      for labelid, value in pairs(ret.msg.label) do
        if type(labelid) == "number" then
          local Listeners = self.data.EventListener.MissionEventRes
          for kk, vv in ipairs(Listeners) do
            if (not ((not (vv.extraParam and vv.extraParam.labelId) or vv.extraParam.labelId ~= labelid) and vv.extraParam) or not vv.extraParam.labelId) and vv.method then
              if vv.obj then
                vv.method(vv.obj, labelid, value)
              else
                vv.method(labelid, value)
              end
            end
          end
        end
      end
    end
    if ret.msg and ret.msg.nextTime and user_data.event then
      self.data.NextTimeReport[user_data.event] = ret.msg.nextTime
      print(string.format("%s\231\154\132nextTime:%s", user_data.event, ret.msg.nextTime))
    else
    end
  end
end

function UserTaskDataManager:ResNationalDayMissionEvent(retstr, user_data)
  retstr = retstr or ""
  local ret = safe_string2table(retstr)
  print(" ResNationalDayMissionFinish ", ret)
  if not (ret.msg and ret.msg.all_data) or not ret.msg.all_data.task then
    return
  end
  for i, v in ipairs(ret.msg.all_data.task) do
    self.nationalDayMissions[i].do_num = v.do_num
    local preStatus = self.nationalDayMissions[i].status
    self.nationalDayMissions[i].status = v.status
    if v.status == 1 and preStatus == 0 and not GetClientInfo():isPC() then
      local param = {
        taskId = 0,
        labelId = 0,
        name = string.format(self.nationalDayMissions[i].name, self.nationalDayMissions[i].do_num or 0, self.nationalDayMissions[i].target or 1),
        bonus = "\229\176\143\231\166\143\228\185\144x" .. v.coupons,
        click_callback = function()
          self:ReqNationalDayMissionFinish({task_number = i})
        end,
        from = "",
        rewardDesc = "\230\129\173\229\150\156\229\174\140\230\136\144\230\184\184\229\155\173\228\188\154\228\187\187\229\138\161",
        btnTitle = GetS(492)
      }
      if not GetInst("UIManager"):GetCtrl("RewardTipsFrame") or not getglobal("RewardTipsFrame"):IsShown() then
        GetInst("UIManager"):Open("RewardTipsFrame")
      end
      GetInst("UIManager"):GetCtrl("RewardTipsFrame"):AddRewardTip1InfoQueue(param)
    end
    if self:HaveNationalTaskFinished() or self:IsNationalDayCanExchangeGift() and GetInst("UserTaskDataManager"):IsNationalActivityTaskEnd() then
      getglobal("MiniLobbyFrameTopActivityRoomBoxNationalDayBtnRedTag"):Show()
    else
      getglobal("MiniLobbyFrameTopActivityRoomBoxNationalDayBtnRedTag"):Hide()
    end
  end
  self.nationalDayTotalCoupons = ret.msg.all_data.total_coupons
end

function UserTaskDataManager:ReqMissionFinish(param, user_data)
  if socket and socket.gettime then
    local cur = socket.gettime()
    local interval = cur - self.data.LastReqMissionFinishTime
    if interval < self.define.MissionFinishReqIntervalTime then
      ShowGameTipsWithoutFilter(GetTextByID(50169, "\229\189\147\229\137\141\230\147\141\228\189\156\233\162\145\231\185\129\239\188\140\232\175\183\231\168\141\229\144\142\229\134\141\232\175\149~"))
      return
    end
    self.data.LastReqMissionFinishTime = cur
  end
  if param and param.labelId and param.taskId then
    print("UserTaskDataManager\232\175\183\230\177\130\228\187\187\229\138\161\228\184\138\230\138\165", param)
    GetInst("UserTaskService"):ReqMissionFinish(param, handler(self, self.ResMissionFinish), user_data)
  else
    local errStr = GetTextByID(50170, "\228\187\187\229\138\161\229\165\150\229\138\177\233\162\134\229\143\150 \229\143\130\230\149\176\232\175\183\230\177\130\233\148\153\232\175\175")
    ShowGameTips(errStr)
    standReportEvent(21, "NOVICE_CONTENT", "TaskGetButton", "failed", {
      standby1 = task.taskId,
      standby3 = errStr
    })
  end
end

function UserTaskDataManager:ResMissionFinish(retstr, user_data)
  retstr = retstr or ""
  local task = user_data.task
  local Items = {}
  local bonus_ids = ""
  local comp_id = ""
  if task.event ~= 7 then
    comp_id = "TaskGetButton"
    if task.bonus and #task.bonus > 0 then
      for i, v in ipairs(task.bonus) do
        table.insert(Items, {
          id = v.itemId,
          num = v.num
        })
        if i == 1 then
          bonus_ids = v.itemId
        else
          bonus_ids = bonus_ids .. "_" .. v.itemId
        end
      end
    end
  else
    comp_id = "CollectGetButton"
    if task.selectBonus and 0 < #task.selectBonus then
      for i, v in ipairs(task.selectBonus[user_data.cur_selected]) do
        table.insert(Items, {
          id = v.itemId,
          num = v.num
        })
        if i == 1 then
          bonus_ids = v.itemId
        else
          bonus_ids = bonus_ids .. "_" .. v.itemId
        end
      end
    end
  end
  local ret = safe_string2table(retstr)
  if ret and ret.ret == 0 then
    if user_data.from == "shortmsg" then
      if user_data.call_back then
        user_data.call_back(user_data)
      end
    else
      SetGameRewardFrameInfo(GetTextByID(50173, "\232\142\183\229\190\151\229\165\150\229\138\177"), Items, "", nil)
    end
    if self.data.ActiveMissionsState[task.labelId] and self.data.ActiveMissionsState[task.labelId][task.taskId] then
      self.data.ActiveMissionsState[task.labelId][task.taskId].cur_progress.status = 2
      if self.data.ActiveMissionsState[task.labelId][task.taskId].event == 7 then
        self.data.ActiveMissionsState[task.labelId][task.taskId].cur_progress.bonusId = user_data.cur_selected
      end
      self:UpdateNoviceTaskEntrance()
      if GetInst("UIManager"):GetCtrl("NoviceTask") and GetInst("UIManager"):GetCtrl("NoviceTask"):IsNoviceTaskFrameShown() then
        self:ReFreshNoviceTask()
      end
    end
    standReportEvent(21, "NOVICE_CONTENT", comp_id, "success", {
      standby1 = task.taskId,
      standby2 = bonus_ids
    })
  elseif ret and ret.ret ~= 0 then
    if ret.msg then
      ShowGameTipsWithoutFilter(ret.msg)
    end
    standReportEvent(21, "NOVICE_CONTENT", comp_id, "failed", {
      standby1 = task.taskId,
      standby2 = bonus_ids,
      standby3 = ret.msg or ""
    })
  else
    local str = ShowGameTips(GetTextByID(50172, "MissionFinish") .. GetTextByID(50171, "\232\191\148\229\155\158\230\149\176\230\141\174\233\148\153\232\175\175"))
    ShowGameTips(str)
    standReportEvent(21, "NOVICE_CONTENT", comp_id, "failed", {
      standby1 = task.taskId,
      standby2 = bonus_ids,
      standby3 = str
    })
  end
end

function UserTaskDataManager:ReqNationalDayMissionFinish(param, user_data)
  if param and param.task_number then
    print("UserTaskDataManager\232\175\183\230\177\130\228\187\187\229\138\161\228\184\138\230\138\165", param)
    GetInst("UserTaskService"):ReqNationalDayMissionFinish(param, handler(self, self.ResNationalDayMissionFinish), user_data)
  else
    ShowGameTips(GetTextByID(50170, "\228\187\187\229\138\161\229\165\150\229\138\177\233\162\134\229\143\150 \229\143\130\230\149\176\232\175\183\230\177\130\233\148\153\232\175\175"))
  end
end

function UserTaskDataManager:ResNationalDayMissionFinish(retstr, user_data)
  retstr = retstr or ""
  local ret = safe_string2table(retstr)
  if ret and ret.ret == 0 then
    print(" ResNationalDayMissionFinish ", ret)
    for i, v in ipairs(ret.msg.all_data.task) do
      self.nationalDayMissions[i].do_num = v.do_num
      self.nationalDayMissions[i].status = v.status
    end
    SetGameRewardFrameInfo(GetTextByID(50173, "\232\142\183\229\190\151\229\165\150\229\138\177"), ret.msg.items, "", nil)
    self.nationalDayTotalCoupons = ret.msg.all_data.total_coupons
    if GetInst("MiniUIManager"):GetUI("MiniUINationalDayMain") then
      GetInst("MiniUIManager"):GetUI("MiniUINationalDayMain"):InitList()
      GetInst("MiniUIManager"):GetUI("MiniUINationalDayMain"):CheckFirstGetRewardTips()
    end
  end
end

function UserTaskDataManager:ReqNationalDayExchangeGift(param, user_data)
  if param and param.task_number then
    print("UserTaskDataManager\232\175\183\230\177\130\228\187\187\229\138\161\228\184\138\230\138\165", param)
    GetInst("UserTaskService"):ReqNationalDayExchangeGift(param, handler(self, self.ResNationalDayExchangeGift), user_data)
  else
    ShowGameTips(GetTextByID(50170, "\228\187\187\229\138\161\229\165\150\229\138\177\233\162\134\229\143\150 \229\143\130\230\149\176\232\175\183\230\177\130\233\148\153\232\175\175"))
  end
end

function UserTaskDataManager:ResNationalDayExchangeGift(retstr, user_data)
  retstr = retstr or ""
  local ret = safe_string2table(retstr)
  if ret and ret.ret == 0 then
    print(" ResNationalDayExchangeGift ", ret)
    local items = ret.msg.items
    self.nationalDayTotalCoupons = ret.msg.all_data.total_coupons
    SetGameRewardFrameInfo(GetTextByID(50173, "\232\142\183\229\190\151\229\165\150\229\138\177"), ret.msg.items, "", nil)
    if GetInst("MiniUIManager"):GetUI("MiniUINationalDayMain") then
      GetInst("MiniUIManager"):GetUI("MiniUINationalDayMain"):InitList()
      GetInst("MiniUIManager"):GetUI("MiniUINationalDayMain"):CheckFirstGetRewardTips()
    end
    if self:HaveNationalTaskFinished() or self:IsNationalDayCanExchangeGift() and GetInst("UserTaskDataManager"):IsNationalActivityTaskEnd() then
      getglobal("MiniLobbyFrameTopActivityRoomBoxNationalDayBtnRedTag"):Show()
    else
      getglobal("MiniLobbyFrameTopActivityRoomBoxNationalDayBtnRedTag"):Hide()
    end
  else
    ShowGameTips(ret.msg)
  end
end

function UserTaskDataManager:RefreshRecordMissionsState()
  local uin = AccountManager:getUin()
  self.data.MissionsFinishState = getkv(self.define.KeyName, self.define.MissionSysFileName, uin) or {}
end

function UserTaskDataManager:PersistenceMissionStatus(disable_mission, enable_mission)
  for k, v in pairs(disable_mission) do
    self:SetMissionsStateByLabel(k, self.define.RecordMissionStateType.disable)
  end
  for k, v in pairs(enable_mission) do
    self:SetMissionsStateByLabel(k, self.define.RecordMissionStateType.enable)
  end
  self:SaveMissionsState()
end

function UserTaskDataManager:SaveMissionsState()
  local uin = AccountManager:getUin()
  local MissionsStateData = self.data.MissionsFinishState or {}
  setkv(self.define.KeyName, MissionsStateData, self.define.MissionSysFileName, uin)
end

function UserTaskDataManager:GetMissionsStateByLabel(labelId)
  if self.data.MissionsFinishState and self.data.MissionsFinishState[labelId] then
    return self.data.MissionsFinishState[labelId]
  end
  return self.define.RecordMissionStateType.unknow
end

function UserTaskDataManager:SetMissionsStateByLabel(labelId, state)
  if self.data.MissionsFinishState and labelId and (state == self.define.RecordMissionStateType.enable or state == self.define.RecordMissionStateType.disable) then
    self.data.MissionsFinishState[labelId] = state
  end
end

function UserTaskDataManager:GetTaskInfoById(labelId, taskId)
  local ActiveMissionsState = self.data.ActiveMissionsState
  if ActiveMissionsState and ActiveMissionsState[labelId] then
    for k, v in pairs(ActiveMissionsState[labelId]) do
      if v.taskId == taskId then
        return v
      end
    end
  end
  return nil
end

function UserTaskDataManager:GetTasksInfoByLabelId(labelId)
  local ActiveMissionsState = self.data.ActiveMissionsState
  if ActiveMissionsState and ActiveMissionsState[labelId] then
    return ActiveMissionsState[labelId]
  end
  return nil
end

function UserTaskDataManager:RegisterEventListener(eventType, method, obj, extraParam)
  if nil == self.data.EventListener[eventType] then
  elseif "function" ~= type(method) then
  else
    for k, v in ipairs(self.data.EventListener[eventType]) do
      if v.method == method and v.obj == obj then
        ShowGameTips("\233\135\141\229\164\141\230\179\168\229\134\140")
        return false
      end
    end
    table.insert(self.data.EventListener[eventType], {
      obj = obj,
      method = method,
      extraParam = extraParam
    })
    return true
  end
end

function UserTaskDataManager:UnRegisterEventListener(eventType, method, obj)
  if nil == self.data.EventListener[eventType] then
  elseif "function" ~= type(method) then
  else
    for k, v in ipairs(self.data.EventListener[eventType]) do
      if v.method == method and v.obj == obj then
        table.remove(self.data.EventListener[eventType], k)
        return true
      end
    end
  end
  return false
end

function UserTaskDataManager:NoviceMissionEventReqListener(param)
end

function UserTaskDataManager:NoviceMissionEventResListener(labelid, value)
  if labelid ~= 1 then
    return
  end
  local flag_need_refresh = false
  if self.data.ActiveMissionsState[labelid] then
    for kk, vv in pairs(value.task) do
      if self.data.ActiveMissionsState[labelid][kk] then
        local now_task_status = self.data.ActiveMissionsState[labelid][kk]
        if vv.status then
          if now_task_status.cur_progress.status == 1 or vv.status ~= 1 or now_task_status.event == 7 or not GetClientInfo():isPC() then
          end
          now_task_status.cur_progress.status = vv.status
          flag_need_refresh = true
        end
        if vv.value then
          now_task_status.cur_progress.value = vv.value
          flag_need_refresh = true
        end
      end
    end
  end
  if flag_need_refresh then
    self:UpdateNoviceTaskEntrance()
    if GetInst("UIManager"):GetCtrl("NoviceTask") and GetInst("UIManager"):GetCtrl("NoviceTask"):IsNoviceTaskFrameShown() then
      self:ReFreshNoviceTask()
    end
  end
end

function UserTaskDataManager:GetInCompleteNationalMission(event)
  for i, v in ipairs(self.nationalDayMissions) do
    if v.event == event and v.status == 0 then
      return v
    end
  end
  return nil
end

function UserTaskDataManager:IsNationalActivityTaskEnd()
  if not self.data.config_parse or not self.data.config_parse[5] then
    return true
  end
  local timeStr = self.data.config_parse[5].task_endTime
  return getServerTime() > YMDToTimestamp1(timeStr)
end

function UserTaskDataManager:HaveNationalTaskFinished()
  for i, v in ipairs(self.nationalDayMissions) do
    if v.status == 1 then
      return true
    end
  end
  return false
end

function UserTaskDataManager:GetNationalStartDay()
  if not self.data.config_parse or not self.data.config_parse[5] then
    return 0
  end
  local timeStr = self.data.config_parse[5].startTime
  return YMDToTimestamp1(timeStr)
end

function UserTaskDataManager:GetNationalEndDay()
  if not self.data.config_parse or not self.data.config_parse[5] then
    return 0
  end
  local timeStr = self.data.config_parse[5].task_endTime
  return YMDToTimestamp1(timeStr)
end

function UserTaskDataManager:ReqNewComeBackGetAward(param, call_back)
  local userTaskService = GetInst("UserTaskService")
  if param.event == 7 then
    local task = self:GetNewComeBackMissionByEvent(param.event)
    local isAllGet = true
    for k, v in pairs(task.target_bonus) do
      if v.status == 1 then
        isAllGet = false
        break
      end
    end
    if not isAllGet then
      userTaskService:ReqNewComeBackGetAward(param, call_back)
    end
  elseif param.status == 1 then
    userTaskService:ReqNewComeBackGetAward(param, call_back)
  end
end

function UserTaskDataManager:ReqNewComeBackEvent(param)
  if not (self.NewComeBackMissions and self.NewComeBackMissions.msg) or not self.NewComeBackMissions.msg.old_or_new then
    return
  end
  local task = self:GetNewComeBackMissionByEvent(param.event)
  if task and task.event == 2 and task.target_bonus[1].time > param.value then
    return
  end
  if task then
    for k, v in pairs(task.target_bonus) do
      if v.do_num < v.target then
        GetInst("UserTaskService"):ReqNewComeBackEvent(param, handler(self, self.ResNewComeBackEvent))
        return
      end
    end
  end
end

function UserTaskDataManager:GetNewComeBackMissionByEvent(event)
  local tasks = self.NewComeBackMissions and self.NewComeBackMissions.msg and self.NewComeBackMissions.msg.task
  if tasks then
    for k, v in pairs(tasks) do
      if v.event == event then
        return v
      end
    end
  end
  return nil
end

function UserTaskDataManager:ResNewComeBackEvent(res)
  local preRes = self.NewComeBackMissions
  if res and res.ret == 0 and res.msg and res.msg.task and preRes and preRes.ret == 0 and preRes.msg and preRes.msg.task then
    local preTask = preRes.msg.task
    local task = res.msg.task
    for k, v in pairs(task) do
      for key, value in pairs(v.target_bonus) do
        if v.event ~= 7 and value.status == 1 and preTask[k].target_bonus[key].status == 0 then
          standReportEvent(9915, "RETURNTASK_MESSAGEBOX", "MessageBox", "view", {
            standby1 = v.event,
            standby2 = v.event
          })
          NewComeBackAwardTips = false
        end
      end
    end
    self.NewComeBackMissions.msg.task = res.msg.task
    ComeBackBtnRefresh()
  end
end

function UserTaskDataManager:ReqNewComeBackStatus()
  GetInst("UserTaskService"):ReqNewComeBackStatus(nil, handler(self, self.ResNewComeBackStatus))
end

local comeBackRegList = {}

function UserTaskDataManager:ResNewComeBackStatus(res)
  if res then
    if type(res) == "string" then
      DebugMissionLog("\229\155\158\230\181\129-ResNewComeBackStatusres is string")
      res = safe_string2table(res)
    end
    DebugMissionLog("\229\155\158\230\181\129-ResNewComeBackStatusres res=", res)
    self.NewComeBackMissions = res
    if res and res.ret == 0 then
      local newComeBackTaskCtrl = GetInst("UIManager"):GetCtrl("NewComeBackTask")
      if newComeBackTaskCtrl then
        newComeBackTaskCtrl:ResMissionInfo()
      end
    else
      DebugMissionLog("\229\155\158\230\181\129-ResNewComeBackStatusres is nil res=", res)
    end
    ComeBackBtnRefresh()
    self:RegComeBackTask()
  end
end

function UserTaskDataManager:GetNewComeBackCanGetRewardCount()
  local task = self.NewComeBackMissions.msg.task
  local count = 0
  for k, v in pairs(task) do
    for key, value in pairs(v.target_bonus) do
      if value.status == 1 then
        count = count + 1
      end
    end
  end
  return count
end

function UserTaskDataManager:GetRemainTimeStr(endTime)
  if type(endTime) == "number" then
    local interval = endTime - getServerTime()
    local day = math.floor(interval / 86400)
    local hours = math.floor(interval / 3600) % 24
    local minutes = math.floor(interval / 60) % 60
    if 0 < day then
      return day .. GetS(3118)
    elseif 0 < hours then
      return hours .. GetS(558)
    elseif 0 < minutes then
      return minutes .. GetS(4975)
    end
  end
  return ""
end

function UserTaskDataManager:IsNationalDayCanExchangeGift()
  for i, v in ipairs(self.nationalDayExchangeGift) do
    if self.nationalDayTotalCoupons >= v.coupons_cost then
      return true
    end
  end
  return false
end

function UserTaskDataManager:GetNewNoviceTaskStatus()
  return self.data.NewNoviceTaskData
end

function UserTaskDataManager:ReqNewNoviceTaskStatus()
  GetInst("UserTaskService"):ReqNewNoviceTaskStatus(nil, handler(self, self.ResNewNoviceTaskStatus))
end

function UserTaskDataManager:GetNewNoviceConfig()
  return self.data.config_parse[9]
end

function UserTaskDataManager:IsOpenNewNoviceTask()
  if self.data.NewNoviceTaskData.init and self.data.NewNoviceTaskData.tasks then
    return true
  end
end

function UserTaskDataManager:RefreshNewNoviceTasks(tasks)
  local config = copy_table(self.data.config_parse[9])
  if not config or not next(config) then
    return
  end
  self.data.NewNoviceTaskData.final_suit_award = config.final_suit_award
  self.data.NewNoviceTaskData.try_suit_award = config.try_suit_award
  self.data.NewNoviceTaskData.final_award_target = config.final_award_target
  self.data.NewNoviceTaskData.final_suit_award_url = config.final_suit_award_url
  self.data.NewNoviceTaskData.try_suit_award_url = config.try_suit_award_url
  self.data.NewNoviceTaskData.final_award_target = config.final_award_target
  if not tasks or not next(tasks) then
    return
  end
  local mission = config.mission
  for k, v in pairs(mission) do
    v.progress = tasks[k].progress
    v.status = tasks[k].status
    v.taskid = k
    if v.status ~= 0 then
      v.progress = v.target
    end
  end
  table.sort(mission, function(a, b)
    if a.status ~= b.status then
      if a.status == 1 then
        return true
      elseif b.status == 1 then
        return false
      end
      return a.status < b.status
    else
      return a.taskid < b.taskid
    end
  end)
  self.data.NewNoviceTaskData.tasks = mission
end

function UserTaskDataManager:ResNewNoviceTaskStatus(res)
  if res and res.ret == 0 then
    DebugMissionLog("\230\150\176\230\137\139\228\187\187\229\138\161 ResNewNoviceTaskStatus \232\175\183\230\177\130\230\136\144\229\138\159")
    self.data.NewNoviceTaskData = copy_table(res.msg)
    self.data.NewNoviceTaskData.init = true
    self:UpdateUserNewNoviceTaskConfig(res.msg.t_conf)
    self:RefreshNewNoviceTasks(res.msg.tasks)
    RefreshMiniLobbyNewNoviceTaskBtn()
    local kv = getkv("autoexpire") or nil
    if kv then
      if kv == 0 then
        return
      elseif kv == 1 then
        GetInst("UserTaskDataManager"):ReqNewNoviceTaskGetExpireAward()
      end
    end
    self:OnNoviceStatusInit()
    DebugMissionLog("\230\150\176\230\137\139\228\187\187\229\138\161 ResNewNoviceTaskStatus \233\135\141\230\150\176\229\136\183\230\150\176\230\150\176\230\137\139\228\187\187\229\138\161\229\133\165\229\143\163")
    local enventMgr = GetInst("eventMgr")
    enventMgr:dispatch(EnumGameEvent.NoticeMode_DealActivityComplete)
  else
    DebugMissionLog("\230\150\176\230\137\139\228\187\187\229\138\161 ResNewNoviceTaskStatus \232\175\183\230\177\130\229\164\177\232\180\165 res=", res)
  end
  strongPopQueueSet:SetNewerTaskInfoComplete()
end

function UserTaskDataManager:ReqNewNoviceTaskEvent(param)
  local tasks = self.data.NewNoviceTaskData.tasks
  if not tasks then
    return
  end
  local needReport = false
  for k, v in pairs(tasks) do
    if v.event == param.event and v.status == 0 then
      if v.event == 2 then
        if v.target <= param.value then
          needReport = true
        end
      else
        needReport = true
      end
    end
    if needReport then
      UserTaskDataManager.curTaskId = v.taskid
      break
    end
  end
  if not needReport then
    return
  end
  GetInst("UserTaskService"):ReqNewNoviceTaskEvent(param, handler(self, self.ResNewNoviceTaskEvent))
end

function UserTaskDataManager:ResNewNoviceTaskEvent(res)
  if res and res.ret == 0 then
    self:RefreshNewNoviceTasks(res.msg.tasks)
    self.data.NewNoviceTaskData.final_award_progress = res.msg.final_award_progress
    self.data.NewNoviceTaskData.final_award_status = res.msg.final_award_status
    RefreshNewNoviceTaskBtnRedTag()
    if not GetClientInfo():isPC() then
      for k, v in pairs(self.data.NewNoviceTaskData.tasks) do
        if v.taskid == UserTaskDataManager.curTaskId and v.status == 1 then
          local awardStr = DefMgr:getItemDef(v.bonus[1].itemId).Name .. "x" .. v.bonus[1].num
          local param = {
            awardId = v.bonus[1].itemId,
            taskId = 0,
            labelId = 0,
            name = v.name,
            bonus = awardStr,
            click_callback = function()
              self:ReqNewNoviceTaskGetAward({
                task_id = v.taskid
              }, function(res)
                if res.ret == 0 then
                  GetInst("UserTaskDataManager"):RefreshNewNoviceTasks(res.msg.tasks)
                  RefreshNewNoviceTaskBtnRedTag()
                end
              end)
              standReportEvent("9907", "NAVICETASK_MESSAGEBOX2", "MessageBox", "click", {
                standby1 = v.taskid
              })
            end,
            from = "",
            rewardDesc = GetS(50353),
            btnTitle = GetS(492)
          }
          if not GetInst("UIManager"):GetCtrl("RewardTipsFrame") or not getglobal("RewardTipsFrame"):IsShown() then
            GetInst("UIManager"):Open("RewardTipsFrame")
          end
          GetInst("UIManager"):GetCtrl("RewardTipsFrame"):AddRewardTip1InfoQueue(param)
          standReportEvent("9907", "NAVICETASK_MESSAGEBOX2", "MessageBox", "view", {
            standby1 = v.taskid
          })
        end
      end
    end
  end
end

function UserTaskDataManager:ReqNewNoviceTaskGetAward(param, callback)
  GetInst("UserTaskService"):ReqNewNoviceTaskGetAward(param, callback)
end

function UserTaskDataManager:ReqNewNoviceTaskGetTotalAward(callback)
  GetInst("UserTaskService"):ReqNewNoviceTaskGetTotalAward(nil, callback)
end

function UserTaskDataManager:ReqNewNoviceTaskGetExpireAward(callback)
  GetInst("UserTaskService"):ReqNewNoviceTaskGetExpireAward(nil, callback)
end

function UserTaskDataManager:ReqNewNoviceTaskGetFinalAward(param, callback)
  GetInst("UserTaskService"):ReqNewNoviceTaskGetFinalAward(param, callback)
end

function UserTaskDataManager:ReqAcceptNoviceTask(param, callback)
  GetInst("UserTaskService"):ReqAcceptNoviceTask(param, function(ret)
    print(" ReqAcceptNoviceTask ", ret)
    if ret.ret == 0 then
      self.data.NewNoviceTaskData.notice_flag = ret.msg.notice_flag
      self.data.NewNoviceTaskData.notice_end_time = ret.msg.notice_end_time
      self.data.NewNoviceTaskData.final_award_progress = ret.msg.final_award_progress
      RefreshMiniLobbyNewNoviceTaskBtn()
    else
      ShowGameTips(ret.msg)
    end
    if callback then
      callback(ret)
    end
  end)
end

function UserTaskDataManager:GetNewNoviceTaskByStatus(status)
  if not self.data.NewNoviceTaskData or not self.data.NewNoviceTaskData.tasks then
    return
  end
  for k, v in pairs(self.data.NewNoviceTaskData.tasks) do
    if v.status == status then
      return v
    end
  end
  return
end

function UserTaskDataManager:ReqNewNoviceTaskStatus2UpdateConfig(callback)
  GetInst("UserTaskService"):ReqNewNoviceTaskStatus(nil, function(res)
    self:ResNewNoviceTaskStatus2UpdateConfig(res, callback)
  end)
end

function UserTaskDataManager:ResNewNoviceTaskStatus2UpdateConfig(res, callback)
  if res and res.ret == 0 then
    DebugMissionLog("\230\150\176\230\137\139\228\187\187\229\138\161 ResNewNoviceTaskStatus2UpdateConfig \232\191\148\229\155\158\230\136\144\229\138\159", res)
    self:UpdateUserNewNoviceTaskConfig(res.msg.t_conf)
    self:RefreshNewNoviceTasks(res.msg.tasks)
    RefreshMiniLobbyNewNoviceTaskBtn()
    if callback then
      callback()
    end
  else
    DebugMissionLog("\230\150\176\230\137\139\228\187\187\229\138\161 ResNewNoviceTaskStatus2UpdateConfig \232\191\148\229\155\158\229\164\177\232\180\165 res=", res)
  end
end

function UserTaskDataManager:UpdateUserNewNoviceTaskConfig(config)
  if not config or not next(config) then
    return
  end
  self.data.config_parse[9] = config
end

local NewNoviceTaskAbTestkey = "work_home_new_user_task_01"
local NewNoviceTaskAbTestFlag = {
  ExpEnv11 = 60,
  CmpEnv11 = 61,
  ExpEnv10 = 90,
  CmpEnv10 = 91
}

function UserTaskDataManager:ReqAbTestConfig()
  local cacheAbTestId = getkv(NewNoviceTaskAbTestkey .. AccountManager:getUin()) and tonumber(getkv(NewNoviceTaskAbTestkey .. AccountManager:getUin()))
  local config = {id = cacheAbTestId, key = NewNoviceTaskAbTestkey}
  if cacheAbTestId then
    self:onGetAbTest(config)
    return
  end
  if config then
    setkv(NewNoviceTaskAbTestkey .. AccountManager:getUin(), config.id)
  end
  self:onGetAbTest(config)
end

function UserTaskDataManager:onGetAbTest(config)
  self:ReqNewNoviceTaskStatus()
end

function UserTaskDataManager:checkCreateTime()
  if self.data and self.data.config_parse and self.data.config_parse[9] then
    local startTimeStr = self.data.config_parse[9].startTime or ""
    local nums = string.split(startTimeStr, "-")
    if #nums == 3 then
      local tb = {
        year = tonumber(nums[1]) or 0,
        month = tonumber(nums[2]) or 0,
        day = tonumber(nums[3]) or 0,
        hour = 0
      }
      self.data.NewNoviceTaskData.beginTime = os.time(tb)
    end
  end
  local createTime = AccountManager.get_account_create_time and AccountManager:get_account_create_time() or 0
  local safeTime = os.time({
    year = 2022,
    month = 3,
    day = 1,
    hour = 0
  })
  if 0 < createTime and createTime > math.max(self.data.NewNoviceTaskData.beginTime, safeTime) then
    return true
  end
  return false
end

function UserTaskDataManager:OnPushOpenNoviceContent()
  if self.data.NewNoviceTaskData.init then
    self:TryOpenNoviceContent()
  else
    push_open_novice_waiting_uin = AccountManager:getUin()
  end
end

function UserTaskDataManager:OnNoviceStatusInit()
  if push_open_novice_waiting_uin and push_open_novice_waiting_uin == AccountManager:getUin() then
    push_open_novice_waiting_uin = nil
    self:TryOpenNoviceContent()
  end
  push_open_novice_waiting_uin = nil
end

function UserTaskDataManager:TryOpenNoviceContent()
  if self.data.NewNoviceTaskData.notice_flag == 0 then
    return
  end
  local remainTime = self.data.NewNoviceTaskData.notice_end_time - getServerTime()
  if remainTime <= 0 then
    return
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_universe",
    "miniui/miniworld/newNoviceTask",
    "miniui/miniworld/c_newNoviceTask"
  })
  GetInst("MiniUIManager"):OpenUI("NewNoviceTaskLanding", "miniui/miniworld/newNoviceTask", "NewNoviceTaskLandingAutoGen")
end

ExploreTaskUpLoadTime = 15
local exploreTime = 0
local regStr = ""

function UserTaskDataManager:RegComeBackTask()
  regStr = self.className
  self:unRegComeBackTask()
  self:initComeBackTaskRegData()
  self:invokeRegComeBackTask()
end

function UserTaskDataManager:initComeBackTaskRegData()
  local task = self.NewComeBackMissions and self.NewComeBackMissions.msg and self.NewComeBackMissions.msg.task
  if task then
    for i, taskItem in pairs(task) do
      local comeBackTaskParam = EnumComeBackTaskParam[taskItem.event]
      if comeBackTaskParam then
        local regTable = deep_copy_table(comeBackTaskParam)
        regTable.task_id = taskItem.taskId
        regTable.eventId = taskItem.event
        table.insert(comeBackRegList, regTable)
      end
    end
  end
end

function UserTaskDataManager:invokeRegComeBackTask()
  local taskManager = ClassList.UserTaskTriggerManager:GetInst()
  for i, comeBackTaskParam in ipairs(comeBackRegList) do
    local taskAction = {}
    
    function taskAction.callback(...)
      self:onTriggerComebackTask(...)
    end
    
    taskAction.regStr = regStr
    taskAction.taskId = comeBackTaskParam.task_id or ""
    taskAction.triggerType = 1
    taskManager:RegUserTask(comeBackTaskParam.regType, comeBackTaskParam.task_id, taskAction)
  end
end

function UserTaskDataManager:unRegComeBackTask()
  local taskManager = ClassList.UserTaskTriggerManager:GetInst()
  for i, comeBackTaskParam in ipairs(comeBackRegList) do
    local content = {}
    content.regStr = regStr
    content.taskId = comeBackTaskParam.task_id or ""
    taskManager:UnRegUserTask(comeBackTaskParam.regType, comeBackTaskParam.task_id, content)
  end
  comeBackRegList = {}
end

function UserTaskDataManager:onTriggerComebackTask(taskInfo, taskValue)
  local taskType, taskID = taskInfo.condition_type, taskInfo.condition_id
  for i, comeBackTaskParam in ipairs(comeBackRegList) do
    if comeBackTaskParam.task_id == taskID and comeBackTaskParam.regType == taskType then
      if comeBackTaskParam.regType == UserTaskReportType.UserTaskReportType_EXPLORE then
        local moveTime = tonumber(taskValue.condition_sub_id_value)
        if tonumber(moveTime) == -1 then
          moveTime = ExploreTaskUpLoadTime
        end
        exploreTime = exploreTime + moveTime
        if exploreTime < 60 then
          return
        else
          exploreTime = exploreTime - 60
        end
      end
      local userTaskService = GetInst("UserTaskService")
      local param = {
        event = comeBackTaskParam.eventId,
        taskId = comeBackTaskParam.task_id
      }
      userTaskService:ReqNewComeBackEvent(param, handler(self, self.ResNewComeBackEvent))
    end
  end
end

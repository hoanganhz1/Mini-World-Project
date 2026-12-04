local MiniWorkerManger = Class("MiniWorkerManger")
local instance

function MiniWorkerManger:GetInst()
  if instance == nil then
    instance = ClassList.MiniWorkerManger.instance()
  end
  return instance
end

function MiniWorkerManger:Init()
  self.lastItemNum = 0
  self.t_reportNum = {}
  self.schedulerKey = nil
  SandboxLua.eventDispatcher:CreateEvent(nil, "ITEM_ADD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "ITEM_ADD", function(context)
    local param = context:GetParamData()
    if CurWorld then
      local mapId = tostring(CurWorld:getOWID())
      if GetInst("MiniWorkerManger"):getTaskConfig() then
        local pMapid = GetInst("MiniWorkerManger"):getWorkerMapId()
        local gain_item = GetInst("MiniWorkerManger"):getGainItemId()
        if tostring(gain_item) == tostring(param.itemId) and mapId == tostring(pMapid) then
          local itemNum = param.itemNum
          itemNum = itemNum - GetInst("MiniWorkerManger").lastItemNum
          if 0 < itemNum then
            table.insert(self.t_reportNum, itemNum)
          end
          GetInst("MiniWorkerManger").lastItemNum = param.itemNum
        end
      end
    end
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "LEAVE_WORLD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "LEAVE_WORLD", function(context)
    self:OnLeaveWorld()
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "ENTER_WORLD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "ENTER_WORLD", function(context)
    self:OnEnterWorld()
  end)
end

function MiniWorkerManger:ReqMiniWorkerTask()
  if self.t_reportNum[1] and self.t_reportNum[1] > 0 then
    local function callBack()
      table.remove(self.t_reportNum, 1)
    end
    
    GetInst("MiniWorkerService"):ReqMiniWorkerTaskData(self.t_reportNum[1], callBack)
  end
end

function MiniWorkerManger:OnLeaveWorld()
  if GetInst("MiniWorkerManger").backUI_ID then
    global_jump_ui(GetInst("MiniWorkerManger").backUI_ID)
    GetInst("MiniWorkerManger").backUI_ID = nil
  end
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function MiniWorkerManger:SetBackUI(UI_ID)
  GetInst("MiniWorkerManger").backUI_ID = UI_ID
end

function MiniWorkerManger:OnEnterWorld()
  local itemId = GetInst("MiniWorkerManger"):getGainItemId()
  self.lastItemNum = ClientBackpack and ClientBackpack:getItemCountInNormalPack(itemId) or 0
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    self:ReqMiniWorkerTask()
  end, 1, nil, 0, false)
  GetInst("MiniUIManager"):CloseUI("main_miniWorkerAutoGen", true)
end

function MiniWorkerManger:InitUI()
end

function MiniWorkerManger:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function MiniWorkerManger:convertTimeToStamp(strDate)
  local _, _, y, m, d, _hour, _min, _sec = string.find(strDate, "(%d+)-(%d+)-(%d+)%s*(%d+):(%d+):(%d+)")
  local timestamp = os.time({
    year = y,
    month = m,
    day = d,
    hour = _hour,
    min = _min,
    sec = _sec
  })
  print("timestamp = ", timestamp)
  return timestamp
end

function MiniWorkerManger:GetSpecialItemId()
  return 12944
end

function MiniWorkerManger:getGainItemId()
  local itemId = 0
  if self.task_config then
    for key, value in pairs(self.task_config.mission or {}) do
      itemId = value.gain_item
      break
    end
  end
  return itemId
end

function MiniWorkerManger:getWorkerMapId()
  if self.task_config then
    return self.task_config.mapID
  end
end

function MiniWorkerManger:getTaskConfig()
  if self.task_config then
    return self.task_config
  end
end

function MiniWorkerManger:getShopConfig()
  if self.configItemList then
    return self.configItemList
  end
end

function MiniWorkerManger:setAwardNum(num)
  self.exchange_num = num or 0
end

function MiniWorkerManger:getAwardNum()
  return self.exchange_num
end

function MiniWorkerManger:setTaskDate(tasks)
  if not tasks or next(tasks) == nil then
    return
  end
  local taskConfiglist = self:getTaskConfig()
  if not taskConfiglist.mission or next(taskConfiglist.mission) == nil then
    return
  end
  self.taskList = {}
  for index = 1, #taskConfiglist.mission do
    if taskConfiglist.mission[index].event == tasks[index].event then
      table.insert(self.taskList, taskConfiglist.mission[index])
      self.taskList[index].taskIndex = index
      self.taskList[index].progress = tasks[index].progress
      self.taskList[index].status = tasks[index].status
      self.taskList[index].sortValue = 0
      if tasks[index].status == 0 then
        self.taskList[index].sortValue = 1
      elseif tasks[index].status == 2 then
        self.taskList[index].sortValue = 2
      end
    end
  end
  table.sort(self.taskList, function(a, b)
    if a.sortValue == b.sortValue then
      return a.target < b.target
    else
      return a.sortValue < b.sortValue
    end
  end)
end

function MiniWorkerManger:getTaskDate()
  return self.taskList
end

function MiniWorkerManger:setMiniWorkerStatus(bOpen)
  self.isOpen = bOpen
end

function MiniWorkerManger:getMiniWorkerStatus()
  return self.isOpen
end

function MiniWorkerManger:OpenMiniWorkerMainView()
  self:ReqConfig(function()
    self:judgeStatus()
  end)
end

function MiniWorkerManger:judgeStatus()
  local taskConfig = self:getTaskConfig()
  local now = getServerTime()
  local startTimeT = self:convertTimeToStamp(taskConfig.startTime)
  local endTimeT = self:convertTimeToStamp(taskConfig.endTime)
  if now < startTimeT or now > endTimeT then
    self:setMiniWorkerStatus(false)
    GetInst("MiniWorkerService"):ReqExchangeStatus("mini_worker_store", self:handler(self, self.setExchangeStatus))
  else
    self:setMiniWorkerStatus(true)
    GetInst("MiniWorkerService"):ReqMissionStatus("mini_worker_mission", self:handler(self, self.setMissionStatus))
  end
end

function MiniWorkerManger:setMissionStatus(ret)
  if ret and ret.ret == 0 then
    self:setAwardNum(ret.msg.exchange_num)
    self:setTaskDate(ret.msg.tasks)
  elseif ret and ret.ret == 6000006 then
    ShowGameTipsWithoutFilter(GetS(102916))
  else
    ShowGameTipsWithoutFilter(GetS(102915))
  end
  GetInst("MiniWorkerService"):ReqExchangeStatus("mini_worker_store", self:handler(self, self.setExchangeStatus))
end

function MiniWorkerManger:setExchangeStatus(ret)
  ShowLoadLoopFrame(false)
  if ret and ret.ret == 0 then
    self:setAwardNum(ret.msg.exchange_num)
    self:openMainView()
  elseif ret and ret.ret == 6000006 then
    ShowGameTipsWithoutFilter(GetS(102916))
  else
    ShowGameTipsWithoutFilter(GetS(102915))
  end
end

function MiniWorkerManger:openMainView()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_miniWorker"
  })
  GetInst("MiniUIManager"):OpenUI("main_miniWorker", "miniui/miniworld/activity_miniWorker", "main_miniWorkerAutoGen")
end

function MiniWorkerManger:openRulesView(param)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_miniWorker"
  })
  GetInst("MiniUIManager"):OpenUI("main_miniWorker_rules", "miniui/miniworld/activity_miniWorker", "main_miniWorker_rulesAutoGen", param)
end

function MiniWorkerManger:oprenRewardUI(itemId, itemNum)
  local param = {}
  param.itemId = itemId
  param.itemNum = itemNum
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_miniWorker"
  })
  GetInst("MiniUIManager"):OpenUI("main_miniWorker_reward", "miniui/miniworld/activity_miniWorker", "main_miniWorker_rewardAutoGen", param)
end

function MiniWorkerManger:ReqConfig(callback)
  ShowLoadLoopFrame(true, "MiniWorkerManger:ReqConfig")
  GetInst("MiniWorkerService"):ReqMissionLuaConfig(function(ret)
    GetInst("MiniWorkerManger"):ResConfig(ret, callback)
  end)
end

function MiniWorkerManger:ResConfig(ret, callback)
  if ret and type(ret) == "table" then
    self.config = ret
    local config_parse = {}
    for k, v in pairs(self.config) do
      if type(k) == "number" and type(v) == "table" then
        config_parse[k] = v
      end
    end
    self:InitMissionConfg(config_parse, callback)
  else
    print("\232\191\183\228\189\160\230\137\147\229\183\165\228\186\186\228\187\187\229\138\161\233\133\141\231\189\174\232\191\148\229\155\158\230\149\176\230\141\174\228\184\186\231\169\186")
  end
end

function MiniWorkerManger:InitMissionConfg(config_parse, callback)
  if not config_parse or not config_parse[21] then
    return
  end
  self.config_parse = config_parse[21]
  self.versionMin = self.config_parse.versionMin
  self.startTime = self.config_parse.startTime
  self.endTime = self.config_parse.endTime
  self.storeDate = self.config_parse.store
  self.configItemList = {}
  for key, value in ipairs(self.storeDate.goods) do
    table.insert(self.configItemList, value)
  end
  print("MiniWorkerManger:ResConfig ", self.config_parse)
  if self.config_parse and self.config_parse.taskList then
    self.task_config = self.config_parse.taskList[1]
    if callback then
      callback()
    end
  end
end

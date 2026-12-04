local ZhaiYueActivity = Class("ZhaiYueActivity", ClassList.BaseActivity)
local activityAddress = "/miniw/mission?"
local activityMapId = {17047943406109, 97303484138697}

function ZhaiYueActivity:Init()
  self.super:Init()
  self.taskTypeTable = {
    shareTaskEnter = -11,
    deepLink = -12,
    gamePlay = -2,
    gamePlayEvery = -8,
    gameOnLine = 8,
    addFriend = 10,
    adventurePlay = 3,
    createPlay = 4,
    pvpPlay = 5,
    runPlay = 6,
    activityGamePlay = 2,
    shareCardEnter = -13,
    activityShareTask = -14,
    kill = 7,
    viewAd = 9
  }
  if get_game_env() == 11 then
    Android.LOG_CONFIG[Android.SITUATION.JAVA2LUA].switch = true
  end
end

function ZhaiYueActivity:getActivityTaskList()
  local reqParam = {
    act = self.taskListAddress,
    id = "10017,10034",
    timezone = GameZoneCsv:getTimeZone(gFunc_getCountry())
  }
  if get_game_env() == 11 then
    Android.LOG_CONFIG[Android.SITUATION.JAVA2LUA].switch = true
    g_ASLog("getActivityTaskList")
  end
  httpServer:SendMsg(reqParam, g_http_root .. activityAddress, httpServer.sendType.normalMsg, function(ret)
    if get_game_env() == 11 then
      Android.LOG_CONFIG[Android.SITUATION.JAVA2LUA].switch = true
      g_ASLog("getActivityTaskList ret ", ret)
    end
    self:onGetActivityTaskList(ret)
  end)
end

function ZhaiYueActivity:onGetActivityTaskList(taskListJson)
  local taskListTable = json2table(taskListJson)
  if taskListTable == nil or taskListTable.msg == nil or taskListTable.msg.tasks == nil then
    self.isPlayingDoubleDanActivity = false
    return
  end
  for i, v in ipairs(taskListTable.msg.tasks) do
    if v.mission_id == self.taskTypeTable.kill then
      self.killTaskNumber = i
    end
    if v.mission_id == self.taskTypeTable.viewAd then
      self.adTaskNumber = i
    end
    if v.mission_id == self.taskTypeTable.addFriend then
      self.addFriendTaskNumber = i
    end
    if v.mission_id == self.taskTypeTable.gameOnLine then
      self.gameOnLineTaskNumber = i
    end
    if v.mission_id == self.taskTypeTable.adventurePlay then
      self.adventurePlayTaskNumber = i
    end
    if v.mission_id == self.taskTypeTable.createPlay then
      self.createPlayTaskNumber = i
    end
    if v.mission_id == self.taskTypeTable.pvpPlay then
      self.pvpPlayTaskNumber = i
    end
    if v.mission_id == self.taskTypeTable.runPlay then
      self.runPlayTaskNumber = i
    end
    if v.mission_id == self.taskTypeTable.activityGamePlay then
      self.activityGamePlayTaskNumber = i
    end
  end
  self.enterLobbyTime = os.time()
end

function ZhaiYueActivity:TriggerKill()
  g_ASLog("\232\167\166\229\143\145\228\186\134\230\184\184\230\136\143\229\134\133\229\135\187\230\157\128")
  self:ActivityTriggerTask(self.killTaskNumber)
end

function ZhaiYueActivity:TriggerViewAd()
  g_ASLog("\232\167\166\229\143\145\228\186\134\232\167\130\231\156\139\229\185\191\229\145\138")
  self:ActivityTriggerTask(self.adTaskNumber)
  self.isReqH5Ad = false
end

function ZhaiYueActivity:OnReqActivityAd()
  g_ASLog("h5 is req ad")
  self.isReqH5Ad = true
end

function ZhaiYueActivity:ActivityTriggerTask(task_number, extParam, callBack, tirggerTime)
  if not self.isPlayingDoubleDanActivity then
    print("\229\189\147\229\137\141\228\184\141\229\156\168\230\180\187\229\138\168\230\151\182\233\151\180\229\134\133")
    return
  end
  if not task_number then
    return
  end
  local reqParam = {
    act = self.currentAct,
    id = "10017,10034",
    timezone = GameZoneCsv:getTimeZone(gFunc_getCountry()),
    task_id = task_number
  }
  if extParam and extParam.count then
    reqParam.count = extParam.count
  else
    reqParam.count = 1
  end
  httpServer:setTriggerTime(tirggerTime)
  httpServer:SendMsg(reqParam, g_http_root .. activityAddress, httpServer.sendType.normalMsg, callBack)
end

function ZhaiYueActivity:TriggerGamOnLine()
  if not self.enterLobbyTime then
    return
  end
  local playTime = math.modf((os.time() - self.enterLobbyTime) / 60)
  self.enterLobbyTime = os.time()
  g_ASLog("\232\167\166\229\143\145\228\186\134\230\184\184\230\136\143\230\151\182\233\149\191", playTime)
  local extParam = {count = playTime}
  self:ActivityTriggerTask(self.gameOnLineTaskNumber, extParam, self.GetTriggerInfo)
end

function ZhaiYueActivity:TriggerPlayGame()
  g_ASLog("\232\167\166\229\143\145\228\186\134\232\191\155\229\133\165\230\184\184\230\136\143")
  if not CurWorld then
    return
  end
  local worldDesc = AccountManager:findWorldDesc(CurWorld:getOWID())
  local currentLab = -1
  if not worldDesc then
    if not (CloudRoomEntranceCtrl and CloudRoomEntranceCtrl.mapInfo) or not CloudRoomEntranceCtrl.mapInfo.label then
      return
    end
    currentLab = tonumber(CloudRoomEntranceCtrl.mapInfo.label)
  else
    currentLab = tonumber(worldDesc.gameLabel)
  end
  local taskNumber
  if currentLab == JsBridge_jumpRoomTable[onLineHallPageType.adventure] then
    g_ASLog("\232\191\155\229\133\165\229\134\146\233\153\169\230\168\161\229\188\143\230\184\184\230\136\143")
    taskNumber = self.adventurePlayTaskNumber
  end
  if currentLab == JsBridge_jumpRoomTable[onLineHallPageType.create] then
    g_ASLog("\232\191\155\229\133\165\229\136\155\233\128\160\230\168\161\229\188\143\230\184\184\230\136\143")
    taskNumber = self.createPlayTaskNumber
  end
  if currentLab == JsBridge_jumpRoomTable[onLineHallPageType.pvp] then
    g_ASLog("\232\191\155\229\133\165\229\175\185\230\136\152\230\168\161\229\188\143\230\184\184\230\136\143")
    taskNumber = self.pvpPlayTaskNumber
  end
  if currentLab == 7 then
    g_ASLog("\232\191\155\229\133\165\232\183\145\233\133\183\230\168\161\229\188\143\230\184\184\230\136\143")
    taskNumber = self.runPlayTaskNumber
  end
  self:ActivityTriggerTask(taskNumber, nil, self.GetTriggerInfo)
end

function ZhaiYueActivity:OnEnterMap()
  self:ActivityTriggerTask(self.activityGamePlayTaskNumber, nil, self.GetTriggerInfo)
end

function ZhaiYueActivity:GetInst()
  if not _G.ZhaiYueActivity then
    _G.ZhaiYueActivity = ClassList.ZhaiYueActivity.instance()
    self:Init()
    self:setAct("set_overseas_task_finish", "get_overseas_task_config")
  end
  return _G.ZhaiYueActivity
end

ZhaiYueActivity:GetInst()

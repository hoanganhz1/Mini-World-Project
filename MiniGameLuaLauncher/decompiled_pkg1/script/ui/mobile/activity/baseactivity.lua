local BaseActivity = Class("BaseActivity")
print("hase require base activity")
local activityAddress = "/miniw/mission?"

function BaseActivity:Init()
  self.taskTypeTable = {
    shareTaskEnter = 11,
    deepLink = 12,
    gamePlay = 2,
    gamePlayEvery = 9,
    addFriend = 10,
    shareCardEnter = 13,
    activityShareTask = 14
  }
  self.isPlayingDoubleDanActivity = true
end

function BaseActivity:CanOperateUI()
  if self.EnterStartTime and os.time() - self.EnterStartTime < 4 then
    return false
  end
  return true
end

function BaseActivity:onEnterLobby()
  print("DoubleDanActivity onEnterLobby")
  self:getActivityTaskList()
end

function BaseActivity:onGetActivityTaskList(taskListJson)
  local taskListTable = json2table(taskListJson)
  print("\232\142\183\229\143\150\228\187\187\229\138\161\229\136\151\232\161\168\228\191\161\230\129\175\228\184\186 ", taskListJson)
  if taskListTable == nil or taskListTable.msg == nil then
    self.isPlayingDoubleDanActivity = false
    return
  end
  for i, v in ipairs(taskListTable.msg) do
    if v.task_type == self.taskTypeTable.shareTaskEnter then
      self.shareTaskEnterNumber = i
    end
    if v.task_type == self.taskTypeTable.deepLink then
      self.deepLinkTaskNumber = i
    end
    if v.task_type == self.taskTypeTable.gamePlay then
      self.gamePlayTaskNumber = i
    end
    if v.task_type == self.taskTypeTable.gamePlayEvery then
      self.gamePlayEveryTaskNumber = i
    end
    if v.task_type == self.taskTypeTable.addFriend then
      self.addFriendTaskNumber = i
    end
    if v.task_type == self.taskTypeTable.shareCardEnter then
      self.shareCardEnterTaskNumber = i
    end
    if v.task_type == self.taskTypeTable.activityShareTask then
      self.activityShareTaskNumber = i
    end
  end
end

function BaseActivity:getActivityTaskList()
  local reqParam = {
    terminal = GetClientInfo():isApple() and "IOS" or "Android",
    play_status = "quit",
    effective_area = get_game_country() or "nil",
    act = self.taskListAddress
  }
  httpServer:SendMsg(reqParam, g_http_root .. activityAddress, httpServer.sendType.normalMsg, function(ret)
    self:onGetActivityTaskList(ret)
  end)
end

function BaseActivity:setAct(act, taskListAddress)
  self.currentAct = act
  self.taskListAddress = taskListAddress
end

function BaseActivity:ActivityTriggerTask(task_number, extParam, callBack, tirggerTime)
  if not self.isPlayingDoubleDanActivity then
    print("\229\189\147\229\137\141\228\184\141\229\156\168\230\180\187\229\138\168\230\151\182\233\151\180\229\134\133")
    return
  end
  if not task_number then
    return
  end
  local reqParam = {
    terminal = GetClientInfo():isApple() and "IOS" or "Android",
    play_status = "quit",
    effective_area = get_game_country() or "nil",
    task_number = task_number,
    act = self.currentAct
  }
  httpServer:setTriggerTime(tirggerTime)
  if extParam then
    table.merge(reqParam, extParam)
  end
  httpServer:SendMsg(reqParam, g_http_root .. activityAddress, httpServer.sendType.normalMsg, callBack)
end

function BaseActivity:TriggerOnLine(tirggerTime)
  if not self.EnterStartTime or self.EnterStartTime == 0 then
    return
  end
  if not self.CurrentMapId or self.CurrentMapId == 0 then
    return
  end
  local mapId = self.CurrentMapId
  local playTime = os.time() - self.EnterStartTime
  print("\232\167\166\229\143\145\228\186\134\230\140\129\231\187\173\229\156\168OnLine\231\154\132\228\187\187\229\138\161", playTime)
  local extParam = {play_time = playTime, map_id = mapId}
  self:ActivityTriggerTask(self.gamePlayTaskNumber, extParam, self.GetTriggerInfo, tirggerTime)
end

function BaseActivity:TriggerEveryOnLine(tirggerTime)
  if not self.EnterStartTime or self.EnterStartTime == 0 then
    return
  end
  if not self.CurrentMapId or self.CurrentMapId == 0 then
    return
  end
  local mapId = self.CurrentMapId
  local playTime = os.time() - self.EnterStartTime
  print("\232\167\166\229\143\145\228\186\134EveryOnLine\231\154\132\228\187\187\229\138\161", playTime)
  local extParam = {play_time = playTime, map_id = mapId}
  self:ActivityTriggerTask(self.gamePlayEveryTaskNumber, extParam, self.GetTriggerInfo, tirggerTime)
end

function BaseActivity:TriggerAddFriend()
  print("\232\167\166\229\143\145\228\186\134\230\183\187\229\138\160\229\165\189\229\143\139\231\154\132\228\187\187\229\138\161")
  self:ActivityTriggerTask(self.addFriendTaskNumber)
end

function BaseActivity.GetTriggerInfo(ret)
  print("GetTriggerInfo is ", ret)
end

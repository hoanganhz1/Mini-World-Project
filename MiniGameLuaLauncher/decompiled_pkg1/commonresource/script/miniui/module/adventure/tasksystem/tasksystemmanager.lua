local TaskSystemManager = Class("TaskSystemManager")
_G.TaskSystemManager = nil

function IsShowTaskSystem()
  return GetInst("TaskSystemManager"):IsShowTask()
end

function TestDeveloper()
  return false
end

function TaskSystemManager:GetInst()
  if not _G.TaskSystemManager then
    _G.TaskSystemManager = ClassList.TaskSystemManager.instance()
  end
  return _G.TaskSystemManager
end

function TaskSystemManager:Init()
  self.objectiveAll = {}
  self.taskAll = {}
  self.showObjective = {}
  self.tabMax = 5
  self.m_TaskFinishTable = {}
  self.m_ObjectiveFinishTable = {}
  self:InitAllSurviveObjective()
  self:InitAllSurviveTask()
  self:GetShowObjective()
end

function TaskSystemManager:OpenTaskSelectView(param)
  UIPackage:addPackage("miniui/miniworld/newTaskSystem")
  GetInst("MiniUIManager"):OpenUI("task_select_ui", "miniui/miniworld/newTaskSystem", "TaskSelectCtrl", param)
end

function TaskSystemManager:ShowTaskSelectView()
  GetInst("MiniUIManager"):ShowUI("TaskSelectCtrl")
end

function TaskSystemManager:HideTaskSelectView()
  GetInst("MiniUIManager"):HideUI("TaskSelectCtrl")
end

function TaskSystemManager:GetShowObjectiveTask(groupid)
  return self.showObjective[groupid] or {}
end

function TaskSystemManager:InitAllSurviveObjective()
  local allNum = SurviveObjectiveDefCsv:getSurviveObjectiveDefCsvNum()
  for i = 1, allNum do
    local def = SurviveObjectiveDefCsv:getSurviveObjectiveDefByIndex(i - 1)
    if def and def.Group > 0 then
      if not self.objectiveAll[def.Group] then
        self.objectiveAll[def.Group] = {}
      end
      table.insert(self.objectiveAll[def.Group], def)
    end
  end
end

function TaskSystemManager:GetAllSurviveTask()
  return self.taskAll or {}
end

function TaskSystemManager:InitAllSurviveTask()
  local allNum = SurviveTaskDefCsv:getSurviveTaskDefCsvNum()
  for i = 1, allNum do
    local def = SurviveTaskDefCsv:getSurviveTaskDefByIndex(i - 1)
    table.insert(self.taskAll, def)
  end
end

function TaskSystemManager:GetShowObjective()
  self.showObjective = {}
  for index = 1, self.tabMax do
    local tempTask = self.objectiveAll[index] or {}
    for k, v in pairs(tempTask) do
      if TaskSubSystem:IsShowObjective(v.ID) then
        if not self.showObjective[index] then
          self.showObjective[index] = {}
        end
        table.insert(self.showObjective[index], v)
      end
    end
  end
end

function TaskSystemManager:GetTab()
  local tabTag = {}
  for k, v in pairs(self.showObjective) do
    table.insert(tabTag, k)
  end
  return tabTag
end

function TaskSystemManager:IsShowTask()
  if TestDeveloper() then
    return true
  end
  if not CurWorld then
    return false
  end
  if CurWorld:isGodMode() then
    return false
  end
  if CurWorld:getOWID() == NewbieWorldId or CurWorld:getOWID() == NewbieWorldId2 then
    return false
  end
  if CurWorld:isCreativeMode() then
    return false
  end
  if CurWorld:isExtremityMode() then
    return false
  end
  if CurWorld:isCreateRunMode() then
    return false
  end
  if CurWorld:isGameMakerMode() then
    return false
  end
  if CurWorld:isGameMakerRunMode() then
    return false
  end
  if CurWorld:isFreeMode() then
    return false
  end
  local wdesc = AccountManager:getCurWorldDesc()
  if wdesc and wdesc.worldtype == 9 then
    return false
  end
  if WorldMgr and WorldMgr:getSpecialType() == HOME_GARDEN_WORLD then
    return false
  end
  return true
end

function TaskSystemManager:GetCurTaskFront(taskId)
  local taskInfo = {}
  local num = SurviveTaskDefCsv:getFrontSize()
  local taskDef = SurviveTaskDefCsv:get(taskId)
  if taskDef then
    for index = 1, num do
      local id = taskDef.FrontIDs[index - 1] or 0
      if id ~= 0 then
        table.insert(taskInfo, id)
      end
    end
  end
  return taskInfo
end

function TaskSystemManager:GetObjectiveFront(objectiveId)
  local taskInfo = {}
  local num = SurviveObjectiveDefCsv:getFrontSize()
  local taskDef = SurviveObjectiveDefCsv:get(objectiveId)
  if taskDef then
    for index = 1, num do
      local id = taskDef.FrontIDs[index - 1] or 0
      if id ~= 0 then
        table.insert(taskInfo, id)
      end
    end
  end
  return taskInfo
end

function TaskSystemManager:IsAllComplishFront(taskInfo)
  local num = 0
  for k, v in pairs(taskInfo) do
    if TaskSubSystem:GetTaskState(CurMainPlayer:getObjId(), v) == TASK_COMPLETE then
      num = num + 1
    end
  end
  return num >= #taskInfo and true or false
end

function TaskSystemManager:UpdateTrack()
  if not self:IsShowTask() then
    GetInst("MiniUIManager"):HideUI("TaskTrackCtrl")
    return
  end
  local taskTrack = GetInst("MiniUIManager"):GetUI("TaskTrackCtrl")
  if not taskTrack then
    UIPackage:addPackage("miniui/miniworld/newTaskSystem")
    GetInst("MiniUIManager"):OpenUI("task_track", "miniui/miniworld/newTaskSystem", "TaskTrackCtrl")
  end
  local taskID = TaskSubSystem:GetCurTrackTaskID(CurMainPlayer:getObjId()) or 0
  if taskID == 0 then
    GetInst("MiniUIManager"):HideUI("TaskTrackCtrl")
  elseif GetInst("MiniUIManager"):IsShown("TaskTrackCtrl") then
    taskTrack = GetInst("MiniUIManager"):GetUI("TaskTrackCtrl")
    if taskTrack then
      taskTrack:updateTrackState()
    end
  else
    GetInst("MiniUIManager"):ShowUI("TaskTrackCtrl")
  end
end

function UpdateTrackCMD()
  GetInst("TaskSystemManager"):UpdateTrack()
end

function TaskSystemManager:OpenObjectiveFinishView(param)
  if param then
    table.insert(self.m_ObjectiveFinishTable, param)
  end
  if not GetInst("MiniUIManager"):IsShown("TaskFinishCtrl") and #self.m_ObjectiveFinishTable > 0 then
    local _param = table.remove(self.m_ObjectiveFinishTable, 1)
    UIPackage:addPackage("miniui/miniworld/newTaskSystem")
    GetInst("MiniUIManager"):OpenUI("objective_finish", "miniui/miniworld/newTaskSystem", "TaskObjectiveFinishCtrl", _param)
  end
end

function TaskSystemManager:UpdateListObjectiveItemInfo(item, itemData)
  local icon = item:getChild("loader_icon")
  local name = item:getChild("title_task_name")
  name:setText(itemData.Name)
  local lang = get_game_lang and get_game_lang() or 0
  if lang == gb_enumLang.LANGUAGE_EN then
    name:setFontSize(14)
    name:setSingleLine(true)
  end
  local objectiveID = itemData.ID
  item:setCustomData(objectiveID)
  local strIDs = TaskSubSystem:GeTaskIDsByObjectiveID(objectiveID)
  local t_Task = StringSplit(strIDs, ",")
  local taskNum = 0
  local titleNumber = item:getChild("title_number")
  local progress_blue = item:getChild("img_progress_blue")
  local rogress_green = item:getChild("img_progress_green")
  local progress_orange = item:getChild("img_progress_orange")
  progress_blue:setVisible(false)
  rogress_green:setVisible(false)
  progress_orange:setVisible(false)
  local playerObjId = CurMainPlayer:getObjId()
  local proNum = TaskSubSystem:GetObjectiveCurProgress(objectiveID) / TaskSubSystem:GetObjectiveTotalProgress(objectiveID)
  local progress = string.format("%.2f", proNum)
  if TaskSubSystem:GetObjectiveTaskRewardState(playerObjId, objectiveID) ~= TASK_UNRECEIVE then
    progress = 1
  end
  progress_blue:setValue(progress * 100)
  rogress_green:setValue(progress * 100)
  progress_orange:setValue(progress * 100)
  titleNumber:setText(string.format("%d", progress * 100) .. "%")
  if type(t_Task) ~= "table" then
  else
    for k, v in pairs(t_Task) do
      local state = TaskSubSystem:GetTaskState(playerObjId, tonumber(v))
      if state == TASK_COMPLETE then
        taskNum = taskNum + 1
      end
    end
    if TaskSubSystem:IsUnlockObjective(playerObjId, objectiveID) then
      local trackTaskID = TaskSubSystem:GetCurTrackTaskID(playerObjId)
      if taskNum < #t_Task and objectiveID ~= TaskSubSystem:GetObjectiveIDByTaskID(trackTaskID) then
        item:getController("c2"):setSelectedIndex(4)
        progress_blue:setVisible(true)
      elseif taskNum < #t_Task and objectiveID == TaskSubSystem:GetObjectiveIDByTaskID(trackTaskID) then
        item:getController("c2"):setSelectedIndex(2)
        rogress_green:setVisible(true)
      elseif taskNum == #t_Task and TaskSubSystem:GetObjectiveTaskRewardState(playerObjId, objectiveID) == TASK_RECEIVED then
        item:getController("c2"):setSelectedIndex(0)
        progress_orange:setVisible(true)
      elseif taskNum == #t_Task and TaskSubSystem:GetObjectiveTaskRewardState(playerObjId, objectiveID) == TASK_CAN_RECEIVE then
        item:getController("c2"):setSelectedIndex(0)
        progress_orange:setVisible(true)
      end
    else
      item:getController("c2"):setSelectedIndex(3)
    end
  end
  icon:setURL("ui/objectiveIcon/" .. itemData.Icon .. ".png")
end

function TaskSystemManager:CloseObjectiveFinishView()
  GetInst("MiniUIManager"):CloseUI("TaskObjectiveFinishCtrl")
  if CurWorld then
    self:OpenTaskFinishView()
    self:OpenObjectiveFinishView()
  else
    self.m_TaskFinishTable = {}
    self.m_ObjectiveFinishTable = {}
  end
end

function TaskSystemManager:OpenTaskFinishView(param)
  print("TaskSystemManager:OpenTaskFinishView", param)
  if param then
    for key, value in pairs(self.m_TaskFinishTable) do
      if value.def.ID == param.def.ID then
        return
      end
    end
    table.insert(self.m_TaskFinishTable, param)
  end
  if not GetInst("MiniUIManager"):IsShown("TaskFinishCtrl") and #self.m_TaskFinishTable > 0 then
    local _param = table.remove(self.m_TaskFinishTable, 1)
    if #self.m_TaskFinishTable > 1 then
      _param.time = 30
    end
    print("TaskSystemManager:OpenTaskFinishView", _param)
    UIPackage:addPackage("miniui/miniworld/newTaskSystem")
    GetInst("MiniUIManager"):OpenUI("task_finish", "miniui/miniworld/newTaskSystem", "TaskFinishCtrl", _param)
  end
end

function TaskSystemManager:CloseTaskFinishView()
  GetInst("MiniUIManager"):CloseUI("TaskFinishCtrl")
  if CurWorld then
    self:OpenTaskFinishView()
    self:OpenObjectiveFinishView()
  else
    self.m_TaskFinishTable = {}
    self.m_ObjectiveFinishTable = {}
  end
end

function ResetTaskTrackSys()
  local taskTrack = GetInst("MiniUIManager"):GetUI("TaskTrackCtrl")
  if taskTrack then
    taskTrack:updateRootNodePos()
  end
  local isAdventureMode = WorldMgr and WorldMgr:isAdventureMode() or false
  if isAdventureMode then
    LuaInterface:get_lua_const().isOpenNewHpdecCalculate = true
  end
end

function UpdateClientTaskById(objid, taskid)
end

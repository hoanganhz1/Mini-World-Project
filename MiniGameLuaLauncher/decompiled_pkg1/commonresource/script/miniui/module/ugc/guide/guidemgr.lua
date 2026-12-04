local GuideMgr = ClassEx("GuideMgr")
local instance

function GuideMgr:GetInst()
  if instance == nil then
    instance = ClassList.GuideMgr.instance()
  end
  return instance
end

function GuideMgr:Init()
  self.saveFileName = "UGCGuide"
  self.saveKey = "guideInfo"
  self.tasks = {}
  self:LoadGuideInfo()
  if self:GetStep() ~= GuideCfg.Step.Finish then
    self:StartUpdate()
  end
  self.isSaveTask = false
  self.isNew = false
  self.isStartGuide = false
end

function GuideMgr:StartUpdate()
end

function GuideMgr:StartGame()
  if not self:GetIsNeedGuide() then
    return
  end
  if GuideCfg.TestGameTask then
    self.isNew = true
  end
  self:InitEventListener()
  if self:IsStartGuideInGame() and self:GetStep() ~= GuideCfg.Step.Finish then
    self:ClearTask()
    self.isSaveTask = true
    if self.isNew then
      self.guidInfo.tasks = {}
      self.guidInfo.mapId = G_GetFromMapid()
      self:SaveGuideInfo()
      self.isNew = false
      self:StartTask(GuideCfg.beginMapGuideName)
    elseif self.guidInfo.mapId == G_GetFromMapid() then
      local task = self.guidInfo.tasks[GuideCfg.beginMapGuideName]
      self.guidInfo.tasks = {}
      if task then
        self:StartTask(GuideCfg.beginMapGuideName, task.index, task.taskName)
      else
        self:StartTask(GuideCfg.beginMapGuideName)
      end
    end
  end
end

function GuideMgr:GameExit()
  self:ClearTask()
  self.isSaveTask = false
end

function GuideMgr:LoadGuideInfo()
  self.guidInfo = getkv(self.saveKey, self.saveFileName) or {}
  self.guidInfo.step = self.guidInfo.step or GuideCfg.Step.Begin
  self.guidInfo.tasks = self.guidInfo.tasks or {}
end

function GuideMgr:SaveGuideInfo(taskLineName, value)
  if self.isSaveTask then
    if taskLineName then
      self.guidInfo.tasks[taskLineName] = value
    end
    setkv(self.saveKey, self.guidInfo, self.saveFileName)
  end
end

function GuideMgr:IsStartGuideInGame()
  if CurWorld and CurWorld.isGameMakerMode and CurWorld.isGameMakerRunMode and (CurWorld:isGameMakerMode() or CurWorld:isGameMakerRunMode()) then
    return true
  end
  return false
end

function GuideMgr:Handle(method)
  return function(...)
    return method(self, ...)
  end
end

function GuideMgr:FrameUpdate(context)
  local paramData = context:GetParamData()
  MiniLog("GuideMgr:FrameUpdate AAAA")
  for _, data in pairs(self.tasks) do
    data.task:OnUpdate(paramData.deltaTime)
  end
end

function GuideMgr:InitEventListener()
  for _, value in pairs(GuideCfg.GameEvent) do
    scriptsupport.reg_event_listen(value)
  end
end

function GuideMgr:Destroy()
  if self.onFrameUpdateCallback then
  end
  self:ClearTask()
end

function GuideMgr:ClearTask()
  self.tasks = {}
end

function GuideMgr:SetNewMapNeedGuide()
  self.isNew = true
end

function GuideMgr:StartTask(taskLineName, index, checkName)
  if type(taskLineName) ~= "string" or taskLineName == "" then
    return
  end
  self.isStartGuide = true
  index = index or 1
  local taskListCfg = GuideCfg.taskCfgs[taskLineName]
  if taskListCfg then
    local taskCfgName = taskListCfg[index]
    if taskCfgName then
      if checkName and checkName ~= taskCfgName then
        return
      end
      local task = self:CreateTask(taskCfgName, taskLineName)
      if task then
        self.tasks[taskLineName] = {index = index, task = task}
        self:SaveGuideInfo(taskLineName, {index = index, taskName = taskCfgName})
      end
    end
  end
end

function GuideMgr:CreateTask(taskName, taskLineName)
  local taskCfg = GuideCfg.taskContent[taskName]
  if taskCfg then
    local task = ClassList.GuideTask.new(taskLineName)
    local interface = {
      NextTask = function()
        self:NextTask(taskLineName)
      end
    }
    task:SetInterfaces(interface)
    task:SetName(taskName)
    task:Start(taskCfg)
    return task
  end
end

function GuideMgr:NextTask(taskLineName)
  local taskInfo = self.tasks[taskLineName]
  if taskInfo then
    taskInfo.task:Destroy()
    local taskListCfg = GuideCfg.taskCfgs[taskLineName]
    local nextTaskName = taskListCfg[taskInfo.index + 1]
    local value
    if nextTaskName then
      local nextTask = self:CreateTask(nextTaskName, taskLineName)
      if nextTask then
        taskInfo.index = taskInfo.index + 1
        taskInfo.task = nextTask
        value = {
          index = taskInfo.index,
          taskName = nextTaskName
        }
      else
        self.tasks[taskLineName] = nil
      end
    else
      self.tasks[taskLineName] = nil
    end
    self:SaveGuideInfo(taskLineName, value)
  end
end

function GuideMgr:StopTask(taskLineName)
  if self.tasks[taskLineName] then
    self.tasks[taskLineName].task:Destroy()
  end
  self.tasks[taskLineName] = nil
  self:SaveGuideInfo(taskLineName, nil)
end

function GuideMgr:PushEvent(event, ...)
  if not self.isStartGuide or not self:GetIsNeedGuide() then
    return
  end
  for _, data in pairs(self.tasks) do
    data.task:PushEvent(event, ...)
  end
end

function GuideMgr:SaveStep(step)
  if step == nil then
    return
  end
  local flag = self.isSaveTask
  self.guidInfo.step = step
  self.isSaveTask = true
  self.isSaveTask = flag
end

function GuideMgr:GetStep()
  return self.guidInfo.step
end

function GuideMgr:GetIsNeedGuide()
  return false
end

local Task = UGCClass("Task")

function Task:Init(errorFn, fn, time, delayTime, num, tag)
  self.num = num or -1
  self.fn = fn
  self.time = time or 0
  self.delayTime = delayTime or 0
  self.tag = tag
  self.errorFn = errorFn
  self.isPause = false
  self.runTime = 0
  self.isValid = true
end

function Task:Cancel()
  self.isValid = false
  self.errorFn = nil
end

function Task:Pause()
  self.pause = true
end

function Task:Resume()
  self.pause = false
end

function Task:OnUpdate(dt)
  if self.isPause then
    return
  end
  if self.isValid then
    if self.delayTime > 0 then
      self.delayTime = self.delayTime - dt
      if self.delayTime > 0 then
        return
      else
        self.runTime = -self.delayTime
      end
    end
    self.runTime = self.runTime + dt
    if self.runTime > self.time then
      if 0 < self.num then
        self.num = self.num - 1
      end
      if self.fn then
        local ok, result = pcall(self.fn)
        if not ok then
          if self.errorFn then
            self.errorFn(self.tag, result)
          end
          self:Cancel()
          return
        end
      end
      if self.num == 0 then
        self:Cancel()
      else
        self.runTime = self.runTime - self.time
      end
    end
  end
end

local Scheduler = UGCClass("Scheduler")

function Scheduler:Init()
  self.tasks = {}
  self.errorFn = nil
  self.isRun = true
end

function Scheduler:OnUpdate(dt)
  if self.isRun then
    local tasks = self.tasks
    for i = #tasks, 1, -1 do
      if tasks[i].isValid then
        tasks[i]:OnUpdate(dt)
      else
        table.remove(tasks, i)
      end
    end
  end
end

function Scheduler:DoTaskInTime(fn, time, tag)
  if fn == nil or time == nil then
    return
  end
  local task = Task(self.errorFn, fn, time, 0, 1, tag)
  table.insert(self.tasks, task)
  return task
end

function Scheduler:DoPeriodicTask(fn, time, delayTime, num, tag)
  if fn == nil or time == nil or num ~= nil and num <= 0 then
    return
  end
  local task = Task(self.errorFn, fn, time, delayTime, num, tag)
  table.insert(self.tasks, task)
  return task
end

function Scheduler:RemoveTask(task)
  if task then
    local tasks = self.tasks
    for i = 1, #tasks do
      if tasks[i] == task then
        tasks[i].isValid = false
        break
      end
    end
  end
end

function Scheduler:SetErrorFn(fn)
  self.errorFn = fn
end

function Scheduler:GetErrorFn()
  return self.errorFn
end

function Scheduler:ClearAll()
  self.tasks = {}
end

function Scheduler:ClearByTag(tag)
  if tag then
    local tasks = self.tasks
    for i = 1, #tasks do
      if tasks[i].tag == tag then
        tasks[i].isValid = false
      end
    end
  end
end

function Scheduler:GetTaskByTag(tag)
  local list = {}
  if tag then
    local tasks = self.tasks
    for i = 1, #tasks do
      if tasks[i].tag == tag and tasks[i].isValid then
        table.insert(list, tasks[i])
      end
    end
  end
  return list
end

function Scheduler:SetIsPause(isPause)
  self.isRun = not isPause
end

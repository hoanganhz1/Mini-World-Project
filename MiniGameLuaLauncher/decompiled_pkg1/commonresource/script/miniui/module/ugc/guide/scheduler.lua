local Task = ClassEx("SchedulerTask")

function Task:Init(params)
  self.num = params[5] or -1
  self.fn = params[2]
  self.time = params[3] or 0
  self.delayTime = params[4] or 0
  self.scheduler = params[1]
  self.tag = self.scheduler:GetTag()
  self.pause = true
  self.runTime = 0
end

function Task:Cancel()
  self.scheduler:RemoveTask(self)
  self.scheduler = nil
end

function Task:Start()
  self.pause = false
end

function Task:Pause()
  self.pause = true
end

function Task:Resume()
  self.pause = false
end

function Task:OnUpdate(dt)
  if not self.pause then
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
      if self.num == 0 then
        self.pause = true
        self:Cancel()
      else
        self.runTime = self.runTime - self.time
      end
      if self.fn then
        local ok, result = pcall(self.fn)
        if not ok then
          print("Scheduler error --", self.tag, result)
        end
      end
    end
  end
end

local Scheduler = ClassEx("Scheduler")

function Scheduler:Init()
  self.tasks = {}
  self.tag = ""
end

function Scheduler:OnUpdate(dt)
  for task, _ in pairs(self.tasks) do
    task:OnUpdate(dt)
  end
end

function Scheduler:DoTaskInTime(fn, time)
  if fn == nil or time == nil then
    return
  end
  local task = ClassList.SchedulerTask.new({
    self,
    fn,
    time,
    0,
    1
  })
  self.tasks[task] = true
  task:Start()
  return task
end

function Scheduler:DoPeriodicTask(fn, time, delayTime, num)
  if fn == nil or time == nil or num ~= nil and num <= 0 then
    return
  end
  local task = ClassList.SchedulerTask.new({
    self,
    fn,
    time,
    delayTime,
    num
  })
  self.tasks[task] = true
  task:Start()
  return task
end

function Scheduler:RemoveTask(task)
  if task then
    self.tasks[task] = nil
  end
end

function Scheduler:SetTag(tag)
  self.tag = tag
end

function Scheduler:GetTag()
  return self.tag
end

function Scheduler:ClearAll()
  self.tasks = {}
end

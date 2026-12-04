_G.g_DelayedTaskMgr = {
  taskTable = {},
  running = false,
  highTaskPriority = 1,
  mediumTaskPriority = 2,
  lowTaskPriority = 3,
  delayTotalTime = 0,
  lastruntasktick = 0
}

function g_DelayedTaskMgr:PushTask(callback, desc_str, priority)
  if not callback then
    return
  end
  priority = priority or self.mediumTaskPriority
  if not self.taskTable[priority] then
    self.taskTable[priority] = {}
  end
  table.insert(self.taskTable[priority], {
    func = callback,
    desc = desc_str or ""
  })
  self:StartTask()
end

function g_DelayedTaskMgr:StartTask()
  if self.running then
    return
  end
  self.running = true
  threadpool:work(function()
    local hasNoTask
    while true do
      threadpool:wait(0)
      local ct = CommonUtil:getSystemTick()
      local dt = ct - self.lastruntasktick
      self.lastruntasktick = ct
      if 60 < dt and self.delayTotalTime < 2000 then
        self.delayTotalTime = self.delayTotalTime + dt
      else
        self.delayTotalTime = 0
        SystemTickTestLog("g_DelayedTaskMgr.StartTask begin")
        hasNoTask = true
        for i = 1, self.lowTaskPriority do
          if self.taskTable[i] and 0 < #self.taskTable[i] then
            local task = self.taskTable[i][1]
            table.remove(self.taskTable[i], 1)
            SystemTickTestLog("g_DelayedTaskMgr.StartTask : " .. task.desc)
            pcall(task.func)
            hasNoTask = false
            break
          end
        end
        if hasNoTask then
          SystemTickTestLog("g_DelayedTaskMgr.StartTask has no task")
          break
        end
        SystemTickTestLog("g_DelayedTaskMgr.StartTask end")
      end
    end
    self.running = false
  end)
end

function g_DelayedTaskMgr:ClearTask()
  self.taskTable = {}
  self.delayTotalTime = 0
end

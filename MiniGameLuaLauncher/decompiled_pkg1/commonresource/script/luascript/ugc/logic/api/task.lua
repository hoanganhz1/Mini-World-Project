if not class then
  return
end
return class.define("ApiTask", {
  TASK_TYPE = {LUA = 1, PY = 2},
  TaskID = 0,
  TaskCount = 0,
  Pool = {},
  PoolCategory = {},
  newTaskID = function(self)
    self.TaskID = self.TaskID + 1
    return self.TaskID
  end,
  makeCallback = function(self, func)
    return function(...)
      local ok, ret = pcall(func, ...)
      if ok then
        return ret
      end
    end
  end,
  makePyCallback = function(self, taskname)
    return function(...)
      local ok, jsonstr = pcall(JSON.encode, JSON, {
        ...
      })
      if ok then
        scriptsupport.send_task2python(taskname, jsonstr)
      end
    end
  end,
  createTaskName = function(self)
    self.TaskCount = self.TaskCount + 1
    return ErrorCode.OK, "AutoTask_" .. tostring(self.TaskCount)
  end,
  reg = function(self, taskname, callback, tasktype, count)
    tasktype = tasktype or self.TASK_TYPE.LUA
    count = count or -1
    if not taskname then
      return ErrorCode.FAILED
    end
    if tasktype == self.TASK_TYPE.LUA and not callback then
      return ErrorCode.FAILED
    end
    local newfunc
    if tasktype == self.TASK_TYPE.LUA then
      newfunc = self:makeCallback(callback)
    elseif tasktype == self.TASK_TYPE.PY then
      newfunc = self:makePyCallback(taskname)
    else
      return ErrorCode.FAILED
    end
    local newtaskid = self:newTaskID()
    local taskinfo = {
      taskid = newtaskid,
      taskname = taskname,
      tasktype = tasktype,
      func = newfunc,
      count = count
    }
    self.Pool[newtaskid] = taskinfo
    self.PoolCategory[taskname] = self.PoolCategory[taskname] or {}
    table.insert(self.PoolCategory[taskname], newtaskid)
    return ErrorCode.OK
  end,
  unreg = function(self, taskid)
    if not taskid then
      return ErrorCode.FAILED
    end
    local taskinfo = self.Pool[taskid]
    if not taskinfo then
      return ErrorCode.FAILED
    end
    local category = self.PoolCategory[taskinfo.taskname]
    for k, v in ipairs(category) do
      if v == taskid then
        table.remove(category, k)
        break
      end
    end
    self.Pool[taskid] = nil
    return ErrorCode.OK
  end,
  regOnce = function(self, taskname, callback)
    return self:reg(taskname, callback, nil, 1)
  end,
  regPython = function(self, taskname)
    return self:reg(taskname, nil, self.TASK_TYPE.PY, -1)
  end,
  regPythonOnce = function(self, taskname)
    return self:reg(taskname, nil, self.TASK_TYPE.PY, 1)
  end,
  send = function(self, taskname)
  end,
  receive = function(self, taskname, ...)
    if not taskname then
      return ErrorCode.FAILED
    end
    local category = self.PoolCategory[taskname]
    if not category then
      return ErrorCode.FAILED
    end
    local value
    local delList = {}
    for k, v in ipairs(category) do
      local taskinfo = self.Pool[v]
      if taskinfo then
        local func = taskinfo and taskinfo.func
        if func then
          value = func(...)
        end
        local count = taskinfo.count
        if 0 < count then
          count = count - 1
        end
        if count == 0 then
          table.insert(delList, v)
        end
      end
    end
    for _, v in ipairs(delList) do
      self:unreg(v)
    end
    return ErrorCode.OK, value
  end,
  receiveAndClear = function(self, taskname, ...)
    if not taskname then
      return ErrorCode.FAILED
    end
    local category = self.PoolCategory[taskname]
    if not category then
      return ErrorCode.FAILED
    end
    local value = ""
    local delList = {}
    for k, v in ipairs(category) do
      local taskinfo = self.Pool[v]
      if taskinfo then
        local func = taskinfo and taskinfo.func
        if func then
          value = func(...)
        end
        table.insert(delList, v)
      end
    end
    for _, v in ipairs(delList) do
      self:unreg(v)
    end
    return ErrorCode.OK, value
  end,
  registerEvent = function(self, eventname, taskname)
    if type(eventname) ~= "string" then
      return ErrorCode.FAILED
    end
    GameVM.ScriptSupportEvent:registerEvent(eventname, function(param)
      if GameVM.Task then
        GameVM.Task:receive(taskname, param)
      end
    end)
    return ErrorCode.OK
  end
}, class.Base)

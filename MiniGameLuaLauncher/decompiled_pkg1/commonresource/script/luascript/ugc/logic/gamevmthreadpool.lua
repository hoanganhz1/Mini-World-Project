local IDLING = 0
local PROCESSING = 1
local ErrorCode = _G.ErrorCode or {
  TIMEOUT = 1000,
  OK = 0,
  NOT_IN_THREAD = 1006
}

local function delegate(func, ...)
  return func(...)
end

local threadpool = {
  env = {
    num_init = 0,
    default_thread = 10,
    free_thread_stack = {},
    free_thread_stack_len = 0,
    threadid2thread = {},
    working_thread = {},
    threadid_idx = 1,
    seed = os.time(),
    timer_list = {},
    frame_callback = {},
    tick = 0,
    c = 0,
    fps = 0,
    tt = 0,
    eid2tid = {},
    logger = {
      debug = function(self, ...)
        MiniLog("DEBUG: ", ...)
      end,
      error = function(self, ...)
        MiniLog("ERROR: ", ...)
      end,
      warn = function(self, ...)
        MiniLog("WARNING: ", ...)
      end
    },
    msec = nil,
    dot_msec_cli = nil,
    dot_msec_srv = nil,
    errorlist = {}
  },
  status = {IDLING = IDLING, PROCESSING = PROCESSING},
  setLogger = function(self, l)
    self.env.logger = l
  end
}
_G.GameVM_threadpool = threadpool
local env = threadpool.env
local UINTMAX = math.pow(2, 32)

local function gen_gid()
  if env.seed < 0 or env.seed >= UINTMAX then
    env.seed = 1
  end
  env.seed = env.seed + 1
  return env.seed
end

local function _adjust_now_(srv_msec, local_msec)
  srv_msec = srv_msec or os.time() * 1000
  local_msec = local_msec or os.time() * 1000
  env.msec = local_msec
  env.dot_msec_cli = local_msec
  env.dot_msec_srv = srv_msec
  env.sec = math.floor(srv_msec / 1000)
end

local new_thread

function new_thread(threadid)
  local co = coroutine.create(function(threadpool, thread)
    while true do
      local ret = delegate(coroutine.yield())
      if ret == 1002 then
        print("destroy coroutine")
        break
      end
      threadpool.running = thread.parent
      thread.status = IDLING
      local l = #env.working_thread
      for i = l, 1, -1 do
        if env.working_thread[i] == thread then
          table.remove(env.working_thread, i)
          break
        end
      end
      thread._frame_ = nil
      thread._tick_ = nil
      thread._timestart_ = nil
      thread._event_ = nil
      thread._frame_func_time = nil
      thread._timeout_ = nil
      env.free_thread_stack_len = env.free_thread_stack_len + 1
      env.free_thread_stack[env.free_thread_stack_len] = thread
    end
  end)
  local thread = {
    co = co,
    id = threadid,
    status = IDLING,
    call = function(self, func, ...)
      self.status = PROCESSING
      table.insert(env.working_thread, self)
      if func and type(func) == "function" then
        return self:resume(func, ...)
      else
        if env.logger then
          env.logger:error("1. error in thread " .. self.id .. ":try to call a " .. type(func) .. "\n" .. tostring(debug.traceback()))
        end
        self.status = IDLING
        local l = #env.working_thread
        for i = l, 1, -1 do
          if env.working_thread[i] == self then
            table.remove(env.working_thread, i)
            break
          end
        end
        self._frame_ = nil
        self._tick_ = nil
        self._timestart_ = nil
        self._event_ = nil
        self._frame_func_time = nil
        self._timeout_ = nil
        env.free_thread_stack_len = env.free_thread_stack_len + 1
        env.free_thread_stack[env.free_thread_stack_len] = self
        return false, "param is nil or param is not a function"
      end
    end,
    resume = function(self, ...)
      self.parent = threadpool.running
      threadpool.running = self
      local succ, msg = coroutine.resume(self.co, ...)
      if not succ then
        if env.logger then
          env.logger:error("2. error in thread " .. self.id .. ":" .. tostring(msg) .. "\n" .. tostring(debug.traceback(co)))
        end
        new_thread(self.id)
      end
      return true
    end,
    destroy = function(self)
      if self.status == IDLING then
        coroutine.resume(self.co, function(code)
          return code
        end, 1002)
      end
    end
  }
  env.threadid2thread[threadid] = thread
  env.free_thread_stack_len = env.free_thread_stack_len + 1
  env.free_thread_stack[env.free_thread_stack_len] = thread
  coroutine.resume(co, threadpool, thread)
  return thread
end

function threadpool:add_thread(num)
  if num == nil then
    return false, "num cannot be nil"
  end
  for i = 1, num do
    new_thread(env.threadid_idx)
    env.threadid_idx = env.threadid_idx + 1
  end
  return true, "add thread ok, env.free_thread_stack len = " .. env.free_thread_stack_len
end

function threadpool:get_thread(id)
  return env.threadid2thread[id]
end

function threadpool:del_thread(num)
end

function threadpool:pop_thread()
  while #env.threadid2thread > env.num_init do
    local thread = self:get_thread(#env.threadid2thread)
    if thread.status == IDLING then
      thread:destroy()
      table.remove(env.threadid2thread)
      env.threadid_idx = env.threadid_idx - 1
      for j = env.free_thread_stack_len, 1, -1 do
        if true then
          local tmp_thread = env.free_thread_stack[j]
          if tmp_thread == thread then
            env.free_thread_stack_len = env.free_thread_stack_len - 1
            table.remove(env.free_thread_stack, j)
          end
        else
          else
            break
          end
        end
      end
  end
end

function threadpool.free_count()
  return env.free_thread_stack_len
end

function threadpool.count()
  return #env.threadid2thread
end

function threadpool:work(f, ...)
  local trace_msg = env and env.logger and debug.traceback()
  if env.free_thread_stack_len == 0 then
    if env and env.logger then
      env.logger:debug("threadpool:work, no free thread")
    end
    self:add_thread(10)
    print("threadpool.work add_thread:10")
  end
  local tmp_thread = env.free_thread_stack[env.free_thread_stack_len]
  env.free_thread_stack_len = env.free_thread_stack_len - 1
  if tmp_thread.status == IDLING then
    if type(f) == "function" then
      local function func(...)
        tmp_thread.ctx = {}
        
        if env and env.logger then
          tmp_thread.ctx.trace = trace_msg
        end
        local a = {
          pcall(f, ...)
        }
        if env and env.logger then
          tmp_thread.ctx.trace = trace_msg
          tmp_thread.ctx.ret = a[1]
          if not a[1] then
            tmp_thread.ctx.err_msg = a[2]
          end
        end
        if a[1] then
          return unpack(a, 2)
        end
        if env.logger then
          env.logger:debug("MessageBoxError Error In threadpool:work", a, a[2])
          if env.errorlist then
            if #env.errorlist >= 10 then
              table.remove(env.errorlist, 1)
            end
            table.insert(env.errorlist, {
              msg = a[2],
              trace = trace_msg,
              args = {
                ...
              }
            })
          end
        end
      end
      
      return tmp_thread:call(func, ...)
    else
      if env.logger then
        env.logger:debug("Error In threadpool:work, not a func")
      end
      return false, "not a func"
    end
  else
    return false, "no free thread .."
  end
end

function threadpool:wait(event, time, frame_func)
  if not threadpool.running then
    if env and env.logger then
      env.logger:error("wait is not in a thread", debug.traceback())
    end
    return ErrorCode.NOT_IN_THREAD
  end
  if not env.msec then
    return
  end
  local Second = env.msec / 1000
  if time == nil then
    if type(event) == "number" then
      time = event
      event = gen_gid()
    else
      time = 99999999
    end
  end
  if env and env.logger and env.eid2tid[event] then
    env.logger:warn("already has a event waitting at ", env.eid2tid[event])
  end
  env.eid2tid[event] = threadpool.running.id
  if type(frame_func) == "table" then
    threadpool.running._tick_ = frame_func.tick
    threadpool.running._frame_ = frame_func.update
  else
    threadpool.running._frame_ = frame_func
  end
  threadpool.running._frame_func_time = Second
  threadpool.running._event_ = event
  threadpool.running._timeout_ = Second + (time or 1)
  threadpool.running._timestart_ = Second
  threadpool.running = threadpool.running.parent
  return coroutine.yield()
end

function threadpool:timer(duration, interval, tick_func, finish_func)
  if not duration or duration <= 0 then
    if tick_func then
      pcall(tick_func)
    end
    return
  end
  interval = interval and 0 < interval and interval or duration
  local Second = env.msec / 1000
  local seq = gen_gid()
  table.insert(env.timer_list, {
    seq = seq,
    left_time = duration,
    interval = interval,
    tick_func = tick_func,
    finish_func = finish_func,
    next_timeout = Second,
    ts = Second,
    start = Second,
    tick = 0,
    total = math.ceil(duration / interval)
  })
  return seq
end

function threadpool:delay(timeout, func)
  return threadpool:timer(timeout, timeout, nil, func)
end

function threadpool:dbg()
  if env and env.logger then
    local n = #env.threadid2thread
    env.logger:debug([[

threadpool info start ===========>]])
    for i = 1, n do
      local thread = env.threadid2thread[i]
      if thread.status == PROCESSING then
        env.logger:debug("thread_id:", i, "ctx:", thread.ctx)
      end
    end
    env.logger:debug("<========================threadpool info finish:\n")
  end
end

function threadpool:check_timeout()
  local Second = env.msec / 1000
  local thread
  local n = #env.working_thread
  for i = 1, n do
    thread = env.working_thread[i]
    if thread and thread.status == PROCESSING and thread._timeout_ then
      if Second >= thread._timeout_ then
        if thread._frame_ then
          local ret, msg = pcall(thread._frame_, Second - thread._timestart_)
          if not ret and env and env.logger then
            env.logger:error("error in wait functions", msg)
          end
        end
        if thread._tick_ then
          local ret, msg = pcall(thread._tick_, Second - thread._timestart_)
          if not ret and env and env.logger then
            env.logger:error("error in wait functions", msg)
          end
        end
        local event = thread._event_
        if event then
          thread._frame_ = nil
          thread._tick_ = nil
          thread._timestart_ = nil
          thread._event_ = nil
          thread._frame_func_time = nil
          thread._timeout_ = nil
          env.eid2tid[event] = nil
          thread:resume(ErrorCode.TIMEOUT)
        end
      elseif thread._event_ and thread._frame_ and Second - thread._timestart_ > 0 and Second > thread._frame_func_time then
        local ret, msg = pcall(thread._frame_, Second - thread._timestart_)
        if not ret and env and env.logger then
          env.logger:error("error in wait functions", msg)
        end
        thread._frame_func_time = Second
      end
    end
  end
  for i = #env.timer_list, 1, -1 do
    local v = env.timer_list[i]
    if Second >= v.next_timeout and v.tick < v.total then
      v.next_timeout = Second + v.interval
      v.tick = v.tick + 1
      local passed = Second - v.ts
      passed = passed >= v.interval and v.interval or passed
      v.left_time = v.left_time - passed
      v.ts = Second
      if v.tick_func then
        pcall(v.tick_func, v, v.tick)
      end
    end
    if Second - v.ts >= v.left_time then
      v.left_time = 0
      v.ts = Second
      if v.finish_func then
        pcall(v.finish_func, v)
      end
      table.remove(env.timer_list, i)
    end
  end
end

function threadpool:notify(event, ...)
  local id = env.eid2tid[event]
  local thread = id and env.threadid2thread[id]
  env.eid2tid[event] = nil
  if thread == nil then
  elseif thread.status ~= PROCESSING then
    if env.logger then
      env.logger:warn("try to wakeup an idle thread, id=" .. tostring(id) .. ", status=" .. tostring(thread.status))
    end
  elseif thread._event_ ~= event then
  else
    thread._event_ = nil
    thread._frame_ = nil
    thread._tick_ = nil
    thread._timeout_ = nil
    thread._timestart_ = nil
    thread._frame_func_time = nil
    return thread:resume(...)
  end
  return false
end

function threadpool:waitting(event)
  local id = env and env.eid2tid and env.eid2tid[event]
  local thread = id and env.threadid2thread[id]
  return event and thread and thread._event_ and thread._event_ == event or false
end

function threadpool:tick(func, ...)
  local seq = gen_gid()
  table.insert(env.frame_callback, {
    seq,
    func,
    ...
  })
  return seq
end

function threadpool:kick(seq)
  local n = #env.frame_callback
  for i = n, 1, -1 do
    if env.frame_callback[i][1] == seq then
      table.remove(env.frame_callback, i)
      break
    end
  end
  local n = #env.timer_list
  for i = n, 1, -1 do
    if env.timer_list[i].seq == seq then
      table.remove(env.timer_list, i)
      break
    end
  end
end

function threadpool:reset(seq)
  local Second = env.msec / 1000
  local n = #env.timer_list
  for i = n, 1, -1 do
    if env.timer_list[i].seq == seq then
      env.timer_list[i].next_timeout = Second + env.timer_list[i].interval
      break
    end
  end
end

function threadpool:init(msec, num)
  if env.num_init == 0 then
    print("init threadpool num = ", num)
    local ret, msg = self:add_thread(num)
    if not ret then
      error(msg)
    end
    env.num_init = num
  end
  _adjust_now_(msec, msec)
end

function threadpool:exit()
  local l = #env.working_thread
  for i = l, 1, -1 do
    local thread = env.working_thread[i]
    if thread then
      local event = thread._event_
      if event then
        thread._frame_ = nil
        thread._tick_ = nil
        thread._timestart_ = nil
        thread._event_ = nil
        thread._frame_func_time = nil
        thread._timeout_ = nil
        env.eid2tid[event] = nil
        thread:resume(1003)
      end
    end
  end
  env.working_thread = {}
  env.eid2tid = {}
end

function threadpool:tid()
  return self.running.id
end

function threadpool:now()
  return env.sec
end

function threadpool:sec()
  return env.sec
end

function threadpool:msec()
  return env.msec
end

function threadpool:ctx()
  return threadpool.running and threadpool.running.ctx
end

function threadpool:update(local_msec)
  env.c = env.c + 1
  env.msec = env.dot_msec_srv + (local_msec - env.dot_msec_cli)
  local sec = env.sec
  env.sec = math.floor(env.msec / 1000)
  if sec ~= env.sec then
    env.fps = env.tt
    env.tt = 0
  else
    env.tt = env.tt + 1
    self:pop_thread()
  end
  for _, cb in ipairs(env.frame_callback) do
    cb[2](env.c)
  end
  threadpool:check_timeout()
end

function threadpool:wrap(func, callback_index, timeout)
  return function(...)
    local a = {
      ...
    }
    local seq = gen_gid()
    local ret
    if callback_index then
      table.insert(a, callback_index, function(...)
        ret = {
          ...
        }
        threadpool:notify(seq)
      end)
    else
      table.insert(a, function(...)
        ret = {
          ...
        }
        threadpool:notify(seq)
      end)
    end
    local ok, msg = pcall(func, unpack(a))
    if not ok and env.logger then
      env.logger:error(msg)
    end
    if ret then
      return unpack(ret)
    end
    threadpool:wait(seq, timeout or env.timeout)
    if ret then
      return unpack(ret)
    end
    return nil
  end
end

return threadpool

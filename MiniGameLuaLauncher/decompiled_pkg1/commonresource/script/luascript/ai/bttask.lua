if not BTClass then
  assert(false)
  return
end
require("sandboxengine.common.CoroutinePool")
local BTTaskClass = BTClass:Class("BTTask")
BTTaskClass.result_successed = 10000
BTTaskClass.result_failed = 10001
BTTaskClass.taskStep = 3
local type = _G.type
local setfenv = _G.setfenv
local setmetatable = _G.setmetatable
local coroutine = _G.coroutine
local tonumber = _G.tonumber
local tostring = _G.tostring
local pcall = _G.pcall

function BTTaskClass:constructor(id, defid, cfg, taskname, nodeptr)
  self.id = id
  self.cfg = cfg or {}
  self.taskname = taskname
  self.this = nodeptr
  self.subparam = {}
  self:ResetStatus()
  self.val = {}
end

function BTTaskClass:destructor()
  if type(self.release) == "function" then
    local ok, msg = pcall(self.release)
    assert(ok, "BTTaskClass:destructor() => self.release() => Call failed. msg: " .. tostring(msg))
  end
  self:ResetStatus()
  self.id = nil
  self.cfg = nil
  self.taskname = nil
  self.subparam = nil
  self.fenv = nil
  self.func = nil
  self.run = nil
  self.on_beg = nil
  self.on_end = nil
  self.co = nil
  self.will = nil
  self.onwait = nil
  self.isAiTree = nil
  self.senddebugdata = nil
  self.val = {}
end

function BTTaskClass:SetSubparam(subparam)
  if type(subparam) == "table" then
    for k, v in pairs(subparam) do
      if type(v) == "table" then
        self.subparam[k] = copy_table(v)
      else
        self.subparam[k] = v
      end
    end
  elseif subparam then
    print("BT ERROR : task load subparam failed! subparam = ", subparam)
  end
end

function BTTaskClass:Begin(...)
  if not self.cfg then
    return
  end
  self:ResetStatus()
  if not self.func then
    local onbeg = self.cfg and type(self.cfg.onbeg) == "function" and self.cfg.onbeg or function()
    end
    local onend = self.cfg and type(self.cfg.onend) == "function" and self.cfg.onend or function()
    end
    local decorator = self.cfg and type(self.cfg.decorator) == "function" and self.cfg.decorator or function()
      return controller.success()
    end
    local run = self.cfg and type(self.cfg.run) == "function" and self.cfg.run or function()
      return controller.fail()
    end
    local controller = self:MakeController(decorator, ...)
    self.controller = controller
    local taskname = self.taskname
    local senddebugdata = self.cfg and type(self.cfg.send_debug_data) == "function" and self.cfg.send_debug_data or function()
      controller.sendValToDebug({})
    end
    local fenv = {
      controller = controller,
      coroutine = setmetatable({}, {
        __index = function()
          print("BT ERROR : coroutine has been limited in btree task!")
        end
      })
    }
    setmetatable(fenv, {__index = _G})
    local release = self.cfg and type(self.cfg.release) == "function" and self.cfg.release or function()
    end
    
    function self.release()
      setfenv(release, fenv)
      release()
    end
    
    local wile = self.cfg and type(self.cfg.will) == "function" and self.cfg.will or function()
      return true
    end
    
    function self.will()
      setfenv(wile, fenv)
      return wile()
    end
    
    function self.senddebugdata()
      setfenv(senddebugdata, fenv)
      senddebugdata()
    end
    
    pcall(self.senddebugdata)
    local ok, msg = pcall(self.will)
    if ok then
      if not msg then
        return
      end
    else
      print("BT ERROR : bttask [will] failed! taskname=" .. tostring(self.taskname) .. ", errorlog = " .. tostring(msg))
    end
    local onwait = self.cfg and type(self.cfg.onwait) == "function" and self.cfg.onwait or function()
      return true
    end
    
    function self.onwait()
      setfenv(onwait, fenv)
      return onwait()
    end
    
    self.fenv = fenv
    self.run = run
    
    function self.on_beg()
      setfenv(onbeg, fenv)
      onbeg()
    end
    
    function self.on_end()
      setfenv(onend, fenv)
      onend()
    end
    
    function self.func()
      setfenv(decorator, fenv)
      setfenv(run, fenv)
      local ok, msg, ret = pcall(function()
        local msg, result = decorator()
        if result == BTTaskClass.result_failed then
          return controller.fail()
        end
        return run()
      end)
      if not ok then
        if string.find(msg, "over", string.len(msg) - 4 + 1) then
          print("BT Task over!")
        else
          print("BT ERROR : bttask instance [run] failed! taskname = " .. tostring(taskname) .. ", errorlog = " .. tostring(msg))
        end
        return controller.fail()
      end
      if ret ~= BTTaskClass.result_failed then
        return controller.success()
      else
        return controller.fail()
      end
    end
  else
    pcall(self.senddebugdata)
    local ok, msg = pcall(self.will)
    if ok then
      if not msg then
        return
      end
    else
      print("BT ERROR : bttask [will] failed! taskname=" .. tostring(self.taskname) .. ", errorlog = " .. tostring(msg))
    end
  end
  local ok, error = pcall(self.on_beg)
  if not ok then
    print("BT ERROR : bttask [onbeg] failed! taskname=" .. tostring(self.taskname) .. ", errorlog = " .. tostring(error))
  end
  self.call_beg_end = true
  self.co = _G.gCoroutinePool:Create(self.func)
end

function BTTaskClass:End()
  if self.co then
    local costatus = coroutine.status(self.co)
    if costatus == "suspended" and self.runstatus ~= "over" then
      coroutine.resume(self.co, "over")
    end
  end
  self:ResetStatus()
  if self.on_end and self.fenv and self.call_beg_end then
    setfenv(self.on_end, self.fenv)
    local ok, error = pcall(self.on_end)
    if not ok then
      print("BT ERROR : bttask [onend] failed! taskname=" .. tostring(self.taskname) .. ", errorlog = " .. tostring(error))
    end
    self.call_beg_end = false
  end
  self.co = nil
end

function BTTaskClass:Run()
  if not self.co then
    return _G.BTEnum.BTNODERESULT.FAIL
  end
  local rt = self:RunByStatus()
  if rt == _G.BTEnum.BTNODERESULT.WAIT and self.onwait then
    local ok, msg = pcall(self.onwait)
    if ok then
      if msg == false then
        self:ResetStatus()
      end
    else
      print("BT ERROR : bttask [onwait] failed! taskname=" .. tostring(self.taskname) .. ", errorlog = " .. tostring(msg))
    end
  end
  if rt then
    return rt
  end
  local ok, msg, param = coroutine.resume(self.co, "run", self)
  if not ok then
    self.co = nil
    return _G.BTEnum.BTNODERESULT.FAIL
  end
  if not self.co then
    msg = "over"
  else
    local costatus = coroutine.status(self.co)
    if costatus == "dead" then
      msg = "over"
    end
  end
  self:SetStatus(msg, param)
  if self.runstatus == "over" then
    return self.result
  end
  return _G.BTEnum.BTNODERESULT.WAIT
end

function BTTaskClass:ResetStatus()
  self.runstatus = "idle"
  self.waittime = 0
  self.wait_predicate = nil
  self.result = _G.BTEnum.BTNODERESULT.SUCCESS
end

function BTTaskClass:SetStatus(msg, param)
  self.runstatus = msg
  if msg == "wait" then
    self.waittime = param or 0
  elseif msg == "wait_until" then
    self.wait_predicate = param or function()
      return true
    end
  elseif msg == "over" then
    self.result = param ~= BTTaskClass.result_failed and _G.BTEnum.BTNODERESULT.SUCCESS or _G.BTEnum.BTNODERESULT.FAIL
  else
    self:ResetStatus()
  end
end

function BTTaskClass:isAiEdit()
  if self.isAiTree == nil then
    local treeins = self.this:GetBehaviorTreeInstance()
    if treeins.isLoadAiEditNode then
      self.isAiTree = treeins:isLoadAiEditNode()
    else
      self.isAiTree = false
    end
  end
  return self.isAiTree
end

function BTTaskClass:RunByStatus()
  if self.runstatus == "wait" then
    if self:isAiEdit() then
      local treeins = self.this:GetBehaviorTreeInstance()
      self.waittime = self.waittime - treeins:getStepCount() * 0.05
    else
      self.waittime = self.waittime - 0.05
    end
    if self.waittime <= 0 then
      self:ResetStatus()
      return
    end
    return _G.BTEnum.BTNODERESULT.WAIT
  elseif self.runstatus == "wait_until" then
    if self.wait_predicate() then
      self:ResetStatus()
      return
    end
    return _G.BTEnum.BTNODERESULT.WAIT
  elseif self.runstatus == "over" then
    return self.result
  end
end

function BTTaskClass:SendDataToDebug()
  local treeins = self.this:GetBehaviorTreeInstance()
  local treeid = treeins:GetInstanceID()
  local nodeid = self.this:GetNodeId() or 0
  if self.sendData and GetInst("AIEditorInterface"):GetDebugModeState() then
    local senddata = GetInst("BTDebugDataManage"):DealSendToDebugData(self.sendData)
    GetInst("AIEditorInterface"):BTreePassRuntimeParam(treeid, nodeid, senddata)
  end
end

function BTTaskClass:MakeController(decorator, btree)
  local coroutine = coroutine
  local blackboard = btree and btree:GetBlackboard()
  local targetf = btree and btree:GetTargetF()
  local result_successed = BTTaskClass.result_successed
  local result_failed = BTTaskClass.result_failed
  local subparam = self.subparam
  local luabb = btree:GetLuaBB()
  local nodeid = self.this:GetNodeId() or 0
  local treeins = self.this:GetBehaviorTreeInstance()
  local treeid = treeins:GetInstanceID()
  local taskparam = self.val
  return {
    task = self,
    wait = function(time)
      time = tonumber(time) or 0.001
      local status, task = coroutine.yield("wait", time)
      if status == "run" then
        return task
      end
      if status == "over" then
        error("over")
        return
      end
      local msg, result = decorator()
      if result == result_failed then
        error("over")
        return
      end
    end,
    wait_until = function(predicate)
      if type(predicate) == "function" then
        local status, task = coroutine.yield("wait_until", predicate)
        if status == "run" then
          return task
        end
        if status == "over" then
          error("over")
          return
        end
      end
      local msg, result = decorator()
      if result == result_failed then
        error("over")
        return
      end
    end,
    success = function()
      return "over", result_successed
    end,
    fail = function()
      return "over", result_failed
    end,
    bb = {
      set = function(key, data)
        if blackboard then
          return blackboard and key and blackboard:SetData(key, data)
        end
        return false
      end,
      get = function(key)
        if type(key) ~= "string" then
          return key
        end
        if blackboard then
          return blackboard and blackboard:GetData(key)
        end
        return false
      end,
      setGroupData = function(key, index, data)
        if blackboard then
          return blackboard and key and blackboard:SetGroupDataByIndex(key, index, data)
        end
        return false
      end,
      getName = function(key)
        if type(key) ~= "string" then
          return ""
        end
        if blackboard then
          return blackboard and blackboard:GetName(key)
        end
        return false
      end,
      getGroupRandomValue = function(key)
        if blackboard then
          return blackboard and blackboard:GetGroupRandomValue(key)
        end
        return false
      end,
      getGroupData = function(key, index)
        if blackboard then
          return blackboard and blackboard:GetGroupDataByIndex(key, index)
        end
        return false
      end
    },
    luabb = luabb,
    taskparam = taskparam,
    target = {
      get = function(type)
        return targetf and targetf(type)
      end,
      getobjid = function()
        if targetf then
          local obj = targetf()
          if obj then
            return obj:getObjId()
          end
        end
        return 0
      end
    },
    subparam = subparam,
    getValue = function(controller, value)
      if value == nil then
        MiniLog("getValue value is nil ")
        return nil
      end
      if value.paramtype == AIDefine.BtreeParamType.GetValueFun then
        local ressult = value.func({controller = controller})
        ressult = GetInst("BTGetValueManage"):DealReesul(value.valtype, ressult)
        return ressult
      elseif value.paramtype == AIDefine.BtreeParamType.Val then
        return value.val
      end
      MiniLog("getValue err not exit paramtype ", value.paramtype)
      return nil
    end,
    setValue = function(controller, value, val)
      if value == nil then
        MiniLog("setValue value is nil ")
        return
      end
      if value.paramtype == AIDefine.BtreeParamType.SetValueFun then
        if value.func then
          value.func({controller = controller, val = val})
        end
      elseif value.paramtype == AIDefine.BtreeParamType.Val then
        controller.bb.set(value.val, val)
        return
      end
    end,
    isExitParam = function(value)
      if value == nil then
        return false
      end
      if value.paramtype == AIDefine.BtreeParamType.SetValueFun or value.paramtype == AIDefine.BtreeParamType.GetValueFun then
        if value.func then
          return true
        end
      elseif value.paramtype == AIDefine.BtreeParamType.Val and value.val then
        return true
      end
      return false
    end,
    isNeedSendDebug = function()
      if GetInst("AIEditorInterface") and GetInst("AIEditorInterface"):GetDebugModeState() then
        return true
      end
      return false
    end,
    sendValToDebug = function(val)
      self.sendData = val
      if GetInst("AIEditorInterface"):GetDebugModeState() then
        self:SendDataToDebug()
      end
    end
  }
end

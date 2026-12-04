require("sandboxengine.common.CoroutinePool")
AILuaManager = {}
AILuaManager.CoTable = {}
AILuaManager.AITask = {}
AILuaManager.AITaskTarget = {}
AILuaManager.CurAITask = nil
AILuaManager.CurAITaskTarget = nil
AILuaManager.isContinue = true
AILuaManager.ActorShareTable = {}
local Tickindex
local Ticklength = 25
local TickNumCount = 25
local maxTime = 10
local l_index = 0

local function getIndex()
  l_index = l_index + 1
  if 2147483647 < l_index then
    l_index = 0
  end
  return l_index
end

function AILuaManager:getActorShareTable(actorId, key)
  if not self.ActorShareTable[actorId] then
    self.ActorShareTable[actorId] = {}
  end
  if key then
    if not self.ActorShareTable[actorId][key] then
      self.ActorShareTable[actorId][key] = {}
    end
    return self.ActorShareTable[actorId][key]
  end
  return self.ActorShareTable[actorId]
end

function AILuaManager:insertToShareTable(actorId, key, value)
  local list = self:getActorShareTable(actorId, key)
  table.insert(list, value)
  return #list
end

function AILuaManager:resetShareTable(actorId, key, resetKey, autoClear)
  local list = self:getActorShareTable(actorId, key)
  list[resetKey] = {}
  if autoClear then
    local needClear = true
    if 1 < #list then
      for index, value in pairs(list) do
        if needClear and type(value) == "table" and next(value) then
          needClear = false
        end
      end
    end
    if needClear then
      self.ActorShareTable[actorId][key] = {}
    end
  end
end

function AILuaManager:AILuaCreate(m_pMobActor, funcname)
  local func = _G[funcname]
  if not func then
    return 0
  end
  m_pMobActor:setIsUseAILua(true)
  local m_AITask = AILuaTask:new(m_pMobActor)
  local m_AITaskTarget = AILuaTask:new(m_pMobActor)
  self.CurAITask = m_AITask
  self.CurAITaskTarget = m_AITaskTarget
  func(m_pMobActor, m_AITask, m_AITaskTarget)
  local co = _G.gCoroutinePool:Create(function(AITask, AITaskTarget)
    coroutine.yield()
    local isContinue = true
    while isContinue do
      if AITask and AITask.onUpdateTasks then
        AITask:onUpdateTasks()
      end
      if AITaskTarget and AITaskTarget.onUpdateTasks then
        AITaskTarget:onUpdateTasks()
      end
      isContinue = coroutine.yield()
    end
  end)
  local key = getIndex()
  self.CoTable[key] = co
  self.AITask[key] = m_AITask
  self.AITaskTarget[key] = m_AITaskTarget
  coroutine.resume(co, m_AITask, m_AITaskTarget)
  self.CurAITask = nil
  self.CurAITaskTarget = nil
  return key
end

function AILuaManager:AILuaUpdate(key)
  local co = self.CoTable[key]
  if not co then
    return
  end
  local status = coroutine.status(co)
  if status == "suspended" then
    local ret, msg = coroutine.resume(co, true)
    if ret == false then
      MiniLog("AILuaUpdate error msg:" .. msg)
    end
  end
end

function AILuaManager:AILuaDelete(key)
  if type(self.CoTable[key]) == "thread" then
    coroutine.resume(self.CoTable[key], false)
  end
  self.CoTable[key] = nil
  self.AITask[key] = nil
  self.AITaskTarget[key] = nil
end

function AILuaManager:clearAllRunningTasks(key)
  if not self.AITask[key] then
    return
  end
  self.AITask[key]:clearAllRunningTasks()
  self.AITaskTarget[key]:clearAllRunningTasks()
end

function AILuaManager:AILuaCurTaskAdd(AIBase)
  if self.CurAITask then
    self.CurAITask:addTask(AIBase)
  end
end

function AILuaManager:AILuaCurTaskTargetAdd(AIBase)
  if self.CurAITaskTarget then
    self.CurAITaskTarget:addTask(AIBase)
  end
end

local function PairsIter(tbl, key)
  Tickindex = key
  if TickNumCount == 0 then
    return
  end
  TickNumCount = TickNumCount - 1
  return next(tbl, key)
end

local function getTickAI(tbl)
  TickNumCount = Ticklength
  return PairsIter, tbl, Tickindex
end

function AILuaManager:AILuaSelfUpdate()
  self.isContinue = true
  threadpool:work(function()
    local index = 0
    while self.isContinue do
      local time1 = CommonUtil:getSystemTick()
      while true do
        for key, value in getTickAI(self.CoTable) do
          local status = coroutine.status(value)
          if status == "suspended" then
            local ret, msg = coroutine.resume(value, true)
            if ret == false then
              MiniLog("AILuaUpdate error msg:" .. msg)
              assert(0)
            end
          end
        end
        index = index + 1
        local time2 = CommonUtil:getSystemTick()
        if time2 - time1 > maxTime then
          break
        end
        if next(self.CoTable, Tickindex) == nil then
          Tickindex = nil
          break
        end
      end
      threadpool:wait(0.25)
    end
  end)
end

function AILuaManager:AILuaUnload()
  self.isContinue = false
  self.ActorShareTable = {}
end

function AILuaManager:TryCallAllTasks(key, funcName, ...)
  if self.AITask[key] then
    self.AITask[key]:TryCallAllTasks(funcName, ...)
  end
  if self.AITaskTarget[key] then
    self.AITaskTarget[key]:TryCallAllTasks(funcName, ...)
  end
end

function AILuaManager:HasTaskRunning(key, motionType)
  local ret
  if self.AITask[key] then
    ret = self.AITask[key]:HasTaskRunning(motionType)
    if ret then
      return true
    end
  end
  if self.AITaskTarget[key] then
    ret = self.AITaskTarget[key]:HasTaskRunning(motionType)
    if ret then
      return true
    end
  end
  return false
end

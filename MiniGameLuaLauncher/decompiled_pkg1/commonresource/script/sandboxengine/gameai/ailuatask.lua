AILuaTask = {}
AILuaTask.m_pMobActor = nil
AILuaTask.m_TickCount = 0
AILuaTask.m_TickRate = 0
AILuaTask.m_RunningTaskEntries = {}
AILuaTask.m_TaskEntries = {}
AILuaTask.MinTickCount = 1

function AILuaTask:new(mob)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = mob
  newclass.m_TickCount = 0
  newclass.m_TickRate = 3
  newclass.m_RunningTaskEntries = {}
  newclass.m_TaskEntries = {}
  newclass.MinTickCount = 2
  return newclass
end

function AILuaTask:RestTickRate(enterRate, updateRate)
  if type(enterRate) == "number" and type(updateRate) == "number" and 0 < enterRate and 0 < updateRate then
    self.m_TickRate = enterRate
    self.MinTickCount = updateRate
  end
end

function AILuaTask:delete()
  for k, v in pairs(self.m_TaskEntries) do
    v:delete()
    table.remove(self.m_TaskEntries, k)
  end
end

function AILuaTask:addTask(pAIBase)
  local min = self.MinTickCount
  if pAIBase.m_TickNum and min > pAIBase.m_TickNum then
    pAIBase.m_TickNum = min
  end
  table.insert(self.m_TaskEntries, pAIBase)
end

function AILuaTask:onUpdateTasks()
  if self.m_pMobActor == nil or not self.m_pMobActor:needUpdateAI() then
    return
  end
  if self.m_pMobActor:getWorld():isRemoteMode() then
    return
  end
  if self.m_pMobActor:getLivingAttrib() and self.m_pMobActor:getLivingAttrib():hasBuff(230) then
    return
  end
  self.m_TickCount = self.m_TickCount + 1
  local m_NewRun = {}
  if 0 == self.m_TickCount % self.m_TickRate then
    for k, v in pairs(self.m_RunningTaskEntries) do
      if self:canUse(v) == false or self:canContinue(v) == false then
        v.m_isRunning = false
        v:reset()
        table.remove(self.m_RunningTaskEntries, k)
      end
    end
    for k, v in pairs(self.m_TaskEntries) do
      if v and v.m_isRunning == false and self:canUse(v) and (v:canInterruptInteract() or self.m_pMobActor:isInteracting() == false) then
        local isRun = v:willRun()
        self:biotaActionTrigger(self.m_pMobActor, v, isRun)
        if isRun then
          table.insert(self.m_RunningTaskEntries, v)
          table.insert(m_NewRun, v)
          if v:canInterruptInteract() and self.m_pMobActor:isInteracting() then
            self.m_pMobActor:closeDialogue()
          end
        end
      end
    end
    for k, v in pairs(self.m_RunningTaskEntries) do
      if not self:canUse(v) then
        v.m_isRunning = false
        v:reset()
        table.remove(self.m_RunningTaskEntries, k)
      end
    end
  else
    for k, v in pairs(self.m_RunningTaskEntries) do
      if v == nil then
        table.remove(self.m_RunningTaskEntries, k)
      elseif v:continueRun() == false then
        v.m_isRunning = false
        v:reset()
        table.remove(self.m_RunningTaskEntries, k)
      end
    end
  end
  for k, v in pairs(m_NewRun) do
    if v then
      v.m_isRunning = true
      v:start()
    end
  end
  if self.m_pMobActor:isDead() then
    return
  end
  for k, v in pairs(self.m_RunningTaskEntries) do
    if v then
      if v.m_TickCount == 0 then
        v:update()
      end
      v.m_TickCount = (v.m_TickCount + 1) % v.m_TickNum
    end
  end
end

function AILuaTask:canContinue(stAITaskEntry)
  if self.m_pMobActor == nil then
    return false
  end
  if (stAITaskEntry:canInterruptedByInteract() == false or self.m_pMobActor:isInteracting() == false) and stAITaskEntry:continueRun() then
    return true
  end
  return false
end

function AILuaTask:canUse(input_entry)
  for k, v in pairs(self.m_RunningTaskEntries) do
    if v ~= input_entry then
      if input_entry.m_bPriority >= v.m_bPriority then
        if self:areTasksCompatible(input_entry, v) == false then
          return false
        end
      elseif v:isInterruptible() == false then
        return false
      end
    end
  end
  return true
end

local function bit_and(a, b)
  local p, c, k = 1, 0, 0
  while true do
    if not (0 <= a and 0 <= b) or a == 0 and b == 0 then
      break
    end
    local ra, rb = a % 2, b % 2
    if 1 < ra + rb then
      c = c + 1 * math.pow(2, k)
    else
      c = c + 0 * math.pow(2, k)
    end
    a = (a - ra) / 2
    b = (b - rb) / 2
    k = k + 1
  end
  return c
end

function AILuaTask:areTasksCompatible(pAIBase1, pAIBase2)
  return bit_and(pAIBase1:getMutexBits(), pAIBase2:getMutexBits()) == 0
end

function AILuaTask:clearAllRunningTasks()
  for k, v in pairs(self.m_RunningTaskEntries) do
    if v then
      v.m_isRunning = false
      v:reset()
      table.remove(self.m_RunningTaskEntries, k)
    end
  end
end

function AILuaTask:canInterruptedByInteract()
  for k, v in pairs(self.m_RunningTaskEntries) do
    if v and v:canInterruptedByInteract() == false then
      return false
    end
  end
  return true
end

function AILuaTask:clearAllTasks()
  for k, v in pairs(self.m_TaskEntries) do
    if v then
      v:delete()
      table.remove(self.m_TaskEntries, k)
    end
  end
end

function AILuaTask:biotaActionTrigger(mob, aiBase, isRun)
  if mob == nil then
    return
  end
  local motion = aiBase:getMotionType()
  local mobMT = mob:GetMotionType()
  if isRun == false then
    if mobMT == motion and mobMT ~= IDLE then
      mob:SetMotionType(IDLE)
      local param = {}
      param.eventobjid = mob:getObjId()
      param.actormotion = OBAMIDLE
      param.actorid = mob:getDefID()
      ScriptSupport_TriggerEvent("Actor.ChangeMotion", param)
    end
    return
  end
  if mobMT == motion then
    return
  else
    local obam = OBAMIDLE
    mob:SetMotionType(motion)
    if motion == IDLE then
      obam = OBAMIDLE
    elseif motion == LOOKIDLE then
      obam = OBAMSTANDBY
    elseif motion == WANDER then
      obam = OBAMSTROLL
    elseif motion == ATK_MELEE then
      obam = OBAMATK_MELEE
    elseif motion == ATK_REMOTE then
      obam = OBAMATK_REMOTE
    elseif motion == FOLLOW_OWNER or motion == FOLLOW_PARENT then
      obam = OBAMFOLLOW
    elseif motion == SWIMMING then
      obam = OBAMSWIM
    elseif motion == INJURED_PANIC or motion == BUFF_PANIC or motion == PLAYER_PANIC or motion == FISH_PANIC or motion == SEPARATE_PANIC then
      obam = OBAMRUN_AWAY
    elseif motion == SELF_BOMB then
      obam = OBAMSELF_BOMB
    elseif motion == FKY_ITEM_ATTRACTED or motion == FKY_BLOCK_ATTRACTED or motion == BE_ATTRACTED then
      obam = OBAMBEATTRACTED
    elseif motion == FCOPULATION then
      obam = OBAMCOPULATION
    else
      return
    end
    local param = {}
    param.eventobjid = mob:getObjId()
    param.actormotion = obam
    param.actorid = mob:getDefID()
    ScriptSupport_TriggerEvent("Actor.ChangeMotion", param)
  end
end

function AILuaTask:TryCallAllTasks(funName, ...)
  for _, v in pairs(self.m_TaskEntries) do
    if type(v[funName]) == "function" then
      v[funName](v, ...)
    end
  end
end

function AILuaTask:HasTaskRunning(motionType)
  for _, value in pairs(self.m_RunningTaskEntries) do
    if value.getMotionType and value:getMotionType() == motionType then
      return true
    end
  end
  return false
end

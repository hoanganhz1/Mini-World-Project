local ActionBase = UGCClass("ActionBase")

function ActionBase:Init(cfg, center, gameObject, index, eventCallBack)
  self.actionCfg = cfg
  self.isStart = false
  self.isBack = false
  self.center = center
  self.gameObject = gameObject
  self.taskTime = 0
  self.taskFn = nil
  self.eventCallBack = eventCallBack
  self.index = index
end

function ActionBase:GetBeginType()
  return self.actionCfg.beginType
end

function ActionBase:BaseLoad(data)
  if data then
    if data.isBack then
      self.isBack = true
    end
    if data.diffData then
      self.diffData = data.diffData
    end
    if data.t then
      self.taskTime = data.t
      if data.tMark then
        self.isDelayTime = true
        
        function self.taskFn()
          self.isStart = true
          self:OnStart()
          if self.eventCallBack then
            self.eventCallBack(self.index, true)
          end
        end
      else
        function self.taskFn()
          self.isStart = true
          
          self:SetToBegin()
          self:OnStart()
        end
      end
    end
    if data.rd then
      return self:OnLoad(data.rd)
    end
    return false
  end
end

function ActionBase:BaseSave()
  local baseData = {}
  if self.isBack then
    baseData.isBack = self.isBack
  end
  if self.taskTime > 0 then
    baseData.t = self.taskTime
    if self.isDelayTime then
      baseData.tMark = 1
    end
  end
  if self.diffData then
    baseData.diffData = self.diffData
  end
  if self.isStart then
    local data = self:OnSave()
    if data then
      baseData.rd = data
    end
  end
  return baseData
end

function ActionBase:OnLoad(data)
  return false
end

function ActionBase:OnSave()
end

function ActionBase:StartTimeTask(time, fn, isDelayTime)
  self.taskTime = time
  self.taskFn = fn
  self.isDelayTime = isDelayTime
end

function ActionBase:OnUpdate(dt)
  if self.taskTime > 0 then
    self.taskTime = self.taskTime - dt
    if self.taskTime <= 0 and self.taskFn then
      self.taskFn()
      self.taskFn = nil
    end
  end
  if self.isStart then
    self:OnActionUpdate(dt)
  end
end

function ActionBase:IsRuning()
  if self.isStart or self.taskTime > 0 then
    return true
  end
  return false
end

function ActionBase:Start()
  if not self:IsRuning() and self.actionCfg and self.gameObject then
    if self.actionCfg.runTime <= 0.01 then
      self:Stop()
      return
    end
    self.isLocal = true
    if Mini.Action.RelativeType.World == self.actionCfg.relativeType then
      self.isLocal = false
    end
    local t = self.actionCfg.delayTime
    if t and 0 < t then
      self:StartTimeTask(t, function()
        self.isStart = true
        self:OnStart()
        if self.eventCallBack then
          self.eventCallBack(self.index, true)
        end
      end, true)
    else
      self.isStart = true
      self:OnStart()
      if self.eventCallBack then
        self.eventCallBack(self.index, true)
      end
    end
  end
end

function ActionBase:SetToBegin()
  if Mini.Action.GoBackType.ToBeginNow == self.actionCfg.goBackType and self.diffData then
    if self.diffData.pos then
      local dpos = self.diffData.pos
      if self.isLocal then
        local pos = self.gameObject:GetPosition()
        self.gameObject:SetPosition(pos.x - dpos.x, pos.y - dpos.y, pos.z - dpos.z)
      else
        local pos = self.gameObject:GetWorldPosition()
        self.gameObject:SetWorldPosition(pos.x - dpos.x, pos.y - dpos.y, pos.z - dpos.z)
      end
    end
    if self.diffData.rotation and self.center then
      local rotation = self.diffData.rotation
      if self.isLocal then
        self.gameObject:SetLocalAroundPosition(-rotation.x, -rotation.y, -rotation.z, self.center.x, self.center.y, self.center.z)
      else
        self.gameObject:SetRotationAroundPosition(-rotation.x, -rotation.y, -rotation.z, self.center.x, self.center.y, self.center.z)
      end
    end
    if self.diffData.scale then
      local dscale = self.diffData.scale
      if self.isLocal then
        local scale = self.gameObject:GetScale()
        self.gameObject:SetScale(scale.x - dscale.x, scale.y - dscale.y, scale.z - dscale.z)
      else
        local scale = self.gameObject:GetWorldScale()
        self.gameObject:SetWorldScale(scale.x - dscale.x, scale.y - dscale.y, scale.z - dscale.z)
      end
    end
    self.diffData = nil
  end
end

function ActionBase:OnFinish(timeLeft, diffData)
  timeLeft = timeLeft or 0
  self.isStart = false
  if not self.actionCfg.isLoop then
    self:Stop()
    return
  end
  self:OnOneCycleStop()
  self.diffData = diffData
  local waittime = self.actionCfg.endWaitTime or 0
  if self.isBack then
    self.isBack = false
  elseif self.actionCfg.goBackType == Mini.Action.GoBackType.GoBack then
    self.isBack = true
  end
  if 0 < waittime then
    local t = waittime - timeLeft
    if 0 < t then
      self:StartTimeTask(waittime, function()
        self.isStart = true
        self:SetToBegin()
        self:OnStart()
      end, false)
    else
      timeLeft = timeLeft - waittime
      self.isStart = true
      self:SetToBegin()
      self:OnStart()
      if 0 < timeLeft then
        self:OnUpdate(timeLeft)
      end
    end
  else
    self.isStart = true
    self:SetToBegin()
    self:OnStart()
    if 0 < timeLeft then
      self:OnUpdate(timeLeft)
    end
  end
end

function ActionBase:Stop()
  self.isStart = false
  self.isBack = false
  self.taskTime = 0
  self.isDelayTime = nil
  self.taskFn = nil
  self.diffData = nil
  self:OnOneCycleStop()
  self:OnStop()
  if self.eventCallBack then
    self.eventCallBack(self.index, false)
  end
end

function ActionBase:Pause()
end

function ActionBase:Resume()
end

function ActionBase:OnEvent(isStart)
  if isStart then
    self:Start()
  else
    self:Stop()
  end
end

function ActionBase:OnActionUpdate(dt)
end

function ActionBase:OnStart()
end

function ActionBase:OnStop()
end

function ActionBase:OnOneCycleStop()
end

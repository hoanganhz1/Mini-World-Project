local ActionPendulum = UGCClass("ActionPendulum", UGCClassList.ActionBase)

function ActionPendulum:Init()
end

function ActionPendulum:OnSave()
  local data = {}
  if self.runTime then
    data.t = self.runTime
  end
  if self.angleDiff then
    data.dis = Mini.Vec3.Serialize(self.angleDiff)
  end
  if self.speed then
    data.speed = Mini.Vec3.Serialize(self.speed)
  end
  if self.isCanChange == false then
    data.change = 0
  end
  return data
end

function ActionPendulum:OnLoad(data)
  if data then
    if data.t then
      self.runTime = data.t
    end
    if data.dis then
      self.angleDiff = Mini.Vec3.UnSerialize(data.dis)
    end
    if data.speed then
      self.speed = Mini.Vec3.UnSerialize(data.speed)
    end
    if data.change ~= nil then
      self.isCanChange = false
    end
    if self.runTime then
      return true
    end
  end
  return false
end

function ActionPendulum:OnActionUpdate(dt)
  if self.isGoBackMode then
    self:GoBackModeRun(dt)
  elseif self.isCanChange and self.runTime <= self.maxRunTime / 2 and self.runTime + dt > self.maxRunTime / 2 then
    self.isCanChange = false
    local ft = self.maxRunTime / 2 - self.runTime
    self:Run(ft)
    self.acceleration.x = -self.acceleration.x
    self.acceleration.y = -self.acceleration.y
    self.acceleration.z = -self.acceleration.z
    self:Run(dt - ft)
  else
    self:Run(dt)
  end
end

function ActionPendulum:GoBackModeRun(dt)
  if self.runTime + dt < self.maxRunTime then
    self.oldSpeed.x = self.speed.x
    self.oldSpeed.y = self.speed.y
    self.oldSpeed.z = self.speed.z
    self.speed.x = self.speed.x + self.acceleration.x * dt
    self.speed.y = self.speed.y + self.acceleration.y * dt
    self.speed.z = self.speed.z + self.acceleration.z * dt
    self.runTime = self.runTime + dt
    self:Rotation((self.speed.x + self.oldSpeed.x) / 2 * dt, (self.speed.y + self.oldSpeed.y) / 2 * dt, (self.speed.z + self.oldSpeed.z) / 2 * dt)
  else
    self:Rotation(self.angleDiff.x, self.angleDiff.y, self.angleDiff.z)
    local t = dt + self.runTime - self.maxRunTime
    if self.isCanChange then
      self.runTime = 0
      self.speed.x = 0
      self.speed.y = 0
      self.speed.z = 0
      local face = -1
      if self.isBack then
        face = 1
      end
      self.angleDiff = Mini.Vec3(self.actionCfg.angleX * face / 2, self.actionCfg.angleY * face / 2, self.actionCfg.angleZ * face / 2)
      self.isCanChange = false
      self:GoBackModeRun(t)
    else
      self:OnFinish(t)
    end
  end
end

function ActionPendulum:Run(dt)
  if self.runTime + dt < self.maxRunTime then
    self.oldSpeed.x = self.speed.x
    self.oldSpeed.y = self.speed.y
    self.oldSpeed.z = self.speed.z
    self.speed.x = self.speed.x + self.acceleration.x * dt
    self.speed.y = self.speed.y + self.acceleration.y * dt
    self.speed.z = self.speed.z + self.acceleration.z * dt
    self.runTime = self.runTime + dt
    self:Rotation((self.speed.x + self.oldSpeed.x) / 2 * dt, (self.speed.y + self.oldSpeed.y) / 2 * dt, (self.speed.z + self.oldSpeed.z) / 2 * dt)
  else
    self:Rotation(self.angleDiff.x, self.angleDiff.y, self.angleDiff.z)
    self:OnFinish(dt + self.runTime - self.maxRunTime, self.actionDif)
  end
end

function ActionPendulum:Rotation(x, y, z)
  if x ~= 0 then
    if self.angleDiff.x == 0 then
      x = 0
    elseif 0 > self.angleDiff.x * x then
      x = self.angleDiff.x
      self.angleDiff.x = 0
    else
      self.angleDiff.x = self.angleDiff.x - x
    end
  end
  if y ~= 0 then
    if self.angleDiff.y == 0 then
      y = 0
    elseif 0 > self.angleDiff.y * y then
      y = self.angleDiff.y
      self.angleDiff.y = 0
    else
      self.angleDiff.y = self.angleDiff.y - y
    end
  end
  if z ~= 0 then
    if self.angleDiff.z == 0 then
      z = 0
    elseif 0 > self.angleDiff.z * z then
      z = self.angleDiff.z
      self.angleDiff.z = 0
    else
      self.angleDiff.z = self.angleDiff.z - z
    end
  end
  if self.isLocal then
    self.gameObject:SetLocalAroundPosition(x, y, z, self.center.x, self.center.y, self.center.z)
  else
    self.gameObject:SetRotationAroundPosition(x, y, z, self.center.x, self.center.y, self.center.z)
  end
end

function ActionPendulum:OnStart()
  if self.actionCfg.goBackType == Mini.Action.GoBackType.GoBack then
    self:OnStartGoBackMode()
    return
  end
  self.maxRunTime = self.actionCfg.runTime
  if self.maxRunTime < 0.01 then
    self:Stop()
    return
  end
  self.isGoBackMode = false
  local face = 1
  if self.isBack then
    face = -1
  end
  local dif = {
    x = self.actionCfg.angleX * face,
    y = self.actionCfg.angleY * face,
    z = self.actionCfg.angleZ * face
  }
  self.angleDiff = self.angleDiff or Mini.Vec3(dif.x, dif.y, dif.z)
  self.actionDif = {rotation = dif}
  local t2 = self.maxRunTime * self.maxRunTime / 4
  self.acceleration = Mini.Vec3(self.angleDiff.x / t2, self.angleDiff.y / t2, self.angleDiff.z / t2)
  self.speed = self.speed or Mini.Vec3(0, 0, 0)
  self.runTime = self.runTime or 0
  self.oldSpeed = self.oldSpeed or Mini.Vec3(0, 0, 0)
  if self.isCanChange == nil then
    self.isCanChange = true
  end
  if self.isCanChange == false then
    self.acceleration.x = -self.acceleration.x
    self.acceleration.y = -self.acceleration.y
    self.acceleration.z = -self.acceleration.z
  end
end

function ActionPendulum:OnStartGoBackMode()
  self.isGoBackMode = true
  local face = 1
  if self.isBack then
    face = -1
  end
  self.maxRunTime = self.actionCfg.runTime / 2
  if self.maxRunTime < 0.01 then
    self:Stop()
    return
  end
  self.maxSpeed = Mini.Vec3(self.actionCfg.angleX * face / self.maxRunTime, self.actionCfg.angleY * face / self.maxRunTime, self.actionCfg.angleZ * face / self.maxRunTime)
  self.angleDiff = self.angleDiff or Mini.Vec3(self.actionCfg.angleX * face / 2, self.actionCfg.angleY * face / 2, self.actionCfg.angleZ * face / 2)
  local t2 = self.maxRunTime
  self.acceleration = Mini.Vec3(-self.maxSpeed.x / t2, -self.maxSpeed.y / t2, -self.maxSpeed.z / t2)
  self.speed = self.speed or Mini.Vec3(self.maxSpeed.x, self.maxSpeed.y, self.maxSpeed.z)
  self.runTime = self.runTime or 0
  self.oldSpeed = self.oldSpeed or Mini.Vec3(0, 0, 0)
  if self.isCanChange == nil then
    self.isCanChange = true
  end
  if self.isCanChange == false then
    self.acceleration.x = -self.acceleration.x
    self.acceleration.y = -self.acceleration.y
    self.acceleration.z = -self.acceleration.z
  end
end

function ActionPendulum:OnOneCycleStop()
  self.angleDiff = nil
  self.runTime = 0
  self.isCanChange = true
  self.speed = nil
  if self.oldSpeed then
    self.oldSpeed.x = 0
    self.oldSpeed.y = 0
    self.oldSpeed.z = 0
  end
end

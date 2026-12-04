local ActionCircle = UGCClass("ActionCircle", UGCClassList.ActionBase)

function ActionCircle:Init()
end

function ActionCircle:OnSave()
  local data = {}
  if self.runTime then
    data.t = self.runTime
  end
  if self.angleDiff then
    data.dis = Mini.Vec3.Serialize(self.angleDiff)
  end
  return data
end

function ActionCircle:OnLoad(data)
  if data then
    if data.t then
      self.runTime = data.t
    end
    if data.dis then
      self.angleDiff = Mini.Vec3.UnSerialize(data.dis)
    end
    if self.runTime then
      return true
    end
  end
  return false
end

function ActionCircle:OnActionUpdate(dt)
  if self.runTime + dt < self.maxRunTime then
    self.runTime = self.runTime + dt
    self:Rotation(self.speed.x * dt, self.speed.y * dt, self.speed.z * dt)
  else
    self:Rotation(self.angleDiff.x, self.angleDiff.y, self.angleDiff.z)
    self:OnFinish(dt + self.runTime - self.maxRunTime, self.actionDif)
  end
end

function ActionCircle:Rotation(x, y, z)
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
  if x == 0 and y == 0 and z == 0 then
    return
  end
  if self.isLocal then
    self.gameObject:SetLocalAroundPosition(x, y, z, self.center.x, self.center.y, self.center.z)
  else
    self.gameObject:SetRotationAroundPosition(x, y, z, self.center.x, self.center.y, self.center.z)
  end
end

function ActionCircle:OnStart()
  local face = 1
  if self.isBack then
    face = -1
  end
  self.maxRunTime = self.actionCfg.runTime
  if self.maxRunTime < 0.01 then
    self:Stop()
    return
  end
  local dif = {
    x = self.actionCfg.angleX * face,
    y = self.actionCfg.angleY * face,
    z = self.actionCfg.angleZ * face
  }
  self.angleDiff = self.angleDiff or Mini.Vec3(dif.x, dif.y, dif.z)
  self.actionDif = {rotation = dif}
  if self.maxRunTime > 0 then
    self.speed = Mini.Vec3(self.actionCfg.angleX * face / self.maxRunTime, self.actionCfg.angleY * face / self.maxRunTime, self.actionCfg.angleZ * face / self.maxRunTime)
  else
    self.speed = Mini.Vec3(0, 0, 0)
  end
  self.runTime = self.runTime or 0
end

function ActionCircle:OnOneCycleStop()
  self.angleDiff = nil
  self.runTime = nil
end

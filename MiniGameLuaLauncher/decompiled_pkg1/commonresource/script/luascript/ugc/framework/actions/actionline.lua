local ActionLine = UGCClass("ActionLine", UGCClassList.ActionBase)

function ActionLine:Init()
end

function ActionLine:OnSave()
  local data = {}
  if self.runTime then
    data.t = self.runTime
  end
  if self.moveAllDis then
    data.dis = Mini.Vec3.Serialize(self.moveAllDis)
  end
  return data
end

function ActionLine:OnLoad(data)
  if data then
    if data.t then
      self.runTime = data.t
    end
    if data.dis then
      self.moveAllDis = Mini.Vec3.UnSerialize(data.dis)
    end
    if self.runTime then
      return true
    end
  end
  return false
end

local mathTb = math

function ActionLine:OnActionUpdate(dt)
  if self.runTime + dt < self.maxRunTime then
    self.runTime = self.runTime + dt
    self:Move(self.speed.x * dt, self.speed.y * dt, self.speed.z * dt)
  else
    self:Move(self.moveAllDis.x, self.moveAllDis.y, self.moveAllDis.z)
    self:OnFinish(dt + self.runTime - self.maxRunTime, self.actionDif)
  end
end

function ActionLine:Move(x, y, z)
  local tmp = 0
  if x ~= 0 then
    tmp = x + self.moveDis.x
    x = mathTb.floor(tmp)
    self.moveDis.x = tmp - x
  end
  if y ~= 0 then
    tmp = y + self.moveDis.y
    y = mathTb.floor(tmp)
    self.moveDis.y = tmp - y
  end
  if z ~= 0 then
    tmp = z + self.moveDis.z
    z = mathTb.floor(tmp)
    self.moveDis.z = tmp - z
  end
  self.moveAllDis.x = self.moveAllDis.x - x
  self.moveAllDis.y = self.moveAllDis.y - y
  self.moveAllDis.z = self.moveAllDis.z - z
  if self.isLocal then
    local pos = self.gameObject:GetPosition()
    self.gameObject:SetPosition(pos.x + x, pos.y + y, pos.z + z)
  else
    local pos = self.gameObject:GetWorldPosition()
    self.gameObject:SetWorldPosition(pos.x + x, pos.y + y, pos.z + z)
  end
end

function ActionLine:OnStart()
  local face = 1
  if self.isBack then
    face = -1
  end
  self.maxRunTime = self.actionCfg.runTime
  if self.maxRunTime < 0.01 then
    self:Stop()
    return
  end
  self.speed = Mini.Vec3(self.actionCfg.speedX * face, self.actionCfg.speedY * face, self.actionCfg.speedZ * face)
  local dif = {
    x = mathTb.floor(self.speed.x * self.maxRunTime),
    y = mathTb.floor(self.speed.y * self.maxRunTime),
    z = mathTb.floor(self.speed.z * self.maxRunTime)
  }
  self.moveAllDis = self.moveAllDis or Mini.Vec3(dif.x, dif.y, dif.z)
  self.actionDif = {pos = dif}
  self.runTime = self.runTime or 0
  self.moveDis = {
    x = 0,
    y = 0,
    z = 0
  }
end

function ActionLine:OnOneCycleStop()
  self.moveDis = nil
  self.runTime = nil
  self.moveAllDis = nil
end

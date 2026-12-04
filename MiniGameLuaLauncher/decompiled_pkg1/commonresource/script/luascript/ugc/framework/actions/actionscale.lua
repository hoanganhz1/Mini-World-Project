local ActionScale = UGCClass("ActionScale", UGCClassList.ActionBase)

function ActionScale:Init()
end

function ActionScale:OnSave()
  local data = {}
  if self.runTime then
    data.t = self.runTime
  end
  if self.allDis then
    data.dis = Mini.Vec3.Serialize(self.allDis)
  end
  return data
end

function ActionScale:OnLoad(data)
  if data then
    if data.t then
      self.runTime = data.t
    end
    if data.dis then
      self.allDis = Mini.Vec3.UnSerialize(data.dis)
    end
    if self.runTime then
      return true
    end
    self.isLoad = true
  end
  return false
end

function ActionScale:OnActionUpdate(dt)
  if self.runTime + dt < self.maxRunTime then
    self.runTime = self.runTime + dt
    self:Scale(self.speed.x * dt, self.speed.y * dt, self.speed.z * dt)
  else
    self:Scale(self.allDis.x, self.allDis.y, self.allDis.z)
    self:OnFinish(dt + self.runTime - self.maxRunTime, self.actionDif)
  end
end

function ActionScale:Scale(x, y, z)
  self.allDis.x = self.allDis.x - x
  self.allDis.y = self.allDis.y - y
  self.allDis.z = self.allDis.z - z
  if self.isLocal then
    local scale = self.gameObject:GetScale()
    self.gameObject:SetScale(scale.x + x, scale.y + y, scale.z + z)
  else
    local scale = self.gameObject:GetWorldScale()
    self.gameObject:SetWorldScale(scale.x + x, scale.y + y, scale.z + z)
  end
end

function ActionScale:OnStart()
  local face = 1
  if self.isBack then
    face = -1
  end
  self.maxRunTime = self.actionCfg.runTime
  if self.maxRunTime < 0.01 then
    self:Stop()
    return
  end
  local dif
  if self.actionCfg.actionType == Mini.Action.ActionType.ScaleAll then
    local sp = self.actionCfg.scale * face / self.maxRunTime
    self.speed = Mini.Vec3(sp, sp, sp)
    dif = {
      x = self.actionCfg.scale * face,
      y = self.actionCfg.scale * face,
      z = self.actionCfg.scale * face
    }
  else
    self.speed = Mini.Vec3(self.actionCfg.scaleX * face / self.maxRunTime, self.actionCfg.scaleY * face / self.maxRunTime, self.actionCfg.scaleZ * face / self.maxRunTime)
    dif = {
      x = self.actionCfg.scaleX * face,
      y = self.actionCfg.scaleY * face,
      z = self.actionCfg.scaleZ * face
    }
  end
  self.allDis = self.allDis or Mini.Vec3(dif.x, dif.y, dif.z)
  self.actionDif = {scale = dif}
  self.runTime = self.runTime or 0
end

function ActionScale:OnOneCycleStop()
  self.runTime = nil
  self.allDis = nil
end

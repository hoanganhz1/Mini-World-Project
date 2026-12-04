local ActionPath = UGCClass("ActionPath", UGCClassList.ActionBase)

function ActionPath:Init()
end

function ActionPath:OnSave()
  local data = {}
  data.index = self.movePointIndex
  if self.runTime then
    data.t = self.runTime
  end
  if self.moveAllDis then
    data.dis = Mini.Vec3.Serialize(self.moveAllDis)
  end
  return data
end

function ActionPath:OnLoad(data)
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
    self.movePointIndex = data.index
    self.isLoad = true
  end
  return false
end

function ActionPath:OnActionUpdate(dt)
  if self.runTime + dt < self.maxRunTime then
    self.runTime = self.runTime + dt
    self:Move(self.speed.x * dt, self.speed.y * dt, self.speed.z * dt)
  else
    self:Move(self.moveAllDis.x, self.moveAllDis.y, self.moveAllDis.z)
    self:MoveEnd(dt + self.runTime - self.maxRunTime)
  end
end

local mathTb = math

function ActionPath:Move(x, y, z)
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

function ActionPath:OnStart()
  if not self.actionCfg.paths or self.actionCfg.paths:Size() == 0 then
    self:Stop()
    return
  end
  if not self.isLoad then
    self.movePointIndex = 1
    if self.isBack then
      self.movePointIndex = self.actionCfg.paths:Size()
    end
  end
  self:StartPoint(self.movePointIndex)
  self.isLoad = false
end

function ActionPath:StartPoint(index, timeLeft)
  local cfg = self.actionCfg.paths[index]
  if index == 0 then
    local dis = {
      x = 0,
      y = 0,
      z = 0
    }
    for i = 1, self.actionCfg.paths:Size() do
      if self.actionCfg.paths[i] then
        local p = self.actionCfg.paths[i].pos
        if p then
          dis.x = dis.x - p.x
          dis.y = dis.y - p.y
          dis.z = dis.z - p.z
        end
      end
    end
    cfg = {
      time = self.actionCfg.toFistTime,
      pos = dis
    }
  end
  if not cfg then
    self:Stop()
    return
  end
  local face = 1
  if self.isBack then
    face = -1
  end
  local inv = cfg.pos
  local runTime = cfg.time
  if runTime == nil or inv == nil or runTime < 0.01 then
    self:Stop()
    return
  end
  self.maxRunTime = runTime
  self.speed = Mini.Vec3(inv.x * face / runTime, inv.y * face / runTime, inv.z * face / runTime)
  self.moveAllDis = self.moveAllDis or Mini.Vec3(inv.x * face, inv.y * face, inv.z * face)
  self.runTime = self.runTime or 0
  self.moveDis = {
    x = 0,
    y = 0,
    z = 0
  }
  if timeLeft then
    self:OnActionUpdate(timeLeft)
  end
end

function ActionPath:MoveEnd(timeLeft)
  self.targetPos = nil
  if self.movePointIndex == self.actionCfg.paths:Size() and not self.isBack then
    local dis
    if self.actionCfg.isLoop and self.actionCfg.paths then
      if self.actionCfg.goBackType == Mini.Action.GoBackType.GoToBegin then
        self.movePointIndex = 0
        self.runTime = 0
        self.moveAllDis = nil
        self:StartPoint(0, timeLeft)
        return
      end
      if self.actionCfg.goBackType == Mini.Action.GoBackType.ToBeginNow then
        dis = {
          x = 0,
          y = 0,
          z = 0
        }
        for i = 1, self.actionCfg.paths:Size() do
          if self.actionCfg.paths[i] then
            local p = self.actionCfg.paths[i].pos
            if p then
              dis.x = dis.x + p.x
              dis.y = dis.y + p.y
              dis.z = dis.z + p.z
            end
          end
        end
      end
    end
    self:OnFinish(timeLeft, {pos = dis})
  elseif self.movePointIndex == 1 and self.isBack or self.movePointIndex == 0 then
    self:OnFinish(timeLeft)
  else
    if self.isBack then
      self.movePointIndex = self.movePointIndex - 1
    else
      self.movePointIndex = self.movePointIndex + 1
    end
    self.runTime = 0
    self.moveAllDis = nil
    self:StartPoint(self.movePointIndex, timeLeft)
  end
end

function ActionPath:OnOneCycleStop()
  self.moveDis = nil
  self.runTime = nil
  self.moveAllDis = nil
end

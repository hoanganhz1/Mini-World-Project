local MobDemo = ComponentClass("MobDemo")

function MobDemo:Init()
  self.interactVal = 0
end

function MobDemo:OnStart()
  MiniLog("MobDemo init")
  self:DoTaskInTime(function()
  end, 5)
  self:DoPeriodicTask(function()
  end, 1)
  self:AddEvent(SysEvent.PlayerClickBlock, function(...)
    MiniLog("PlayerClickBlock=========================")
  end)
end

function MobDemo:OnTick(dt)
end

function MobDemo:OnUpdate(dt)
end

function MobDemo:OnDestroy()
  MiniLog("MobDemo OnDestroy")
end

function MobDemo:OnInteract(...)
  for i, j in pairs({
    ...
  }) do
    MiniLog("MOB OnInteract=========================", j)
  end
  local getVal = self.script:GetAttribute("interactVal")
  if getVal then
    MiniLog("MOB OnInteract getVal interactVal", getVal)
  else
    MiniLog("MOB OnInteract not getVal interactVal")
    self.script:AddAttribute("interactVal", Sandbox.Enum.AttributeType.Number)
  end
  self.interactVal = self.interactVal + 1
  MiniLog("MOB OnInteract interactVal", self.interactVal)
  self.script:SetAttribute("interactVal", self.interactVal)
end

function MobDemo:OnAttacked(...)
  MiniLog("MOB OnAttacked=========================")
end

function MobDemo:OnDie(...)
  MiniLog("MOB OnDie=========================")
end

function MobDemo:OnCollide(...)
  MiniLog("MOB OnCollide=========================")
end

function MobDemo:OnEnterWorld(...)
  MiniLog("MOB OnEnterWorld=========================")
end

function MobDemo:OnLeaveWorld(...)
  MiniLog("MOB OnLeaveWorld=========================")
end

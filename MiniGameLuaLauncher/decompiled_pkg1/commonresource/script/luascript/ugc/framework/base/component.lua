Component = {}

function Component:Init()
  self.isEnable = true
  self.isValid = true
end

function Component:GetName()
  return self.name
end

function Component:GetGameObject()
  return self.gameObject
end

function Component:IsValid()
  return self.isValid
end

function Component:SetIsValid(flag)
  self.isValid = flag
end

function Component:IsEnable()
  return self.isEnable
end

function Component:SetEnable(flag)
  self.isEnable = flag
  self.gameObject:SetTaskIsPauseByTag(self.__className_, not flag)
end

function Component:PushActorEvent(event, ...)
  if self.gameObject and event then
    self.gameObject:PushActorEvent(event, ...)
  end
end

function Component:PushEvent(event, ...)
  if self.gameObject and event then
    self.gameObject:PushEvent(event, ...)
  end
end

function Component:PushEventAsync(event, ...)
  if self.gameObject and event then
    self.gameObject:PushEventAsync(event, ...)
  end
end

function Component:AddEvent(event, fn)
  if self.gameObject and fn then
    self.gameObject:AddEvent(event, fn, self)
    return fn
  end
end

function Component:AddTriggerEvent(event, fn)
  if event and fn and self.gameObject then
    self.gameObject:AddTriggerEvent(event, fn, self)
    return fn
  end
end

function Component:AddActorEvent(event, fn)
  if event and fn and self.gameObject then
    self.gameObject:AddActorEvent(event, fn, self)
    return fn
  end
end

function Component:RemoveEvent(event, fn)
  if self.gameObject and fn then
    self.gameObject:RemoveEvent(event, fn)
  end
end

function Component:DoTaskInTime(fn, time)
  if self.gameObject and fn and time then
    return self.gameObject:DoTaskInTime(self, self:handler(self, fn), time)
  end
end

function Component:DoPeriodicTask(fn, time, delayTime, num)
  if self.gameObject and fn and time then
    return self.gameObject:DoPeriodicTask(self, self:handler(self, fn), time, delayTime, num)
  end
end

function Component:AddComponent(name)
  if self.gameObject then
    return self.gameObject:AddComponent(name)
  end
end

function Component:RemoveComponent(name)
  if self.gameObject then
    self.gameObject:RemoveComponent(name)
  end
end

function Component:GetComponent(name)
  if self.gameObject then
    return self.gameObject:GetComponent(name)
  end
end

function Component:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function Component:IsParamType(value, pType)
  if type(value) == "table" and pType and value.__className_ == pType.__className_ then
    return true
  end
  return false
end

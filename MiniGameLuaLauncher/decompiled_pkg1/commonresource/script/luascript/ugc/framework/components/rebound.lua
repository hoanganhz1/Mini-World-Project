local Rebound = ComponentClass("Rebound")
Rebound.displayName = "\229\143\141\229\188\185\231\187\132\228\187\182"
Rebound.propertys = {
  speed = {
    type = Mini.Number,
    format = "%.0f",
    default = 100,
    minValue = 0,
    maxValue = 500,
    displayName = UGCTools.GetS(300533)
  }
}

function Rebound:Init(data)
end

function Rebound:OnStart()
  local script = self.gameObject:GetScriptComponet()
  if script then
    script:SetIsRebound(true)
  end
  self.speed = self.speed or 100
  self:AddActorEvent(ObjectEvent.OnCollide, self.OnCollide)
end

function Rebound:OnDestroy(isRemove)
  if isRemove then
    local script = self.gameObject:GetScriptComponet()
    if script then
      script:SetIsRebound(false)
    end
  end
end

function Rebound:OnCollide(event, target, isTrigger, isEnter, point, normal, impulse)
  if not target or not normal then
    return
  end
  if isTrigger then
  elseif isEnter and normal and not target:isDead() then
    target:setMotionChange(Rainbow.Vector3f(normal.x * self.speed, normal.y * self.speed, normal.z * self.speed))
  end
end

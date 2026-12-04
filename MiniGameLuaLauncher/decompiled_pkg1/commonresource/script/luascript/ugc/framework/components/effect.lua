local Effect = ComponentClass("Effect")
Effect.displayName = UGCTools.GetS(307044)
Effect.propertys = {
  particleId = {
    type = Mini.Number,
    style = ComponentUIStyle.Effect,
    displayName = UGCTools.GetS(307044),
    tips = "tips",
    sort = 1,
    Get = function(self)
      return self:GetParticleId()
    end,
    Set = function(self, value)
      self:SetParticleId(value)
    end
  },
  isLoop = {
    type = Mini.Bool,
    displayName = UGCTools.GetS(307046),
    sort = 2,
    Get = function(self)
      return self:GetIsLoop()
    end,
    Set = function(self, value)
      self:SetIsLoop(value)
    end
  }
}

function Effect:Init(data)
  self._isStart = false
  self._effectCmp = self.gameObject:CreateComponentByFactory("EffectComponent")
end

function Effect:OnStart()
  self._isStart = true
  if self._particleId then
    self:SetParticleId(self._particleId)
  end
end

function Effect:OnDestroy()
  if self._effectCmp then
    self._effectCmp:StopEffectParticle()
    self.gameObject:RemoveComponentCC(self._effectCmp)
    self._effectCmp = nil
  end
end

function Effect:GetParticleId()
  return self._particleId
end

function Effect:SetParticleId(value)
  if type(value) == "number" then
    self._particleId = value
    if self._effectCmp then
      self._effectCmp:SetParticleId(self._particleId)
    end
  end
end

function Effect:GetIsLoop()
  return self._isLoop
end

function Effect:SetIsLoop(value)
  if type(value) == "boolean" then
    self._isLoop = value
    if self._effectCmp then
      self._effectCmp:SetIsLoop(self._isLoop)
    end
  end
end

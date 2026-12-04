m_IsInWaterLastTick = false
m_owner = nil

function playEnterWaterSound()
  print("[zain]: InWaterComponent playEnterWaterSound")
  if m_owner then
    local locomotion = m_owner:getLocoMotion()
    if not locomotion then
      return
    end
    local pos = locomotion:getPosition()
    local world = m_owner:getWorld()
    if world then
      local effectMgr = world:getEffectMgr()
      if effectMgr then
        effectMgr:playSound(pos, "env.splash", 1, 1)
        effectMgr:playParticleEffectAsync("particles/1024.ent", pos, 40)
        effectMgr:playParticleEffectAsync("particles/1025.ent", pos, 40)
      end
    end
  end
end

function script.Event.OnEnterWater(context)
  print("[zain]: InWaterComponent onEnterWater")
end

function script.Event.OnEnterWorld(context)
  print("[zain]: InWaterComponent script.Event.OnEnterWorld ")
  local this = tolua.cast(script.this, "ActorComponentBase")
  m_owner = this:GetOwnerActor()
  m_IsInWaterLastTick = m_owner:isInWater()
  return true
end

function script.Event.OnLeaveWorld(context)
  print("[zain]: InWaterComponent script.Event.OnLeaveWorld ")
  m_owner = nil
end

function script.Event.OnTick(context)
  if not m_owner then
    return
  end
  if not m_IsInWaterLastTick and m_owner:isInWater() and not m_owner:isDead() then
    script.Emit("OnEnterWater", MNSandbox.SandboxContext(script.this))
  end
  m_IsInWaterLastTick = m_owner:isInWater()
end

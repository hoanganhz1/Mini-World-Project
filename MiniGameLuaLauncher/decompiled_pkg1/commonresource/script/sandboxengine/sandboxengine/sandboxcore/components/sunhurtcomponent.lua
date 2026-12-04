m_canPlaySunHurtEffet = false
m_SunHurt = false
m_SunFleeTick = math.random(50, 100)
m_owner = nil

local function _goDead(actor)
  if ActorComponentCallModule(actor, "RiddenComponent", "isRiding") then
    ActorComponentCallModule(actor, "RiddenComponent", "mountActor", NULL)
  end
  actor:setNeedClear(40)
end

function updateSunHurt()
  if not m_owner then
    return
  end
  local pWorld = m_owner:getWorld()
  local locoMotion = m_owner:getLocoMotion()
  if not pWorld or not locoMotion then
    return
  end
  if m_owner:needClear() or not pWorld:isDaytime() then
    return
  end
  local bright = locoMotion:getBrightness()
  if bright and 0.5 < bright then
    m_SunFleeTick = m_SunFleeTick - 1
    if m_SunFleeTick < 0 then
      _goDead()
    end
  end
end

function script.Event.OnEnterWorld(context)
  local this = tolua.cast(script.this, "ActorComponentBase")
  m_owner = this:GetOwnerActor()
  return true
end

function script.Event.sunhurt_set(context)
  m_SunHurt = context.GetData_Bool()
end

function script.Event.sunhurt_get(context)
  return m_SunHurt
end

function script.Event.OnTick(context)
  if m_SunHurt then
    updateSunHurt()
  end
end

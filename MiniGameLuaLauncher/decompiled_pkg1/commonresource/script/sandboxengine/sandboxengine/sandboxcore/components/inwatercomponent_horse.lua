script.Super = "sandboxengine/sandboxengine/sandboxcore/components/InWaterComponent.lua"

function script.Event.OnEnterWater(context)
  print("[zain]: InWaterComponent_horse onEnterWater")
  local owner = tolua.cast(m_owner, "ActorHorse")
  if not owner or not owner:isUseSwimSpeed() then
    return
  end
  local locomotion = owner:getLocoMotion()
  if not locomotion then
    return
  end
  if owner:hasWaterSkill(2) then
    locomotion.m_Motion.y = 1
  end
  playEnterWaterSound()
end

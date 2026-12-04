local MAX_HORSE_CHARGE = 80
local m_iDragonFlyHeight, m_bDragonFlyIsFly, m_iDragonFlyState, m_horse
local m_skillId = 57
local m_skillvals

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
  m_iDragonFlyHeight = 0
  m_iDragonFlyState = 0
  m_bDragonFlyIsFly = false
end

function script.Event.OnTick()
  if m_horse == nil then
    return false
  end
  local locaMotion = m_horse:getLocoMotion()
  local curCharge = m_horse:getCurCharge()
  if m_iDragonFlyState == 1 then
    local charge = MAX_HORSE_CHARGE - 1
    charge = charge - 4 * m_skillvals[6]
    if locaMotion:getOnGround() and (curCharge <= charge or m_bDragonFlyIsFly == false) then
      m_iDragonFlyState = 0
      m_bDragonFlyIsFly = false
    end
    if curCharge <= 0 then
      m_bDragonFlyIsFly = false
      m_iDragonFlyState = 0
      m_horse:setCurCharge(0)
      ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffectByName", "screw_fly")
    elseif m_bDragonFlyIsFly then
      m_horse:setCurCharge(curCharge - m_skillvals[6])
    end
    
    local function func()
      local locaMotion = m_horse:getLocoMotion()
      if m_bDragonFlyIsFly then
        local x, y, z = locaMotion:getMotion(0, 0, 0)
        if 0 < m_horse:getCurCharge() then
          m_horse:setMotionChange(x, m_skillvals[0], z)
        else
          m_horse:setMotionChange(x, m_skillvals[1], z)
        end
      end
      m_horse:toDoMoveStep()
      local x, y, z = m_horse:getPosition(0, 0, 0)
      if y >= m_iDragonFlyHeight and m_bDragonFlyIsFly then
        m_horse:setPosition(x, m_iDragonFlyHeight, z)
      end
    end
    
    func()
  elseif m_iDragonFlyState == 0 and locaMotion:getOnGround() then
    if curCharge > MAX_HORSE_CHARGE then
      m_horse:setCurCharge(MAX_HORSE_CHARGE)
    elseif curCharge < MAX_HORSE_CHARGE then
      m_horse:setCurCharge(curCharge + m_skillvals[5])
    end
  end
  m_horse:checkBindPlayer(false)
  m_horse:RefreshRiddenActor()
  return true
end

function script.Event.OnStartCharge()
  local charge = m_horse:getCurCharge()
  local x, y, z = m_horse:getPosition(0, 0, 0)
  if m_iDragonFlyState == 0 and charge == MAX_HORSE_CHARGE then
    m_iDragonFlyState = 1
    if m_skillvals ~= nil then
      m_iDragonFlyHeight = y + m_skillvals[4]
      m_bDragonFlyIsFly = true
      ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffectByName", "screw_fly")
      ActorComponentCallModule(m_horse, "SoundComponent", "playLoopSound", 0, "ent.4510.attack1")
    end
  elseif m_iDragonFlyState == 1 and m_bDragonFlyIsFly == false then
    if y < m_iDragonFlyHeight then
      m_iDragonFlyHeight = y
    end
    m_bDragonFlyIsFly = true
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffectByName", "screw_fly")
    ActorComponentCallModule(m_horse, "SoundComponent", "playLoopSound", 0, "ent.4510.attack1")
  end
  return true
end

function script.Event.OnEndCharge()
  m_bDragonFlyIsFly = false
  ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffectByName", "screw_fly")
  ActorComponentCallModule(m_horse, "SoundComponent", "playLoopSound", -1, "")
  return true
end

function script.Event.OnUpdateHorseBodyAnim(context)
  if m_iDragonFlyState == 1 and m_bDragonFlyIsFly then
    return 30
  end
  return -1
end

function script.Event.OnUpdateRiddenBodyAnim(context)
  return 0
end

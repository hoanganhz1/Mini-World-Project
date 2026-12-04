local m_horse
local m_fDragonFlyBoneHeight = 0

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_fDragonFlyBoneHeight = 0
end

function script.Event.OnUpdate(context)
  if m_horse == nil then
    return
  end
  local ridden = m_horse:getRiddenByActor()
  if ridden and ridden:getBody() then
    local body = m_horse:getBody()
    local x, y, z = m_horse:getLocoMotion():getFramePos(0, 0, 0)
    y = y + m_fDragonFlyBoneHeight * 10
    body:setPosition(x, y, z)
  end
  return true
end

function script.Event.OnSetRiddenByActor(context)
  local actor = context:GetParamData().actor
  m_fDragonFlyBoneHeight = 0
  if not actor then
    ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffectByName", "screw_fly")
    ActorComponentCallModule(m_horse, "SoundComponent", "playLoopSound", -1, "")
  end
  return true
end

function script.Event.OnGetRiddenBindPos(context)
  local actor = context:GetParamData().actor
  if actor == nil or actor:getBody() == nil then
    return {
      x = 0,
      y = 0,
      z = 0
    }
  end
  local x1, y1, z1 = m_horse:getBody():getBindPointPos(200, 0, 0, 0)
  if m_fDragonFlyBoneHeight < 5 then
    m_fDragonFlyBoneHeight = m_fDragonFlyBoneHeight + 1
    if 4 < m_fDragonFlyBoneHeight then
      local x2, y2, z2 = actor:getBody():getBindPointPos(106, 0, 0, 0)
      m_fDragonFlyBoneHeight = y2 - y1 + 35
      if m_fDragonFlyBoneHeight < 100 then
        m_fDragonFlyBoneHeight = 1
      end
    end
  end
  return {
    x = x1,
    y = y1 - m_fDragonFlyBoneHeight,
    z = z1
  }
end

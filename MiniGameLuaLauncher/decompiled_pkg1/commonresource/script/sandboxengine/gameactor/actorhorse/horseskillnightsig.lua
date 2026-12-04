local m_horse
local m_skillId = 140
local m_skillvals, m_player
local m_lightVal = 10

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_def = m_horse:getHorseDef()
  if m_skillvals == nil then
    m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
    if m_skillvals[1] then
      m_lightVal = m_skillvals[1]
    end
  end
  return true
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
  return true
end

function script.Event.OnTick(context)
  m_horse:RefreshRiddenActor()
  return true
end

function script.Event.OnStartCharge(context)
  return true
end

function script.Event.OnEndCharge(context)
  return true
end

function script.Event.OnSetRiddenByActor(context)
  local acotr = context:GetParamData().actor
  local idx = context:GetParamData().idx
  return true
end

function script.Event.OnUpdateHorseBodyAnim(context)
  return -1
end

function script.Event.OnUpdateRiddenBodyAnim(context)
  return -1
end

function script.Event.OnGetRiddenBindPos(context)
  local actor = context:GetParamData().actor
  return {
    x = 0,
    y = 0,
    z = 0
  }
end

local function dismounted()
  if m_horse == nil then
    return
  end
  ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "Light140")
  if CurWorld and CurWorld:isRemoteMode() then
    local params = {
      objid = m_horse:getObjId(),
      effect = "Light140",
      isplay = 0
    }
    SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.BUZZ.HORSE_SKILL_PLAY_EFFECT_TOHOST, params)
  end
  if m_player then
    m_player:getLivingAttrib():removeBuff(16)
  end
end

function script.Event.OnHorseMounted(context)
  m_player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
  if m_player then
    local livAtr = m_player:getLivingAttrib()
    if CurMainPlayer then
      local light = CurMainPlayer:getBlockLight()
      if light < m_lightVal then
        if not livAtr:hasBuff(16) then
          livAtr:addBuff(16, 5)
          ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Light140")
          if CurWorld and CurWorld:isRemoteMode() then
            local params = {
              objid = m_horse:getObjId(),
              effect = "Light140",
              isplay = 1
            }
            SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.BUZZ.HORSE_SKILL_PLAY_EFFECT_TOHOST, params)
          end
        end
      elseif livAtr:hasBuff(16) then
        dismounted()
      end
    end
  end
end

function script.Event.OnHorseDismounted(context)
  dismounted()
end

function script.Event.OnCheckBindPlayer(context)
  return true
end

function script.Event.OnGetFallHurtRate(context)
  return -1
end

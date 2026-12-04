local m_protal = {
  m_startTick = -1,
  m_markPosA = nil,
  m_markPosB = nil,
  m_markPosC = nil,
  m_markPosD = nil
}
local m_horse
local m_fSkillCD = 0
local m_skillStep = 0
local m_stayTick = 0
local m_transTimes = 0
local m_perTick = 0.05
local m_skillvals
local m_skillId = 159
local m_errorCode = {
  failMarkPos = 30751,
  tooFar = 30752,
  havePortal = 30753
}
local m_effect1, m_effect2

function script.Event.OnInit(context)
  m_horse = tolua.cast(context:GetParamData().horse, "ActorHorse")
  m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
  return true
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
  return true
end

local function checkInProtalPos(pos)
  local m_LocoMotion = m_horse:getLocoMotion()
  local curpos = m_LocoMotion:getPosition()
  for i = -1, 1 do
    for j = -1, 1 do
      local blockPosX, blockPosY, blockPosZ = CoordDivBlock(curpos.x + i * 100, curpos.y + 100, curpos.z + j * 100)
      if pos[1] == blockPosX and pos[2] == blockPosY and pos[3] == blockPosZ then
        return true
      end
    end
  end
  return false
end

local function checkSkillEnd()
  if m_transTimes >= m_skillvals[2] then
    m_protal.m_startTick = 0
    return true
  end
end

local function createPortEffect(path, posx, posy, posz, rotateYaw)
  return {
    startEffect = function()
      if CurWorld then
        CurWorld:getEffectMgr():playParticleEffectAsync(path, posx, posy, posz, -1, rotateYaw, 0, true, 0)
      end
    end,
    stopEffect = function()
      if CurWorld then
        CurWorld:stopParticleEffectOnPos(math.floor(posx / 100), math.floor(posy / 100), math.floor(posz / 100), path)
      end
    end
  }
end

local function endSkill()
  if m_effect1 then
    m_effect1.stopEffect()
    m_effect1 = nil
  end
  if m_effect2 then
    m_effect2.stopEffect()
    m_effect2 = nil
  end
  m_transTimes = 0
end

local function playLightEffect()
  ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Light159")
end

local function sendCountDownTips()
  local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
  if not player then
    return
  end
  local rest = tostring(3 - m_stayTick)
  
  local function sendtips()
    if player:hasUIControl() then
      ShowGameTips(rest)
    else
      local params = {countdown = rest}
      SandboxLuaMsg.sendToClient(player:getObjId(), _G.SANDBOX_LUAMSG_NAME.BUZZ.HORSE_SKILL_ERROR_CODE_TOCLIENT, params)
    end
  end
  
  if tostring(m_stayTick) == "0" then
    sendtips()
  elseif tostring(m_stayTick) == "1" then
    sendtips()
  elseif tostring(m_stayTick) == "2" then
    sendtips()
  end
end

function script.Event.OnTick(context)
  if m_protal.m_startTick > 0 then
    m_protal.m_startTick = m_protal.m_startTick - m_perTick
    if checkInProtalPos(m_protal.m_markPosB) then
      sendCountDownTips()
      m_stayTick = m_stayTick + m_perTick
      if 3 <= m_stayTick then
        local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
        if player then
          player:setPosition(BlockBottomCoord(m_protal.m_markPosC[1], m_protal.m_markPosC[2], m_protal.m_markPosC[3]))
        end
        local m_LocoMotion = m_horse:getLocoMotion()
        m_LocoMotion:setPosition(BlockBottomCoord(m_protal.m_markPosC[1], m_protal.m_markPosC[2], m_protal.m_markPosC[3]))
        m_transTimes = m_transTimes + 1
        playLightEffect()
        if checkSkillEnd() then
          endSkill()
        end
        m_stayTick = 0
      end
    elseif checkInProtalPos(m_protal.m_markPosD) then
      sendCountDownTips()
      m_stayTick = m_stayTick + m_perTick
      if 3 <= m_stayTick then
        local m_LocoMotion = m_horse:getLocoMotion()
        m_LocoMotion:setPosition(BlockBottomCoord(m_protal.m_markPosA[1], m_protal.m_markPosA[2], m_protal.m_markPosA[3]))
        local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
        if player then
          player:setPosition(BlockBottomCoord(m_protal.m_markPosA[1], m_protal.m_markPosA[2], m_protal.m_markPosA[3]))
        end
        playLightEffect()
        m_transTimes = m_transTimes + 1
        if checkSkillEnd() then
          endSkill()
        end
        m_stayTick = 0
      end
    else
      m_stayTick = 0
    end
    if m_protal.m_startTick <= 0 then
      endSkill()
      m_fSkillCD = m_skillvals[3]
    end
  elseif 0 < m_fSkillCD then
    m_fSkillCD = m_fSkillCD - m_perTick
    m_skillStep = 0
    if m_fSkillCD <= 0 then
      ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Star159")
    end
  end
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

function script.Event.OnHorseMounted(context)
  OnActorHorseMounted(true)
end

function script.Event.OnHorseDismounted(context)
  OnActorHorseMounted(false)
end

local function markPos()
  local m_LocoMotion = m_horse:getLocoMotion()
  local fdir = Yaw2FowardDir(m_LocoMotion.m_RotateYaw)
  local pos = m_LocoMotion:getPosition()
  local x, y, z = pos.x, pos.y, pos.z
  local aPos = {}
  local nextB = {}
  nextB.x = fdir.x * 200
  nextB.y = fdir.y * 200
  nextB.z = fdir.z * 200
  local bPos = {}
  aPos[1], aPos[2], aPos[3] = CoordDivBlock(x, y, z)
  bPos[1], bPos[2], bPos[3] = CoordDivBlock(x + nextB.x, y + nextB.y + 100, z + nextB.z)
  if aPos[1] == bPos[1] and aPos[2] == bPos[2] and aPos[3] == bPos[3] then
    return false
  end
  for i = -1, 1 do
    for j = -1, 1 do
      for k = 0, 2 do
        local world = m_horse:getWorld()
        if world:isBlockSolid(bPos[1] + i, bPos[2] + j, bPos[3] + k) then
          return false
        end
      end
    end
  end
  return true, aPos, bPos
end

local function getSqrtDistance(posA, posC)
  local a = posA[1] - posC[1]
  local b = posA[2] - posC[2]
  local c = posA[3] - posC[3]
  return a * a + b * b + c * c
end

local function sameArea(cPos, dPos)
  for i = -1, 1 do
    for j = -1, 1 do
      if m_protal.m_markPosB[1] + i == dPos[1] and dPos[2] == m_protal.m_markPosB[2] and dPos[3] == m_protal.m_markPosB[3] + j then
        return true
      end
      if m_protal.m_markPosB[1] + i == cPos[1] and cPos[2] == m_protal.m_markPosB[2] and cPos[3] == m_protal.m_markPosB[3] + j then
        return true
      end
    end
  end
  if m_protal.m_markPosA[1] == dPos[1] and dPos[2] == m_protal.m_markPosA[2] and dPos[3] == m_protal.m_markPosA[3] then
    return true
  end
  if m_protal.m_markPosA[1] == cPos[1] and cPos[2] == m_protal.m_markPosA[2] and cPos[3] == m_protal.m_markPosA[3] then
    return true
  end
  return false
end

local function sendStrid(strid)
  local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
  if not player then
    return true
  end
  if player:hasUIControl() then
    ShowGameTips(GetS(strid))
  else
    local params = {strid = strid}
    SandboxLuaMsg.sendToClient(player:getObjId(), _G.SANDBOX_LUAMSG_NAME.BUZZ.HORSE_SKILL_ERROR_CODE_TOCLIENT, params)
  end
  return false
end

function script.Event.OnUseSkill(context)
  if 0 < m_fSkillCD then
    return false
  end
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_skillStep == 0 then
    local result, aPos, bPos = markPos()
    if result then
      local curPos = m_horse:getPosition()
      local m_LocoMotion = m_horse:getLocoMotion()
      local fdir = Yaw2FowardDir(m_LocoMotion.m_RotateYaw)
      local bposx, bposy, bposz = BlockCenterCoord(CoordDivBlock(curPos.x + fdir.x * 250, curPos.y, curPos.z + fdir.z * 250))
      m_effect1 = createPortEffect("particles/Delivery158.ent", bposx, bposy, bposz, m_LocoMotion.m_RotateYaw)
      m_effect1.startEffect()
      m_protal.m_markPosA = aPos
      m_protal.m_markPosB = bPos
      m_skillStep = 1
      ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffectByName", "Star159")
    else
      sendStrid(m_errorCode.failMarkPos)
    end
  elseif m_skillStep == 1 then
    local result, cPos, dPos = markPos()
    if result then
      if getSqrtDistance(m_protal.m_markPosA, cPos) >= m_skillvals[0] * m_skillvals[0] then
        sendStrid(m_errorCode.tooFar)
        return false
      end
      if sameArea(cPos, dPos) then
        sendStrid(m_errorCode.havePortal)
        return false
      end
      local curPos = m_horse:getPosition()
      local m_LocoMotion = m_horse:getLocoMotion()
      local fdir = Yaw2FowardDir(m_LocoMotion.m_RotateYaw)
      local bposx, bposy, bposz = BlockCenterCoord(CoordDivBlock(curPos.x + fdir.x * 250, curPos.y, curPos.z + fdir.z * 250))
      m_effect2 = createPortEffect("particles/Delivery159.ent", bposx, bposy, bposz, m_LocoMotion.m_RotateYaw)
      m_effect2.startEffect()
      m_protal.m_markPosC = cPos
      m_protal.m_markPosD = dPos
      m_skillStep = 2
      m_protal.m_startTick = m_skillvals[1]
    else
      sendStrid(m_errorCode.failMarkPos)
    end
  end
  return true
end

function script.Event.OnAttackedFrom(context)
  local atkdata = context:GetParamData().atkdata
  local attacker = context:GetParamData().attacker
  return -1
end

function script.Event.OnCheckBindPlayer(context)
  return false
end

function script.Event.OnDestroy(context)
  endSkill()
  return true
end

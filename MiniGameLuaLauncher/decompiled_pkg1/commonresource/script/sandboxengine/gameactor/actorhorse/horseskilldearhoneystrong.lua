local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 177
local m_skillvals
local m_buffLevel = 0
local m_addBuffLevel = 0
local m_def
local m_JumpHeight = 0

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_def = m_horse:getHorseDef()
  m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
  local minJumpHeight = m_def.MinJumpHeight
  local maxJumpHeight = m_def.MaxJumpHeight
  math.randomseed(os.time())
  m_JumpHeight = math.random(minJumpHeight, maxJumpHeight)
  return true
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
  return true
end

local function RefreshPlayerBuff(addLv)
  if addLv == m_buffLevel then
    return
  end
  local uin = m_horse:getAccountBindId()
  if addLv > m_buffLevel and CurMainPlayer and CurMainPlayer:getUin() == uin then
    ShowGameTipsWithoutFilter("\230\136\152\230\150\151\228\188\164\229\174\179\230\143\144\229\141\135\228\186\134\239\188\129")
  end
  local player = CurWorld:getActorMgr():findPlayerByUin(uin)
  local buffid1 = m_skillvals[5]
  local buffid2 = m_skillvals[6]
  player:getLivingAttrib():removeBuff(buffid1)
  player:getLivingAttrib():removeBuff(buffid2)
  if 0 < addLv then
    player:getLivingAttrib():addBuff(buffid1, addLv)
    player:getLivingAttrib():addBuff(buffid2, addLv)
  end
  m_buffLevel = addLv
end

function script.Event.OnTick()
  local m_Body = m_horse:getBody()
  if m_horse:getWorld() and m_Body and m_Body:isLoaded() then
    local uin = m_horse:getAccountBindId()
    local player = CurWorld:getActorMgr():findPlayerByUin(uin)
    if not player then
      return
    end
    local curHP = player:getLivingAttrib():getHP()
    if curHP <= tonumber(m_skillvals[0]) then
      m_addBuffLevel = 5
    elseif curHP > tonumber(m_skillvals[0]) and curHP <= tonumber(m_skillvals[1]) then
      m_addBuffLevel = 4
    elseif curHP > tonumber(m_skillvals[1]) and curHP <= tonumber(m_skillvals[2]) then
      m_addBuffLevel = 3
    elseif curHP > tonumber(m_skillvals[2]) and curHP <= tonumber(m_skillvals[3]) then
      m_addBuffLevel = 2
    elseif curHP > tonumber(m_skillvals[3]) and curHP <= tonumber(m_skillvals[4]) then
      m_addBuffLevel = 1
    else
      m_addBuffLevel = 0
    end
    RefreshPlayerBuff(m_addBuffLevel)
  end
  return true
end

function script.Event.OnStartCharge(context)
  return true
end

function script.Event.OnEndCharge(context)
  return true
end

function script.Event.OnUpdateRiddenBodyAnim(context)
  return -1
end

function script.Event.OnDestroy(context)
  RefreshPlayerBuff(0)
  return true
end

function script.Event.OnCheckBindPlayer(context)
  return false
end

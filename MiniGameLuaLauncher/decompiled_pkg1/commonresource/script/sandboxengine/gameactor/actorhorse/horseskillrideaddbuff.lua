local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 124
local m_skillvals
local GAME_TICK_TIME = 0.05
local m_ChargePeakTicks = 0
local BLOCK_SIZE = 100
local m_def
local m_JumpHeight = 0
local m_cdMaxIsShow = false
local MAX_RIDDEN_NUM = 4
local m_bIsShowingChargeEffect = false

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
  m_def = m_horse:getHorseDef()
  local minJumpHeight = m_def.MinJumpHeight
  local maxJumpHeight = m_def.MaxJumpHeight
  math.randomseed(os.time())
  m_JumpHeight = math.random(minJumpHeight, maxJumpHeight)
  m_cdMaxIsShow = false
  if m_skillId == 124 then
    ActorComponentCallModule(m_horse, "RiddenComponent", "setNumRiddenPos", 2)
  end
end

function script.Event.OnSetRiddenByActor(context)
  print("kekeke OnSetRiddenByActor")
  local actor = context:GetParamData().actor
  local idx = context:GetParamData().idx
  if not m_horse:getWorld():isRemoteMode() and m_skillId == 124 then
    if actor and 0 < idx then
      print("kekeke OnSetRiddenByActor addbuff")
      local buffid = math.floor(m_skillvals[0] / 1000)
      local lv = math.floor(m_skillvals[0] - buffid * 1000)
      m_horse:getLivingAttrib():addBuff(buffid, lv)
      ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Wings124")
    elseif not actor then
      print("kekeke OnSetRiddenByActor removebuff")
      local buffid = math.floor(m_skillvals[0] / 1000)
      m_horse:getLivingAttrib():removeBuff(buffid)
    end
  end
  return true
end

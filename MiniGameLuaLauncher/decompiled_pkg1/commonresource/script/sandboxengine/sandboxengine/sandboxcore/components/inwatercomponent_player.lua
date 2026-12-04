script.Super = "sandboxengine/sandboxengine/sandboxcore/components/InWaterComponent.lua"
m_player = nil
m_leaveWaterTimer = nil
m_enterWaterTimer = nil
m_onTickCallback = nil
m_enterWaterEffect = nil
m_leaveWaterEffect = nil
m_enterWaterTick = nil
m_leaveWaterTick = nil
UnRegTimer = nil

local function CheckMermaid()
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    return
  end
  if tolua.isnull(m_player) then
    UnRegTimer()
    if m_onTickCallback then
      threadpool:kick(m_onTickCallback)
      m_onTickCallback = nil
    end
    return
  end
  if not CurWorld then
    return
  end
  if m_player:isDead() then
    return
  end
  local skinId = m_player:getSkinID()
  local skinDef = RoleSkinCsv:get(skinId)
  local attr = m_player:getLivingAttrib()
  if skinDef and skinDef.Geniusbuff and CurWorld and not CurWorld:isRemoteMode() and not attr:hasBuff(skinDef.Geniusbuff / 1000, 1) and skinId == 324 then
    attr:addBuff(skinDef.Geniusbuff / 1000, 1)
  end
  if attr and attr:hasBuff(2004) and skinId ~= 324 then
    attr:removeBuff(2004)
  end
  if not (skinDef and skinDef.ChangeCondition) or skinDef.ChangeCondition == "" then
    return
  end
  local spiltData = split(skinDef.ChangeCondition, "_")
  local area = tonumber(spiltData[1])
  local toSkinId = tonumber(spiltData[2])
  local effect = skinDef.ChangeEffect
  if m_player:isInWater() then
    local x, y, z = 1, 1, 1
    x, y, z = m_player:getPosition(x, y, z)
    local blockid = CurWorld:getBlockID(CoordDivBlock(x, y, z))
    if blockid ~= BLOCK_FLOW_WATER and blockid ~= BLOCK_STILL_WATER then
      return
    end
    m_leaveWaterTick = nil
    if m_leaveWaterTimer then
      threadpool:kick(m_leaveWaterTimer)
      m_leaveWaterTimer = nil
      ActorComponentCallModule(m_player, "EffectComponent", "stopBodyEffectByName", m_leaveWaterEffect)
    end
    if area ~= 2 then
      return
    end
    if m_enterWaterTick ~= nil then
      if CommonUtil:getSystemTick() - m_enterWaterTick >= 660 and not m_enterWaterTimer then
        m_enterWaterEffect = effect
        ActorComponentCallModule(m_player, "EffectComponent", "playBodyEffectByName", m_enterWaterEffect)
        m_enterWaterTimer = threadpool:delay(skinDef.ChangeTime, function()
          local playerIndex = ComposePlayerIndex(1, 0, toSkinId)
          m_player:changePlayerModel(playerIndex, 0)
          standReportEvent("1003", "MINI_GAMEOPEN_GAME_1", "GameRoomChangeSkin", "change", {standby1 = skinId})
          m_enterWaterTimer = nil
        end)
      end
    else
      m_enterWaterTick = CommonUtil:getSystemTick()
    end
  else
    m_enterWaterTick = nil
    if m_enterWaterTimer then
      threadpool:kick(m_enterWaterTimer)
      m_enterWaterTimer = nil
      ActorComponentCallModule(m_player, "EffectComponent", "stopBodyEffectByName", m_enterWaterEffect)
    end
    if area ~= 1 then
      return
    end
    if m_leaveWaterTick then
      if CommonUtil:getSystemTick() - m_leaveWaterTick >= 500 and not m_leaveWaterTimer then
        m_leaveWaterEffect = effect
        ActorComponentCallModule(m_player, "EffectComponent", "playBodyEffectByName", m_leaveWaterEffect)
        m_leaveWaterTimer = threadpool:delay(skinDef.ChangeTime, function()
          local model = AccountManager:getRoleModel()
          local geniuslv = AccountManager:getAccountData():getGenuisLv(model)
          local playerIndex = ComposePlayerIndex(model, geniuslv, toSkinId)
          m_player:changePlayerModel(playerIndex, 0)
          standReportEvent("1003", "MINI_GAMEOPEN_GAME_1", "GameRoomChangeSkin", "change", {standby1 = skinId})
          m_leaveWaterTimer = nil
        end)
      end
    else
      m_leaveWaterTick = CommonUtil:getSystemTick()
    end
  end
end

local function Tick()
  CheckMermaid()
end

function UnRegTimer()
  if m_onTickCallback then
    threadpool:kick(Tick)
  end
end

function script.Event.OnInit(context)
  local this = tolua.cast(script.this, "ActorComponentBase")
  m_player = this:GetOwnerPlayer()
  local attr = m_player:getLivingAttrib()
  local skinId = m_player:getSkinID()
  local skinDef = RoleSkinCsv:get(skinId)
  local attr = m_player:getLivingAttrib()
  if attr and attr:hasBuff(2004) and skinId ~= 324 then
    attr:removeBuff(2004)
  end
  m_onTickCallback = threadpool:tick(Tick)
end

function script.Event.OnLeaveWorld(context)
  m_player = nil
  m_leaveWaterTimer = nil
  m_enterWaterTimer = nil
  UnRegTimer()
  if m_onTickCallback then
    threadpool:kick(m_onTickCallback)
  end
  m_onTickCallback = nil
end

function script.Event.OnEnterWater(context)
  print("[zain]: InWaterComponent onEnterWater")
  playEnterWaterSound()
end

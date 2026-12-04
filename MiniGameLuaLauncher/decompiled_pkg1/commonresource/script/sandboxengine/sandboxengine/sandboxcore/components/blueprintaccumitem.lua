local m_player
local m_itemId = 0
local m_accumNum = 0

function script.Event.OnInitItem(context)
  local data = context:GetParamData()
  m_player = tolua.cast(data.player, "ClientPlayer")
  m_itemId = data.itemId
  m_accumNum = 0
  return true
end

function script.Event.OnTrigger(context)
  if not m_player then
    return false
  end
  m_accumNum = 0
  local locomotion = m_player:getLocoMotion()
  local world = m_player:getWorld()
  if world and locomotion then
    local curPos = WCoord()
    local pos = locomotion:getPosition()
    local dir = locomotion:getLookDir()
    curPos.x = pos.x + 2 * BLOCK_SIZE * dir.x
    curPos.y = pos.y + 2 * BLOCK_SIZE * (dir.y + 0.5)
    curPos.z = pos.z + 2 * BLOCK_SIZE * dir.z
    world:getEffectMgr():playParticleEffectAsync("particles/item_zhishiqi.ent", curPos, 20, 0, 0, false)
  end
  return true
end

function script.Event.OnIsSuitCondition(context)
  if m_player:getCurToolID() ~= m_itemId then
    return false
  end
  m_accumNum = m_accumNum + 1
  return 11 <= m_accumNum
end

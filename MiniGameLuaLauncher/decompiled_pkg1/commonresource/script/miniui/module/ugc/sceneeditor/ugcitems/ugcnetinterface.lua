function UGCTreeItem_OnUse(player, world, x, y, z, dir)
  if UGCModeMgr and UGCModeMgr.UseSpecialItem then
    local uin = player:getUin()
    
    local index = player:GetTreeItemIndex() or 1
    local direction = player:getCameraLookDir()
    local eyePos = player:getEyePosition()
    local pos = Rainbow.Vector3f()
    pos.x = eyePos.x
    pos.y = eyePos.y
    pos.z = eyePos.z
    UGCModeMgr:UseSpecialItem(uin, UGCSPECIALITEM_TREE, index, direction, pos)
  end
  return true
end

function UGCRiverItem_OnUse(player, world, x, y, z, dir)
  if UGCModeMgr and UGCModeMgr.UseSpecialItem then
    local uin = player:getUin()
    local index = player:GetTreeItemIndex() or 1
    local direction = player:getCameraLookDir()
    local eyePos = player:getEyePosition()
    local pos = Rainbow.Vector3f()
    pos.x = eyePos.x
    pos.y = eyePos.y
    pos.z = eyePos.z
    UGCModeMgr:UseSpecialItem(uin, UGCSPECIALITEM_RIVER, index, direction, pos)
  end
  return true
end

function OnRiverItemUse(x, y, z, pworld, riverType)
  if riverType < 1 and 5 < riverType then
    return false
  end
  if not GetClientInfo():isPureServer() then
    standReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_MAINSCENE", "RiverMakerUse", "click", {
      standby1 = tostring(riverType)
    })
  end
  if riverType < 5 then
    return GenerateRiver1(x, y, z, pworld, riverType)
  else
    return GenerateRiver2(x, y, z, pworld)
  end
end

function GenerateRiver1(x, y, z, pworld, riverType)
  local r = 0
  if riverType == 1 then
    r = 0
  elseif riverType == 2 then
    r = 1
  elseif riverType == 3 then
    r = 2
  elseif riverType == 4 then
    r = 4
  end
  pworld:setBlockAll(x, y, z, BLOCK_STILL_WATER, 0)
  for i = 0, r do
    local curX = x + i
    pworld:setBlockAll(curX, y, z, BLOCK_STILL_WATER, 0)
    for j = 1, r - i do
      local curZ = z + j
      pworld:setBlockAll(curX, y, curZ, BLOCK_STILL_WATER, 0)
      curZ = z - j
      pworld:setBlockAll(curX, y, curZ, BLOCK_STILL_WATER, 0)
    end
    if i ~= 0 then
      curX = x - i
      pworld:setBlockAll(curX, y, z, BLOCK_STILL_WATER, 0)
      for j = 1, r - i do
        local curZ = z + j
        pworld:setBlockAll(curX, y, curZ, BLOCK_STILL_WATER, 0)
        curZ = z - j
        pworld:setBlockAll(curX, y, curZ, BLOCK_STILL_WATER, 0)
      end
    end
  end
  return true
end

function GenerateRiver2(x, y, z, pworld)
  return GenerateRiverSphere(x, y, z, pworld)
end

function GenerateRiverSphere(x, y, z, pworld)
  local r = 5
  local startX = x - r - 1
  local startY = y - r - 1
  local startZ = z - r - 1
  for l = 0, r * 2 + 1 do
    for w = 0, r * 2 + 1 do
      for h = 0, r + 1 do
        local pos = {
          x = startX + l,
          y = startY + h,
          z = startZ + w
        }
        local distance = math.pow(pos.x - x, 2) + math.pow(pos.y - y, 2) + math.pow(pos.z - z, 2)
        if distance < math.pow(r, 2) and not pworld:isBlockAir(pos.x, pos.y, pos.z) then
          pworld:setBlockAll(pos.x, pos.y, pos.z, BLOCK_STILL_WATER, 0)
        end
      end
    end
  end
  return true
end

function UGCGetBluePrintParam()
  local m_distance = 20
  local m_buildCountPerFrame = 32
  local m_buildingCount = 5
  if GetClientInfo():isPureServer() then
    m_buildCountPerFrame = 64
  end
  return m_distance, m_buildCountPerFrame, m_buildingCount
end

function UGCDownOfficeBluePrintAndLoad(key)
  GetInst("UgcBluePrintService"):DownOfficeBluePrintAndLoad(key)
end

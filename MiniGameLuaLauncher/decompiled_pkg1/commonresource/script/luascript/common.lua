DIR_NEG_X = 0
DIR_POS_X = 1
DIR_NEG_Z = 2
DIR_POS_Z = 3
DIR_NEG_Y = 4
DIR_POS_Y = 5
BLOCK_SIZE = 100
MAPID_GROUND = 0
MAPID_EARTHCORE = 1
MAPID_PLANETSPACE = 2
local SECTION_BLOCK = 16

function NeighborBlock(x, y, z, dir)
  if dir == DIR_NEG_X then
    return x - 1, y, z
  elseif dir == DIR_POS_X then
    return x + 1, y, z
  elseif dir == DIR_NEG_Z then
    return x, y, z - 1
  elseif dir == DIR_POS_Z then
    return x, y, z + 1
  elseif dir == DIR_NEG_Y then
    return x, y - 1, z
  else
    return x, y + 1, z
  end
end

local dirCoord = {
  -1,
  1,
  -1,
  1,
  -1,
  1
}

function NeighborBlockXYZ(xyz, dir, num)
  if dir < DIR_NEG_X or dir > DIR_POS_Y then
    return xyz
  end
  return dirCoord[dir + 1] * num + xyz
end

function NeighborBlock2(x, y, z, dir)
  if dir == DIR_NEG_X then
    return x + 1, y, z
  elseif dir == DIR_POS_X then
    return x - 1, y, z
  elseif dir == DIR_NEG_Z then
    return x, y, z + 1
  elseif dir == DIR_POS_Z then
    return x, y, z - 1
  elseif dir == DIR_NEG_Y then
    return x, y + 1, z
  else
    return x, y - 1, z
  end
end

function BlockCenterCoord(x, y, z)
  return x * BLOCK_SIZE + BLOCK_SIZE / 2, y * BLOCK_SIZE + BLOCK_SIZE / 2, z * BLOCK_SIZE + BLOCK_SIZE / 2
end

function BlockBottomCoord(x, y, z)
  return x * BLOCK_SIZE + BLOCK_SIZE / 2, y * BLOCK_SIZE, z * BLOCK_SIZE + BLOCK_SIZE / 2
end

function CoordDivBlock(x, y, z)
  x = x or 0
  y = y or 0
  z = z or 0
  return math.floor(x / BLOCK_SIZE), math.floor(y / BLOCK_SIZE), math.floor(z / BLOCK_SIZE)
end

function CoordDivSection(x)
  local cx = x / SECTION_BLOCK
  if x < 0 then
    cx = cx - 1
  end
  return cx
end

function BlockDivSection(x)
  return CoordDivSection(CoordDivBlock(x))
end

function ReverseDirection(dir)
  if dir == DIR_NEG_X then
    return DIR_POS_X
  elseif dir == DIR_POS_X then
    return DIR_NEG_X
  elseif dir == DIR_NEG_Z then
    return DIR_POS_Z
  elseif dir == DIR_POS_Z then
    return DIR_NEG_Z
  elseif dir == DIR_NEG_Y then
    return DIR_POS_Y
  else
    return DIR_NEG_Y
  end
end

function LeftOnPlaceDir(nx, ny, nz, placedir)
  if placedir == DIR_NEG_X then
    return nx, ny, nz + 1
  elseif placedir == DIR_POS_X then
    return nx, ny, nz - 1
  elseif placedir == DIR_NEG_Z then
    return nx - 1, ny, nz
  else
    return nx + 1, ny, nz
  end
end

function RightOnPlaceDir(nx, ny, nz, placedir)
  if placedir == DIR_NEG_X then
    return nx, ny, nz - 1
  elseif placedir == DIR_POS_X then
    return nx, ny, nz + 1
  elseif placedir == DIR_NEG_Z then
    return nx + 1, ny, nz
  else
    return nx - 1, ny, nz
  end
end

function RollPoint(x)
  return math.random() <= x / 100
end

function GenRandomFloat()
  return math.random()
end

function CanBlockBurnWithOxygen(world, x, y, z)
  if world:getCurMapID() < MAPID_PLANETSPACE then
    return world:getBlockID(x, y, z) == 0
  else
    return world:getBlockID(x, y, z) == BLOCK_PLANTSPACE_OXYGEN
  end
end

BigMushroom_Data_Top = {
  4,
  2,
  7,
  0,
  12,
  1,
  5,
  3,
  6
}
BigMushroom_Data_Negx = {
  8,
  -1,
  9,
  8,
  -1,
  9,
  4,
  0,
  5
}
BigMushroom_Data_Posx = {
  11,
  -1,
  10,
  11,
  -1,
  10,
  7,
  1,
  6
}
BigMushroom_Data_Negz = {
  8,
  -1,
  11,
  8,
  -1,
  11,
  4,
  2,
  7
}
BigMushroom_Data_Posz = {
  9,
  -1,
  10,
  9,
  -1,
  10,
  5,
  3,
  6
}

function PlaceBigMushroomBlock(x, y, z, id, data)
  if CurWorld:getBlockID(x, y, z) == 0 then
    CurWorld:setBlockAll(x, y, z, id, data)
  end
end

function CheckBigMushroomSpace(ox, oy, oz, height)
  for i = 1, height do
    if CurWorld:getBlockID(ox, oy + i, oz) > 0 then
      return false
    end
  end
  return true
end

function PlaceBigMushroom(ox, oy, oz, height, leaf, leaf_center, stem)
  if not CheckBigMushroomSpace(ox, oy, oz, height) then
    return
  end
  for i = 0, height - 2 do
    CurWorld:setBlockAll(ox, oy + i, oz, stem, 0)
  end
  for z = -1, 1 do
    for x = -1, 1 do
      if x == 0 and z == 0 then
        PlaceBigMushroomBlock(ox, oy + height - 1, oz, leaf_center, DIR_POS_Y)
      else
        bdata = BigMushroom_Data_Top[(z + 1) * 3 + x + 1 + 1]
        PlaceBigMushroomBlock(ox + x, oy + height - 1, oz + z, leaf, bdata)
      end
    end
  end
  for y = -1, 1 do
    newy = oy + height - 3 + y
    for z = -1, 1 do
      if y <= 0 and z == 0 then
        PlaceBigMushroomBlock(ox - 2, newy, oz, leaf_center, DIR_NEG_X)
        PlaceBigMushroomBlock(ox + 2, newy, oz, leaf_center, DIR_POS_X)
      else
        bdata = BigMushroom_Data_Negx[(y + 1) * 3 + z + 1 + 1]
        PlaceBigMushroomBlock(ox - 2, newy, oz + z, leaf, bdata)
        bdata = BigMushroom_Data_Posx[(y + 1) * 3 + z + 1 + 1]
        PlaceBigMushroomBlock(ox + 2, newy, oz + z, leaf, bdata)
      end
    end
  end
  for y = -1, 1 do
    newy = oy + height - 3 + y
    for x = -1, 1 do
      if y <= 0 and x == 0 then
        PlaceBigMushroomBlock(ox, newy, oz - 2, leaf_center, DIR_NEG_Z)
        PlaceBigMushroomBlock(ox, newy, oz + 2, leaf_center, DIR_POS_Z)
      else
        bdata = BigMushroom_Data_Negz[(y + 1) * 3 + x + 1 + 1]
        PlaceBigMushroomBlock(ox + x, newy, oz - 2, leaf, bdata)
        bdata = BigMushroom_Data_Posz[(y + 1) * 3 + x + 1 + 1]
        PlaceBigMushroomBlock(ox + x, newy, oz + 2, leaf, bdata)
      end
    end
  end
end

BigMushroomBrown_Top = {
  {
    -1,
    4,
    2,
    2,
    2,
    7,
    -1
  },
  {
    0,
    8,
    8,
    8,
    8,
    8,
    1
  },
  {
    0,
    8,
    8,
    8,
    8,
    8,
    1
  },
  {
    0,
    8,
    8,
    8,
    8,
    8,
    1
  },
  {
    0,
    8,
    8,
    8,
    8,
    8,
    1
  },
  {
    0,
    8,
    8,
    8,
    8,
    8,
    1
  },
  {
    -1,
    5,
    3,
    3,
    3,
    6,
    -1
  }
}

function PlaceBigMushroomBrown(ox, oy, oz, height, leaf, leaf_center, stem)
  if not CheckBigMushroomSpace(ox, oy, oz, height) then
    return
  end
  for i = 0, height - 2 do
    CurWorld:setBlockAll(ox, oy + i, oz, stem, 0)
  end
  for z = -3, 3 do
    for x = -3, 3 do
      bdata = BigMushroomBrown_Top[z + 4][x + 4]
      if bdata == 8 then
        PlaceBigMushroomBlock(ox + x, oy + height - 1, oz + z, leaf_center, DIR_POS_Y)
      elseif 0 <= bdata then
        PlaceBigMushroomBlock(ox + x, oy + height - 1, oz + z, leaf, bdata)
      end
    end
  end
end

function Utf8StringSub(str, numChar)
  if not str then
    return ""
  end
  local lenInByte = #str
  local count = 0
  local i = 1
  while true do
    local curByte = string.byte(str, i)
    if lenInByte < i then
      break
    end
    local byteCount = 1
    if 0 < curByte and curByte < 128 then
      byteCount = 1
    elseif 128 <= curByte and curByte < 224 then
      byteCount = 2
    elseif 224 <= curByte and curByte < 240 then
      byteCount = 3
    elseif 240 <= curByte and curByte <= 247 then
      byteCount = 4
    else
      break
    end
    i = i + byteCount
    count = count + 1
    if numChar == count then
      break
    end
  end
  return string.sub(str, 1, i - 1)
end

function Utf8StringSubByWidth(str, width_max, addDot)
  local lenInByte = #tostring(str)
  if width_max >= lenInByte then
    return str
  end
  if addDot == nil then
    addDot = true
  end
  local width = 0
  local allByteCount = 1
  local strLen = 0
  while lenInByte >= allByteCount do
    local curByte = string.byte(str, allByteCount)
    local byteCount = 0
    if 224 <= curByte then
      width = width + 2
      byteCount = 3
    else
      width = width + 1
      byteCount = 1
    end
    strLen = strLen + 1
    allByteCount = allByteCount + byteCount
    if width_max <= width then
      if addDot then
        return Utf8StringSub(str, strLen) .. "..."
      else
        return Utf8StringSub(str, strLen)
      end
    end
  end
  return str
end

function Utf8StringLen(str)
  local lenInByte = #str
  local count = 0
  local i = 1
  while true do
    local curByte = string.byte(str, i)
    if lenInByte < i then
      break
    end
    local byteCount = 1
    if 0 < curByte and curByte < 128 then
      byteCount = 1
    elseif 128 <= curByte and curByte < 224 then
      byteCount = 2
    elseif 224 <= curByte and curByte < 240 then
      byteCount = 3
    elseif 240 <= curByte and curByte <= 247 then
      byteCount = 4
    else
      break
    end
    i = i + byteCount
    count = count + 1
  end
  return count
end

function Utf8StringInsert(str, numChar, char_)
  local lenInByte = #str
  local count = 0
  local i = 1
  while true do
    local curByte = string.byte(str, i)
    if lenInByte < i then
      break
    end
    local byteCount = 1
    if 0 < curByte and curByte < 128 then
      byteCount = 1
    elseif 128 <= curByte and curByte < 224 then
      byteCount = 2
    elseif 224 <= curByte and curByte < 240 then
      byteCount = 3
    elseif 240 <= curByte and curByte <= 247 then
      byteCount = 4
    else
      break
    end
    i = i + byteCount
    count = count + 1
    if numChar == count then
      break
    end
  end
  local f1 = string.sub(str, 1, i - 1)
  local f2 = string.sub(str, i)
  return f1 .. char_ .. f2
end

function ClientNeedDevelopmentMask()
  return true
end

local function IsParamNumber(...)
  local param = {
    ...
  }
  if next(param) == nil then
    return false
  end
  local num = 0
  for k, v in pairs(param) do
    num = num + 1
    if type(v) ~= "number" then
      return false
    end
  end
  return num == #param
end

function Direction2PitchYaw(x, y, z)
  if not IsParamNumber(x, y, z) then
    return 0, 0
  end
  local yaw = math.atan2(-x, -z)
  yaw = math.deg(yaw)
  local r = math.sqrt(x * x, z * z)
  local pitch = math.atan2(y, r)
  pitch = -math.deg(pitch)
  return yaw, pitch
end

function PitchYaw2Direction(yaw, pitch)
  if not IsParamNumber(yaw, pitch) then
    return 0, 0, 0
  end
  yaw = math.rad(yaw)
  pitch = math.rad(pitch)
  local y = -math.sin(pitch)
  local r = math.cos(pitch)
  local x = -r * math.sin(yaw)
  local z = -r * math.cos(yaw)
  return x, y, z
end

function WrapAngleTo180(a)
  if not IsParamNumber(a) then
    return a
  end
  local da = math.fmod(a, 360)
  if 180 <= da then
    da = da - 360
  end
  if da < -180 then
    da = da + 180
  end
  return da
end

function math.clamp(value, min, max)
  if not IsParamNumber(value, min, max) then
    return value
  end
  if value < min then
    return min
  elseif max < value then
    return max
  else
    return value
  end
end

function math.lerp(from, to, t)
  if not IsParamNumber(from, to, t) then
    return from
  end
  t = math.clamp(t, 0, 1)
  return from * (1 - t) + to * t
end

function math.approximately(a, b)
  if not IsParamNumber(a, b) then
    return false
  end
  return math.abs(b - a) < math.max(1.0E-6 * math.max(math.abs(a), math.abs(b)), 9.4039548E-38)
end

function WrapAngleToSameSign(dstAngle, srcAngle)
  local absAngle = math.abs(dstAngle - srcAngle)
  if absAngle < 180 then
    return dstAngle
  end
  if 0 < dstAngle and srcAngle < 0 then
    dstAngle = dstAngle - 360
  end
  if dstAngle < 0 and 0 < srcAngle then
    dstAngle = dstAngle + 360
  end
  return dstAngle
end

function RefreshStrengthConsumptionCfg()
  if not LuaConstants or not WorldMgr then
    return
  end
  local modeIdx = 1
  if WorldMgr:isEasyMode() then
    modeIdx = 2
  elseif WorldMgr:isSurviveMode() then
    modeIdx = 1
  end
  local list = LuaConstants:get().strengthConsumptionCfg
  for i, cfg in ipairs(list) do
    if modeIdx == i then
      local c = LuaInterface:get_lua_const()
      for _k, _v in pairs(cfg) do
        c[_k] = _v
      end
    end
  end
end

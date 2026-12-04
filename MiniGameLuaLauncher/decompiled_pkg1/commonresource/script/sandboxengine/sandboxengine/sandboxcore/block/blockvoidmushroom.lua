local BaseClsName = "BlockBase"
local BlockVoidMushroom = SandboxClass:Class("BlockVoidMushroom", BaseClsName)

function BlockVoidMushroom:destroy()
  self._superList[BaseClsName].destroy(self)
  BlockUtil:OGRE_RELEASE(self.m_Mtl)
end

function BlockVoidMushroom:constructor(root)
  self._superList[BaseClsName].constructor(self, root)
end

local localCfg = {
  height = -1,
  radius = -1,
  factor = 0.6,
  min_limit_speed = 20,
  speed = 100,
  getGebounceSpeed = function(fallSpeed, fallDist)
    return fallSpeed * (math.sqrt(fallDist / 2900) + 0.65)
  end
}

local function GetVoidMushroomCfg()
  return localCfg
end

function BlockVoidMushroom_GetCfg()
  local height = -1
  local radius = -1
  local cfg = GetVoidMushroomCfg()
  if cfg then
    height = cfg.height
    radius = cfg.radius
  end
  return height, radius
end

function BlockVoidMushroom_GetJumpCfg()
  local factor = 0.6
  local min_limit_speed = 5
  local cfg = GetVoidMushroomCfg()
  if cfg then
    factor = cfg.factor
    min_limit_speed = cfg.min_limit_speed
  end
  return factor, min_limit_speed
end

function BlockVoidMushroom_GetJumpSpeed()
  local speed = 0
  local cfg = GetVoidMushroomCfg()
  if cfg then
    speed = cfg.speed
  end
  return speed
end

function BlockVoidMushroom_GetRebounceSpeed(fallSpeed, fallDist)
  local rebounceSpeed = 0
  local cfg = GetVoidMushroomCfg()
  if cfg then
    rebounceSpeed = cfg.getGebounceSpeed(fallSpeed, fallDist)
  end
  return rebounceSpeed
end

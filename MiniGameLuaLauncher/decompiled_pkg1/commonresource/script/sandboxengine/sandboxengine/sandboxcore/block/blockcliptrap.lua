local BaseClsName = "BlockBase"
local BlockClipTrap = SandboxClass:Class("BlockClipTrap", BaseClsName)

function BlockClipTrap:destroy()
  self._superList[BaseClsName].destroy(self)
  BlockUtil:OGRE_RELEASE(self.m_Mtl)
end

function BlockClipTrap:constructor(root)
  self._superList[BaseClsName].constructor(self, root)
end

local localCfg = {
  buffCfg = {
    ID = 110,
    LV = 1,
    ATK_POINT = 10,
    COST_TIME = -1
  },
  containerOffset = {
    x = 50,
    y = -1,
    z = 50
  },
  angle = {
    getAngleX = function(dir)
      return 0
    end,
    getAngleY = function(dir)
      local angleList = {
        90,
        -90,
        0,
        180
      }
      return angleList[dir + 1]
    end,
    getAngleZ = function(dir)
      return 0
    end
  },
  scale = 1.6
}

function BlockClipTrap_GetBuffData()
  local buffid, bufflv, atkpoint, second
  local cfg = localCfg
  if cfg and cfg.buffCfg then
    buffid = cfg.buffCfg.ID
    bufflv = cfg.buffCfg.LV
    atkpoint = cfg.buffCfg.ATK_POINT
    second = cfg.buffCfg.COST_TIME
  end
  return buffid, bufflv, second
end

function BlockClipTrap_GetModelCfg(dir)
  local xOffset = 0
  local yOffset = 0
  local zOffset = 0
  local xAngle = 0
  local yAngle = 0
  local zAngle = 0
  local scale = 1
  local cfg = localCfg
  if cfg then
    if cfg.containerOffset then
      xOffset = cfg.containerOffset.x
      yOffset = cfg.containerOffset.y
      zOffset = cfg.containerOffset.z
    end
    if cfg.angle then
      xAngle = cfg.angle.getAngleX(dir)
      yAngle = cfg.angle.getAngleY(dir)
      zAngle = cfg.angle.getAngleZ(dir)
    end
    if cfg.scale then
      scale = cfg.scale
    end
  end
  return xOffset, yOffset, zOffset, xAngle, yAngle, zAngle, scale
end

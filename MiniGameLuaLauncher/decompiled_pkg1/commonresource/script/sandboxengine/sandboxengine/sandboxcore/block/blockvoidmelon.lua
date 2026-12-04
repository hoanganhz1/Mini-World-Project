local BaseClsName = "BlockBase"
local BlockVoidMelon = SandboxClass:Class("BlockVoidMelon", BaseClsName)

function BlockVoidMelon:destroy()
  self._superList[BaseClsName].destroy(self)
  BlockUtil:OGRE_RELEASE(self.m_Mtl)
end

function BlockVoidMelon:constructor(root)
  self._superList[BaseClsName].constructor(self, root)
end

local localCfg = {
  scale = 3.6,
  yaw = 0,
  pitch = 90,
  roll = 0,
  yOffset = 0
}

function BlockVoidMelon_GetScale()
  local scale = 1
  local cfg = localCfg
  if cfg then
    scale = cfg.scale
  end
  return scale
end

function BlockVoidMelon_GetEular()
  local yaw, pitch, roll
  local cfg = localCfg
  if cfg then
    yaw = cfg.yaw
    pitch = cfg.pitch
    roll = cfg.roll
  end
  return yaw, pitch, roll
end

function BlockVoidMelon_yOffset()
  local yOffset = 0
  local cfg = localCfg
  if cfg then
    yOffset = cfg.yOffset
  end
  return yOffset
end
